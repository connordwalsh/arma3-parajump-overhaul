// Shared route from keys and actions. An exit is only a request at this point.
params ["_op",["_extra",[]],["_u",player]];
private _r = +(_u getVariable ["SLPO_trip",[]]);
private _pose = _u getVariable ["SLPO_local",[]];
if ((_r param [1,0]) == 1 && {count _pose > 0}) then {_r set [2,_pose # 4]};
private _a = _r param [0,vehicle _u];
if !([_a] call SLPO_fnc_supported) exitWith {false};
private _board = _a getVariable ["SLPO_board",SLPO_blank];
if (!(_op in ["move","released","abort","confirmSeat","seated","resumeStand"]) && {!([_u,_a,_op,_board,_r] call SLPO_fnc_allowed)}) exitWith {
    [_u,_a,_op,_board,_r] call SLPO_fnc_reason;
    false
};
if (_op == "aid") then {
    private _jumper = [_u,_a,_board] call SLPO_fnc_peer;
    _extra = [_jumper,(_jumper getVariable ["SLPO_trip",[]]) param [6,-1],unitBackpack _jumper];
};
if (_op in ["acceptAid","declineAid"]) then {_extra = [(_board # 11) # 5]};
private _msg = [_u,_a,_op,_r param [6,0],_extra];
if (isRemoteExecuted || {!local _u}) exitWith {false};
if (isServer) then {
    (localNamespace getVariable "SLPO_queue") pushBack (_msg+[clientOwner]);
} else {
    _msg remoteExecCall ["SLPO_fnc_request",2];
};
true
