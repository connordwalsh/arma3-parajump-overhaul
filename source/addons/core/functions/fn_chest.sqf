// Local visual correction for nested moving attachments. Inventory, provider
// variables, original attachment and global simulation stay with BackpackOnChest.
params ["_scene",["_dispose",false]];
_scene params ["_a","","","","","","","_proxies","_due"];
if (!_dispose && {diag_tickTime >= _due}) then {
    _scene set [8,diag_tickTime + 0.22];
    private _redux = !isNil "bocr_main_fnc_chestpackContainer";
    private _legacy = !isNil "zade_boc_fnc_chestpackContainer";
    if (_redux || _legacy) then {
        {
            private _u = _x;
            if (([_u] call SLPO_fnc_plane) == _a && {_proxies findIf {(_x # 0) == _u} < 0}) then {
                private _cls = if (_redux) then {[_u] call bocr_main_fnc_chestpack} else {[_u] call zade_boc_fnc_chestpack};
                if (_cls isEqualType "" && {_cls != ""} && {isClass (configFile >> "CfgVehicles" >> _cls)}) then {
                    private _item = if (_redux) then {[_u] call bocr_main_fnc_chestpackContainer} else {[_u] call zade_boc_fnc_chestpackContainer};
                    if (!isNull _item && {attachedTo _item == _u} && {isSimpleObject _item} && {!isObjectHidden _item} && {typeOf _item == _cls}) then {
                        private _proxy = createSimpleObject [_cls,getPosASL _u,true];
                        if (!isNull _proxy) then {
                            _item hideObject true;
                            if (isObjectHidden _item) then {
                                private _bounds = boundingBoxReal _proxy;
                                private _origin = ((_bounds # 0) vectorAdd (_bounds # 1)) vectorMultiply 0.5;
                                _proxies pushBack [_u,_item,_proxy,_origin];
                            } else {deleteVehicle _proxy};
                        };
                    };
                };
            };
        } forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
    };
};
for "_i" from (count _proxies - 1) to 0 step -1 do {
    (_proxies # _i) params ["_u","_item","_proxy","_origin"];
    if (_dispose || {!alive _a} || {!alive _u} || {isNull _item} || {([_u] call SLPO_fnc_plane) != _a} || {attachedTo _item != _u} || {!isObjectHidden _item}) then {
        if (!isNull _item && {isObjectHidden _item} && {isNull objectParent _u || {objectParent _u != _a}}) then {_item hideObject false};
        deleteVehicle _proxy;
        _proxies deleteAt _i;
    } else {
        private _dir = _u vectorWorldToModel vectorDir _item;
        private _up = _u vectorWorldToModel vectorUp _item;
        _proxy setVectorDirAndUp [_u vectorModelToWorldVisual _dir,_u vectorModelToWorldVisual _up];
        private _shoulder = _u selectionPosition ["spine3","Memory"];
        private _belly = [0,0.32+((_shoulder # 1)*0.37),0.71 max (0.92 min ((_shoulder # 2)-0.48))];
        _proxy setPosWorld ((_u modelToWorldVisualWorld _belly) vectorDiff (_proxy vectorModelToWorldVisual _origin));
    };
};
