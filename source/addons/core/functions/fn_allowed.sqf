// Evaluate server data for mutations and the replicated snapshot for action visibility.
params ["_u","_a","_op","_board","_r"];
if (!alive _u || {!alive _a} || {lifeState _u in ["INCAPACITATED","DEAD"]} || {_u getVariable ["ACE_isUnconscious",false]}) exitWith {false};
_board params ["_roles","_lamps","_ready","_rev","_mode","_busy"];
private _role = _roles find _u;
private _seat = [_u,_a] call SLPO_fnc_seat;
private _stage = _r param [1,0];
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
            !_walk || {_role >= 0} || {SLPO_autoJump == 2} || {_hook != _side} ||
            {!(_lamps # _side)} || {_p distance2D (SLPO_first # _side) > (SLPO_jumpRange min 0.38)}
        }) exitWith {false};
        // A braced jumpmaster occupies this opening until they return or commit.
        private _master = _roles # _side;
        if (!_jm && {!isNull _master} && {((_master getVariable ["SLPO_trip",[]]) param [1,0]) == 2}) exitWith {false};
        private _entry = if (_jm) then {SLPO_stations # _side} else {SLPO_first # _side};
        (_lean || {_p distance2D _entry <= SLPO_jumpRange}) &&
        {[_a,_side] call SLPO_fnc_phase == 1} &&
        {_jm || {!SLPO_strict} || {_lamps # _side}} &&
        {_hook < 0 || {[_u,_r # 5] call SLPO_fnc_usable}}
    };
    default {false};
}
