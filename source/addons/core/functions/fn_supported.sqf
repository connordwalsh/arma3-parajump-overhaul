params ["_a"];
!isNull _a && {typeOf _a == SLPO_type} && {"USAF_C130J_C" in configSourceAddonList (configOf _a)}
