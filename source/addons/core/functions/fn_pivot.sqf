// One attachment for the whole walk. Change rotations only. Repeating attachTo
// snaps the rendered man to simulation time, several metres ahead at 80 m/s.
// Two arms of length L. Solve the horizontal triangle with the second arm
// shortened in projection for the small step down during an exit.
params ["_u","_pair","_p","_yaw"];
_pair params ["_root","_tip"];
// The last SimpleObject turns in place with its owner. The passenger vehicle
// never receives setDir or setVectorDirAndUp, even on the authority.
// Two-link bench experiments supply their own terminal object.
private _axis = _pair param [3,_u];
private _v = _p vectorDiff SLPO_origin;
_v params ["_x0","_y0","_z0"];
private _r = sqrt (_x0^2+_y0^2);
private _l = SLPO_arm;
private _c = sqrt (0 max (_l^2-_z0^2));
if (_r < 0.01 || {_c < 0.01} || {_r > _l+_c}) exitWith {false};
private _a = acos (((_r^2+_z0^2)/(2*_l*_r)) min 1 max -1);
private _b = if (_z0 == 0) then {_a} else {acos (((_r^2-_z0^2)/(2*_r*_c)) min 1 max -1)};
private _heading = _x0 atan2 _y0;
private _d = _yaw-_heading-_b;
_root setDir (_heading-_a);
if (_z0 == 0) then {
    _tip setDir (_a+_b);
    if (!isNull _axis) then {_axis setDir _d};
} else {
    private _s = _z0/_l;
    _c = _c/_l;
    private _dx = sin (_a+_b);
    private _dy = cos (_a+_b);
    _tip setVectorDirAndUp [[_dx*_c,_dy*_c,_s],[-_dx*_s,-_dy*_s,_c]];
    if (!isNull _axis) then {_axis setVectorDirAndUp [[sin _d,(cos _d)*_c,-(cos _d)*_s],[0,_s,_c]]};
};
true
