// First-life control for LineReturn, without any scripted life loss.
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

        // Initial-life control. No death is induced, no swap is requested.
        diag_log "[SLT] first life control ready";
        sleep 11;
        _air animateSource [SLPO_sources # 0,1];
    };
};
if (!hasInterface) exitWith {};
[] spawn {
    waitUntil {time > 1 && {!isNil "SLT_air"} && {!isNull player} && {!isNull SLT_air} && {!isNil "SLPO_mode"}};
    private _air = SLT_air;
    SLPO_debug = true;
    diag_log format ["[SLT] client ready %1 %2 %3",clientOwner,isServer,didJIP];
    waitUntil {sleep 0.12; !isNull findDisplay 46 && {local player} && {alive player}};
    sleep 2;
    // Match the replacement's empty back and seat on the first life.
    SLPO_debug=true;
    player switchCamera "INTERNAL";
    private _state = {(player getVariable ["SLPO_trip",[]]) param [1,0]};
    diag_log format ["[SLT] first life main %1",[backpack player]];
    if (backpack player != "") exitWith {diag_log "[A3TEST] FAIL unexpected initial pack"};
    private _fire = {
        params ["_op"];
        private _target = vehicle player;
        private _ops = ["left","right","give","stand","sit","open","close","hook","off","jump","inside"];
        private _entry = localNamespace getVariable ["SLPO_actions",[objNull,[]]];
        private _id = (_entry # 1) param [_ops find _op,-1];
        private _ok = _id >= 0 && {_entry # 0 == _target} && {_op in (localNamespace getVariable ["SLPO_visible",[]])};
        diag_log format ["[SLT] menu %1 target %2 visible %3 id %4 title %5",_op,typeOf _target,_ok,_id,(_target actionParams _id) param [0,""]];
        if (_ok) then {player action ["User",_target,_id]};
        sleep 0.94;
        diag_log format ["[SLT] after %1 seat %2 attached %3 health %4 stage %5",_op,objectParent player,attachedTo player,lifeState player,call _state];
    };
    // Same supported station and return as the post-respawn trial.
    SLT_returnLife=player;
    SLT_samples=[];
    private _kill = player addEventHandler ["Killed",{
        params ["_u","_killer","_instigator"];
        diag_log format ["[SLT] replacement killed %1",[diag_tickTime,typeOf _killer,typeOf _instigator,typeOf objectParent _u,damage _u,getPosASL _u,velocity _u]];
    }];
    // Join near the point at which the other exercise's new life boarded.
    sleep 23;
    player moveInCargo [_air,39];
    sleep 1.2;
    if ("left" in (localNamespace getVariable ["SLPO_visible",[]])) exitWith {diag_log "[A3TEST] FAIL seated reacquisition"};
    ["stand"] call _fire;
    private _route = {
        params ["_goal"];
        private _start = (player getVariable "SLPO_local") # 4;
        private _n = ceil ((_goal distance _start) / 0.055);
        for "_step" from 1 to _n do {
            (player getVariable "SLPO_local") set [4,_start vectorAdd ((_goal vectorDiff _start) vectorMultiply (_step/_n))];
            sleep 0.065;
        };
        sleep 0.5;
    };
    [[-0.62,-1.83,SLPO_deck]] call _route;
    [SLPO_stations # 0] call _route;
    ["left"] call _fire;
    private _current = {((_air getVariable ["SLPO_board",SLPO_blank]) # 0) # 0};
    private _had = call _current == player;
    [[-0.62,-1.83,SLPO_deck]] call _route;
    [[-0.68,-0.61,SLPO_deck]] call _route;
    if (!_had || {!alive player}) exitWith {diag_log "[A3TEST] FAIL replacement authority"};
    private _log = addMissionEventHandler ["EachFrame",{
        private _u=SLT_returnLife;
        private _row=_u getVariable ["SLPO_trip",[]];
        SLT_samples pushBack [diag_tickTime,lifeState _u,damage _u,typeOf objectParent _u,
            _row param [1,0],_row param [7,-1],_u getVariable ["SLPO_transfer",[]],
            vectorMagnitude velocity _u,damage SLT_air,backpack _u,typeOf vehicle _u,local _u];
    }];
    ["sit"] call _fire;
    sleep 1.2;
    removeMissionEventHandler ["EachFrame",_log];
    SLT_returnLife removeEventHandler ["Killed",_kill];
    {diag_log format ["[SLT] reseat detail %1",_x]} forEach SLT_samples;
    private _seat = [player,_air] call SLPO_fnc_seat;
    private _after = (call _current) == player && {alive player} && {_seat >= 0} && {SLT_returnLife == player};
    diag_log format ["[SLT] replacement seated %1",[_after,_had,_seat,lifeState player,vehicle player == _air,damage _air,backpack player,player getVariable ["SLPO_timer",[]]]];
    if (!_after) exitWith {diag_log "[A3TEST] FAIL replacement supported seat"};
    ["give"] call _fire;
    sleep 0.75;
    if (isNull (call _current) && {alive player} && {([player,_air] call SLPO_fnc_seat) == _seat} &&
        {isNil {player getVariable "SLPO_timer"}} && {SLT_returnLife == player}) then {
        diag_log "[A3TEST] PASS first life seat and normal handoff"
    } else {diag_log "[A3TEST] FAIL replacement normal handoff"};
};
