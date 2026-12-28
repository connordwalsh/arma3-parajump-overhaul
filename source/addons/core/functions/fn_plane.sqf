// Identify only our physical support chain. Remains usable during loss of a trip.
params ["_u"];
private _place = objectParent _u;
if (isNull _place || {typeOf _place != "SLPO_CabinPlace"}) exitWith {objNull};
private _swivel = attachedTo _place;
if (isNull _swivel || {!isSimpleObject _swivel}) exitWith {objNull};
private _tip = attachedTo _swivel;
if (isNull _tip || {!isSimpleObject _tip}) exitWith {objNull};
private _root = attachedTo _tip;
if (isNull _root || {!isSimpleObject _root}) exitWith {objNull};
private _pair = (_u getVariable ["SLPO_trip",[]]) param [11,[]];
if (count _pair > 0 && {_pair isNotEqualTo [_root,_tip,_place,_swivel]}) exitWith {objNull};
if (_pair isNotEqualTo [_root,_tip,_place,_swivel] && {
    (toLower ((getModelInfo _swivel) # 0)) != "slpo_pivot.p3d" ||
    (toLower ((getModelInfo _tip) # 0)) != "slpo_pivot.p3d" ||
    {toLower ((getModelInfo _root) # 0) != "slpo_pivot.p3d"}
}) exitWith {objNull};
attachedTo _root
