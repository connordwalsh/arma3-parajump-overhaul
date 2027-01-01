// Owner input and immediate local feedback. The server can mirror a fixed cue
// for current observers. No automatic orders, role, light or movement changes.
params ["_u","_command"];
if (isRemoteExecuted || {!hasInterface} || {isNull _u}) exitWith {};
if (_command == "lowerCheck") exitWith {
    if (gestureState _u != "slpo_harness" || {!alive _u} || {lifeState _u == "INCAPACITATED"} ||
        {_u getVariable ["ACE_isUnconscious",false]}) exitWith {};
    // Setting the empty gesture from a high grip can move the wrist to
    // the hip in one draw. Match this viewer's hand to the return keys.
    // Heights are in the character model, independent of deck attitude.
    private _z = (_u selectionPosition "LeftHand") # 2;
    private _phase = switch true do {
        case (_z < 0.94): {linearConversion [0.82,0.94,_z,0.94,0.855,true]};
        case (_z < 1.18): {linearConversion [0.94,1.18,_z,0.855,0.764,true]};
        case (_z < 1.32): {linearConversion [1.18,1.32,_z,0.764,0.725,true]};
        case (_z < 1.41): {linearConversion [1.32,1.41,_z,0.725,0.66,true]};
        default {linearConversion [1.41,1.47,_z,0.66,0.515,true]};
    };
    _u switchGesture ["SLPO_LowerCheck",_phase,1,false];
};
if (_u != player || {!local _u}) exitWith {};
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
if (_id < 0 || {!(gestureState _u in ["","<none>","gestureempty","slpo_lowercheck"])}) exitWith {};
// Use named one-arm overlays so the gesture never raises a stowed rifle.
private _action = SLPO_handSignals # _id;
if (!isClass (configFile >> "CfgGesturesMale" >> "States" >> _action)) exitWith {};
_u setVariable ["SLPO_menu",nil];
if !(["handSignal",[_id],_u] call SLPO_fnc_send) exitWith {};
_u setVariable ["SLPO_gesture",[toLower _action,_r # 6,diag_tickTime+4.10]];
_u switchGesture [_action,0,0.28,false];
