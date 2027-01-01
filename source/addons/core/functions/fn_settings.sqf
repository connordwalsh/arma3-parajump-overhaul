call SLPO_fnc_profile;
call SLPO_fnc_mains;
private _title = localize "STR_SLPO_TITLE";
["SLPO_gestures","CHECKBOX",[localize "STR_SLPO_OPT_GESTURES",localize "STR_SLPO_HELP_GESTURES"],[_title,localize "STR_SLPO_CAT_STATIONS"],true,1] call CBA_fnc_addSetting;
["SLPO_readiness","CHECKBOX",[localize "STR_SLPO_OPT_READINESS",localize "STR_SLPO_HELP_READINESS"],[_title,localize "STR_SLPO_CAT_STATIONS"],true,1] call CBA_fnc_addSetting;
["SLPO_safety","CHECKBOX",[localize "STR_SLPO_OPT_SAFETY",localize "STR_SLPO_HELP_SAFETY"],[_title,localize "STR_SLPO_CAT_STATIONS"],false,1] call CBA_fnc_addSetting;
["SLPO_checks","CHECKBOX",[localize "STR_SLPO_OPT_CHECKS",localize "STR_SLPO_HELP_CHECKS"],[_title,localize "STR_SLPO_CAT_STATIONS"],true,1] call CBA_fnc_addSetting;
["SLPO_kitMotion","CHECKBOX",[localize "STR_SLPO_OPT_KITMOTION",localize "STR_SLPO_HELP_KITMOTION"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],true,0] call CBA_fnc_addSetting;
["SLPO_kitVolume","SLIDER",[localize "STR_SLPO_OPT_KITVOLUME",localize "STR_SLPO_HELP_KITVOLUME"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],[0,1,0.45,2],0] call CBA_fnc_addSetting;
["SLPO_wind","SLIDER",[localize "STR_SLPO_OPT_WIND",localize "STR_SLPO_HELP_WIND"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],[0,1,0.30,2],0] call CBA_fnc_addSetting;
["SLPO_context","CHECKBOX",[localize "STR_SLPO_OPT_CONTEXT",localize "STR_SLPO_HELP_CONTEXT"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],true,0] call CBA_fnc_addSetting;
["SLPO_intercom","CHECKBOX",[localize "STR_SLPO_OPT_INTERCOM",localize "STR_SLPO_HELP_INTERCOM"],[_title,localize "STR_SLPO_CAT_CABIN"],false,1] call CBA_fnc_addSetting;
["SLPO_mode","LIST",[localize "STR_SLPO_OPT_MODE",localize "STR_SLPO_HELP_MODE"],[_title,localize "STR_SLPO_CAT_SIGNALS"],[[0,1,2],["Independent","Synchronized","Coordinated"],0],1] call CBA_fnc_addSetting;
["SLPO_strict","CHECKBOX",[localize "STR_SLPO_OPT_STRICT",localize "STR_SLPO_HELP_STRICT"],[_title,localize "STR_SLPO_CAT_SIGNALS"],false,1] call CBA_fnc_addSetting;
["SLPO_autoJump","LIST",[localize "STR_SLPO_OPT_AUTOJUMP",localize "STR_SLPO_HELP_AUTOJUMP"],[_title,localize "STR_SLPO_CAT_EXIT"],[[0,1,2],["Automatic, deliberate movement","Automatic, immediate","Manual"],0],1] call CBA_fnc_addSetting;
["SLPO_jumpInterval","SLIDER",[localize "STR_SLPO_OPT_INTERVAL",localize "STR_SLPO_HELP_INTERVAL"],[_title,localize "STR_SLPO_CAT_EXIT"],[0,5,0.35,2],1] call CBA_fnc_addSetting;
["SLPO_closeRed","CHECKBOX",[localize "STR_SLPO_OPT_CLOSERED",localize "STR_SLPO_HELP_CLOSERED"],[_title,localize "STR_SLPO_CAT_SIGNALS"],true,1] call CBA_fnc_addSetting;
["SLPO_controlRange","SLIDER",[localize "STR_SLPO_OPT_CONTROLRANGE",localize "STR_SLPO_HELP_CONTROLRANGE"],[_title,localize "STR_SLPO_CAT_STATIONS"],[0.45,1.5,0.86,2],1] call CBA_fnc_addSetting;
["SLPO_stationRange","SLIDER",[localize "STR_SLPO_OPT_STATIONRANGE",localize "STR_SLPO_HELP_STATIONRANGE"],[_title,localize "STR_SLPO_CAT_STATIONS"],[0.30,0.76,0.70,2],1] call CBA_fnc_addSetting;
["SLPO_seatRange","SLIDER",[localize "STR_SLPO_OPT_SEATRANGE",localize "STR_SLPO_HELP_SEATRANGE"],[_title,localize "STR_SLPO_CAT_STATIONS"],[0.75,2.25,1.45,2],1] call CBA_fnc_addSetting;
["SLPO_hold","CHECKBOX",[localize "STR_SLPO_OPT_HOLD",localize "STR_SLPO_HELP_HOLD"],[_title,localize "STR_SLPO_CAT_STATIONS"],false,0] call CBA_fnc_addSetting;
["SLPO_pace","SLIDER",[localize "STR_SLPO_OPT_PACE",localize "STR_SLPO_HELP_PACE"],[_title,localize "STR_SLPO_CAT_CABIN"],[0.55,1.85,1.24,2],1] call CBA_fnc_addSetting;
["SLPO_limit","CHECKBOX",[localize "STR_SLPO_OPT_LIMIT",localize "STR_SLPO_HELP_LIMIT"],[_title,localize "STR_SLPO_CAT_CABIN"],true,1] call CBA_fnc_addSetting;
["SLPO_reach","SLIDER",[localize "STR_SLPO_OPT_REACH",localize "STR_SLPO_HELP_REACH"],[_title,localize "STR_SLPO_CAT_CABIN"],[1.05,2.1,1.38,2],1] call CBA_fnc_addSetting;
["SLPO_hookRange","SLIDER",[localize "STR_SLPO_OPT_HOOKRANGE",localize "STR_SLPO_HELP_HOOKRANGE"],[_title,localize "STR_SLPO_CAT_CABIN"],[0.86,1.45,1.13,2],1] call CBA_fnc_addSetting;
["SLPO_jumpRange","SLIDER",[localize "STR_SLPO_OPT_JUMPRANGE",localize "STR_SLPO_HELP_JUMPRANGE"],[_title,localize "STR_SLPO_CAT_EXIT"],[0.31,0.92,0.62,2],1] call CBA_fnc_addSetting;
["SLPO_delay","SLIDER",[localize "STR_SLPO_OPT_DELAY",localize "STR_SLPO_HELP_DELAY"],[_title,localize "STR_SLPO_CAT_EXIT"],[0.4,6,2.4,2],1] call CBA_fnc_addSetting;
["SLPO_packs","EDITBOX",[localize "STR_SLPO_OPT_PACKS",localize "STR_SLPO_HELP_PACKS"],[_title,localize "STR_SLPO_CAT_EXIT"],"",1] call CBA_fnc_addSetting;
["SLPO_light","SLIDER",[localize "STR_SLPO_OPT_LIGHT",localize "STR_SLPO_HELP_LIGHT"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],[0,2,0.65,2],0] call CBA_fnc_addSetting;
["SLPO_range","SLIDER",[localize "STR_SLPO_OPT_RANGE",localize "STR_SLPO_HELP_RANGE"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],[25,200,75,0],0] call CBA_fnc_addSetting;
["SLPO_detail","LIST",[localize "STR_SLPO_OPT_DETAIL",localize "STR_SLPO_HELP_DETAIL"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],[[4,5,6],["Low","Standard","High"],1],0] call CBA_fnc_addSetting;
["SLPO_feedback","CHECKBOX",[localize "STR_SLPO_OPT_FEEDBACK",localize "STR_SLPO_HELP_FEEDBACK"],[_title,localize "STR_SLPO_CAT_PRESENTATION"],true,0] call CBA_fnc_addSetting;
["SLPO_viewWalk","CHECKBOX",[localize "STR_SLPO_OPT_VIEWWALK",localize "STR_SLPO_HELP_VIEWWALK"],[_title,localize "STR_SLPO_CAT_CABIN"],true,0] call CBA_fnc_addSetting;
["SLPO_evaluation","CHECKBOX",[localize "STR_SLPO_OPT_EVALUATION",localize "STR_SLPO_HELP_EVALUATION"],[_title,localize "STR_SLPO_CAT_DIAGNOSTICS"],false,1] call CBA_fnc_addSetting;
["SLPO_debug","CHECKBOX",[localize "STR_SLPO_OPT_DEBUG",localize "STR_SLPO_HELP_DEBUG"],[_title,localize "STR_SLPO_CAT_DIAGNOSTICS"],false,0] call CBA_fnc_addSetting;
if (!hasInterface) exitWith {};
private _mod = [true,true,false];
[_title,"SLPO_Lean",localize "STR_SLPO_LEAN",{
    private _phase = (player getVariable ["SLPO_trip",[]]) param [1,0];
    if !(_phase in [1,2]) exitWith {false};
    player setVariable ["SLPO_key",true];
    if (_phase == 2 && {!SLPO_hold}) then {["inside"] call SLPO_fnc_send} else {["lean"] call SLPO_fnc_send}
},{
    if !(player getVariable ["SLPO_key",false]) exitWith {false};
    player setVariable ["SLPO_key",false];
    if (SLPO_hold) then {["inside"] call SLPO_fnc_send} else {false}
},[200,_mod],false] call CBA_fnc_addKeybind;
[_title,"SLPO_Red",localize "STR_SLPO_RED",{["red"] call SLPO_fnc_send},{},[203,_mod],false] call CBA_fnc_addKeybind;
[_title,"SLPO_Green",localize "STR_SLPO_GREEN",{["green"] call SLPO_fnc_send},{},[205,_mod],false] call CBA_fnc_addKeybind;
[_title,"SLPO_Jump",localize "STR_SLPO_JUMP",{
    if !(((player getVariable ["SLPO_trip",[]]) param [1,0]) in [1,2]) exitWith {false};
    ["jump"] call SLPO_fnc_send
},{},[208,_mod],false] call CBA_fnc_addKeybind;
