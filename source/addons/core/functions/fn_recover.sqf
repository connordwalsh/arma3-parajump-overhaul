// Explicit vacant indices work on incapacitated cargo. Unindexed moveInCargo can
// silently fail with the C-130J (no passenger place zero). Never change medical state.
params ["_u","_a",["_retiring",false]];
if (isRemoteExecuted || {!local _u} || {isNull _a} || {([_u] call SLPO_fnc_plane) != _a}) exitWith {};
private _place = vehicle _u;
// Don't release a live passenger into an aircraft with no usable cargo.
// The original carrier can wait without keeping a station or trip alive.
private _index = if (alive _a && {alive _u}) then {[_u,_a,[],[],true] call SLPO_fnc_seat} else {-1};
if (alive _a && {alive _u} && {_index < 1}) exitWith {};
if (_retiring && {alive _a}) exitWith {
    // Pin the controlling role at the start of this one retired handoff.
    private _controlled = isPlayer _u;
    if (_controlled && {!hasInterface || {_u != player}}) exitWith {};
    if ((_place getVariable ["SLPO_retiring",[]]) isNotEqualTo [_u,_a]) exitWith {};
    [_u,_place,_a,-2] call SLPO_fnc_seatLink;
    if (isNil {_u getVariable "SLPO_seatLink"}) exitWith {};
    [{
        params ["_actor","_carrier","_air","_seat","_deadline","_sent","_controlled"];
        private _link = _actor getVariable ["SLPO_seatLink",[]];
        if ((_link param [2,-1]) != -2 || {_link # 0 != _carrier}) exitWith {true};
        if (!local _actor || {!alive _actor} || {!alive _air} || {isPlayer _actor != _controlled} ||
            {_controlled && {_actor != player}} || {(_carrier getVariable ["SLPO_retiring",[]]) isNotEqualTo [_actor,_air]} ||
            {diag_tickTime >= _deadline} || {(_actor getVariable ["SLPO_trip",[]]) isNotEqualTo []} ||
            {!isNil {_actor getVariable "SLPO_timer"}}) exitWith {true};
        if (objectParent _actor == _carrier) exitWith {false};
        if (!isNull objectParent _actor) exitWith {true};
        // Native moveOut can clear the cargo parent before GetOutMan runs.
        // Keep the event handler alive inside this same deadline. A foreign
        // attachment or a lost link after the event still cancels recovery.
        if (attachedTo _actor != _carrier) exitWith {
            !isNull attachedTo _actor || {_link # 4}
        };
        if (!_sent) then {
            _this set [5,true];
            if (([_actor,_air,[],[],true] call SLPO_fnc_seat) == _seat) then {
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
    params ["_u","_a","_relative","_place"];
    if (!local _u || {!alive _u} || {isNull _a} || {!isNull objectParent _u} || {!isNull attachedTo _u} || {!isNil {_u getVariable "SLPO_timer"}}) exitWith {};
    _u setPosASL (_a modelToWorldWorld _relative);
    _u setVelocity velocity _a;
    if (alive _a) then {
        private _seat = [_u,_a,[],[],true] call SLPO_fnc_seat;
        if (_seat > 0) then {
            _u moveInCargo [_a,_seat];
        } else {
            if (!isNull _place && {crew _place isEqualTo []} &&
                {(_place getVariable ["SLPO_retiring",[]]) isEqualTo [_u,_a]}) then {_u moveInCargo [_place,0]};
        };
    };
};
unassignVehicle _u;
moveOut _u;
_u enableCollisionWith _a;
if (isNull objectParent _u) then {
    [_u,_a,_relative,_place] call _rejoin;
} else {
    // A remote driver may acknowledge the release a few frames later.
    [{params ["_u","","","_place"]; isNull _u || {!alive _u} || {objectParent _u != _place}},
        _rejoin,[_u,_a,_relative,_place],1.6,{}] call CBA_fnc_waitUntilAndExecute;
};
