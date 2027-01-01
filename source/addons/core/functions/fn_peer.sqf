// Find one living jumper on this aircraft, within reach on the same line.
// Never select another native seat, an outsider or the other jumpmaster.
params ["_u","_a","_board"];
private _role = (_board # 0) find _u;
if (!alive _u || {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]} || {(_role < 0) && {_board # 10 != _u}} || {[_u] call SLPO_fnc_plane != _a}) exitWith {objNull};
private _at = _a worldToModel ASLToAGL getPosASL vehicle _u;
private _side = if (_role >= 0) then {_role} else {parseNumber ((_at # 0) > 0)};
private _winner = objNull;
private _closest = 1.65;
{
    private _other = _x;
    private _trip = _other getVariable ["SLPO_trip",[]];
    if (_other != _u && {alive _other} && {!(_other in (_board # 0))} && {(_trip param [1,0]) == 1} &&
        {_trip # 0 == _a} && {lifeState _other != "INCAPACITATED"} && {!(_other getVariable ["ACE_isUnconscious",false])} &&
        {[_other] call SLPO_fnc_plane == _a}) then {
        private _there = _a worldToModel ASLToAGL getPosASL vehicle _other;
        private _range = _there distance _at;
        if (_range <= _closest && {parseNumber ((_there # 0) > 0) == _side}) then {
            _winner = _other;
            _closest = _range;
        };
    };
} forEach (_board # 6);
_winner
