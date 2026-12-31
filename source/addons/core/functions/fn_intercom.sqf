// Run once on the owner, before the native GetOut. Carry only the passenger's
// own live permissions onto this one disposable place. The provider still
// owns its controls, PTT, mixing, selection and native vehicle stations.
params ["_unit","_air","_place"];
if (!SLPO_intercom || {isRemoteExecuted} || {!hasInterface} || {_unit != player} || {!local _unit} ||
    {vehicle _unit != _air} || {typeOf _place != "SLPO_CabinPlace"} ||
    {!isNil {_place getVariable "SLPO_link"}}) exitWith {};
private _seat = _air getCargoIndex _unit;
if (_seat < 1 || {_seat >= count SLPO_seats}) exitWith {};
if (localNamespace getVariable ["SLPO_tfar",false]) then {
    if (([typeOf _air,"TFAR_hasIntercom",0] call TFAR_fnc_getVehicleConfigProperty) <= 0 ||
        {!isNil {_unit getVariable "TFAR_vehicleIDOverride"}}) exitWith {};
    private _id = _air getVariable ["TFAR_vehicleIDOverride",netId _air];
    private _channel = [_air,_unit] call TFAR_fnc_getIntercomChannel;
    if (!(_id isEqualType "") || {_id in ["","0:0","no"] || {_id != netId _air}} || {!(_channel isEqualType 0)}) exitWith {};
    // TFAR beta reads both values from the actual vehicle, including when
    // describing another unit. Never alias a person or touch a global default.
    _place setVariable ["TFAR_defaultIntercomSlot",-1,true];
    _place setVariable ["TFAR_IntercomSlot_"+netId _unit,_channel,true];
    _place setVariable ["TFAR_vehicleIDOverride",_id,true];
    _place setVariable ["SLPO_link",[_air,_unit,_seat,_channel],true];
};
if !(localNamespace getVariable ["SLPO_acre",false]) exitWith {};
private _native = format ["acre_sys_intercom_station_cargo_%1",_seat];
private _list = _air getVariable ["acre_sys_intercom_intercomNames",[]];
private _airRows = _air getVariable [_native,[]];
private _bcast = _air getVariable ["acre_sys_intercom_broadcasting",[]];
if (_list isEqualTo [] || {count _airRows != count _list} || {count _bcast != count _list} ||
    {!(_native in (_air getVariable ["acre_sys_intercom_intercomStations",[]]))} ||
    {(_unit getVariable ["acre_sys_intercom_role",""]) != _native}) exitWith {};
// Copy the hash contents, including volume and voice activation. Never
// borrow a limited slot, a master station or a disconnected channel.
private _copy = +_airRows;
private _access = [];
{
    private _connected = [_x,"connection"] call CBA_fnc_hashGet;
    private _ok = ([_x,"unit"] call CBA_fnc_hashGet) isEqualTo _unit &&
        {([_x,"hasAccess"] call CBA_fnc_hashGet) isEqualTo true} &&
        {([_x,"isLimited"] call CBA_fnc_hashGet) isEqualTo false} &&
        {_connected in [1,2,3]};
    _access pushBack (if (_ok) then {_connected} else {0});
    [_x,"masterStation",false] call CBA_fnc_hashSet;
    if (!_ok) then {
        [_x,"hasAccess",false] call CBA_fnc_hashSet;
        [_x,"connection",0] call CBA_fnc_hashSet;
        [_x,"unit",objNull] call CBA_fnc_hashSet;
    };
} forEach _copy;
if (_access findIf {_x > 0} < 0) exitWith {};
private _key = "acre_sys_intercom_station_cargo_0";
_place setVariable [_key,_copy,true];
_place setVariable ["acre_sys_intercom_broadcasting",+_bcast];
_place setVariable ["acre_sys_intercom_intercomStations",[_key]];
_place setVariable ["acre_sys_intercom_intercomNames",+_list];
_place setVariable ["SLPO_link",[_air,_unit,_seat,_access],true];
