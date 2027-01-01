// Owner input and immediate local feedback. The server can mirror a fixed cue
// for current observers. No automatic orders, role, light or movement changes.
params ["_u","_command"];
if (isRemoteExecuted || {!hasInterface} || {_u != player} || {!local _u}) exitWith {};
private _r = _u getVariable ["SLPO_trip",[]];
private _air = _r param [0,objNull];
private _b = _air getVariable ["SLPO_board",SLPO_blank];
if (_command == "update") exitWith {
    private _active = _u getVariable ["SLPO_gesture",[]];
    if (_active isEqualTo []) exitWith {};
    _active params ["_name","_ticket","_until"];
    if (gestureState _u != _name || {diag_tickTime > _until} || {!SLPO_gestures} || {!alive _u} || {!alive _air} ||
        {(_r param [6,-1]) != _ticket} || {animationState _u != "slpo_idle"} ||
        {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]}) then {
        if (alive _u && {gestureState _u == _name}) then {_u switchGesture ["GestureEmpty",0,0.24,false]};
        _u setVariable ["SLPO_gesture",nil];
    };
};
if (_command == "back") exitWith {_u setVariable ["SLPO_menu",nil]};
if !([_u,_air,"signals",_b,_r] call SLPO_fnc_allowed) exitWith {};
if (_command == "signals") exitWith {_u setVariable ["SLPO_menu",diag_tickTime+12]};
if (diag_tickTime >= (_u getVariable ["SLPO_menu",0])) exitWith {};
private _id = ["hand0","hand1","hand2","hand3","hand4","hand5","hand6"] find _command;
if (_id < 0 || {!(gestureState _u in ["","<none>","gestureempty"])}) exitWith {};
// Use named one-arm overlays so the gesture never raises a stowed rifle.
private _action = SLPO_handSignals # _id;
if (!isClass (configFile >> "CfgGesturesMale" >> "States" >> _action)) exitWith {};
_u setVariable ["SLPO_menu",nil];
if !(["handSignal",[_id],_u] call SLPO_fnc_send) exitWith {};
_u setVariable ["SLPO_gesture",[toLower _action,_r # 6,diag_tickTime+4.10]];
_u switchGesture [_action,0,0.28,false];
