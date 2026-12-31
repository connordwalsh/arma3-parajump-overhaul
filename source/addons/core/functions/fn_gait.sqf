// Project the step that survived cable and cabin constraints. Both machines
// use the same eight sectors, with zero along the current body heading.
params ["_from","_to","_heading"];
private _dx = (_to # 0) - (_from # 0);
private _dy = (_to # 1) - (_from # 1);
if (abs _dx + abs _dy < 0.0001) exitWith {"SLPO_Idle"};
private _angle = (_dx atan2 _dy) - _heading;
SLPO_gaits # ((round (_angle / 45) + 16) % 8)
