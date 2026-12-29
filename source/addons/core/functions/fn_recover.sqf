// Explicit vacant indices work on incapacitated cargo. Unindexed moveInCargo can
// silently fail with the C-130J (no passenger place zero). Never change medical state.
params ["_u","_a",["_retiring",false]];
if (isRemoteExecuted || {!local _u} || {isNull _a} || {([_u] call SLPO_fnc_plane) != _a}) exitWith {};
private _place = vehicle _u;
if (_retiring && {alive _a}) exitWith {
    // Pin the controlling role at the start of this one retired handoff.
    private _controlled = isPlayer _u;
    if (_controlled && {!hasInterface || {_u != player}}) exitWith {};
    if ((_place getVariable ["SLPO_retiring",[]]) isNotEqualTo [_u,_a]) exitWith {};
    // Preserve any other leading passenger's pending seat on this aircraft.
    private _held = [];
    {
        private _trip = _x getVariable ["SLPO_trip",[]];
        if ((_trip param [1,0]) == 4 && {_trip # 0 == _a}) then {_held pushBack (_trip # 7)};
    } forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
    private _free = (fullCrew [_a,"cargo",true]) select {
        isNull (_x # 0) && {_x # 2 > 0} && {!((_x # 2) in _held)} && {!(_a lockedCargo (_x # 2))}
    };
    if (_free isEqualTo []) exitWith {};
    private _index = (_free # (count _free - 1)) # 2;
    [_u,_place,_a,-2] call SLPO_fnc_seatLink;
    if (isNil {_u getVariable "SLPO_seatLink"}) exitWith {};
    unassignVehicle _u;
    moveOut _u;
    [{
        params ["_actor","_carrier","_air","_seat","_deadline","_sent","_controlled"];
        private _link = _actor getVariable ["SLPO_seatLink",[]];
        if ((_link param [2,-1]) != -2 || {_link # 0 != _carrier}) exitWith {true};
        if (!local _actor || {!alive _actor} || {!alive _air} || {isPlayer _actor != _controlled} ||
            {_controlled && {_actor != player}} || {(_carrier getVariable ["SLPO_retiring",[]]) isNotEqualTo [_actor,_air]} ||
            {diag_tickTime >= _deadline} || {(_actor getVariable ["SLPO_trip",[]]) isNotEqualTo []} ||
            {!isNil {_actor getVariable "SLPO_timer"}}) exitWith {true};
        if (objectParent _actor == _carrier) exitWith {false};
        if (!isNull objectParent _actor || {attachedTo _actor != _carrier}) exitWith {true};
        if (!_sent) then {
            _this set [5,true];
            if ([_air,_seat] call SLPO_fnc_vacant) then {
                _actor moveInCargo [_air,_seat];
            } else {
                _actor moveInCargo [_carrier,0];
            };
        };
        false
    },{
        params ["_actor","_carrier"];
        private _link = _actor getVariable ["SLPO_seatLink",[]];
        if ((_link param [2,-1]) == -2 && {_link # 0 == _carrier}) then {[_actor] call SLPO_fnc_seatLink};
    },[_u,_place,_a,_index,diag_tickTime+1.6,false,_controlled]] call CBA_fnc_waitUntilAndExecute;
};
private _relative = _a worldToModel ASLToAGL getPosASL _place;
private _rejoin = {
    params ["_u","_a","_relative"];
    if (!local _u || {!alive _u} || {isNull _a} || {!isNull objectParent _u} || {!isNull attachedTo _u} || {!isNil {_u getVariable "SLPO_timer"}}) exitWith {};
    _u setPosASL (_a modelToWorldWorld _relative);
    _u setVelocity velocity _a;
    if (alive _a) then {
        private _places = (fullCrew [_a,"cargo",true]) select {isNull (_x # 0) && {_x # 2 > 0} && {!(_a lockedCargo (_x # 2))}};
        for "_i" from (count _places - 1) to 0 step -1 do {
            _u moveInCargo [_a,(_places # _i) # 2];
            if (vehicle _u == _a || {!local _a}) exitWith {};
        };
    };
};
unassignVehicle _u;
moveOut _u;
_u enableCollisionWith _a;
if (isNull objectParent _u) then {
    [_u,_a,_relative] call _rejoin;
} else {
    // A remote driver may acknowledge the release a few frames later.
    [{params ["_u","","","_place"]; isNull _u || {!alive _u} || {objectParent _u != _place}},
        _rejoin,[_u,_a,_relative,_place],1.6,{}] call CBA_fnc_waitUntilAndExecute;
};
