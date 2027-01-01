// A short, interruptible visual check. No extra inventory interface, camera
// or command to the other player. Re-read the evidence at completion.
params ["_op","_u","_a"];
if (!hasInterface || {isRemoteExecuted} || {_u != player} || {!local _u}) exitWith {};
// Manual cancellation uses the same gesture cleanup as an interrupted
// check. Send the matching withdrawal now, without waiting for a poll.
private _lower = {
    params ["_u","_ticket","_serial","_arm"];
    if (_arm isEqualTo []) exitWith {};
    if (!isNull _u && {local _u} && {_u == player} && {alive _u}) then {
        if (_arm # 0 && {(localNamespace getVariable ["SLPO_checkSerial",0]) == _serial}) then {
            [_u,"lowerCheck"] call SLPO_fnc_gesture;
        };
        if (((_u getVariable ["SLPO_trip",[]]) param [6,-1]) == _ticket) then {
            ["checkMotion",[_serial,false],_u] call SLPO_fnc_send;
        };
    };
    _arm resize 0;
};
if (_op == "cancelCheck") exitWith {
    private _pending = _u getVariable ["SLPO_check",[]];
    if (_pending isNotEqualTo []) then {
        [_u,_pending # 2,_pending # 5,_pending param [12,[]]] call _lower;
        _u setVariable ["SLPO_check",nil];
    };
};
private _b = _a getVariable ["SLPO_board",SLPO_blank];
private _r = _u getVariable ["SLPO_trip",[]];
if !([_u,_a,_op,_b,_r] call SLPO_fnc_allowed) exitWith {};
private _other = if (_op == "inspectKit") then {[_u,_a,_b] call SLPO_fnc_peer} else {_u};
if (isNull _other) exitWith {};
// Identify this attempt separately from the aircraft trip. Even two actions
// within one frame must never retire or complete one another.
private _serial = 1 + (localNamespace getVariable ["SLPO_checkSerial",0]);
localNamespace setVariable ["SLPO_checkSerial",_serial];
private _pack = unitBackpack _other;
private _peerKey = (_other getVariable ["SLPO_trip",[]]) param [6,-1];
private _check = [_u,_a,_r # 6,_op,_other,_serial,CBA_missionTime+0.85,_peerKey,_pack,!isNull _pack,isPlayer _other,(_b # 0) find _u];
// The person checking a harness can still move or cancel. Show a short
// shoulder pull only from rest. Each viewer controls their own preference.
private _arm = [];
if (_op == "selfCheck" && {animationState _u == "slpo_idle"} &&
    {gestureState _u in ["","<none>","gestureempty"]} &&
    {["checkMotion",[_serial,true],_u] call SLPO_fnc_send}) then {
    _arm pushBack SLPO_kitMotion;
    if (SLPO_kitMotion) then {_u switchGesture ["SLPO_Harness",0,0.28,false]};
};
// Share the cancellation token only. Report and expiry stay in the handler.
_u setVariable ["SLPO_check",_check + [_arm]];
// One local, temporary check. Validate the same person, authority and physical
// main during the action. Never reassign a check to the next nearby jumper.
[{
    disableSerialization;
    params ["_attempt","_handle"];
    _attempt params ["_check","_arm","_lower"];
    _check params ["_u","_a","_ticket","_op","_other","_serial","_due","_peerKey","_main","_hadPack","_human","_role"];
    private _expires = _check param [12,-1];
    private _showing = _expires >= 0;
    private _finish = {
        [_u,_ticket,_serial,_arm] call _lower;
        [_handle] call CBA_fnc_removePerFrameHandler;
        private _view = uiNamespace getVariable ["SLPO_report",[]];
        if ((_view param [0,-1]) == _serial) then {
            "SLPO_Inspection" cutFadeOut 0;
            uiNamespace setVariable ["SLPO_report",nil];
        };
    };
    if (isNull _u || {(localNamespace getVariable ["SLPO_checkSerial",0]) != _serial} ||
        {!_showing && {((_u getVariable ["SLPO_check",[]]) param [5,-1]) != _serial}}) exitWith {call _finish};
    private _now = CBA_missionTime;
    if (_showing && {_now >= _expires}) exitWith {call _finish};
    private _b = _a getVariable ["SLPO_board",SLPO_blank];
    private _r = _u getVariable ["SLPO_trip",[]];
    private _ok = _u == player && {local _u} && {alive _a} && {alive _other} &&
        {isPlayer _other == _human} && {(_r param [6,-1]) == _ticket} &&
        {((_b # 0) find _u) == _role} && {[_u] call SLPO_fnc_plane == _a} &&
        {((_other getVariable ["SLPO_trip",[]]) param [6,-1]) == _peerKey} &&
        // Two empty slots compare unequal with ==. Keep the original presence
        // flag too, since deleting a worn pack can invalidate its saved handle.
        {_op == "inspectDoor" || {
            if (_hadPack) then {!isNull _main && {unitBackpack _other == _main}} else {isNull unitBackpack _other}
        }} &&
        {[_u,_a,_op,_b,_r,_other] call SLPO_fnc_allowed};
    if (_arm isNotEqualTo []) then {
        if (!_ok || {animationState _u != "slpo_idle"}) then {
            [_u,_ticket,_serial,_arm] call _lower;
        } else {
            if (_arm # 0 && {!SLPO_kitMotion}) then {
                [_u,"lowerCheck"] call SLPO_fnc_gesture;
                _arm set [0,false];
            };
            // A completed one-shot winds down naturally, even behind a menu.
            if (_now >= _due) then {_arm resize 0};
        };
    };
    if (_ok && {_now < _due}) exitWith {};
    if (!_showing) then {
        _u setVariable ["SLPO_check",nil];
        if (SLPO_debug) then {diag_log format ["[SLPO] inspection %1",[_serial,_op,_ok]]};
    };
    if (!_ok || {!(shownHUD param [0,true])} || {visibleMap} || {dialog} ||
        {isNull findDisplay 46} || {!isNull findDisplay 602}) exitWith {call _finish};
    private _message = if (_op == "inspectDoor") then {
        private _side = (_b # 0) find _u;
        private _phase = [_a,_side] call SLPO_fnc_phase;
        private _door = [localize "STR_SLPO_DOOR_SHUT",localize "STR_SLPO_DOOR_OPEN",localize "STR_SLPO_DOOR_MOVING",localize "STR_SLPO_DOOR_MOVING"] param [[_phase,2] select (_phase < 0),localize "STR_SLPO_DOOR_MOVING"];
        private _lamp = [localize "STR_SLPO_LAMP_RED",localize "STR_SLPO_LAMP_GREEN"] select ((_b # 1) # _side);
        private _gap = if ((_b # 5) # _side || {(_b # 7) # _side} || {_r # 1 == 2}) then {localize "STR_SLPO_WAIT"} else {localize "STR_SLPO_CHECK_CLEAR"};
        private _sticks = if (SLPO_readiness) then {
            ((_b # 9) apply {[localize "STR_SLPO_UNCONFIRMED",localize "STR_SLPO_CONFIRMED"] select _x}) joinString " / "
        } else {"-"};
        format [localize "STR_SLPO_DOOR_REPORT",[localize "STR_SLPO_PORT",localize "STR_SLPO_STARBOARD"] select _side,_door,_lamp,_gap,_sticks,endl]
    } else {
        private _trip = _other getVariable ["SLPO_trip",[]];
        if (count _trip < 11) exitWith {""};
        private _line = _trip # 4;
        private _linked = _line >= 0;
        private _intact = !_linked || {unitBackpack _other == _trip # 10};
        // The named jumper may be someone else. Only identify supported mains.
        private _pack = switch (true) do {
            case (!_intact): {localize "STR_SLPO_REPORT_CHANGED"};
            case (isNull unitBackpack _other): {localize "STR_SLPO_REPORT_NONE"};
            case ([_other] call SLPO_fnc_usable): {
                getText (configFile >> "CfgVehicles" >> backpack _other >> "displayName")
            };
            default {localize "STR_SLPO_REPORT_UNSUPPORTED"};
        };
        private _state = [localize "STR_SLPO_FREE",localize "STR_SLPO_PORT",localize "STR_SLPO_STARBOARD"] # (_line+1);
        format [localize "STR_SLPO_KIT_REPORT",name _other,_pack,_state,endl]
    };
    // A report describes the checked state, never a stream of live updates.
    // Retire it on a changed door, person, main or line, or when a menu covers the view.
    if (_message == "") exitWith {call _finish};
    if (_showing) exitWith {
        private _box = (uiNamespace getVariable ["SLPO_report",[]]) param [1,controlNull];
        if (isNull _box || {_message != _check # 13}) exitWith {call _finish};
        if (_expires-_now <= 0.25 && {count _check == 14}) then {
            _check pushBack true;
            _box ctrlSetFade 1;
            _box ctrlCommit 0.23;
        };
    };
    // Do not occupy the shared hint slot or interpret names as markup.
    "SLPO_Inspection" cutRsc ["SLPO_Inspection","PLAIN",0,false];
    private _box = (uiNamespace getVariable ["SLPO_inspectionHint",displayNull]) displayCtrl 100;
    if (isNull _box) exitWith {"SLPO_Inspection" cutFadeOut 0; call _finish};
    private _width = (safeZoneH*0.55) min (safeZoneW*0.8);
    private _height = safeZoneH*0.024;
    private _pos = [safeZoneX+(safeZoneW-_width)/2,safeZoneY+safeZoneH*0.68,_width,safeZoneH*0.23];
    _box ctrlSetPosition _pos;
    _box ctrlSetText _message;
    _box ctrlShow true;
    _box ctrlCommit 0;
    _pos set [3,((ctrlTextHeight _box + 0.012*safeZoneH) max (_height*3.6)) min (_pos # 3)];
    _box ctrlSetPosition _pos;
    _box ctrlCommit 0;
    uiNamespace setVariable ["SLPO_report",[_serial,_box]];
    _check append [_now+4.5,_message];
},0.05,[_check,_arm,_lower]] call CBA_fnc_addPerFrameHandler;
