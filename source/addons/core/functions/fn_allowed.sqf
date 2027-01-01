// Evaluate server data for mutations and the replicated snapshot for action visibility.
// The optional person is supplied only by an in-progress local inspection.
params ["_u","_a","_op","_board","_r",["_subject",objNull]];
if (!alive _u || {!alive _a} || {lifeState _u in ["INCAPACITATED","DEAD"]} || {_u getVariable ["ACE_isUnconscious",false]}) exitWith {false};
_board params ["_roles","_lamps","_ready","_rev","_mode","_busy"];
private _role = _roles find _u;
private _stage = _r param [1,0];
private _seat = if (_stage == 0 && {_op in ["stand","red"]}) then {[_u,_a] call SLPO_fnc_seat} else {-1};
private _p = _r param [2,[0,0,0]];
private _hook = _r param [4,-1];
private _side = parseNumber ((_p # 0)>0);
private _cable = [([-1,1] select _side)*SLPO_cable,((_p # 1) max SLPO_aftStop min SLPO_foreStop),SLPO_top];
private _walk = _stage == 1;
private _lean = _stage == 2;
private _near = _role >= 0 && {(_walk || _lean)} && {_p distance2D (SLPO_stations # _role) <= SLPO_controlRange || _lean};
// The same predicate gates the native menu, local request and server mutation.
// Verify the accepted row and the actual standing support at this aircraft.
private _claim = {
    params ["_door"];
    if (!_walk || {_role >= 0} || {_side != _door} || {!isNull (_roles # _door)} || {!(_hook in [-1,_door])}) exitWith {false};
    private _at = SLPO_stations # _door;
    private _limit = SLPO_stationRange min SLPO_controlRange;
    _p distance2D _at <= _limit &&
    {([_u] call SLPO_fnc_plane) == _a} &&
    {(_a worldToModel ASLToAGL getPosASL vehicle _u) distance2D _at <= _limit} &&
    {!local _u || {(_u getVariable ["SLPO_local",[]]) param [7,false]}}
};
private _phase = if (_role >= 0) then {[_a,_role] call SLPO_fnc_phase} else {-1};
switch _op do {
    case "checkMotion": {_walk};
    case "handSignal": {SLPO_gestures && {_role >= 0} && {_walk}};
    case "signals": {SLPO_gestures && {_role >= 0} && {_walk} && {animationState _u == "slpo_idle"} && {isNil {_u getVariable "SLPO_gesture"}} && {isNil {_u getVariable "SLPO_check"}}};
    case "cancelCheck": {!isNil {_u getVariable "SLPO_check"}};
    case "selfCheck": {SLPO_checks && {_walk} && {_subject == _u || isNil {_u getVariable "SLPO_check"}}};
    case "inspectDoor": {(SLPO_checks || SLPO_readiness) && {_near} && {_subject == _u || isNil {_u getVariable "SLPO_check"}}};
    case "inspectKit": {
        SLPO_checks && {_walk} && {_role >= 0 || {_board # 10 == _u}} &&
        {!isNull _subject || isNil {_u getVariable "SLPO_check"}} && {
            private _peer = [_u,_a,_board] call SLPO_fnc_peer;
            !isNull _peer && {isNull _subject || {_peer == _subject}}
        }
    };
    case "ready": {SLPO_readiness && {_role >= 0} && {_walk || _lean} && {!((_board # 9) # _role)}};
    case "waitStick": {_role >= 0 && {_walk || _lean} && {(_board # 9) # _role}};
    case "safety": {SLPO_safety && {_walk} && {_role < 0} && {_hook < 0} && {isNull (_board # 10)}};
    case "leaveSafety": {_walk && {_board # 10 == _u}};
    case "aid": {
        SLPO_safety && {_walk} && {_board # 10 == _u} && {_board # 11 isEqualTo []} &&
        {!(_lamps # _side)} && {
            private _jumper = [_u,_a,_board] call SLPO_fnc_peer;
            !isNull _jumper && {[_jumper] call SLPO_fnc_usable}
        }
    };
    case "declineAid";
    case "acceptAid": {
        private _ask = _board # 11;
        if (!SLPO_safety || {!_walk} || {count _ask != 8} || {_ask # 1 != _u} || {_role >= 0} ||
            {_r # 6 != _ask # 2} || {serverTime >= _ask # 4} || {_side != _ask # 7} ||
            {isNull (_ask # 6)} || {unitBackpack _u != _ask # 6}) exitWith {false};
        if (_op == "declineAid") exitWith {true};
        private _helper = _ask # 0;
        _helper == _board # 10 && {alive _helper} && {!(_lamps # _side)} &&
            {[_helper,_a,_board] call SLPO_fnc_peer == _u} &&
            {[_u,_a,_ask # 3,_board,_r] call SLPO_fnc_allowed}
    };
    case "left": {[0] call _claim};
    case "right": {[1] call _claim};
    case "give": {_role >= 0 && {_stage <= 1}};
    case "stand": {
        _stage == 0 && {_seat > 0} && {_seat < count SLPO_aisles} && {isNull attachedTo _u} && {
            private _entry = SLPO_aisles # _seat;
            // A standing passenger, including a returning jumpmaster, has
            // priority over a seat transfer. Recheck against server rows in handle.
            ((_board # 6) findIf {
                private _other = _x;
                private _trip = _other getVariable ["SLPO_trip",[]];
                _other != _u && {(_trip param [1,0]) in [1,2]} && {(_trip # 0)==_a} && {
                    private _pose = _other getVariable ["SLPO_pose",[]];
                    private _at = if ((_pose param [0,-1]) == (_trip # 6) && {_trip # 1 == 1}) then {_pose # 1} else {_trip # 2};
                    _entry distance2D _at < 0.61
                }
            }) < 0
        }
    };
    case "sit": {_walk && {_hook < 0} && {([_u,_a,_p] call SLPO_fnc_seat) > 0}};
    case "open": {_near && {_phase == 0} && {!(_busy # _role)}};
    case "close": {_near && {!_lean} && {_phase == 1} && {!(_busy # _role)}};
    case "lean": {
        _near && {_walk} && {_phase == 1} && {!(_busy # _role)} && {_hook in [-1,_role]} && {
            private _at = SLPO_stations # _role;
            ((_board # 6) findIf {
                private _other = _x;
                private _trip = _other getVariable ["SLPO_trip",[]];
                _other != _u && {(_trip param [1,0]) in [1,2]} && {(_trip # 0) == _a} && {
                    private _pose = _other getVariable ["SLPO_pose",[]];
                    private _point = if ((_pose param [0,-1]) == (_trip # 6)) then {_pose # 1} else {_trip # 2};
                    _point distance2D _at < 0.55
                }
            }) < 0
        }
    };
    case "inside": {_lean};
    case "green": {_near};
    case "red": {_role >= 0 && {(_walk || _lean || _seat > 0)}};
    case "hook": {_walk && {_hook < 0} && {abs (_p # 0) >= 0.15} && {[_u] call SLPO_fnc_usable} && {
        (_p vectorAdd [0,0,1.37]) distance _cable <= (SLPO_hookRange min SLPO_reach)
    }};
    case "off": {_walk && {_hook >= 0}};
    case "auto";
    case "jump": {
        if (!_walk && !_lean) exitWith {false};
        if (_lean) then {_side = _role};
        if (_side < 0 || {isTouchingGround _a} || {!(_hook in [-1,_side])} || {_busy # _side}) exitWith {false};
        private _jm = _role == _side;
        if (!_jm && {(_board param [7,[false,false]]) # _side}) exitWith {false};
        if (_op == "auto" && {
            !_walk || {_role >= 0} || {(_board # 10) == _u} || {SLPO_autoJump == 2} || {_hook != _side} ||
            {!(_lamps # _side)} || {_p distance2D (SLPO_first # _side) > (SLPO_jumpRange min 0.38)}
        }) exitWith {false};
        // A braced jumpmaster occupies this opening until they return or commit.
        private _master = _roles # _side;
        if (!_jm && {!isNull _master} && {((_master getVariable ["SLPO_trip",[]]) param [1,0]) == 2}) exitWith {false};
        private _entry = if (_jm) then {SLPO_stations # _side} else {SLPO_first # _side};
        (_lean || {_p distance2D _entry <= SLPO_jumpRange}) &&
        {[_a,_side] call SLPO_fnc_phase == 1} &&
        {_jm || {!SLPO_strict} || {_lamps # _side}} &&
        {_hook < 0 || {
            // Public trips carry the pack at 10. Server rows have a timestamp
            // there and keep the physical pack at 13. Both must match the hook.
            private _pack = _r param [[10,13] select ((_r # 0) == _u),objNull];
            !isNull _pack && {unitBackpack _u == _pack} && {[_u,_r # 5] call SLPO_fnc_usable}
        }}
    };
    default {false};
}
