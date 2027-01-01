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
private _check = [_u,_a,_r # 6,_op,_other,diag_tickTime];
_u setVariable ["SLPO_check",_check];
[{
    params ["_u","_a","_ticket","_op","_other"];
    if (isNull _u || {(_u getVariable ["SLPO_check",[]]) isNotEqualTo _this}) exitWith {};
    _u setVariable ["SLPO_check",nil];
    if (_u != player || {!local _u} || {!alive _a} || {[_u] call SLPO_fnc_plane != _a}) exitWith {};
    private _b = _a getVariable ["SLPO_board",SLPO_blank];
    private _r = _u getVariable ["SLPO_trip",[]];
    if ((_r param [6,-1]) != _ticket || {!([_u,_a,_op,_b,_r] call SLPO_fnc_allowed)}) exitWith {};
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
    if (_op == "inspectKit" && {isNull _other || {[_u,_a,_b] call SLPO_fnc_peer != _other}}) exitWith {};
    private _trip = _other getVariable ["SLPO_trip",[]];
    if (count _trip < 11) exitWith {};
    private _line = _trip # 4;
    private _linked = _line >= 0;
    private _intact = !_linked || {unitBackpack _other == _trip # 10};
    private _pack = if (!_intact) then {localize "STR_SLPO_KIT_CHANGED"} else {
        if ([_other] call SLPO_fnc_usable) then {
            getText (configFile >> "CfgVehicles" >> backpack _other >> "displayName")
        } else {localize "STR_SLPO_NO_MAIN"}
    };
    private _state = [localize "STR_SLPO_FREE",localize "STR_SLPO_PORT",localize "STR_SLPO_STARBOARD"] # (_line+1);
    hintSilent format [localize "STR_SLPO_KIT_REPORT",name _other,_pack,_state,endl];
},_check,0.85] call CBA_fnc_waitAndExecute;
