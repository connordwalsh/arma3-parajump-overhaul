// Owner-only controller. Explicit subject also permits isolated non-player engine tests.
params ["_u"];
if (isNull _u || {!local _u} || {isRemoteExecuted}) exitWith {};
private _now = diag_tickTime;
private _timer = _u getVariable ["SLPO_timer",[]];
if (_timer isNotEqualTo []) then {
    _timer params ["_life","","","_id","_object","_bag","_when","_delay"];
    // The release can outlive its server row, but never another trip or
    // a replaced main. Consume the timer before invoking the native action.
    private _live = _u getVariable ["SLPO_trip",[]];
    private _valid = _life == _u && {alive _u} && {!isNull _object} &&
        {_live isEqualTo [] || {(_live # 6)==_id && {_live # 1 == 3}}} && {isNull objectParent _u} && {isNull attachedTo _u} &&
        {unitBackpack _u == _object} && {[_u,_bag] call SLPO_fnc_usable} && {!isTouchingGround _u};
    if (!_valid || {_now >= _when+_delay}) then {
        _u setVariable ["SLPO_timer",nil];
        if (_valid) then {
            _u action ["OpenParachute",_u];
            if (SLPO_debug) then {diag_log format ["[SLPO] opening %1",[_id,_bag,diag_tickTime,_delay]]};
            if (SLPO_debug) then {diag_log format ["[SLPO] command %1 elapsed %2 target %3",_id,_now-_when,_delay]};
        };
    };
};
private _collision = _u getVariable ["SLPO_collision",[]];
if (count _collision > 0 && {_now >= _collision # 1 || {!alive _u}}) then {
    if (!isNull (_collision # 0)) then {_u enableCollisionWith (_collision # 0)};
    _u setVariable ["SLPO_collision",nil];
};
private _r = _u getVariable ["SLPO_trip",[]];
private _local = _u getVariable ["SLPO_local",[]];
private _a = _r param [0,objNull];
private _stage = _r param [1,0];
if (_stage > 0 && {alive _u} && {isNil {_u getVariable "SLPO_life"}}) then {
    [_u,"watch"] call SLPO_fnc_life;
};
if (_stage == 0 && {!isNil {_u getVariable "SLPO_life"}} &&
    {isNil {_u getVariable "SLPO_timer"}} && {isNil {_u getVariable "SLPO_collision"}}) then {
    [_u,"done"] call SLPO_fnc_life;
};
if (_stage == 0 || {!alive _u} || {!alive _a} || {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]}) exitWith {
    // A cold takeover never had a live controller. Its bounded recovery owns
    // this link until entry, death, locality loss or its deadline.
    private _link = _u getVariable ["SLPO_seatLink",[]];
    if (_link isNotEqualTo [] && {(_link # 2) != -2 || {!alive _u} || {_stage > 0} || {_local isNotEqualTo []}}) then {
        [_u] call SLPO_fnc_seatLink;
    };
    if (!isNil {_u getVariable "SLPO_transfer"}) then {
        _u setVariable ["SLPO_transfer",nil];
        _u setVariable ["SLPO_vacancy",nil];
        if (!isNull _a) then {_u enableCollisionWith _a};
    };
    if (!isNil {_u getVariable "SLPO_warm"}) then {_u setVariable ["SLPO_warm",nil]};
    if (!isNil {_u getVariable "SLPO_aborted"}) then {_u setVariable ["SLPO_aborted",nil]};
    if (count _local > 0) then {
        private _old = _local # 8;
        private _prior = _local param [18,[]];
        if (count _prior == 4 && {!isNull (_prior # 2)} && {objectParent _u == _prior # 2} && {isNull _old || {([_u] call SLPO_fnc_plane) != _old}}) then {
            unassignVehicle _u;
            moveOut _u;
        };
        if (!isNull _old && {([_u] call SLPO_fnc_plane) == _old}) then {
            [_u,_old] call SLPO_fnc_recover;
        };
        if (count _collision == 0 && {!isNull _old}) then {_u enableCollisionWith _old};
        if (alive _u && {isNull objectParent _u} && {(animationState _u find "slpo_") == 0}) then {_u switchMove ""};
        _u setVariable ["SLPO_local",nil];
    };
};
_r params ["","","_p","_yaw","_hook","","_ticket"];
if (_ticket == (_u getVariable ["SLPO_aborted",-1])) exitWith {};
private _pair = _r param [11,[]];
// A late client may see the row before all replicated links. Stay seated until ready.
if (count _local == 0 && {count _pair != 4 || {isNull (_pair # 0)} || {isNull (_pair # 1)} || {isNull (_pair # 2)} || {isNull (_pair # 3)} || {attachedTo (_pair # 2) != _pair # 3} || {attachedTo (_pair # 3) != _pair # 1} || {attachedTo (_pair # 1) != _pair # 0} || {attachedTo (_pair # 0) != _a}}) exitWith {};
if (count _local == 0 && {_stage == 1} && {vehicle _u == _a} && {_now < (_u getVariable ["SLPO_warm",_now+1])}) exitWith {
    // Let the freshly created parent links acquire both simulation and render
    // transforms while the player still has the ordinary seated view.
    if (isNil {_u getVariable "SLPO_warm"}) then {
        if (hasInterface && {_u == player} && {SLPO_intercom}) then {
            [_u,_a,_pair # 2] call SLPO_fnc_intercom;
        };
        private _bench = SLPO_seats # (_r # 7);
        [objNull,_pair,[_bench # 0,_bench # 1,SLPO_deck],_yaw] call SLPO_fnc_pivot;
        _u setVariable ["SLPO_warm",_now+0.15];
        // Arma drops render interpolation briefly when leaving a fast cargo seat.
        // Use an independent layer during that one handoff. Never take the camera.
        if (hasInterface && {_u == player} && {abs speed _a > 35}) then {
            ("SLPO_Handoff" call BIS_fnc_rscLayer) cutText ["","BLACK OUT",0.09,false,false];
            localNamespace setVariable ["SLPO_blinkUntil",_now+0.26];
        };
    };
};
if (_stage == 1 && {count _local == 0}) then {
    _u disableCollisionWith _a;
    private _status = [_u,_ticket,_a,_pair # 2,0] call SLPO_fnc_transfer;
    if (_status == -1) then {
        if (isNull objectParent _u && {alive _a} && {alive _u} && {isNull attachedTo _u}) then {
            private _seat = [_u,_a,[],[],true] call SLPO_fnc_seat;
            if (_seat > 0) then {_u moveInCargo [_a,_seat]};
        };
        _u enableCollisionWith _a;
        _u setVariable ["SLPO_aborted",_ticket];
        ["abort",[],_u] call SLPO_fnc_send;
    };
    if (hasInterface && {_u == player} && {!isNil {localNamespace getVariable "SLPO_blinkUntil"}}) then {
        localNamespace setVariable ["SLPO_blinkUntil",_now+0.11];
    };
};
if (count _local == 0 && {_stage == 1} && {objectParent _u != _pair # 2}) exitWith {};
if (_ticket != (_local param [0,-1])) then {
    private _before = _local param [9,0];
    _u setVariable ["SLPO_intent",nil];
    private _start = _local param [4,_p];
    private _angle = _local param [5,_yaw];
    if (_before == 0 && {_stage == 1}) then {
        private _seat = SLPO_seats # (_r # 7);
        _start = [_seat # 0,_seat # 1,SLPO_deck];
        _u setVariable ["SLPO_warm",nil];
        [_u,_pair,_start,_yaw] call SLPO_fnc_pivot;
    };
    if (([_u] call SLPO_fnc_plane) != _a) exitWith {
        _u setVariable ["SLPO_aborted",_ticket];
        ["abort",[],_u] call SLPO_fnc_send;
    };
    // Keep the actual backpack for one accepted connection. Equipment
    // invalidation is not a deliberate release of a snap hook.
    private _lastMain = _u getVariable ["SLPO_clasp",objNull];
    private _connected = _hook >= 0 && {(_local param [14,-1]) < 0} && {!isNull (_r # 10)} && {unitBackpack _u == _r # 10};
    private _disconnected = _hook < 0 && {(_local param [14,-1]) >= 0} &&
        {!isNull _lastMain} && {unitBackpack _u == _lastMain} && {[_u] call SLPO_fnc_usable};
    if (_hook >= 0) then {_u setVariable ["SLPO_clasp",_r # 10]} else {_u setVariable ["SLPO_clasp",nil]};
    // A hookup, pack loss or correction may publish a fresh ticket during
    // the 0.68 s step. Keep the original elapsed time and animation if the
    // role target is unchanged. A reversal starts from the current bearing.
    if (_stage == 1 && {_before == 1} && {_local param [20,false]} &&
        {(_local # 21) == _yaw} && {_p distance2D _start <= 0.27}) exitWith {
        _local set [0,_ticket]; _local set [14,_hook];
    };
    private _anim = switch (_stage) do {
        case 2: {"SLPO_Brace"};
        case 3: {"SLPO_Exit"};
        default {"SLPO_Idle"};
    };
    private _until = 0;
    if (_stage == 1 && {_before == 0}) then {_anim = "SLPO_Rise"; _until = _now+0.40};
    if (SLPO_kitMotion && {_stage == 1} && {_before == 1} && {_connected || {_disconnected}}) then {
        _anim = "SLPO_Hook";
        _until = _now+0.79;
    };
    // A new station changes the standing target without changing stage. Keep the
    // native cargo view and step around the current point, even if already hooked.
    private _turn = _stage == 1 && {_before == 1} && {abs (((_yaw-_angle+540)%360)-180) > 0.1};
    if (_turn) then {
        private _mid = [_angle,_yaw,_start # 0,0.5] call SLPO_fnc_turn;
        _anim = ["SLPO_Left","SLPO_Right"] select (_mid > _angle);
        _until = _now+SLPO_turnTime;
    };
    if (_before != _stage || {_until > 0} || {(_local param [17,0]) > 0} || {(_local param [13,""]) != _anim}) then {
        private _phase = if (_stage == 3) then {SLPO_exitPhases select (abs (_start # 0) > SLPO_shortExitX)} else {0};
        // A refused return can leave the body already standing in this place.
        // Restarting that idle on cancellation jerks the owner's view.
        private _held = _before == 4 && {_stage == 1} && {_anim == "SLPO_Idle"} &&
            {objectParent _u == _pair # 2} && {animationState _u == "slpo_idle"};
        if (!_held) then {_u switchMove [_anim,_phase,0.18,false]};
    };
    private _straight = _stage == 1 && {_before == 1} && {!_turn};
    if (_straight && {_start distance _p > 0.27}) then {_start = _p; [_u,_pair,_p,_yaw] call SLPO_fnc_pivot};
    _local = [_ticket,_now,_start,_angle,_start,_angle,0,_straight,_a,_stage,_now,_now,_start,_anim,_hook,[_start,_angle],_angle,_until,_pair,0,_turn,_yaw];
    // Index 22 holds a single pending stop check, independent of rotation.
    _local pushBack (if (_straight && {_start distance2D _p > 0.008}) then {_now+0.15} else {0});
    _u setVariable ["SLPO_local",_local];
};
if (count _local == 0 || {_ticket != _local # 0}) exitWith {};
private _waiting = ((_u getVariable ["SLPO_transfer",[]]) param [0,-1]) == _ticket;
if (!_waiting && {!(_local # 7) || {_stage in [1,2]}} && {([_u] call SLPO_fnc_plane) != _a}) exitWith {
    if (SLPO_debug) then {diag_log format ["[SLPO] interruption %1 phase %2 age %3 seat %4 attached %5",_ticket,_stage,_now-(_local # 1),vehicle _u == _a,([_u] call SLPO_fnc_plane) == _a]};
    _u setVariable ["SLPO_aborted",_ticket];
    ["abort",[],_u] call SLPO_fnc_send;
    if (([_u] call SLPO_fnc_plane) != _a) then {_u enableCollisionWith _a};
};
if !(_local # 7) exitWith {[_u,_r,_local,_now-(_local # 1)] call SLPO_fnc_transition};
if (_stage == 2 && {animationState _u != "slpo_brace"} && {_now - (_local # 1) > 0.7}) exitWith {["inside",[],_u] call SLPO_fnc_send};
if (_stage == 1 && {_local # 17 > 0} && {_now >= _local # 17}) then {
    _local set [17,0];
    _local set [13,"SLPO_Idle"];
    _u switchMove [_local # 13,0,0.19,false];
};
if (_stage == 1 && {hasInterface} && {_u == player}) then {[_u,_r,_local,_now] call SLPO_fnc_motion};
