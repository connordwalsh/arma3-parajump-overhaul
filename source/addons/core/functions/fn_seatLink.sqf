// Unit-local, one native seat return only. Local moveOut can clear the
// parent before GetOutMan. Remote release may arrive several frames later.
// With just the unit, remove our handlers and only our own temporary link.
params ["_u",["_from",objNull],["_air",objNull],["_ticket",-1],["_recall",false]];
if (isNull _u || {isRemoteExecuted}) exitWith {};
private _link = _u getVariable ["SLPO_seatLink",[]];
if (_link isNotEqualTo []) then {
    _u setVariable ["SLPO_seatLink",nil];
    {_u removeEventHandler _x} forEach (_link # 3);
    if ((_link # 4) && {!isNull (_link # 0)} && {attachedTo _u == _link # 0}) then {
        detach _u;
    };
};
private _origin = [_from,_air] select _recall;
if (!local _u || {isNull _from} || {!alive _air} || {objectParent _u != _origin} ||
    {typeOf _from != "SLPO_CabinPlace"} || {!isNull attachedTo _u}) exitWith {};
private _events = [];
private _bridge = {
    params ["_actor","","_carrier"];
    private _active = _actor getVariable ["SLPO_seatLink",[]];
    if (_active isEqualTo [] || {!local _actor} || {!alive _actor} ||
        {_carrier != _active # 5} || {!alive (_active # 1)} || {!isNull attachedTo _actor} ||
        {!isNull objectParent _actor && {objectParent _actor != _carrier}}) exitWith {};
    private _trip = _actor getVariable ["SLPO_trip",[]];
    private _retiring = (_active # 2) == -2 && {_trip isEqualTo []} &&
        {isPlayer _actor == _active # 6} && {!isPlayer _actor || {hasInterface && {_actor == player}}} &&
        {(_carrier getVariable ["SLPO_retiring",[]]) isEqualTo [_actor,_active # 1]};
    if (!_retiring && {(_trip param [1,0]) != 4 || {_trip # 6 != _active # 2} || {_trip # 0 != _active # 1}}) exitWith {};
    _actor attachTo [_active # 0,[0,0,0]];
    _active set [4,attachedTo _actor == _active # 0];
};
private _id = _u addEventHandler ["GetOutMan",_bridge];
_events pushBack ["GetOutMan",_id];
{
    private _handler = _u addEventHandler [_x,{[_this # 0] call SLPO_fnc_seatLink}];
    _events pushBack [_x,_handler];
} forEach ["GetInMan","Local","Killed"];
_u setVariable ["SLPO_seatLink",[_from,_air,_ticket,_events,false,_origin,isPlayer _u]];
// Cover both orderings with exactly the same ticket and owner checks.
// The first successful attachment makes a second callback a no-op.
unassignVehicle _u;
moveOut _u;
if (isNull objectParent _u) then {[_u,"",_origin] call _bridge};
