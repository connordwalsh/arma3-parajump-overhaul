// Continuous deck-relative motion shared by live axes and the instrumented mission.
params ["_u","_r","_local","_now","_dt","_forward","_strafe"];
if (isRemoteExecuted || {!local _u} || {_r # 1 != 1} || {!(_local # 7)} || {([_u] call SLPO_fnc_plane) != _r # 0}) exitWith {};
private _a = _r # 0;
// Direction comes from the standing role. Legacy extra yaw arguments have no effect.
private _yaw = _r # 3;
private _pace = SLPO_pace * (1 - (0.27 min ((load _u) * 0.24)));
private _delta = [sin _yaw*_forward+cos _yaw*_strafe,cos _yaw*_forward-sin _yaw*_strafe,0];
if (vectorMagnitude _delta > 1) then {_delta = vectorNormalized _delta};
private _p = _local # 4;
private _q = if (_forward == 0 && {_strafe == 0}) then {_p} else {
    [_p,_p vectorAdd (_delta vectorMultiply (_dt*_pace)),_r # 4,_a,_u] call SLPO_fnc_constrain
};
private _walk = _p distance _q > 0.0001;
if (_walk) then {
    // Animate the actual accepted step relative to the line.
    private _dx = (_q # 0)-(_p # 0);
    private _dy = (_q # 1)-(_p # 1);
    _forward = (sin _yaw)*_dx+(cos _yaw)*_dy;
    _strafe = (cos _yaw)*_dx-(sin _yaw)*_dy;
};
_local set [4,_q]; _local set [5,_yaw];
private _last = _local param [15,[_p,_yaw]];
if (_q distance (_last # 0) > 0.0001 || {abs (((_yaw-(_last # 1)+540)%360)-180) > 0.025}) then {
    [_u,_r # 11,_q,_yaw] call SLPO_fnc_pivot;
    _local set [15,[_q,_yaw]];
};
private _anim = "SLPO_Idle";
if (_walk) then {
    _anim = if (abs _strafe > abs _forward) then {["SLPO_Left","SLPO_Right"] select (_strafe>0)} else {["SLPO_Back","SLPO_Forward"] select (_forward>0)};
};
if (_walk) then {_local set [17,0]};
if (_local # 17 == 0 && {_anim != _local # 13}) then {_u switchMove [_anim,0,0.16,false]; _local set [13,_anim]};
if (_now >= (_local # 11) && {_q distance (_local # 12) > 0.008 || {abs (((_yaw-(_local param [16,180])+540)%360)-180) > 0.025}}) then {
    ["move",[_q # 0,_q # 1,_yaw],_u] call SLPO_fnc_send;
    // Raise cadence only while taking a step. Idle checks and
    // the final stop correction retain their previous throttle.
    _local set [11,_now+([0.075,0.050] select _walk)]; _local set [12,_q]; _local set [16,_yaw];
    _local set [22,_now+0.30];
};
// A server tick may coalesce the last two steps. Check once after motion
// stops, only re-sending the final sample if the published pose still differs.
// New input postpones the check. Idle owners never poll the network.
if ((_local param [22,0]) > 0 && {_now >= (_local # 22)}) then {
    _local set [22,0];
    private _pose = _u getVariable ["SLPO_pose",[]];
    if (count _pose < 3 || {_pose # 0 != _r # 6} || {_q distance2D (_pose # 1) > 0.008} || {abs (((_yaw-(_pose # 2)+540)%360)-180) > 0.05}) then {
        ["move",[_q # 0,_q # 1,_yaw],_u] call SLPO_fnc_send;
        _local set [11,_now+0.075];
    };
};
