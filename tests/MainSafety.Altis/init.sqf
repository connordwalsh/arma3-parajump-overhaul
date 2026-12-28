// Real departures. Verify negative timer cases at altitude before manual recovery.
SLT_main=["B_Parachute","J_e_J_backpack_t11"] select (isClass (configFile >> "CfgVehicles" >> "J_e_J_backpack_t11"));
SLT_wing=getText (configFile >> "CfgVehicles" >> SLT_main >> "parachuteClass");
SLT_created=[]; SLT_entries=[];
SLT_kit = {
    params ["_u"]; removeBackpack _u; _u addBackpack SLT_main;
    _u addEventHandler ["GetInMan",{
        params ["_u","_role","_v"];
        if (_v isKindOf "ParachuteBase") then {SLT_entries pushBack [SLT_group find _u,typeOf _v,diag_tickTime]};
    }];
};
SLT_inventory = {params ["_u"]; private _kit=getUnitLoadout _u; _kit set [5,[]]; [_kit,[]]};

if (!isServer) exitWith {};
[] spawn {
    waitUntil {time > 1 && {!isNil "SLPO_mode"}};
    SLPO_debug = true;
    SLT_errors = 0;
    SLT_check = {
        params ["_ok","_label",["_value",""]];
        diag_log format ["[SLT] %1 %2 %3",["FAIL","OK"] select _ok,_label,_value];
        if (!_ok) then {SLT_errors = SLT_errors+1};
    };
    [SLPO_mode == 0 && {!SLPO_strict} && {SLPO_delay == 2.4},"defaults",[SLPO_mode,SLPO_strict,SLPO_delay]] call SLT_check;
private _air = createVehicle ["USAF_C130J",[14140,13700,533],[],0,"FLY"];
_air setDir 0;
_air setPosASL [14140,13700,533];
_air setVelocityModelSpace [0,82,0];
private _pilot = (createGroup west) createUnit ["B_Pilot_F",[0,0,0],[],0,"NONE"];
_pilot moveInDriver _air;
_pilot setBehaviour "CARELESS";
_air flyInHeight 520;
_pilot doMove [14700,24000,600];
_air limitSpeed 290;
SLT_air = _air; publicVariable "SLT_air";

    private _group = createGroup west;
    addMissionEventHandler ["EntityCreated",{
        params ["_v"];
        if (_v isKindOf "ParachuteBase") then {SLT_created pushBack [typeOf _v,diag_tickTime]};
    }];
    private _people = [];
    private _baseline = [];
    {
        private _u = _group createUnit ["B_Soldier_F",[14500,16500,0],[],0,"NONE"];
        _u disableAI "ALL";
        _u setVariable ["BIS_enableRandomization",false];
        _u addGoggles "G_Tactical_Black";
        [_u] call SLT_kit;
        _baseline pushBack ([_u] call SLT_inventory);
        _u moveInCargo [_air,_x];
        _people pushBack _u;
    } forEach [41,42,39,40];
    _people params ["_l","_r","_j","_k"];
    SLT_group=_people;
    [_people findIf {backpack _x != SLT_main} < 0,"issued",SLT_main] call SLT_check;
    // Observe natural timer consumption and first live canopy independently
    // of debug messages. Retain the four results through landing.
    SLT_timing = [[],[],[],[]];
    SLT_beforeOpening = [[],[],[],[]];
    private _pfh = [{
        {
            private _prior = _x getVariable ["SLPO_timer",[]];
            if (_prior isNotEqualTo []) then {
                SLT_beforeOpening set [_forEachIndex,[_prior # 3,diag_tickTime-(_prior # 6),isNull objectParent _x,
                    unitBackpack _x==(_prior # 4),backpack _x,typeOf vehicle _x,isTouchingGround _x]];
            };
            [_x] call SLPO_fnc_owner;
            private _row = SLT_timing # _forEachIndex;
            private _current = _x getVariable ["SLPO_timer",[]];
            private _ctrl = _x getVariable ["SLPO_local",[]];
            if (count _ctrl>0 && {(_ctrl # 9)==3 || {!(_ctrl # 7)}}) then {
                private _dir = SLT_air vectorWorldToModelVisual vectorDirVisual _x;
                diag_log format ["[SLT] path %1",[_forEachIndex,_ctrl # 9,_ctrl # 0,diag_tickTime-(_ctrl # 1),_ctrl # 2,_ctrl # 3,_ctrl # 4,_ctrl # 5,(_dir#0) atan2 (_dir#1),animationState _x,(_x getVariable ["SLPO_trip",[]]) param [8,-1],_ctrl#7]];
            };
            if (_prior isEqualTo [] && {_current isNotEqualTo []}) then {
                diag_log format ["[SLT] clearance %1",[_forEachIndex,_current # 3,SLT_air worldToModel ASLToAGL getPosASL _x,SLT_air vectorWorldToModel ((velocity _x) vectorDiff (velocity SLT_air)),backpack _x,_current # 7]];
            };
            if (_prior isEqualTo [] && {_current isNotEqualTo []}) then {
                _row append [_current # 3,_current # 6,_current # 7,-1,-1,0];
            };
            if (count _row>=6) then {
                if (count _prior>0 && {_current isEqualTo []}) then {
                    _row set [3,diag_tickTime-(_row # 1)];
                    _row set [5,(_row # 5)+1];
                };
                if (_row # 4 < 0 && {vehicle _x isKindOf "ParachuteBase"}) then {
                    _row set [4,diag_tickTime-(_row # 1)];
                };
            };
        } forEach (_this # 0);
    },0,_people] call CBA_fnc_addPerFrameHandler;
    sleep 1.2;
    private _state = {params ["_u"]; (_u getVariable ["SLPO_trip",[]]) param [1,0]};
    private _do = {
        params ["_u","_op"];
        private _accepted = [_op,[],_u] call SLPO_fnc_send;
        diag_log format ["[SLT] input %1 %2 %3 %4",_op,_accepted,[_u] call _state,diag_tickTime];
        _accepted
    };
    private _board = {_air getVariable ["SLPO_board",SLPO_blank]};
    private _walk = {
        params ["_u","_to"];
        private _local = _u getVariable ["SLPO_local",[]];
        if (count _local == 0) exitWith {diag_log "[SLT] walk ignored"};
        private _start = _local # 4;
        private _steps = ceil ((_start distance _to)/0.115);
        for "_i" from 1 to _steps do {
            private _p = _start vectorAdd ((_to vectorDiff _start) vectorMultiply (_i/_steps));
            [_u,_local # 18,_p,_local # 5] call SLPO_fnc_pivot;
            _local set [4,_p];
            ["move",[_p # 0,_p # 1,_local # 5],_u] call SLPO_fnc_send;
            sleep 0.10;
        };
        diag_log format ["[SLT] route %1 %2 %3",_to,_air worldToModel ASLToAGL getPosASL _u,(_u getVariable ["SLPO_trip",[]]) param [6,-1]];
    };
    [!([_l,"left"] call _do) && {!([_r,"right"] call _do)} && {((call _board) # 0) isEqualTo [objNull,objNull]},"seated claims refused"] call SLT_check;
    [_l,"stand"] call _do; [_r,"stand"] call _do;
    sleep 0.75;
    [([_l] call SLPO_fnc_plane) == _air && {([_r] call SLPO_fnc_plane) == _air},"stood",[[_l] call _state,[_r] call _state]] call SLT_check;
    [_l,SLPO_stations # 0] call _walk; [_r,SLPO_stations # 1] call _walk;
    sleep 0.25;
    [_l,"left"] call _do; [_r,"right"] call _do;
    sleep 0.95;
    [((call _board) # 0) isEqualTo [_l,_r],"authority",(call _board) # 0] call SLT_check;
    private _heads = [_l,_r] apply {(_air vectorWorldToModel vectorDir vehicle _x) # 1};
    [selectMin _heads > 0.99,"station faces nose",_heads] call SLT_check;
    [_l,"open"] call _do; [_r,"open"] call _do;
    sleep 0.3;
    [_j,"stand"] call _do; [_k,"stand"] call _do;
    sleep 0.85;
    [_j,"hook"] call _do; [_k,"hook"] call _do;
    sleep 0.5;
    [_j,SLPO_first # 0] call _walk; [_k,SLPO_first # 1] call _walk;
    private _deadline = diag_tickTime + 14;
    waitUntil {sleep 0.15; diag_tickTime > _deadline || {[_air,0] call SLPO_fnc_phase == 1 && {[_air,1] call SLPO_fnc_phase == 1}}};
    sleep 0.25;
    [(_air animationPhase "door_2_1") > 0.99 && {(_air animationPhase "door_2_2")>0.99},"doors",[(_air animationPhase "door_2_1"),(_air animationPhase "door_2_2")]] call SLT_check;
    [SLPO_delay == 2.4,"stock delay"] call SLT_check;
    SLPO_strict = true;
    private _jh = backpack _l;
    [_l,"hook"] call _do; [_r,"hook"] call _do;
    sleep 0.65;
    private _armed = {count (_this getVariable ["SLPO_timer",[]])>0};
    private _linked = {((_this getVariable ["SLPO_trip",[]]) param [4,-1])>=0};
    [(_people findIf {!(_x call _linked)})==-1,"all four attached",_people apply {backpack _x}] call SLT_check;
    [_k,"off"] call _do;
    sleep 0.65;
    [!(_k call _linked) && {(_j call _linked)},"deliberate unhook"] call SLT_check;
    [_l,"green"] call _do; [_r,"green"] call _do;
    sleep 0.32;
    [_j,"jump"] call _do; [_j,"jump"] call _do; [_k,"jump"] call _do;
    sleep 1.22;
    [_j call _armed && {!(_k call _armed)} && {vehicle _j == _j} && {vehicle _k==_k},"only hooked timer",SLT_timing] call SLT_check;
    private _early = diag_tickTime;
    _j action ["OpenParachute",_j];
    sleep 0.62;
    [typeOf vehicle _j==SLT_wing && {!(_j call _armed)},"manual priority",[_early,diag_tickTime,typeOf vehicle _j]] call SLT_check;
    sleep 2.3;
    [vehicle _k == _k && {!(_k call _armed)} && {backpack _k==_jh} && {count (SLT_timing # 3)==0},"no timer for unhooked",SLT_timing] call SLT_check;
    _k action ["OpenParachute",_k];
    sleep 0.7;
    [_l,"red"] call _do; [_r,"red"] call _do; sleep 0.32;
    [_l,"jump"] call _do; [_r,"jump"] call _do;
    sleep 1.12;
    [_l call _armed && {_r call _armed} && {typeOf vehicle _j==SLT_wing} && {typeOf vehicle _k==SLT_wing},"manual canopies and two pending masters",SLT_timing] call SLT_check;
    private _old = unitBackpack _l;
    removeBackpack _l; _l addBackpack _jh;
    removeBackpack _r;
    sleep 0.32;
    [unitBackpack _l != _old && {backpack _l==_jh} && {backpack _r==""} && {!(_l call _armed)} && {!(_r call _armed)},"replacement and loss cancel",SLT_timing] call SLT_check;
    sleep 2.4;
    [vehicle _l==_l && {vehicle _r==_r} && {count SLT_created==2} && {count SLT_entries==2},"one each and no stale openings",[SLT_created,SLT_entries,SLT_timing]] call SLT_check;
    _r addBackpack "B_Parachute";
    _l action ["OpenParachute",_l]; _r action ["OpenParachute",_r];
    sleep 1.8;
    [count SLT_created==4 && {count SLT_entries==4} && {typeOf vehicle _l==SLT_wing} && {typeOf vehicle _r=="Steerable_Parachute_F"},"manual after replacement",[SLT_created,SLT_entries]] call SLT_check;
    [_pfh] call CBA_fnc_removePerFrameHandler;
    if (SLT_errors == 0) then {diag_log "[A3TEST] PASS release safeguards"} else {diag_log format ["[A3TEST] FAIL %1 assertions",SLT_errors]};
};
