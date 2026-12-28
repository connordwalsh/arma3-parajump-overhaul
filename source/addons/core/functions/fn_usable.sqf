// Check the worn main only. The transaction also verifies the physical
// backpack object on hookup, at commit, at separation and while pending.
params ["_u",["_snapshot",""]];
private _pack = backpack _u;
if (_pack == "" || {_snapshot != "" && {_snapshot != _pack}} || {isNull unitBackpack _u}) exitWith {false};
if (_pack in (localNamespace getVariable ["SLPO_nativeMains",["B_Parachute"]])) exitWith {true};
if (SLPO_packs == "" || {!(_pack in (SLPO_packs splitString ",; "))} ||
    {_pack in (localNamespace getVariable ["SLPO_excludedPacks",[]])}) exitWith {false};
private _v = configFile >> "CfgVehicles";
private _bag = _v >> _pack;
private _wing = getText (_bag >> "parachuteClass");
getNumber (_bag >> "isBackpack") == 1 && {_wing != ""} && {isClass (_v >> _wing)} &&
    {_wing isKindOf "ParachuteBase"} && {getText (_bag >> "backpackSimulation") != ""}
