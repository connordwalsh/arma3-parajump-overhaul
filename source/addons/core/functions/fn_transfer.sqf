// Poll from the subject's owner. A remote vehicle's moveOut often completes
// on a later simulation frame. Never moveInCargo while the old parent remains.
// Result is -1 on interruption, 0 while pending, 1 on confirmed arrival.
params ["_u","_ticket","_from","_to","_seat"];
if (!local _u || {isRemoteExecuted} || {isNull _from} || {_seat >= 0 && {!alive _to}}) exitWith {-1};
private _now = diag_tickTime;
private _work = _u getVariable ["SLPO_transfer",[]];
if ((_work param [0,-1]) != _ticket) then {
    _work = [_ticket,_now,false,0];
    _u setVariable ["SLPO_transfer",_work];
};
private _parent = objectParent _u;
if (_parent == _from && {!(_work # 2)}) then {
    _work set [2,true];
    unassignVehicle _u;
    moveOut _u;
    _parent = objectParent _u;
};
if (isNull _parent && {_seat >= 0} && {_now >= _work # 3}) then {
    _work set [3,_now+0.24];
    _u moveInCargo [_to,_seat];
    _parent = objectParent _u;
};
private _arrived = if (_seat < 0) then {isNull _parent} else {_parent == _to};
if (!_arrived && {_now-(_work # 1) < 1.32} && {isNull _parent || {_parent == _from}}) exitWith {0};
_u setVariable ["SLPO_transfer",nil];
if (SLPO_debug) then {diag_log format ["[SLPO] transfer %1 %2 %3 %4 %5",_ticket,typeOf _from,typeOf _to,_now-(_work # 1),_arrived]};
[-1,1] select _arrived
