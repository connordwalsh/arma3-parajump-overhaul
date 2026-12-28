// Explicit vacant indices work on incapacitated cargo. Unindexed moveInCargo can
// silently fail with the C-130J (no passenger place zero). Never change medical state.
params ["_u","_a"];
if (isRemoteExecuted || {!local _u} || {isNull _a} || {([_u] call SLPO_fnc_plane) != _a}) exitWith {};
private _place = vehicle _u;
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
