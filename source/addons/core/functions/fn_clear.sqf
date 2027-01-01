// Losing a station has the same authority effect as red on that side.
if (!isServer || {isRemoteExecuted}) exitWith {};
params ["_f","_side"];
private _b = _f # 1;
(_b # 0) set [_side,objNull];
(_b # 9) set [_side,false];
private _new = [_b # 4,_side,false,_b # 0,_b # 1,_b # 2] call SLPO_fnc_signal;
_b set [1,_new # 0]; _b set [2,_new # 1];
