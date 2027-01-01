params ["_scene"];
_scene params ["_a","","_lights","_boxes","_sets","_last","_next"];
if (!alive _a) exitWith {[_scene,true] call SLPO_fnc_chest};
[_scene] call SLPO_fnc_chest;
private _board = _a getVariable ["SLPO_board",SLPO_blank];
{
    private _i = _forEachIndex;
    if ((_last # _i) isNotEqualTo _x) then {
        // Arma may defer deletion to the next frame. Never show a stale
        // green lens through the red replacement on a stop command.
        private _old = _boxes # _i;
        if (!isNull _old) then {_old hideObject true; deleteVehicle _old};
        private _name = ["lamp_red","lamp_green"] select _x;
        private _lamp = createSimpleObject [format ["\x\slpo\addons\core\art\%1.p3d",_name],getPosASL _a,true];
        _lamp attachTo [_a,SLPO_signs # _i];
        _lamp setDir ([23,-23] select _i);
        _boxes set [_i,_lamp];
        private _c = [[1,0.045,0.015],[0.04,1,0.07]] select _x;
        private _spill = _lights # _i;
        private _z = [SLPO_lensHeight,-SLPO_lensHeight] select _x;
        _spill lightAttachObject [_a,(SLPO_signs # _i) vectorAdd [[0.064,-0.064] select _i,0.15,_z]];
        _spill setLightColor _c;
        _spill setLightAmbient (_c vectorMultiply 0.12);
        _last set [_i,_x];
    };
} forEach (_board # 1);
if (diag_tickTime >= _next) then {
    _scene set [6,diag_tickTime+0.10];
    // This is a personal preference. It has no effect on lens state.
    if ((_scene param [11,-1]) != SLPO_light) then {
        {_x setLightIntensity (9*SLPO_light)} forEach _lights;
        _scene set [11,SLPO_light];
    };
    {
        private _u = _x;
        private _r = _u getVariable ["SLPO_trip",[]];
        if ((_r param [4,-1]) >= 0 && {(_r # 1) in [1,2]} && {_sets findIf {(_x # 0) == _u} < 0}) then {
            private _parts = [createSimpleObject ["\x\slpo\addons\core\art\snap.p3d",getPosASL _a,true]];
            private _tile = ["\x\slpo\addons\core\art\web_low.p3d","\x\slpo\addons\core\art\web.p3d","\x\slpo\addons\core\art\web_high.p3d"] select (SLPO_detail-4);
            for "_j" from 1 to SLPO_detail do {
                _parts pushBack createSimpleObject [_tile,getPosASL _a,true];
            };
            _sets pushBack [_u,_parts,[],0,0,0,-1,false,0,[],[]];
        };
    } forEach (_board # 6);
};
// A moving aircraft has separate simulation and visual transforms. Never
// attach resting webbing to its simulation object. Cache the local shape,
// then project it into this rendered frame just like a moving strap.
private _previous = _scene param [9,[]];
private _frame = [getPosWorldVisual _a,vectorDirVisual _a,vectorUpVisual _a];
private _same = _previous isEqualTo _frame;
private _straight = _same || {count _previous == 3 && {_previous # 1 isEqualTo _frame # 1} && {_previous # 2 isEqualTo _frame # 2}};
_scene set [9,_frame];
for "_i" from (count _sets-1) to 0 step -1 do {
    private _line = _sets # _i;
    _line params ["_u","_parts","_ref","_changed","_when","_lag","_was","_fixed","_reach","_anchor","_shape"];
    private _r = _u getVariable ["SLPO_trip",[]];
    private _side = _r param [4,-1];
    if (!alive _u || {_side < 0} || {_r # 0 != _a} || {!((_r # 1) in [1,2])} || {count _parts != SLPO_detail+1}) then {
        {_x hideObject true; deleteVehicle _x} forEach _parts;
        _sets deleteAt _i;
    } else {
        private _fit = _u getVariable ["SLPO_riser",[]];
        private _tip = if (_fit isNotEqualTo [] && {_fit # 1 == _r # 10}) then {_fit # 6} else {
            (_u selectionPosition ["spine3","Memory"]) vectorAdd [0,-0.265,0.025]
        };
        private _pack = _u modelToWorldVisual _tip;
        private _b = _a worldToModelVisual _pack;
        // Resample the passenger on every frame, even at apparent rest.
        private _now = diag_tickTime;
        private _renew = _was != _side || {_reach != SLPO_reach} || {_ref isEqualTo []};
        private _moved = _renew || {_b distance _anchor > 0.007};
        if (_fixed && {!_moved}) then {
            if (!_same) then {
                {
                    _x params ["_obj","_mid","_dir","_up","_scale"];
                    if (!_straight) then {
                        _obj setVectorDirAndUp [_a vectorModelToWorldVisual _dir,_a vectorModelToWorldVisual _up];
                    };
                    _obj setPosWorld (_a modelToWorldVisualWorld _mid);
                    if (!_straight && {_scale > 0}) then {_obj setObjectScale _scale};
                } forEach _shape;
            };
            continue
        };
        if (_moved) then {_changed = _now; _line set [3,_now]; _line set [9,_b]};
        private _rest = _now - _changed > 0.35;
        // Ease the slider behind actual travel. Time-based decay gives
        // a short follow-through on reversal and no perpetual wag at rest.
        _lag = if (_renew || {_rest}) then {0} else {
            (((_lag + (_ref # 1) - (_b # 1)) * exp (-11*(_now-_when))) max -0.09) min 0.09
        };
        _line set [2,_b]; _line set [4,_now]; _line set [5,_lag];
        _line set [6,_side]; _line set [7,_rest]; _line set [8,SLPO_reach];
        if (_fixed || {_rest}) then {_shape resize 0};
        private _hook = [([-1,1] select _side)*SLPO_cable,(((_b # 1)+_lag) max SLPO_aftStop min SLPO_foreStop),SLPO_top-SLPO_snapDrop];
        private _snap = _parts # 0;
        _snap setVectorDirAndUp [_frame # 1,_frame # 2];
        _snap setPosWorld (_a modelToWorldVisualWorld _hook);
        if (_rest) then {_shape pushBack [_snap,_hook,[0,1,0],[0,0,1],0]};
        private _top = _hook vectorAdd [0,0,-0.067];
        private _span = _b vectorDiff _top;
        private _length = vectorMagnitude _span;
        // A piece scales uniformly in the engine. Give each piece the same
        // chord length. Opposite bows cancel in pairs and the longitudinal
        // weights sum to the detail count, placing the end on the riser.
        private _axis = if (_length > 0.001) then {_span vectorMultiply (1/_length)} else {[0,0,-1]};
        private _bias = _a vectorWorldToModelVisual (_u vectorModelToWorldVisual [[0.56,-0.56] select _side,-0.44,-0.94]);
        _bias set [1,(_bias # 1)+_lag*1.4];
        private _normal = _axis vectorCrossProduct _bias;
        if (vectorMagnitude _normal < 0.05) then {
            _normal = _axis vectorCrossProduct ([[0,1,0],[1,0,0]] select (abs (_axis # 1) > 0.85));
        };
        _normal = vectorNormalized _normal;
        private _bow = _normal vectorCrossProduct _axis;
        // Only the exposed working portion is drawn. Shorten the loop by
        // the riser and straighten it when the span takes up the slack.
        private _laid = _length max ((1+0.1*(SLPO_reach-1.38)) min (2.34*_length));
        private _link = _laid/SLPO_detail;
        private _slack = (_laid-_length)/SLPO_detail;
        private _scale = 0.13 max ((_link+0.003)/0.282);
        private _prev = _top;
        private _rollX = 0;
        private _rollY = 0;
        {
            private _along = _link - (abs _x)*_slack;
            private _rise = sqrt (0 max ((_link-_along)*(_link+_along)));
            if (_x < 0) then {_rise = -_rise};
            private _seg = (_axis vectorMultiply _along) vectorAdd (_bow vectorMultiply _rise);
            private _node = _prev vectorAdd _seg;
            private _piece = _parts # (_forEachIndex+1);
            private _dir = if (_link > 0.0001) then {_seg vectorMultiply (1/_link)} else {_axis};
            // Carry the orientation of the snap bar through the fold.
            // Reprojecting world right per link twists near lateral steps.
            private _inPlane = _normal vectorCrossProduct _dir;
            if (_forEachIndex == 0) then {
                _rollX = _normal # 0;
                _rollY = _inPlane # 0;
                if (abs _rollX + abs _rollY < 0.08) then {_rollX = 1};
            };
            private _up = vectorNormalized ((_inPlane vectorMultiply _rollX) vectorDiff (_normal vectorMultiply _rollY));
            private _mid = (_prev vectorAdd _node) vectorMultiply 0.5;
            _piece setVectorDirAndUp [_a vectorModelToWorldVisual _dir,_a vectorModelToWorldVisual _up];
            _piece setPosWorld (_a modelToWorldVisualWorld _mid);
            _piece setObjectScale _scale;
            if (_rest) then {_shape pushBack [_piece,_mid,_dir,_up,_scale]};
            _prev = _node;
        } forEach (SLPO_weave # (SLPO_detail-4));
    };
};
