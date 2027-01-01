// Local visual correction for nested moving attachments. Inventory, provider
// variables, original attachment and global simulation stay with BackpackOnChest.
params ["_scene",["_dispose",false]];
_scene params ["_a","","","","","","","_proxies","_due"];
// Both providers can store a detached container while its wearer is in
// cargo. Redux peers can see the previous world position and a clear
// hidden bit. Only draw for the provider's own detached object when both
// sim and render place it well outside the wearer's reach. A near or
// reattached visible original takes precedence on this very frame.
private _parked = {
    params ["_wearer","_container"];
    isNull attachedTo _container && {isObjectHidden _container || {
        !isNil "bocr_main_fnc_chestpackContainer" &&
        {getPosWorldVisual _container distanceSqr getPosWorldVisual _wearer > 9} &&
        {getPosWorld _container distanceSqr getPosWorld _wearer > 9}
    }}
};
if (!_dispose && {diag_tickTime >= _due}) then {
    _scene set [8,diag_tickTime + 0.22];
    private _redux = !isNil "bocr_main_fnc_chestpackContainer";
    private _legacy = !isNil "zade_boc_fnc_chestpackContainer";
    if (_redux || _legacy) then {
        // A detached, provider-hidden container may be replaced without changing
        // class. Never transfer the old display to a new container by name.
        {
            _x params ["_u","_item"];
            if (!isNull _u && {alive _u}) then {
                private _current = if (_redux) then {[_u] call bocr_main_fnc_chestpackContainer} else {[_u] call zade_boc_fnc_chestpackContainer};
                if (_item != _current) then {_x set [5,true]};
            };
        } forEach _proxies;
        {
            private _u = _x;
            if (([_u] call SLPO_fnc_plane) == _a && {_proxies findIf {(_x # 0) == _u} < 0}) then {
                private _cls = if (_redux) then {[_u] call bocr_main_fnc_chestpack} else {[_u] call zade_boc_fnc_chestpack};
                if (_cls isEqualType "" && {_cls != ""} && {isClass (configFile >> "CfgVehicles" >> _cls)}) then {
                    private _item = if (_redux) then {[_u] call bocr_main_fnc_chestpackContainer} else {[_u] call zade_boc_fnc_chestpackContainer};
                    // Both tested providers can leave a detached container
                    // in cargo. Leave its visibility and attachment untouched.
                    private _stored = !isNull _item && {[_u,_item] call _parked};
                    if (!isNull _item && {isSimpleObject _item} && {typeOf _item == _cls} && {!isObjectHidden _u} &&
                        {_stored || {attachedTo _item == _u && {!isObjectHidden _item}}}) then {
                        private _proxy = createSimpleObject [_cls,getPosASL _u,true];
                        if (!isNull _proxy) then {
                            if (!_stored) then {_item hideObject true};
                            if (_stored || {isObjectHidden _item}) then {
                                private _bounds = boundingBoxReal _proxy;
                                private _origin = ((_bounds # 0) vectorAdd (_bounds # 1)) vectorMultiply 0.5;
                                _proxies pushBack [_u,_item,_proxy,_origin,_stored,false];
                            } else {deleteVehicle _proxy};
                        };
                    };
                };
            };
        } forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
    };
};
for "_i" from (count _proxies - 1) to 0 step -1 do {
    (_proxies # _i) params ["_u","_item","_proxy","_origin","_stored","_replaced"];
    // Null object references never compare equal. Use isNull to detect a
    // parked provider item returning to an attachment.
    if (_dispose || {!alive _a} || {!alive _u} || {isNull _item} || {([_u] call SLPO_fnc_plane) != _a} ||
        {_replaced} || {isObjectHidden _u} ||
        {if (_stored) then {!([_u,_item] call _parked)} else {attachedTo _item != _u || {!isObjectHidden _item}}}) then {
        if (!_stored && {!isNull _item} && {isObjectHidden _item} && {isNull objectParent _u || {objectParent _u != _a}}) then {_item hideObject false};
        _proxy hideObject true;
        deleteVehicle _proxy;
        _proxies deleteAt _i;
    } else {
        // Match the centre and orientation of the actual on-foot kitbag.
        private _dir = if (_stored) then {[-0.242536,-0.970143,0]} else {_u vectorWorldToModel vectorDir _item};
        private _up = if (_stored) then {[0,0,1]} else {_u vectorWorldToModel vectorUp _item};
        _proxy setVectorDirAndUp [_u vectorModelToWorldVisual _dir,_u vectorModelToWorldVisual _up];
        if (_stored) then {
            private _belt = (_u selectionPosition ["pelvis","Memory"]) vectorAdd [0.036,0.112,-0.210];
            _proxy setPosWorld ((_u modelToWorldVisualWorld _belt) vectorDiff (_proxy vectorModelToWorldVisual _origin));
        } else {
            private _shoulder = _u selectionPosition ["spine3","Memory"];
            private _belly = [0,0.32+((_shoulder # 1)*0.37),0.71 max (0.92 min ((_shoulder # 2)-0.48))];
            _proxy setPosWorld ((_u modelToWorldVisualWorld _belly) vectorDiff (_proxy vectorModelToWorldVisual _origin));
        };
    };
};

// Native cargo hides worn mains on this support. Draw only the installed
// class actually worn. The local simple object has no inventory or network
// identity. Never create a usable bag, hide the wearer or touch their kit.
private _shells = _scene # 10;
if (!_dispose && {diag_tickTime >= _due}) then {
    private _known = localNamespace getVariable ["SLPO_nativeMains",[]];
    {
        private _u = _x;
        private _bag = unitBackpack _u;
        private _cls = backpack _u;
        if (_cls in _known && {!isNull _bag} && {alive _u} && {!isObjectHidden _u} &&
            {_shells findIf {_x # 0 == _u} < 0} && {[_u] call SLPO_fnc_plane == _a}) then {
            private _model = createSimpleObject [_cls,getPosASL _u,true];
            if (!isNull _model) then {
                private _bounds = boundingBoxReal _model;
                private _center = ((_bounds # 0) vectorAdd (_bounds # 1)) vectorMultiply 0.5;
                // Side and rear references give centre depth and drop first,
                // then the independent webbing exit on the pack face.
                private _cut = switch (_cls) do {
                    case "J_e_J_backpack_t11";
                    case "J_e_J_backpack_mc6": {[0.045,0.175,0.292,0.050]};
                    case "J_e_J_backpack_t10_Old";
                    case "J_e_J_backpack_t10_35": {[0.045,0.175,0.280,0.050]};
                    default {[0.075,0.205,0.251,0.078]};
                };
                _shells pushBack [_u,_bag,_model,objectParent _u,_center,_cut,[0,0,0]];
            };
        };
    } forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
};
for "_i" from (count _shells - 1) to 0 step -1 do {
    private _item = _shells # _i;
    _item params ["_u","_bag","_model","_place","_center","_cut"];
    if (_dispose || {!alive _a} || {!alive _u} || {isObjectHidden _u} || {isNull _bag} ||
        {unitBackpack _u != _bag} || {isNull _place} || {objectParent _u != _place} ||
        {((_u getVariable ["SLPO_trip",[]]) param [0,objNull]) != _a}) then {
        if (!isNull _u && {((_u getVariable ["SLPO_riser",[]]) param [2,objNull]) == _model}) then {_u setVariable ["SLPO_riser",nil]};
        // Arma finalizes deleteVehicle on the next frame. Cut visibility
        // immediately when native inventory rendering resumes.
        _model hideObject true;
        deleteVehicle _model;
        _shells deleteAt _i;
    } else {
        private _shoulder = _u selectionPosition ["spine3","Memory"];
        // Follow the animated torso, independent of head tracking and aircraft
        // attitude. Keep a safe local frame on non-standard character models.
        private _axis = (_u selectionPosition ["neck","Memory"]) vectorDiff (_u selectionPosition ["pelvis","Memory"]);
        private _across = (_u selectionPosition ["RightShoulder","Memory"]) vectorDiff (_u selectionPosition ["LeftShoulder","Memory"]);
        private _normal = _axis vectorCrossProduct _across;
        private _front = [0,1,0];
        private _up = [0,0,1];
        if (vectorMagnitude _normal > 0.06 && {vectorMagnitude _axis < 0.98} && {vectorMagnitude _across < 0.72}) then {
            _front = vectorNormalized _normal;
            _up = vectorNormalized (_across vectorCrossProduct _front);
        };
        private _offset = (_shoulder vectorDiff (_front vectorMultiply (_cut # 0))) vectorDiff (_up vectorMultiply (_cut # 1));
        _model setVectorDirAndUp [_u vectorModelToWorldVisual _front,_u vectorModelToWorldVisual _up];
        _model setPosWorld ((_u modelToWorldVisualWorld _offset) vectorDiff (_model vectorModelToWorldVisual _center));
        private _top = (_shoulder vectorDiff (_front vectorMultiply (_cut # 2))) vectorAdd (_up vectorMultiply (_cut # 3));
        _item set [6,_top];
        if (isNil {_u getVariable "SLPO_riser"}) then {_u setVariable ["SLPO_riser",_item]};
    };
};
