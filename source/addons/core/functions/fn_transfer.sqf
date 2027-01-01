// Poll only on the unit owner. A remote moveOut need not finish this frame.
// -1 interrupted, 0 pending, 1 arrived, 2 cancelled back on the standing support.
params ["_u","_ticket","_from","_to","_seat"];
if (!local _u || {isRemoteExecuted} || {isNull _from} || {_seat >= 0 && {!alive _to}}) exitWith {-1};
private _now = diag_tickTime;
private _work = _u getVariable ["SLPO_transfer",[]];
if ((_work param [0,-1]) != _ticket) then {
    // Released, next poll, restoring, first hold, challenge sent, entry
    // sent, final hold. Both holds share the original 180 ms budget.
    _work = [_ticket,_now,false,0,false,0,false,false,0];
    _u setVariable ["SLPO_transfer",_work];
};
private _parent = objectParent _u;
private _return = _seat > 0 && {typeOf _from == "SLPO_CabinPlace"};
private _available = {[_to,_seat] call SLPO_fnc_vacant};
private _age = _now-(_work # 1);
private _offer = _u getVariable ["SLPO_vacancy",[]];
// A remote passenger keeps the original cargo parent for the whole
// challenge. A rejected request must not trigger GetOutMan or a seat link.
if (_return && {!isServer} && {!(_work # 2)} && {_parent == _from}) then {
    if (_age >= 1.32 || {!isNull attachedTo _u} || {!(call _available)} ||
        {([_u] call SLPO_fnc_plane) != _to}) then {_work set [4,true]};
    if ((_offer param [0,-1]) == _ticket && {!(_work # 4)}) then {
        if !(_offer # 1) exitWith {_work set [4,true]};
        if ((_work # 5) == 0) then {_work set [5,_now+0.04]};
        if (!(_work # 6) && {_now >= _work # 5}) then {
            _work set [6,["confirmSeat",[],_u] call SLPO_fnc_send];
        };
        if ((_work # 6) && {_offer param [2,false]} && {(_work # 8)==0}) then {
            _work set [8,_now+0.14];
        };
    };
};
if (_return && {!(_work # 2)} && {_parent != _from}) exitWith {
    _u setVariable ["SLPO_vacancy",nil];
    _u setVariable ["SLPO_transfer",nil];
    -1
};
if (_return && {!isServer} && {!(_work # 2)} && {!(_work # 4)} &&
    {!(_work # 6) || {(_offer param [0,-1]) != _ticket} || {!(_offer param [2,false])} ||
     {(_work # 8)==0} || {_now < _work # 8}}) exitWith {0};
if (_parent == _from && {!(_work # 2)} && {!(_work # 4)}) then {
    if (_return && {!(call _available) || {!isNull attachedTo _u}}) exitWith {_work set [4,true]};
    _work set [2,true];
    if (_return) then {
        if (SLPO_debug) then {diag_log format ["[SLPO] support release %1",[_ticket,_seat,local _from,_age,systemTimeUTC]]};
        [_u,_from,_to,_ticket] call SLPO_fnc_seatLink;
    } else {
        unassignVehicle _u;
        moveOut _u;
    };
    _parent = objectParent _u;
};
// A pre-release approval never authorizes a move by itself. Wait only
// on our own live link, within the original deadline. Respect a veto or
// a local occupant immediately, including while the receipt is in flight.
if (_return && {isNull _parent} && {!isNull attachedTo _u} && {attachedTo _u != _from}) exitWith {
    [_u] call SLPO_fnc_seatLink;
    _u setVariable ["SLPO_vacancy",nil];
    _u setVariable ["SLPO_transfer",nil];
    -1
};
private _pending = false;
if (_return && {!isServer} && {_work # 2} && {isNull _parent} && {!(_work # 7)} && {!(_work # 4)}) then {
    private _ours = (_offer param [0,-1]) == _ticket;
    if (_age >= 1.32 || {_ours && {!(_offer # 1)}} || {!(call _available)} ||
        {attachedTo _u != _from}) then {
        _work set [4,true];
    } else {
        _pending = !_ours || {!(_offer param [3,false])};
    };
};
if (_pending) exitWith {0};
if (isNull _parent && {_seat >= 0} && {_now >= _work # 3}) then {
    _work set [3,_now+0.24];
    if (_return) then {
        // A native request can take longer than the polling interval.
        // Do not submit a second move while the first may still arrive.
        private _veto = !isServer && {(_offer param [0,-1]) == _ticket} && {!(_offer # 1)};
        if (_age >= 1.32 || {_veto} || {!(call _available)}) then {_work set [4,true]};
        if (_work # 4) then {
            _u moveInCargo [_from,0];
        } else {
            if !(_work # 7) then {
                _work set [7,true];
                if (SLPO_debug) then {diag_log format ["[SLPO] confirmed return %1",[_ticket,_seat,local _to,typeOf attachedTo _u,_age]]};
                _u moveInCargo [_to,_seat];
            };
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
    if (!_arrived && {_index > 0} && {_work # 7} && {!(_work # 4)}) then {
        _work set [4,true];
        [_u,_from,_to,_ticket,true] call SLPO_fnc_seatLink;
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
