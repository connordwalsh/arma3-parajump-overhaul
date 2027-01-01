// A short, interruptible visual check. No extra inventory interface, camera
// or command to the other player. Re-read the evidence at completion.
params ["_op","_u","_a"];
if (!hasInterface || {isRemoteExecuted} || {_u != player} || {!local _u}) exitWith {};
if (_op == "cancelCheck") exitWith {_u setVariable ["SLPO_check",nil]};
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
_u setVariable ["SLPO_check",_check];
// One local, temporary check. Validate the same person, authority and physical
// main during the action. Never reassign a check to the next nearby jumper.
[{
    params ["_check","_handle"];
    _check params ["_u","_a","_ticket","_op","_other","_serial","_due","_peerKey","_main","_hadPack","_human","_role"];
    if (isNull _u || {((_u getVariable ["SLPO_check",[]]) param [5,-1]) != _serial}) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
    };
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
    if (_ok && {CBA_missionTime < _due}) exitWith {};
    [_handle] call CBA_fnc_removePerFrameHandler;
    _u setVariable ["SLPO_check",nil];
    if (SLPO_debug) then {diag_log format ["[SLPO] inspection %1",[_serial,_op,_ok]]};
    if (!_ok) exitWith {};
    if (_op == "inspectDoor") exitWith {
        private _side = (_b # 0) find _u;
        private _phase = [_a,_side] call SLPO_fnc_phase;
        private _door = [localize "STR_SLPO_DOOR_SHUT",localize "STR_SLPO_DOOR_OPEN",localize "STR_SLPO_DOOR_MOVING",localize "STR_SLPO_DOOR_MOVING"] param [[_phase,2] select (_phase < 0),localize "STR_SLPO_DOOR_MOVING"];
        private _lamp = [localize "STR_SLPO_LAMP_RED",localize "STR_SLPO_LAMP_GREEN"] select ((_b # 1) # _side);
        private _gap = if ((_b # 5) # _side || {(_b # 7) # _side} || {_r # 1 == 2}) then {localize "STR_SLPO_WAIT"} else {localize "STR_SLPO_CHECK_CLEAR"};
        private _sticks = if (SLPO_readiness) then {
            ((_b # 9) apply {[localize "STR_SLPO_UNCONFIRMED",localize "STR_SLPO_CONFIRMED"] select _x}) joinString " / "
        } else {"-"};
        hintSilent format [localize "STR_SLPO_DOOR_REPORT",[localize "STR_SLPO_PORT",localize "STR_SLPO_STARBOARD"] select _side,_door,_lamp,_gap,_sticks,endl];
    };
    private _trip = _other getVariable ["SLPO_trip",[]];
    if (count _trip < 11) exitWith {};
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
    hintSilent format [localize "STR_SLPO_KIT_REPORT",name _other,_pack,_state,endl];
},0.05,_check] call CBA_fnc_addPerFrameHandler;
