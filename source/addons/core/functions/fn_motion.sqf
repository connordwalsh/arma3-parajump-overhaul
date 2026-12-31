// The passenger camera owns pitch, yaw, mouse settings, head tracking and free look.
// Never inject mouse deltas into an already turning native camera. Rotate the walk
// vector into the body frame instead. The deck and the body stay level with the aircraft.
params ["_u","_r","_local","_now"];
private _dt = (0.10 min (_now-(_local # 10))) max 0;
_local set [10,_now];
private _blocked = dialog || {userInputDisabled} || {diag_tickTime < (localNamespace getVariable ["SLPO_chord",0])} || {visibleMap} || {!isNull findDisplay 602} || {!isNull findDisplay 49};
private _forward = 0;
private _strafe = 0;
if (!_blocked) then {
    _forward = ((inputAction "MoveForward") max (inputAction "MoveFastForward") max (inputAction "MoveSlowForward")) - inputAction "MoveBack";
    _strafe = (inputAction "TurnRight") - inputAction "TurnLeft";
    if (SLPO_viewWalk && {abs _forward + abs _strafe > 0} && {!freeLook} && {inputAction "LookAround" < 0.1} && {inputAction "LookAroundToggle" < 0.1}) then {
        private _v = (_r # 0) vectorWorldToModelVisual getCameraViewDirection _u;
        if (abs (_v # 0) + abs (_v # 1) > 0.04) then {
            private _yaw = ((_v # 0) atan2 (_v # 1)) - (_local # 5);
            private _f = _forward;
            _forward = (cos _yaw)*_f - (sin _yaw)*_strafe;
            _strafe = (sin _yaw)*_f + (cos _yaw)*_strafe;
        };
    };
};
[_u,_r,_local,_now,_dt,_forward,_strafe,_blocked] call SLPO_fnc_advance;
