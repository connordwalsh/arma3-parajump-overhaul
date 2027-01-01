// Only an explicit lobby choice enables detailed RPT sampling. Independent of instructor review.
SLT_trace = (["SLT_Samples",0] call BIS_fnc_getParamValue) == 1;
// Exercise-only loadout. The addon never issues or swaps anyone's pack.
SLT_main = {
    params ["_index","_choice"];
    if (_choice == 2) then {_choice = parseNumber (_index in [0,2,6])};
    private _options = ["B_Parachute","J_e_J_backpack_t11","B_Parachute","J_e_J_backpack_t10_Old",
        "J_e_J_backpack_t10_35","J_e_J_backpack_mc6","J_e_J_backpack_intruder","J_e_J_backpack_intruder_Blue_AFF"];
    private _requested = _options param [_choice,"B_Parachute"];
    private _matched = _requested in (localNamespace getVariable ["SLPO_nativeMains",["B_Parachute"]]);
    [_requested,["B_Parachute",_requested] select _matched]
};
SLT_kit = {
    params ["_u","_index"];
    private _choice = ["SLT_Main",0] call BIS_fnc_getParamValue;
    ([_index,_choice] call SLT_main) params ["_requested","_selected"];
    if (_requested != _selected) then {
        systemChat "The selected JH main is unavailable. This drill will start with the vanilla parachute.";
    };
    removeBackpack _u;
    if (isClass (configFile >> "CfgPatches" >> "bocr_main") || {isClass (configFile >> "CfgPatches" >> "zade_boc")}) then {
        _u addBackpack "B_Kitbag_rgr";
        if (isClass (configFile >> "CfgPatches" >> "bocr_main")) then {_u addItemToBackpack "Binocular"};
        _u addItemToBackpack "SmokeShellGreen";
        _u addItemToBackpack "SmokeShellGreen";
        _u addItemToBackpack "30Rnd_65x39_caseless_mag";
        _u addItemToBackpack "optic_Holosight";
        _u addItemToBackpack "Chemlight_green";
        if (isClass (configFile >> "CfgPatches" >> "bocr_main")) then {[_u] call bocr_main_fnc_actionOnChest} else {[_u] call zade_boc_fnc_actionOnChest};
    };
    if (backpack _u == "") then {_u addBackpack _selected};
    if (SLT_trace) then {diag_log format ["[SLT] drill gear %1",[_index,_choice,_requested,_selected,backpack _u]]};
    if (backpack _u != _selected) then {systemChat "Training kit unavailable. Check the selected mods before standing."};
};
SLT_inventory = {
    params ["_u"];
    private _kit = getUnitLoadout _u;
    _kit set [5,[]];
    private _chest = [];
    if (isClass (configFile >> "CfgPatches" >> "bocr_main")) then {
        _chest = [[_u] call bocr_main_fnc_chestpack,[_u] call bocr_main_fnc_chestpackLoadout];
    } else {
        if (isClass (configFile >> "CfgPatches" >> "zade_boc")) then {
            _chest = [[_u] call zade_boc_fnc_chestpack,[_u] call zade_boc_fnc_chestpackItems,[_u] call zade_boc_fnc_chestpackMagazines];
        };
    };
    [_kit,_chest]
};

// Fixture only. The addon decides release according to the server option. No NPC jumpers.
SLT_seats = [41,-1,39,37,42,40,38];
SLT_slots = ["SLT_0","SLT_1","SLT_2","SLT_3","SLT_4","SLT_5","SLT_6"];
SLT_index = {
    params ["_unit"];
    SLT_slots findIf {(missionNamespace getVariable [_x,objNull]) == _unit}
};
SLT_sample = {
    params ["_a","_role"];
    private _view = [];
    if (hasInterface) then {
        _view = [_a worldToModelVisual positionCameraToWorld [0,0,0],_a vectorWorldToModelVisual getCameraViewDirection player,cameraView];
    };
    private _rows = [];
    {
        private _u = missionNamespace getVariable [_x,objNull];
        if (!isNull _u && {isPlayer _u}) then {
            private _t = _u getVariable ["SLPO_trip",[]];
            _rows pushBack [_forEachIndex,typeOf vehicle _u,_a worldToModel ASLToAGL getPosASL _u,animationState _u,damage _u,_t param [1,0],_t param [4,-1],_t param [6,0]];
        };
    } forEach SLT_slots;
    diag_log format ["[SLT] trace %1 %2 %3 %4 %5 %6 %7 %8 %9",serverTime,_role,diag_fps,getPosASL _a,velocity _a,[vectorDir _a,vectorUp _a],(_a getVariable ["SLPO_board",[]]) param [1,[false,false]],_view,_rows];
};
// Only the pilot and designated jumpmaster training slots receive the
// current exercise sheet. Never send names or results to the whole lobby.
SLT_course = {
    params ["_state","_handler"];
    _state params ["_a","_last","_sent"];
    private _on = alive _a && {SLPO_evaluation};
    if (_on) then {[_a,"poll"] call SLPO_fnc_evaluate};
    private _recipients = [];
    if (_on) then {
        {
            private _u = missionNamespace getVariable [_x,objNull];
            if (alive _u && {isPlayer _u} && {local _u || {owner _u > 2}}) then {
                _recipients pushBack [_u,owner _u];
            };
        } forEach ["SLT_0","SLT_1","SLT_4"];
    };
    {
        _x params ["_u","_peer"];
        if (!isNull _u && {_peer == owner _u} && {!(_x in _recipients)}) then {
            _u setVariable ["SLT_sheet",nil,[false,_peer] select (!local _u)];
        };
    } forEach _sent;
    if (!_on) exitWith {
        [_a,"stop"] call SLPO_fnc_evaluate;
        [_handler] call CBA_fnc_removePerFrameHandler;
        _a setVariable ["SLT_lesson",nil];
    };
    if (_sent isNotEqualTo _recipients) then {_last = -1};
    private _data = [_a,"read",[],_last] call SLPO_fnc_evaluate;
    if (_data isNotEqualTo []) then {
        {
            _x params ["_u","_peer"];
            _u setVariable ["SLT_sheet",_data,[false,_peer] select (!local _u)];
        } forEach _recipients;
        _state set [1,_data # 0];
        _state set [2,_recipients];
    };
};
SLT_begin = {
    params ["_a"];
    if (SLPO_evaluation && {isNil {_a getVariable "SLT_lesson"}}) then {
        [_a,"start"] call SLPO_fnc_evaluate;
        _a setVariable ["SLT_lesson",[SLT_course,0.1,[_a,-1,[]]] call CBA_fnc_addPerFrameHandler];
    };
};
// Present short labels for the training mains. Other classes use their own display name.
SLT_itemName = {
    params ["_class"];
    switch (toLower _class) do {
        case "": {"No main"};
        case "b_parachute": {"Vanilla"};
        case "j_e_j_backpack_t11": {"T-11"};
        case "j_e_j_backpack_t10_old": {"T-10 Olive"};
        case "j_e_j_backpack_t10_35": {"T-10 Modern"};
        case "j_e_j_backpack_mc6": {"MC6"};
        case "j_e_j_backpack_intruder": {"Intruder"};
        case "j_e_j_backpack_intruder_blue_aff": {"Intruder Blue AFF"};
        default {
            private _label = getText (configFile >> "CfgVehicles" >> _class >> "displayName");
            [_label,_class] select (_label == "")
        };
    }
};
SLT_attempt = {
    params ["","_who","_side","_hook","_pack","_result","_order","_gap","_wing","_delay"];
    private _outcome = ["Exiting","Awaiting canopy","Canopy matched","Wrong canopy","Interrupted","Main changed or unusable","Canopy unconfirmed"] select _result;
    private _lines = [
        format ["%1  %2  %3",["-",str _order] select (_order>0),["Left","Right"] select _side,_who],
        format ["%1  |  %2  |  %3",[_pack] call SLT_itemName,["Free","Hooked"] select _hook,_outcome]
    ];
    if (_result == 3 && {_wing != ""}) then {_lines pushBack ("Observed "+([_wing] call SLT_itemName))};
    if (_order > 0) then {
        private _interval = ["First on side","Gap "+(_gap toFixed 2)+" s"] select (_gap >= 0);
        if (_delay >= 0) then {_interval = _interval+"  |  Canopy "+(_delay toFixed 2)+" s"};
        _lines pushBack _interval;
    };
    _lines
};
SLT_review = {
    params ["_target","_u"];
    if (_u != player || {vehicle _u != _target} || {!SLPO_evaluation}) exitWith {};
    private _data = _u getVariable ["SLT_sheet",[]];
    if (_data isEqualTo []) exitWith {};
    _data params ["_revision","_entries"];
    if (_entries isEqualTo []) exitWith {hintSilent "No recorded attempts this flight."};
    private _cursor = _u getVariable ["SLT_page",[-1,0]];
    private _page = [0,_cursor # 1] select (_cursor # 0 == _revision);
    private _pages = ceil (count _entries / 3);
    private _end = (count _entries) - 3*_page;
    private _lines = [format ["Flight review  %1/%2",_page+1,_pages],"Server estimates from separation"];
    for "_i" from (_end-1) to (0 max (_end-3)) step -1 do {
        _lines pushBack "";
        _lines append ((_entries # _i) call SLT_attempt);
    };
    if (_pages > 1) then {
        _lines pushBack (["Select again for older entries.","Select again for newest entries."] select (_page+1==_pages));
    };
    hintSilent (_lines joinString toString [10]);
    _u setVariable ["SLT_page",[_revision,(_page+1) mod _pages]];
};
if (isServer) then {
    [] spawn {
        waitUntil {time > 1};
        private _hour = ["SLT_Light",12] call BIS_fnc_getParamValue;
        private _h = ["SLT_Height",650] call BIS_fnc_getParamValue;
        setDate [2035,6,16,_hour,0];
        private _a = createVehicle ["USAF_C130J",[14150,11000,_h],[],0,"FLY"];
        if (isNull _a || {typeOf _a != "USAF_C130J"} || {count fullCrew [_a,"cargo",true] != 42}) exitWith {diag_log "[A3TEST] FAIL check USAF Utility"};
        _a setDir 0;
        _a setPosASL [14150,11000,_h];
        _a setVelocityModelSpace [0,82,0];
        _a engineOn true;
        private _group = createGroup west;
        private _auto = _group createUnit ["B_Pilot_F",[14600,16660,0],[],0,"NONE"];
        _auto moveInDriver _a;
        _auto setBehaviour "CARELESS";
        _a flyInHeight _h; _a limitSpeed 285;
        {
            private _leg = _group addWaypoint [_x,0];
            _leg setWaypointType "MOVE";
            _leg setWaypointCompletionRadius 500;
        } forEach [[14150,22100,_h],[19000,22400,_h],[19000,10300,_h],[14150,10300,_h]];
        private _loop = _group addWaypoint [[14150,10900,_h],0];
        _loop setWaypointType "CYCLE";
        private _mark = createMarker ["SLT_mark",[14550,16725,0]];
        _mark setMarkerType "mil_circle"; _mark setMarkerText "Airfield reference";
        SLT_air = _a; publicVariable "SLT_air";
        [_a] call SLT_begin;
        sleep 2;
        if (alive _a && {speed _a > 100} && {driver _a == _auto}) then {
            if (SLT_trace) then {diag_log format ["[SLT] flight boot %1 %2 %3 %4",typeOf _a,speed _a,getPosASL _a,date]};
            if (isDedicated) then {diag_log "[A3TEST] PASS exercise aircraft and AI flight started"};
        } else {diag_log "[A3TEST] FAIL flight boot"};
        while {alive _a} do {
            [_a] call SLT_begin;
            private _pilot = missionNamespace getVariable ["SLT_1",objNull];
            if (!isNull _auto && {driver _a == _auto} && {!isPlayer _auto} && {isPlayer _pilot} && {alive _pilot} && {_pilot getVariable ["SLT_fly",false]}) then {
                _a deleteVehicleCrew _auto;
            };
            if (isDedicated && {SLT_trace}) then {[_a,-1] call SLT_sample};
            sleep 0.35;
        };
    };
};
if (!hasInterface) exitWith {};
// Scheduled trace samples and rendered eyes have different clocks. Sample both.
// Read the engine's menu flag. No mouse/key handlers, UI controls or menu overrides.
SLT_drawDue = 0;
if (SLT_trace) then {
    addMissionEventHandler ["Draw3D",{
        if (diag_tickTime < SLT_drawDue || {isNull player}) exitWith {};
        SLT_drawDue = diag_tickTime + 0.25;
        private _a = missionNamespace getVariable ["SLT_air",objNull];
        private _r = player getVariable ["SLPO_trip",[]];
        if (!alive _a || {vehicle player != _a && {count _r == 0}}) exitWith {};
        private _b = _a getVariable ["SLPO_board",SLPO_blank];
        private _v = _a vectorWorldToModelVisual getCameraViewDirection player;
        private _cam = _a worldToModelVisual positionCameraToWorld [0,0,0];
        private _body = _a vectorWorldToModelVisual vectorDirVisual player;
        private _foot = _a worldToModelVisual (player modelToWorldVisual [0,0,0]);
        private _actual = _a worldToModel ASLToAGL getPosASL vehicle player;
        private _local = player getVariable ["SLPO_local",[]];
        private _wanted = _local param [4,[]];
        if ((_local param [9,0]) in [1,2]) then {
            diag_log format ["[SLT] facing %1", [serverTime,_local # 0,_local # 5,_local # 20,freeLook,[inputAction "LookAround",inputAction "LookAroundToggle"],SLPO_viewWalk,animationState player]];
        };
        private _axes = [inputAction "MoveForward",inputAction "MoveBack",inputAction "TurnLeft",inputAction "TurnRight"];
        diag_log format ["[SLT] view %1 %2 %3 %4 %5 %6 %7 %8 %9",serverTime,[cameraView,diag_fps,asin (_v#2),(_v#0) atan2 (_v#1),(_body#0) atan2 (_body#1)],[(_b#0) find player,_r param [1,0],_r param [4,-1]],_cam,_foot,_actual,_wanted,[isActionMenuVisible,shownAction,localNamespace getVariable ["SLPO_visible",[]]],_axes];
    }];
};
// Local boarding receipt. A fast Stand transfers the passenger to a support
// vehicle. Verify its live parent chain AND the server's departure seat.
SLT_boardState = {
    params ["_u","_a","_index"];
    if (!alive _a || {!alive _u} || {_a != (missionNamespace getVariable ["SLT_air",objNull])} ||
        {_index < 0} || {_index >= count SLT_seats}) exitWith {""};
    if (_index == 1) exitWith {["","pilot"] select (driver _a == _u)};
    private _seat = SLT_seats # _index;
    private _trip = _u getVariable ["SLPO_trip",[]];
    private _stage = _trip param [1,0];
    if (_stage == 0) exitWith {["","seat"] select (([_u,_a] call SLPO_fnc_seat) == _seat)};
    if (_stage in [1,2] && {(_trip # 0) == _a} && {(_trip param [7,-1]) == _seat} &&
        {([_u] call SLPO_fnc_plane) == _a}) exitWith {"standing"};
    ""
};
SLT_board = {
    params ["_u","_index"];
    if (_index < 0 || {_index >= count SLT_seats}) exitWith {};
    private _current = {alive _u && {player == _u} && {local _u}};
    private _readyBy = diag_tickTime + 30;
    waitUntil {
        sleep 0.1;
        !(call _current) || {diag_tickTime >= _readyBy} ||
        {time > 1 && {!isNull (missionNamespace getVariable ["SLT_air",objNull])} && {!isNull findDisplay 46}}
    };
    if (!(call _current)) exitWith {};
    private _a = missionNamespace getVariable ["SLT_air",objNull];
    if (!alive _a || {isNull findDisplay 46}) exitWith {diag_log "[A3TEST] FAIL exercise aircraft or display unavailable"};
    if (_index == 1) then {
        _u setVariable ["SLT_fly",true,true];
        private _deadline = diag_tickTime + 5;
        waitUntil {sleep 0.05; isNull driver _a || {driver _a == _u} || {!alive _a} || {!(call _current)} || {diag_tickTime >= _deadline}};
        if ((call _current) && {alive _a} && {isNull driver _a}) then {_u moveInDriver _a};
        if (!isNull _u) then {_u setVariable ["SLT_fly",false,true]};
    } else {
        [_u,_index] call SLT_kit;
        if (SLT_trace) then {_u setVariable ["SLT_before",[_u] call SLT_inventory]};
        _u moveInCargo [_a,SLT_seats # _index];
    };
    private _state = "";
    private _confirmBy = diag_tickTime + 5;
    waitUntil {
        _state = [_u,_a,_index] call SLT_boardState;
        if (_state != "" || {!(call _current)} || {!alive _a} || {diag_tickTime >= _confirmBy}) exitWith {true};
        sleep 0.05;
        false
    };
    if (!(call _current)) exitWith {};
    if (SLT_trace) then {diag_log format ["[SLT] boarding slot %1 seat %2 result %3 vehicle %4",_index,SLT_seats # _index,_state,typeOf vehicle _u]};
    if (_state != "") then {
        // Restore native UI in this exercise only. No stored settings changes.
        showHUD [true,true,true,true,true,true,true,true,true,true,false];
        if (SLT_trace) then {diag_log format ["[SLT] hud %1 %2 %3 %4",shownHUD,[safeZoneX,safeZoneY,safeZoneW,safeZoneH],profileNamespace getVariable ["IGUI_GRID_MENU_X",0],localNamespace getVariable ["SLPO_visible",[]]]};
        if (_state == "seat" && {([_u,_a,_index] call SLT_boardState) == "seat"}) then {
            private _first = switch _index do {
                case 0: {"Scroll to Stand. The left station is just past the door on your right as you face the ramp."};
                case 4: {"Scroll to Stand. The right station is just past the door on your left as you face the ramp."};
                default {["Scroll to Stand, then hook on. On green, approach the opening or take a fresh step toward it if waiting.","Scroll to Stand, then hook on. A ready jumper at an open door leaves as soon as green and clear.","Scroll to Stand, then hook on. Use Jump when cleared."] select SLPO_autoJump};
            };
            systemChat (_first+" Click the wheel to select. Avoid Eject.");
        };
        if (SLT_trace) then {diag_log format ["[SLT] assigned %1 %2 %3 kit %4",_index,SLT_seats # _index,backpack _u,_u getVariable ["SLT_before",[]]]};
        diag_log "[A3TEST] PASS exercise local boarding only";
    } else {diag_log "[A3TEST] FAIL exercise seat busy or aircraft unavailable"};
    private _guide = _index != 1;
    private _wasFlying = false;
    private _reported = false;
    private _prior = objNull;
    private _review = -1;
    while {alive _u && {player == _u}} do {
        if (_index in [0,1,4]) then {
            private _target = if (SLPO_evaluation && {alive _a} && {!isNil {_u getVariable "SLT_sheet"}}) then {vehicle _u} else {objNull};
            if (_target != _prior) then {
                if (!isNull _prior) then {_prior removeAction _review};
                _prior = _target;
                if (!isNull _target) then {
                    _review = _target addAction ["Review training exits",SLT_review,nil,0,false,true,"",
                        "_this == player && {vehicle _this == _target} && {SLPO_evaluation} && {!isNil {_this getVariable 'SLT_sheet'}}"];
                };
            };
        };
        if (_guide && {((_u getVariable ["SLPO_trip",[]]) param [1,0]) == 1} && {(_u getVariable ["SLPO_local",[]]) param [7,false]}) then {
            _guide = false;
            private _side = ["right","left"] select (_index >= 4);
            if (_index in [0,4]) then {
                systemChat format ["Walk to the aft frame on your %1. Scroll to Assume %2 jumpmaster. Use the aircraft's %2 jump door action.",_side,["left","right"] select (_index == 4)];
            } else {
                systemChat format ["Scroll for Hook On. Look with the mouse. Walk toward your view or hold free look to walk relative to your body. Door on the %1 facing the ramp.",_side];
            };
        };
        if (SLT_trace && {alive _a} && {!_reported}) then {[_a,_index] call SLT_sample};
        if (SLT_trace && {!_wasFlying} && {vehicle _u isKindOf "ParachuteBase"}) then {
            _wasFlying = true;
            diag_log format ["[SLT] drill wing %1",[_index,typeOf vehicle _u,animationState _u,backpack _u]];
        };
        if (_wasFlying && {vehicle _u == _u} && {isTouchingGround _u} && {!_reported}) then {
            private _after = [_u] call SLT_inventory;
            diag_log format ["[SLT] landed %1 gearEqual %2 worn %3 after %4",_index,_after isEqualTo (_u getVariable ["SLT_before",[]]),backpack _u,_after];
            _u setVariable ["SLT_before",nil];
            _reported = true;
        };
        sleep 0.33;
    };
    if (!isNull _prior) then {_prior removeAction _review};
    if (SLT_trace && {!isNull _u}) then {_u setVariable ["SLT_before",nil]};
};
[] spawn {
    waitUntil {sleep 0.2; !isNull player};
    private _id = [player] call SLT_index;
    player setVariable ["SLT_id",_id];
    player createDiaryRecord ["Diary",["Exercise","The lobby parameter Training parachute chooses the main for this drill only. Vanilla is the default. Pilot slot takes over on joining. Otherwise AI flies north toward the airport. The two rearmost bench slots start as ordinary passengers. Stand and walk just past your door. Use the action menu at its aft frame to assume the vacant station. You face aft until you take a station. You turn toward the line on taking it and back toward the ramp when you relinquish it. Hooking on leaves your heading alone. Walk toward your view or use free look to move relative to your body. Check Jump on green in Addon Options. A hooked jumper on deliberate needs a new step if waiting when green appears. Immediate releases a waiting jumper as soon as the green door is clear. Manual uses Jump. Jumpmasters always choose Jump. Use the aircraft's Open Left Jump Door or Open Right Jump Door action at the matching frame. The lamp resets on closure by default. Use voice for all calls. If the server enables training evaluation, the pilot and both jumpmaster slots can scroll to Review training exits. Select again to cycle through pages. Gap measures time between exits on one side. Canopy measures time from separation to the first observed canopy. Both are server estimates. Detailed diagnostic logging is off by default and independent of review. Respawns rejoin their assigned seat when vacant."]];
    [player,_id] spawn SLT_board;
    addMissionEventHandler ["EntityRespawned",{
        params ["_new","_old"];
        if (local _new && {_new == player}) then {
            private _id = _old getVariable ["SLT_id",[_new] call SLT_index];
            _new setVariable ["SLT_id",_id];
            [_new,_id] spawn SLT_board;
        };
    }];
};
