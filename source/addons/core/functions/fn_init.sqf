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
if (!isServer) then {
    [{
        localNamespace setVariable ["SLPO_watch",(entities SLPO_type) select {
            alive _x && {!isNil {_x getVariable "SLPO_board"}}
        }];
    },0.45] call CBA_fnc_addPerFrameHandler;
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
    [{call SLPO_fnc_controls},0.15] call CBA_fnc_addPerFrameHandler;
    [{call SLPO_fnc_present},0.45] call CBA_fnc_addPerFrameHandler;
    [{
        if (!isNull player) then {[player] call SLPO_fnc_owner};
        if (diag_tickTime >= (localNamespace getVariable ["SLPO_blinkUntil",1e10])) then {
            ("SLPO_Handoff" call BIS_fnc_rscLayer) cutText ["","BLACK IN",0.11,false,false];
            localNamespace setVariable ["SLPO_blinkUntil",nil];
        };
        {[_x] call SLPO_fnc_render} forEach (localNamespace getVariable ["SLPO_scenes",[]]);
    },0] call CBA_fnc_addPerFrameHandler;
};
