// Apply the same navigable envelope and cable reach on the owner and server.
// Use a two-aisle cross section forward of row 25. Prevent cutting through the bench.
params ["_from","_want","_hook",["_air",objNull],["_u",objNull],["_rows",[]],["_slide",true]];
private _y = (_want # 1) max -3.32 min 8.84;
private _x = _want # 0;
// A longitudinal step into a narrower section must stop at its lip.
// Clamping the destination width alone could teleport a shoulder
// sideways. Accept a requested sidestep along the edge independently.
private _fy = _from # 1;
// Round the approach to the aft bench instead of catching shoulders at a
// square corner. Only forward travel from inside the approach can slide.
// Preserve lateral access to the doorway, walking aft and idle positions.
// A player already outside this path at the frame must sidestep clear.
if (_fy < -1.61 && {_y > _fy}) then {
    private _before = 0.84 + 0.28 * (-1.61-_fy);
    if (abs (_from # 0) <= _before + 0.00001) then {
        private _edge = 0.84 + 0.28 * ((-1.61-_y) max 0);
        if (abs _x > _edge) then {
            // 0.9629 < 1 / sqrt(1 + 0.28^2). The slide can never give
            // the player more travel than the requested forward step.
            if (abs (_from # 0) > _edge) then {
                _y = _fy + (_y-_fy)*0.9629;
                _edge = 0.84 + 0.28 * ((-1.61-_y) max 0);
            };
            _x = (_x max (-_edge)) min _edge;
        };
    } else {
        if (_y >= -1.61 && {abs _x > 0.84}) then {_y = _fy max -1.611};
    };
};
if (_fy >= 4.75 && {_y < 4.75} && {abs _x > 0.72}) then {_y = 4.75};
if (_fy <= 4.61 && {_y > 4.61} && {abs _x < 0.67 || {abs (_from # 0)<0.59} || {_x*(_from # 0)<0}}) then {_y = 4.61};
// The aft benches sit farther outboard. Leave room under the cable
// (x +/-0.82), then taper toward the narrower forward seats. Reserve
// travel for sliding along this 0.12 / 0.90 slope without gaining speed.
private _wall = if (_y < -1.61) then {1.17} else {[0.96,0.72] select (_y < 4.75)};
if (_y >= -1.61 && {_y < 4.75} && {_fy < 0.4 || {_y < 0.4}}) then {
    _wall = 0.72 + 0.12 * (((0.4-_y)/0.9) max 0 min 1);
    if (_y > _fy && {_fy >= -1.61} && {abs (_from # 0) > _wall} && {abs _x > _wall}) then {
        _y = _fy + (_y-_fy)*0.99;
        _wall = 0.72 + 0.12 * (((0.4-_y)/0.9) max 0 min 1);
    };
};
_x = (_x max (-_wall)) min _wall;
if (_y > 4.61) then {
    _x = ([-1,1] select ((_from # 0) >= 0)) * (0.67 max abs _x);
};
if (_hook >= 0 && {SLPO_limit}) then {
    private _sign = [-1,1] select _hook;
    private _offset = _sign * SLPO_cable;
    private _dz = SLPO_top - SLPO_deck - 1.37;
    private _stop = (_y max SLPO_aftStop) min SLPO_foreStop;
    private _radius2 = 0 max (SLPO_reach^2 - _dz^2);
    // Clamp the side of the aisle first. On a short line at the end stop,
    // solving only for X can turn a straight pull into a faster sideways step.
    // The nearest point on the circle removes radial motion and keeps the tangent.
    _x = _sign * (0.15 max (_x * _sign));
    if ((_x-_offset)^2 + (_y-_stop)^2 > _radius2) then {
        // Project the original request before clipping a component at the
        // floor edge. A radial push at the intersection must also stay still.
        private _dx = (_want # 0)-_offset;
        private _dy = (_want # 1)-_stop;
        private _scale = sqrt (_radius2 / (0.000001 max (_dx^2 + _dy^2)));
        private _along = _stop + _dy*_scale;
        _x = _sign * (0.15 max (((_offset + _dx*_scale)*_sign) min _wall));
        _y = (_along max -3.32) min 8.84;
    };
};
private _next = [_x,_y,SLPO_deck];
if (_next isEqualTo _from) exitWith {_next};
// On the authority, compare with accepted row coordinates directly. Leave
// each occupied JM station clear during the brace, including its return path.
private _blocked = if (count _rows > 0) then {
    (_rows findIf {
        (_x # 0) != _u && {(_x # 1) in [1,2]} && {
            (_next distance2D (_x # 2)) < 0.59 && {_next distance2D (_x # 2) < _from distance2D (_x # 2)}
        }
    }) >= 0
} else {
    if (isNull _air) exitWith {false};
    // Do not move a stationary neighbour. Ignore a retreat which increases clearance.
    private _occupied = (_air getVariable ["SLPO_board",SLPO_blank]) # 6;
    (_occupied findIf {
        private _other = _x;
        _other != _u && {!isNull _other} && {
            private _state = _other getVariable ["SLPO_trip",[]];
            private _p = if ((_state param [1,0]) == 2) then {_state # 2} else {_air worldToModelVisual (_other modelToWorldVisual [0,0,0])};
            // A full support-chain check matters only for a neighbour who
            // could block this exact step. Keep the same rendered clearance.
            private _gap = _next distance2D _p;
            _gap < 0.59 && {_gap < _from distance2D _p} && {([_other] call SLPO_fnc_plane) == _air}
        }
    }) >= 0
};
if (!_blocked) exitWith {_next};
// An oblique contact may use a clear component of the requested step.
// Check that component against the full envelope and all neighbours too.
// A straight-on collision never supplies a new direction or pushes anyone.
if (!_slide || {abs (_x-(_from # 0))<0.0001} || {abs (_y-_fy)<0.0001}) exitWith {+_from};
private _across = [_from,[_x,_fy,SLPO_deck],_hook,_air,_u,_rows,false] call SLPO_fnc_constrain;
private _along = [_from,[_from # 0,_y,SLPO_deck],_hook,_air,_u,_rows,false] call SLPO_fnc_constrain;
[_along,_across] select ((_across distance2D _next) <= (_along distance2D _next))
