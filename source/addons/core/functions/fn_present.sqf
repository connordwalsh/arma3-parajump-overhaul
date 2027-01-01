// Client-only proximity cache. Local simple objects have no collision or network identity.
private _all = localNamespace getVariable ["SLPO_scenes",[]];
private _near = (player nearEntities [SLPO_type,SLPO_range]) select {alive _x && {[_x] call SLPO_fnc_supported}};
private _self = (player getVariable ["SLPO_trip",[]]) param [0,vehicle player];
if (alive _self && {[_self] call SLPO_fnc_supported}) then {_near pushBackUnique _self};
for "_i" from (count _all - 1) to 0 step -1 do {
    private _scene = _all # _i;
    if !((_scene # 0) in _near) then {
        [_scene,true] call SLPO_fnc_chest;
        {deleteVehicle _x} forEach ((_scene # 1) + (_scene # 2) + (_scene # 3));
        {{_x hideObject true; deleteVehicle _x} forEach (_x # 1)} forEach (_scene # 4);
        _all deleteAt _i;
    };
};
{
    private _a = _x;
    if (_all findIf {(_x # 0) == _a} < 0) then {
        private _wires = [];
        private _lights = [];
        {
            private _wire = createSimpleObject ["\x\slpo\addons\core\art\anchor.p3d",getPosASL _a,true];
            _wire attachTo [_a,[_x*SLPO_cable,3.0,SLPO_top+SLPO_wireOffset]];
            _wires pushBack _wire;
            private _l = "#lightpoint" createVehicleLocal [0,0,0];
            _l setLightUseFlare false;
            _l setLightDayLight true;
            _l setLightAttenuation [0.05,0.05,1,4,0.42,1.28];
            _l lightAttachObject [_a,(SLPO_signs # _forEachIndex) vectorAdd [0,0.18,0]];
            _lights pushBack _l;
        } forEach [-1,1];
        _all pushBack [_a,_wires,_lights,[objNull,objNull],[],[-1,-1],0,[],0,[],[]];
    };
} forEach _near;
localNamespace setVariable ["SLPO_scenes",_all];
