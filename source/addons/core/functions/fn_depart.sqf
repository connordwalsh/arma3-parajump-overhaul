// Ordinary auto departure is a request. The server rechecks the current lamp,
// the original pack object, the accepted row and the exact doorway before commit.
params ["_u","_r","_state","_now","_origin","_axes","_blocked"];
private _side = _r # 4;
if (SLPO_autoJump == 2 || {_side < 0} || {_r # 12 >= 0} || {_r # 1 != 1} ||
    {_blocked} || {!(_state # 7)} || {_state # 17 > 0} || {!alive _u} ||
    {isNull (_r # 10)} || {unitBackpack _u != _r # 10}) exitWith {
    _u setVariable ["SLPO_intent",nil];
};
private _air = _r # 0;
private _board = _air getVariable ["SLPO_board",SLPO_blank];
if (_board # 10 == _u) exitWith {_u setVariable ["SLPO_intent",nil]};
private _epoch = (_board # 8) # _side;
private _go = (_board # 1) # _side;
private _mark = SLPO_first # _side;
private _radius = SLPO_jumpRange min 0.38;
private _q = _state # 4;
private _inside = _q distance2D _mark <= _radius;
private _crossed = _inside && {_origin distance2D _mark > _radius} && {_origin distance2D _q > 0.0001};
// Accept an aft step, an outward step or a diagonal toward the opening.
// An actual new press can express intent even against the line's travel limit.
private _lateral = ([-1,1] select _side) * (_axes # 0);
private _toward = (_lateral > 0.2 && {_axes # 1 < 0.19}) || {_axes # 1 < -0.2 && {_lateral > -0.19}};
private _prior = _u getVariable ["SLPO_intent",[]];
private _same = _prior isNotEqualTo [] && {_prior # 0 == _r # 6} &&
    {_prior # 1 == _epoch} && {_prior # 2 == SLPO_autoJump} && {_prior # 3 == _side};
private _gate = if (_same) then {_prior} else {[_r # 6,_epoch,SLPO_autoJump,_side,_toward,0,0]};
private _fresh = _toward && {!(_gate # 4)};
_gate set [4,_toward];
_u setVariable ["SLPO_intent",_gate];
if (!_go || {!_inside}) exitWith {_gate set [5,0]};
if (SLPO_autoJump == 0) then {
    // Never carry an input across a red, hook, resume, role or context change.
    if (_toward && {_same} && {_fresh || _crossed}) then {_gate set [5,_now+0.36]};
};
if (_now < _gate # 6 || {SLPO_autoJump == 0 && {_now >= _gate # 5}}) exitWith {};
if ((_board # 5) # _side || {(_board # 7) # _side} || {[_air,_side] call SLPO_fnc_phase != 1}) exitWith {
    _gate set [5,0];
};
// Stop after one request until a reply can arrive. The ticket makes competing
// manual, automatic and delayed requests mutually exclusive on the server.
_gate set [6,_now+0.20];
if !(["auto",[SLPO_autoJump,_epoch],_u] call SLPO_fnc_send) then {_gate set [5,0]};
