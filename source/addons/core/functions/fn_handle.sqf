// Unscheduled, called only by the server's ordered queue drain.
if (!isServer || {isRemoteExecuted}) exitWith {};
params ["_u","_a","_op","_ticket","_extra","_peer"];
if (!alive _u || {!alive _a} || {isMultiplayer && {owner _u != _peer}}) exitWith {};
private _world = localNamespace getVariable "SLPO_world";
private _fi = _world findIf {(_x # 0) == _a};
private _cargo = [_u,_a] call SLPO_fnc_seat;
if (_fi < 0) then {
    if (_cargo > 0 && {_ticket == 0} && {_op == "stand"}) then {
        private _board = +SLPO_blank;
        _board set [4,SLPO_mode];
        _fi = _world pushBack [_a,_board,[],[[0,-1],[0,-1]],[0,0],[0,1] apply {[_a,_x] call SLPO_fnc_phase}];
    };
};
if (_fi < 0) exitWith {};
private _f = _world # _fi;
_f params ["","_b","_rows","_locks"];
_b params ["_roles","_lamps","_votes","","_mode"];
private _idx = _rows findIf {(_x # 0) == _u};
private _r = _rows param [_idx max 0,[]];
if (_idx < 0) then {_r = []};
if (_ticket != (_r param [6,0])) exitWith {};
// Locality can move between the last maintenance pass and the fast walk
// queue. A new owner cannot continue the previous owner's cabin ticket.
if (_idx >= 0 && {_r # 12 != _peer}) exitWith {};
if (_idx < 0 && {(_world findIf {((_x # 2) findIf {(_x # 0) == _u}) >= 0}) >= 0}) exitWith {};
private _role = _roles find _u;
private _stage = _r param [1,0];
if (_stage > 0 && {_stage < 3} && {_op != "abort"} && {([_u] call SLPO_fnc_plane) != _a}) exitWith {};
// Recheck the server's own reservation when the owner has finished the
// replication hold. A delayed or repeated challenge must never renew it.
if (_op == "confirmSeat") exitWith {
    if (_stage != 4 || {(_r param [17,-1]) != _ticket} ||
        {(_r param [19,-1]) == _ticket} || {objectParent _u != (_r # 14) # 2} ||
        {([_u] call SLPO_fnc_plane) != _a}) exitWith {};
    _r set [19,_ticket];
    private _seat = _r # 7;
    private _ok = diag_tickTime < (_r # 18) && {!isNull ((_r # 14) # 2)} &&
        {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])} &&
        {_rows findIf {(_x # 0) != _u && {_x # 1 == 4} && {_x # 7 == _seat}} < 0} &&
        {[_a,_seat] call SLPO_fnc_vacant};
    if (!_ok) then {_r set [18,0]};
    _u setVariable ["SLPO_vacancy",[_ticket,_ok,_ok],_peer];
    if (SLPO_debug) then {diag_log format ["[SLPO] final seat check %1",[_ticket,_seat,_ok]]};
};
if (_op in ["released","abort","seated","resumeStand"]) exitWith {
    if (_idx < 0) exitWith {};
    if (_op == "abort" || {_op == "released" && {_stage == 3}}) then {
        if (SLPO_evaluation && {_op == "released"}) then {[_a,"release",_r] call SLPO_fnc_evaluate};
        if (_op == "released" && {_r param [20,false]} && {SLPO_jumpInterval > 0}) then {
            // Start only on confirmed physical separation. Jumpmasters and
            // the opposite door remain usable during the ordinary-jumper gap.
            (_f # 4) set [_r # 8,diag_tickTime+SLPO_jumpInterval];
            (_b # 7) set [_r # 8,true];
        };
        if (_role >= 0) then {[_f,_role] call SLPO_fnc_clear};
        [_f,_r,true] call SLPO_fnc_publish;
    };
    // The owner's receipt can beat native parent replication to the server.
    // Keep it on this return only. No permission or timeout is renewed.
    if (_stage == 4 && {_op in ["resumeStand","seated"]} && {isNull objectParent _u}) exitWith {
        if (((_r param [21,[]]) param [0,-1]) != _ticket) then {
            _r set [21,[_ticket,_op]];
            if (SLPO_debug) then {diag_log format ["[SLPO] parent pending %1 %2",_ticket,_op]};
        };
    };
    if (_op == "resumeStand" && {_stage == 4} && {([_u] call SLPO_fnc_plane) == _a} &&
        {objectParent _u == (_r # 14) # 2}) then {
        _r set [1,1];
        _r set [11,diag_tickTime];
        [_f,_r] call SLPO_fnc_publish;
    };
    if (_op == "seated" && {_stage == 4} && {_cargo > 0} && {_cargo == _r # 7}) then {
        _r set [1,0]; _r set [7,_cargo];
        [_f,_r,_role < 0] call SLPO_fnc_publish;
    };
};
if (_op == "move") exitWith {
    // Frame-end moves can precede the next invalid-row sweep.
    if (_stage != 1 || {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]}) exitWith {};
    // A 40 ms sender can be sampled on consecutive 31 ms server frames.
    // Carry at most one interval of credit, keeping the 35 ms sustained
    // budget and refusing same-frame duplicates. Index 16 stays private.
    private _arrival = diag_tickTime;
    private _elapsed = _arrival - (_r # 11);
    private _next = (_r param [16,_arrival-0.035]) max (_arrival-0.035);
    if (_elapsed < 0.015 || {_arrival < _next}) exitWith {};
    _r set [16,_next+0.035];
    private _from = _r # 2;
    private _want = [_extra # 0,_extra # 1,SLPO_deck];
    private _p = [_from,_want,_r # 4,_a,_u,_rows] call SLPO_fnc_constrain;
    if (_want distance2D _p > 0.075 || {_from distance2D _p > (SLPO_pace * (1.1 min _elapsed) + 0.24)}) exitWith {
        [_f,_r] call SLPO_fnc_publish;
    };
    // A movement sample can predate the handover. Never trust a client yaw.
    _r set [2,_p]; _r set [11,diag_tickTime];
    private _pose = [_ticket,_p,_r # 3];
    // Publish a reduced foot speed only after the ordinary route, rate and
    // range checks. A correction has no reliable cadence of its own.
    if (count _extra == 4 && {_want distance2D _p < 0.001} && {_from distance2D _p > 0.001}) then {
        private _normal = SLPO_pace * (1 - (0.27 min ((load _u) * 0.24)));
        if ((_extra # 3) > 0 && {(_extra # 3) < _normal}) then {_pose pushBack (_extra # 3)};
    };
    _u setVariable ["SLPO_pose",_pose,true];
};
// A plausible path alone does not grant access at a door. Confirm the replicated
// body as well. Allow for a few network frames, never a walk from another row.
if (_stage == 1 && {_op in ["lean","open","close","green","hook","jump","auto","sit","left","right","ready","safety","aid","acceptAid"]} && {
    (_a worldToModel ASLToAGL getPosASL vehicle _u) distance (_r # 2) > 0.43
}) exitWith {[_f,_r] call SLPO_fnc_publish};
if !([_u,_a,_op,_b,_r] call SLPO_fnc_allowed) exitWith {};
// The private inspection report stays on the wearer's machine. Mirror
// just a fixed left-arm cue. No inventory, target, report or new ticket.
if (_op == "checkMotion") exitWith {
    _extra params ["_serial","_start"];
    private _last = _u getVariable ["SLPO_cue",[]];
    if (!_start) exitWith {
        // A cancellation cannot retract another check or a hand signal.
        if ((_last param [3,-1]) == _serial && {_last # 0 == _ticket} && {_last # 1 == 7}) then {
            _u setVariable ["SLPO_cue",[_ticket,-1,_last # 2,_serial],true];
        };
    };
    if (!SLPO_checks || {serverTime - (_last param [2,-1]) < 0.50}) exitWith {};
    _u setVariable ["SLPO_cue",[_ticket,7,serverTime,_serial],true];
};
if (_op == "handSignal") exitWith {
    if (count _extra != 1 || {!(_extra # 0 in [0,1,2,3,4,5,6])}) exitWith {};
    private _last = _u getVariable ["SLPO_cue",[]];
    if (count _last == 3 && {serverTime - (_last # 2) < 0.50}) exitWith {};
    _u setVariable ["SLPO_cue",[_ticket,_extra # 0,serverTime],true];
};
// Readiness is advisory and never a release vote. A helper can offer one
// action at a time. Only the intended recipient can accept on their own trip.
if (_op == "aid") exitWith {
    private _jumper = [_u,_a,_b] call SLPO_fnc_peer;
    private _other = _rows findIf {_x # 0 == _jumper};
    if (_other < 0 || {isNull _jumper}) exitWith {};
    private _subject = _rows # _other;
    private _pack = unitBackpack _jumper;
    private _line = parseNumber ((_subject # 2) # 0 > 0);
    // The subject can change equipment or hook status between the wheel
    // action and the server tick. Never reinterpret a request for that kit.
    if (isNull _pack || {_extra isNotEqualTo [_jumper,_subject # 6,_pack]} ||
        {_line != parseNumber ((_r # 2) # 0 > 0)} || {(_b # 1) # _line} ||
        {_subject # 4 >= 0 && {_subject # 13 != _pack}}) exitWith {};
    private _command = ["hook","off"] select (_subject # 4 >= 0);
    if (_subject # 1 != 1 || {_subject # 12 != owner _jumper} ||
        {(_a worldToModel ASLToAGL getPosASL vehicle _jumper) distance (_subject # 2) > 0.43} ||
        {!([_jumper,_a,_command,_b,_subject] call SLPO_fnc_allowed)}) exitWith {};
    _b set [11,[_u,_jumper,_subject # 6,_command,serverTime+10,(_b # 3)+1,_pack,_line]];
    [_f] call SLPO_fnc_publish;
};
// A delayed response to an earlier offer can never accept a later one.
if (_op in ["acceptAid","declineAid"] && {_extra isNotEqualTo [(_b # 11) # 5]}) exitWith {};
if (_op == "acceptAid" && {
    private _helper = _b # 10;
    _rows findIf {_x # 0 == _helper && {_x # 1 == 1} && {_x # 12 == owner _helper} &&
        {(_a worldToModel ASLToAGL getPosASL vehicle _helper) distance (_x # 2) <= 0.43}} < 0
}) exitWith {};
if (_op == "declineAid") exitWith {
    _b set [11,[]];
    [_f] call SLPO_fnc_publish;
};
if (_op == "acceptAid") then {
    _op = (_b # 11) # 3;
    _b set [11,[]];
};
if (_op == "auto" && {
    private _door = _r # 4;
    private _target = SLPO_first # _door;
    private _out = [([-1,1] select _door)*SLPO_jamb,SLPO_doorY,SLPO_deck];
    // A stale green cannot authorize a later pass. The row and physical support
    // must both be here, even when more than one request arrives in a frame.
    _extra isNotEqualTo [SLPO_autoJump,(_b # 8) # _door] ||
    {objectParent _u != (_r # 14) # 2} ||
    {(_a worldToModel ASLToAGL getPosASL vehicle _u) distance2D _target > (SLPO_jumpRange min 0.38)+0.075} ||
    {_rows findIf {
        _x # 0 != _u && {_x # 1 in [1,2,3]} && {
            (_x # 2) distance2D _out < ((_r # 2) distance2D _out) && {(_x # 2) distance2D _target < 0.60}
        }
    } >= 0}
}) exitWith {};
if (_idx < 0) then {
    _r = [_u,0,[0,0,0],180,-1,"",0,_cargo,-1,0,diag_tickTime,diag_tickTime,_peer,objNull];
    _rows pushBack _r;
};
private _publishRow = true;
private _remove = false;
private _p = _r # 2;
private _side = parseNumber ((_p # 0) > 0);
switch _op do {
    case "ready";
    case "waitStick": {
        _publishRow = false;
        (_b # 9) set [_role,_op == "ready"];
    };
    case "safety": {_b set [10,_u]};
    case "leaveSafety": {_b set [10,objNull]};
    case "left";
    case "right": {_roles set [_side,_u]; _r set [3,0]};
    case "give": {[_f,_role] call SLPO_fnc_clear; _r set [3,180]; _remove = _stage == 0};
    case "stand": {
        private _seat = SLPO_seats # _cargo;
        private _pos = +(SLPO_aisles # _cargo);
        if (_rows findIf {(_x # 1) in [1,2] && {(_x # 2) distance2D _pos < 0.61}} >= 0) then {
            _remove = _role < 0;
        } else {
            // Persistent support owned and retired by this server, even after a disconnect.
            private _model = "\x\slpo\addons\core\art\slpo_pivot.p3d";
            private _root = createSimpleObject [_model,getPosASL _a,false];
            private _tip = createSimpleObject [_model,getPosASL _a,false];
            // Rotate a SimpleObject, keeping the network vehicle fixed in its frame.
            // Otherwise periodic vehicle snapshots interrupt a locally interpolated turn.
            private _swivel = createSimpleObject [_model,getPosASL _a,false];
            private _place = createVehicle ["SLPO_CabinPlace",[0,0,500],[],0,"CAN_COLLIDE"];
            if (isNull _root || {isNull _tip} || {isNull _swivel} || {isNull _place}) exitWith {
                {deleteVehicle _x} forEach [_root,_tip,_place,_swivel];
                _remove = _role < 0;
            };
            _root attachTo [_a,SLPO_origin];
            _tip attachTo [_root,[0,SLPO_arm,0]];
            _place disableCollisionWith _a;
            _swivel attachTo [_tip,[0,SLPO_arm,0]];
            _place attachTo [_swivel,[0,0,0]];
            _place lock 2;
            if (isClass (configFile >> "CfgPatches" >> "tfar_core")) then {
                _place setVariable ["TFAR_defaultIntercomSlot",-1,true];
            };
            _r set [14,[_root,_tip,_place,_swivel]];
            private _facing = [180,0] select (_role >= 0);
            [objNull,_r # 14,[_seat # 0,_seat # 1,SLPO_deck],_facing] call SLPO_fnc_pivot;
            // Wait for the remote passenger to occupy this support before
            // transferring the swivel. A creation-frame handoff can be rejected.
            _r set [15,if (!local _u && {_peer > 2}) then {[diag_tickTime+0.2,0]} else {[]}];
            _r set [1,1]; _r set [2,_pos]; _r set [3,_facing]; _r set [7,_cargo]; _r set [11,diag_tickTime];
        };
    };
    case "sit": {
        // Another seated return may still be animated. Reserve the seat
        // in the ordered server queue before the engine marks it occupied.
        private _held = (_rows select {(_x # 1) == 4}) apply {_x # 7};
        private _seat = [_u,_a,_p,_held] call SLPO_fnc_seat;
        if (_seat > 0) then {
            _r set [1,4]; _r set [7,_seat];
        };
    };
    case "open";
    case "close": {
        _publishRow = false;
        private _goal = parseNumber (_op == "open");
        if (_goal == 1 || {_rows findIf {(_x # 1) in [2,3] && {(_x # 8) == _role}} < 0}) then {
            _locks set [_role,[diag_tickTime + 14,_goal]];
            _a animateSource [SLPO_sources # _role,_goal];
        };
    };
    case "lean": {
        if (_rows findIf {(_x # 0) != _u && {(_x # 1) in [1,2]} && {(_x # 2) distance2D (SLPO_stations # _role) < 0.55}} < 0) then {
            _r set [1,2]; _r set [2,SLPO_stations # _role]; _r set [8,_role];
        };
    };
    case "inside": {
        _r set [1,1]; _r set [3,0];
        _locks set [_role,[diag_tickTime + 0.31,-1]];
    };
    case "red";
    case "green": {
        _publishRow = false;
        if (_op == "red") then {
            if (_mode == 0) then {(_b # 9) set [_role,false]} else {_b set [9,[false,false]]};
        };
        private _result = [_mode,_role,_op == "green",_roles,_lamps,_votes] call SLPO_fnc_signal;
        {
            if (_x && {!(_lamps # _forEachIndex)}) then {(_b # 8) set [_forEachIndex,(_b # 3)+1]};
        } forEach (_result # 0);
        _b set [1,_result # 0]; _b set [2,_result # 1];
    };
    case "hook": {
        _r set [4,_side]; _r set [5,backpack _u]; _r set [13,unitBackpack _u];
    };
    case "off": {_r set [4,-1]; _r set [5,""]; _r set [13,objNull]};
    case "auto";
    case "jump": {
        if (_stage == 2) then {_side = _role};
        // Atomic commit. Retain hookup, equipment identity and life through physical release.
        if ((_r # 4) >= 0 && {unitBackpack _u != (_r # 13)}) exitWith {};
        _r set [20,_role < 0];
        _r set [1,3]; _r set [8,_side]; _r set [9,SLPO_delay];
        // Hold this opening only until confirmed clear. Four seconds is the
        // stale transition timeout, never a scripted interval between jumpers.
        _locks set [_side,[diag_tickTime + 4.1,-2]];
        if (_role >= 0) then {[_f,_role] call SLPO_fnc_clear};
    };
};
[_f,[_r,[]] select (!_publishRow),_remove] call SLPO_fnc_publish;
if (SLPO_evaluation && {_op in ["auto","jump"]} && {_r # 1 == 3}) then {
    [_a,"commit",_r] call SLPO_fnc_evaluate;
};
