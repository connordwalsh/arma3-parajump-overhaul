if (localNamespace getVariable ["SLPO_boot",false]) exitWith {};
localNamespace setVariable ["SLPO_boot",true];
if (isServer) then {
    localNamespace setVariable ["SLPO_world",[]];
    localNamespace setVariable ["SLPO_queue",[]];
    [{call SLPO_fnc_server},0.05] call CBA_fnc_addPerFrameHandler;
    // A walk-only batch need not wait for the next maintenance tick.
    // Keep mixed batches in the original FIFO so movements never pass a
    // stop, role change, hook, return or exit. The normal handler still
    // validates every accepted position. No extra traffic for idle actors.
    addMissionEventHandler ["EachFrame",{
        private _queue = localNamespace getVariable ["SLPO_queue",[]];
        if (_queue isNotEqualTo [] && {_queue findIf {(_x # 2) != "move"} < 0}) then {
            localNamespace setVariable ["SLPO_queue",[]];
            {_x call SLPO_fnc_handle} forEach _queue;
        };
    }];
};
// Listen hosts present remote participants in the authority loop. Dedicated
// clients cache only active aircraft and reconstruct the current accepted pose.
if (!isServer || {hasInterface}) then {
    [{
        if (!isServer) then {
            localNamespace setVariable ["SLPO_watch",(entities SLPO_type) select {
                alive _x && {!isNil {_x getVariable "SLPO_board"}}
            }];
        };
        // A joining player may inherit a retired AI carrier without ever
        // receiving the previous trip. Only recover its exact occupant once
        // the new owner has no active controller, transfer or deployment.
        if (isServer && {isNull player || {isNull objectParent player}}) exitWith {};
        private _places = if (isServer) then {[objectParent player]} else {entities "SLPO_CabinPlace"};
        {
            private _lost = _x getVariable ["SLPO_retiring",[]];
            if (_lost isEqualTypeParams [objNull,objNull]) then {
                _lost params ["_u","_a"];
                if (local _u && {alive _u} && {!isPlayer _u || {hasInterface && {_u == player}}} &&
                    {objectParent _u == _x} &&
                    {(_u getVariable ["SLPO_trip",[]]) isEqualTo []} &&
                    {isNil {_u getVariable "SLPO_local"}} &&
                    {isNil {_u getVariable "SLPO_transfer"}} &&
                    {isNil {_u getVariable "SLPO_seatLink"}} &&
                    {isNil {_u getVariable "SLPO_timer"}} &&
                    {isNull attachedTo _u} && {[_a] call SLPO_fnc_supported} &&
                    {([_u] call SLPO_fnc_plane) == _a}) then {
                    [_u,_a,true] call SLPO_fnc_recover;
                };
            };
        } forEach _places;
    },0.45] call CBA_fnc_addPerFrameHandler;
};
if (!isServer) then {
    [{
        {
            private _a = _x;
            if (!isNull _a) then {
                {[_x,_a] call SLPO_fnc_observe} forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
            };
        } forEach (localNamespace getVariable ["SLPO_watch",[]]);
    },0.016] call CBA_fnc_addPerFrameHandler;
};
if (hasInterface) then {
    // Only the tested station and identity layouts. Neither voice provider
    // is required. Never combine the two or load a speaker without a listener.
    private _patches = configFile >> "CfgPatches";
    private _acre = isClass (_patches >> "acre_sys_intercom");
    private _tfar = isClass (_patches >> "tfar_core");
    if (_acre isNotEqualTo _tfar) then {
        private _a = _acre && {getText (_patches >> "acre_main" >> "versionStr") == "2.15.0.1066"};
        private _t = _tfar && {getText (_patches >> "tfar_core" >> "versionStr") == "1.-1.0.341"} &&
            {!isNil "TFAR_fnc_getIntercomChannel"} && {!isNil "TFAR_fnc_getVehicleConfigProperty"};
        localNamespace setVariable ["SLPO_acre",_a];
        localNamespace setVariable ["SLPO_tfar",_t];
        if (_a || _t) then {[{call SLPO_fnc_listen},0.18] call CBA_fnc_addPerFrameHandler};
    };
    [{call SLPO_fnc_controls},0.15] call CBA_fnc_addPerFrameHandler;
    [{call SLPO_fnc_present},0.45] call CBA_fnc_addPerFrameHandler;
    [{call SLPO_fnc_cabinAudio},0.10] call CBA_fnc_addPerFrameHandler;
    [{
        // A scripted player change can leave both soldiers local. Do not
        // leave a pending command behind when the controlled body changes.
        private _last = localNamespace getVariable ["SLPO_subject",objNull];
        if (_last != player) then {
            localNamespace setVariable ["SLPO_subject",player];
            if (!isNull _last && {!isNil {_last getVariable "SLPO_life"}}) then {
                private _trip = _last getVariable ["SLPO_trip",[]];
                if (local _last && {alive _last} && {_trip isNotEqualTo []}) then {
                    ["abort",[],_last] call SLPO_fnc_send;
                    if (([_last] call SLPO_fnc_plane) == _trip # 0) then {
                        [_last,_trip # 0] call SLPO_fnc_recover;
                    };
                };
                [_last,"lost"] call SLPO_fnc_life;
            };
        };
        if (!isNull player) then {[player] call SLPO_fnc_owner};
        if (diag_tickTime >= (localNamespace getVariable ["SLPO_blinkUntil",1e10])) then {
            ("SLPO_Handoff" call BIS_fnc_rscLayer) cutText ["","BLACK IN",0.11,false,false];
            localNamespace setVariable ["SLPO_blinkUntil",nil];
        };
        {[_x] call SLPO_fnc_render} forEach (localNamespace getVariable ["SLPO_scenes",[]]);
    },0] call CBA_fnc_addPerFrameHandler;
};
