// Poll only on the unit owner. A remote moveOut need not finish this frame.
// -1 interrupted, 0 pending, 1 arrived, 2 cancelled back on the standing support.
params ["_u","_ticket","_from","_to","_seat"];
if (!local _u || {isRemoteExecuted} || {isNull _from} || {_seat >= 0 && {!alive _to}}) exitWith {-1};
private _now = diag_tickTime;
private _work = _u getVariable ["SLPO_transfer",[]];
if ((_work param [0,-1]) != _ticket) then {
    _work = [_ticket,_now,false,0,false,0];
    _u setVariable ["SLPO_transfer",_work];
};
private _parent = objectParent _u;
private _return = _seat > 0 && {typeOf _from == "SLPO_CabinPlace"};
private _available = {
    !(_to lockedCargo _seat) && {
        (fullCrew [_to,"cargo",true]) findIf {(_x # 2) == _seat && {isNull (_x # 0)}} >= 0
    }
};
if (_parent == _from && {!(_work # 2)}) then {
    if (_return && {!(call _available) || {!isNull attachedTo _u}}) exitWith {_work set [4,true]};
    if (_return) then {[_u,_from,_to,_ticket] call SLPO_fnc_seatLink};
    _work set [2,true];
    unassignVehicle _u;
    moveOut _u;
    _parent = objectParent _u;
};
private _age = _now-(_work # 1);
private _offer = _u getVariable ["SLPO_vacancy",[]];
if (_return && {isNull _parent} && {!isServer} && {!(_work # 4)}) then {
    if ((_offer param [0,-1]) == _ticket) then {
        // Cargo occupancy can arrive after clearance. Keep the actor on
        // the physical link through that replication interval. A server veto
        // can cancel the offer until we request entry. After that the actual
        // native index decides whether to accept or recall this passenger.
        if ((_work # 3) == 0) then {
            if !(_offer # 1) then {_work set [4,true]};
            if ((_work # 5) == 0) then {_work set [5,_now+0.18]};
            if (_age >= 1.32) then {_work set [4,true]};
        };
    } else {
        if (_age >= 1.32) then {_work set [4,true]};
    };
};
if (_return && {isNull _parent} && {!isServer} && {!(_work # 4)} &&
    {(_offer param [0,-1]) != _ticket || {_now < _work # 5}}) exitWith {0};
if (isNull _parent && {_seat >= 0} && {_now >= _work # 3}) then {
    _work set [3,_now+0.24];
    if (_return) then {
        // Check the actual seat before every indexed request. If an
        // outside seat change won, keep the same actor on the same support.
        if (_now-(_work # 1) > 1.32 || {!(call _available)}) then {_work set [4,true]};
        if (_work # 4) then {
            _u moveInCargo [_from,0];
        } else {
            if (SLPO_debug) then {diag_log format ["[SLPO] confirmed return %1",[_ticket,_seat,local _to,typeOf attachedTo _u,_age]]};
            _u moveInCargo [_to,_seat];
        };
    } else {
        _u moveInCargo [_to,_seat];
    };
    _parent = objectParent _u;
};
// A late external seat change can make the engine choose the first
// free index. Only undo our own outstanding request, never an unrelated ride.
private _arrived = if (_seat < 0) then {isNull _parent} else {_parent == _to};
if (_return && {_arrived}) then {
    private _index = [_u,_to] call SLPO_fnc_seat;
    _arrived = _index == _seat;
    if (!_arrived && {_index > 0} && {_work # 3 > 0} && {!(_work # 4)}) then {
        _work set [4,true];
        [_u,_from,_to,_ticket,true] call SLPO_fnc_seatLink;
        unassignVehicle _u;
        moveOut _u;
        _parent = objectParent _u;
    };
};
private _restored = _return && {_work # 4} && {_parent == _from};
private _limit = [1.32,2.65] select _return;
if (!_arrived && {!_restored} && {_now-(_work # 1) < _limit} && {isNull _parent || {_parent == _from} || {_return && {_parent == _to}}}) exitWith {0};
if (_return) then {
    _u setVariable ["SLPO_vacancy",nil];
    [_u] call SLPO_fnc_seatLink;
};
_u setVariable ["SLPO_transfer",nil];
if (SLPO_debug) then {diag_log format ["[SLPO] transfer %1 %2 %3 %4 %5",_ticket,typeOf _from,typeOf _to,_now-(_work # 1),_arrived]};
if (_restored) exitWith {2};
[-1,1] select _arrived
