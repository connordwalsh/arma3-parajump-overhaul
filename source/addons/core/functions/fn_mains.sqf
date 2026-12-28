// Config-only integration. Called once per mission on client, server and HC.
// Discover the exact native equipment mappings observed in the two surveys.
// The registry contains strings only. Never create a pack, canopy or reserve.
private _v = configFile >> "CfgVehicles";
private _mains = ["B_Parachute"];
private _reserved = [];
private _expected = [];
private _patches = configFile >> "CfgPatches";
if (isClass (_patches >> "J_e_J_parachute_T10") && {isClass (_patches >> "J_e_J_Anims")}) then {
    {
        _x params ["_pack","_wing"];
        private _bag = _v >> _pack;
        private _canopy = _v >> _wing;
        _expected pushBack _pack;
        if (isClass _bag && {isClass _canopy} && {_pack isKindOf "B_Parachute"} &&
            {getNumber (_bag >> "isBackpack") == 1} && {getNumber (_bag >> "scope") == 2} &&
            {getText (_bag >> "backpackSimulation") == "ParachuteSteerable"} &&
            {getText (_bag >> "parachuteClass") == _wing} && {_wing isKindOf "ParachuteBase"} &&
            {"J_e_J_parachute_T10" in configSourceAddonList _bag} &&
            {"J_e_J_parachute_T10" in configSourceAddonList _canopy}) then {
            _mains pushBack _pack;
        };
    } forEach [
        ["J_e_J_backpack_t11","J_e_J_parachute_t11"],
        ["J_e_J_backpack_t10_Old","J_e_J_parachute_t10_old"],
        ["J_e_J_backpack_t10_35","J_e_J_parachute_t10_35"],
        ["J_e_J_backpack_mc6","J_e_J_parachute_mc6"],
        ["J_e_J_backpack_intruder","J_e_J_parachute_intruder"],
        ["J_e_J_backpack_intruder_Blue_AFF","J_e_J_parachute_intruder_blue"]
    ];
};
// A reserve can itself inherit B_Parachute. Never infer a valid main from
// inheritance alone, even if a reserve was added to the extra class setting.
if (isClass (_patches >> "ace_parachute")) then {
    {
        _reserved pushBackUnique (getText (_x >> "ace_reserveParachute"));
    } forEach ("isText (_x >> 'ace_reserveParachute') && {getText (_x >> 'ace_reserveParachute') != ''}" configClasses _v);
};
localNamespace setVariable ["SLPO_nativeMains",_mains];
localNamespace setVariable ["SLPO_excludedPacks",_reserved + _expected];
