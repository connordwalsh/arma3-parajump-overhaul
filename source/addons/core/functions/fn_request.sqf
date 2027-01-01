// Sole network entry. No execution of client code, object mutations or JIP calls.
if (!isServer || {!(_this isEqualTypeParams [objNull,objNull,"",0,[]])}) exitWith {};
params ["_u","_a","_op","_ticket","_extra"];
if (isNull _u || {!alive _a} || {!([_a] call SLPO_fnc_supported)}) exitWith {};
private _peer = remoteExecutedOwner;
if (SLPO_debug && {_op != "move"}) then {diag_log format ["[SLPO] network %1 caller %2 actor owner %3 player %4 remote %5",_op,_peer,owner _u,isPlayer _u,isRemoteExecuted]};
if (_peer <= 2 || {_peer != owner _u} || {!isPlayer _u} || {!isRemoteExecuted}) exitWith {};
if !(_op in ["left","right","give","stand","sit","hook","off","open","close","red","green","lean","inside","jump","auto","move","checkMotion","handSignal","ready","waitStick","safety","leaveSafety","aid","acceptAid","declineAid","confirmSeat","seated","resumeStand","abort","released"]) exitWith {};
if (_op == "move" && {
    !(count _extra in [3,4]) || {!(_extra isEqualTypeAll 0)} ||
    {_extra findIf {!finite _x || {abs _x > 720}} >= 0} ||
    {count _extra == 4 && {(_extra # 3) <= 0 || {(_extra # 3) > 1.85}}}
}) exitWith {};
if (_op == "auto" && {count _extra != 2 || {!(_extra isEqualTypeAll 0)} || {!(_extra # 0 in [0,1])} || {!finite (_extra # 1)}}) exitWith {};
if (_op == "aid" && {
    count _extra != 3 || {!(_extra isEqualTypeParams [objNull,0,objNull])} ||
    {isNull (_extra # 0)} || {!finite (_extra # 1)} || {isNull (_extra # 2)}
}) exitWith {};
if (_op in ["acceptAid","declineAid"] && {count _extra != 1 || {!(_extra isEqualTypeParams [0])} || {!finite (_extra # 0)}}) exitWith {};
if (_op == "handSignal" && {count _extra != 1 || {!(_extra isEqualTypeParams [0])} || {!(_extra # 0 in [0,1,2,3,4,5,6])}}) exitWith {};
if (_op == "checkMotion" && {
    count _extra != 2 || {!(_extra isEqualTypeParams [0,true])} ||
    {!finite (_extra # 0)} || {_extra # 0 < 1} || {_extra # 0 != floor (_extra # 0)}
}) exitWith {};
if (!(_op in ["move","auto","checkMotion","handSignal","aid","acceptAid","declineAid"]) && {count _extra > 0}) exitWith {};
private _queue = localNamespace getVariable ["SLPO_queue",[]];
if (count _queue >= 256 || {{(_x # 0) == _u} count _queue >= 6}) exitWith {};
_queue pushBack [_u,_a,_op,_ticket,_extra,_peer];
