SLT_kit = {
    params ["_u"];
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
    if (backpack _u == "") then {_u addBackpack "B_Parachute"};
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

if (isServer) then {
    [] spawn {
        waitUntil {time > 0.5 && {!isNil "SLPO_mode"}};
        SLPO_debug = true;
        if (isDedicated && {isClass (configFile >> "CfgPatches" >> "SLPO_Core")}) then {diag_log "[A3TEST] PASS server loaded, awaiting peer"};
        waitUntil {sleep 0.25; count (allPlayers - entities "HeadlessClient_F") > 0};
private _air = createVehicle ["USAF_C130J",[14200,14000,430],[],0,"FLY"];
_air setDir 0;
_air setPosASL [14200,14000,430];
_air setVelocityModelSpace [0,82,0];
private _pilot = (createGroup west) createUnit ["B_Pilot_F",[0,0,0],[],0,"NONE"];
_pilot moveInDriver _air;
_pilot setBehaviour "CARELESS";
_air flyInHeight 430;
_pilot doMove [14700,24000,600];
_air limitSpeed 290;
SLT_air = _air; publicVariable "SLT_air";

        for "_i" from 1 to 230 do {
            sleep 0.5;
            if (_i % 4 == 0) then {
                private _u = (allPlayers - entities "HeadlessClient_F") param [0,objNull];
                diag_log format ["[SLT] authority %1 %2 %3 %4 %5 %6",owner _u,owner _air,(_u getVariable ["SLPO_trip",[]]) param [1,0],(_air getVariable ["SLPO_board",SLPO_blank]) # 1,_air worldToModel ASLToAGL getPosASL _u,typeOf vehicle _u];
            };
        };
    };
};
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil {time > 1 && {!isNil "SLT_air"} && {!isNull player} && {!isNull SLT_air} && {!isNil "SLPO_mode"}};
    private _air = SLT_air;
    private _subject=player;
    SLPO_debug = true;
    diag_log format ["[SLT] client ready %1 %2 %3",clientOwner,isServer,didJIP];
    waitUntil {sleep 0.12; !isNull findDisplay 46 && {local player} && {alive player}};
    sleep 2;
    [player] call SLT_kit;
    player moveInCargo [_air,41];
    player switchCamera "INTERNAL";
    private _state = {(player getVariable ["SLPO_trip",[]]) param [1,0]};
    waitUntil {sleep 0.1; [player,_air] call SLPO_fnc_seat == 41};
    sleep 0.8;
    SLPO_debug = true;
    private _fire = {
        params ["_op"];
        private _target = vehicle player;
        private _ops = ["left","right","give","stand","sit","open","close","hook","off","jump","inside"];
        private _entry = localNamespace getVariable ["SLPO_actions",[objNull,[]]];
        private _id = (_entry # 1) param [_ops find _op,-1];
        private _ok = _id >= 0 && {_entry # 0 == _target} && {_op in (localNamespace getVariable ["SLPO_visible",[]])};
        diag_log format ["[SLT] menu %1 target %2 visible %3 id %4 title %5",_op,typeOf _target,_ok,_id,(_target actionParams _id) param [0,""]];
        if (_ok) then {player action ["User",_target,_id]};
        sleep 1.15;
        diag_log format ["[SLT] after %1 seat %2 attached %3 health %4 stage %5",_op,objectParent player,attachedTo player,lifeState player,call _state];
    };
    SLT_checks = [];
    SLT_arcs = [];
    private _check = {
        params ["_test","_label",["_info",[]]];
        SLT_checks pushBack _test;
        diag_log format ["[SLT] station test %1 %2 %3",_label,_test,_info];
    };
    private _role = {((_air getVariable ["SLPO_board",SLPO_blank]) # 0) find player};
    private _menu = {localNamespace getVariable ["SLPO_visible",[]]};
    private _deny = {
        params ["_label",["_ops",["left","right"]]];
        private _blocked = ((call _menu) arrayIntersect _ops) isEqualTo [];
        {
            if ([_x] call SLPO_fnc_send) then {_blocked = false};
            private _ticket = (player getVariable ["SLPO_trip",[]]) param [6,0];
            private _req = [player,_air,_x,_ticket,[]];
            if (isServer) then {(_req+[clientOwner]) call SLPO_fnc_handle} else {_req remoteExecCall ["SLPO_fnc_request",2]};
        } forEach _ops;
        sleep 0.4;
        [_blocked && {call _role == -1},_label,[call _role,call _menu]] call _check;
    };
    private _walk = {
        params ["_to"];
        if (player!=_subject || {count (player getVariable ["SLPO_local",[]])<5}) exitWith {diag_log "[A3TEST] FAIL subject changed before walk"};
        private _from = (player getVariable "SLPO_local") # 4;
        private _steps = 1 max ceil ((_from distance _to)/0.065);
        for "_i" from 1 to _steps do {
            private _p = _from vectorAdd ((_to vectorDiff _from) vectorMultiply (_i/_steps));
            (player getVariable "SLPO_local") set [4,_p];
            sleep 0.071;
        };
        sleep 0.65;
    };
    private _turn = {
        params ["_op","_expected","_target"];
        SLT_arcs = [];
        private _eh = addMissionEventHandler ["Draw3D",{
            private _dir = SLT_air vectorWorldToModelVisual vectorDirVisual player;
            private _look = SLT_air vectorWorldToModelVisual getCameraViewDirection player;
            private _p = SLT_air worldToModelVisual (player modelToWorldVisual [0,0,0]);
            private _eye = SLT_air worldToModelVisual positionCameraToWorld [0,0,0];
            SLT_arcs pushBack [diag_tickTime,_p,(_dir#0) atan2 (_dir#1),(_look#0) atan2 (_look#1),_eye,animationState player];
        }];
        [_op] call _fire;
        removeMissionEventHandler ["Draw3D",_eh];
        {diag_log format ["[SLT] turn sample %1",[_side,_op,_x]]} forEach SLT_arcs;
        private _at = (SLPO_stations # _side);
        private _n = count SLT_arcs;
        if (_n < 3) exitWith {[false,"no rendered turn frames",_n] call _check};
        private _drift = selectMax (SLT_arcs apply {(_x # 1) distance2D _at});
        private _worst = selectMax (SLT_arcs apply {(_x # 4) distance2D _at});
        private _mid = SLT_arcs findIf {abs ((_x # 2) - ([90,-90] select _side)) < 40};
        private _end = SLT_arcs # (_n-1);
        private _err = abs ((((_end # 2) - _target+540)%360)-180);
        private _view = abs ((((_end # 3) - _target+540)%360)-180);
        diag_log format ["[SLT] arc %1 %2 %3 %4 %5",_side,_op,SLT_arcs # 0,SLT_arcs # (_mid max 0),_end];
        private _trip = player getVariable ["SLPO_trip",[]];
        [call _role == _expected && {(_trip # 3)==_target} && {_err<3} && {_view<12} && {_drift<0.090} && {_worst<0.52} && {_mid>=0} && {(_trip # 4)==_side},_op,[_side,_n,_mid,_err,_view,_drift,_worst,_trip # 3]] call _check;
    };
    // Begin only after the graphical client is drawing the live mission.
    SLT_drawn = 0;
    private _draw = addMissionEventHandler ["Draw3D",{SLT_drawn=SLT_drawn+1}];
    private _readyUntil = diag_tickTime+50;
    waitUntil {sleep 0.1;SLT_drawn>16 || {diag_tickTime>_readyUntil}};
    removeMissionEventHandler ["Draw3D",_draw];
    diag_log format ["[SLT] surface ready %1",[SLT_drawn,diag_tickTime,isGameFocused]];
    if (SLT_drawn<=16) exitWith {diag_log "[A3TEST] FAIL no rendered view before test"};
    ["seated"] call _deny;
    ["stand"] call _fire;
    if (call _state != 1) exitWith {diag_log "[A3TEST] FAIL no stand"};
    ["aisle"] call _deny;
    {
        private _side = _x;
        private _name = ["left","right"] select _side;
        [SLPO_first # _side] call _walk;
        if (player!=_subject || {call _state!=1}) exitWith {diag_log "[A3TEST] FAIL subject changed during walk"};
        ["first jumper"] call _deny;
        ["hook"] call _fire;
        [SLPO_stations # _side] call _walk;
        ["wrong door",[["right","left"] select _side]] call _deny;
        [_name,_side,0] call _turn;
        private _ticket = (player getVariable "SLPO_trip") # 6;
        private _at = SLPO_stations # _side;
        ["move",[_at # 0,_at # 1,180]] call SLPO_fnc_send;
        sleep 0.32;
        private _pose = player getVariable ["SLPO_pose",[]];
        [(_pose param [0,-1]) == _ticket && {(_pose # 2) == 0},"authority heading",_pose] call _check;
        ["give",-1,180] call _turn;
        ["off"] call _fire;
        private _line = (player getVariable "SLPO_trip") # 4;
        [_line == -1,"off before crossing",[_side,_line,isGameFocused]] call _check;
        if (_side == 0) then {[[0.48,-2.97,SLPO_deck]] call _walk};
    } forEach [0,1];
    if (count SLT_checks == 14 && {!(false in SLT_checks)}) then {diag_log "[A3TEST] PASS stations and turns"} else {diag_log format ["[A3TEST] FAIL stations %1",SLT_checks]};
};
