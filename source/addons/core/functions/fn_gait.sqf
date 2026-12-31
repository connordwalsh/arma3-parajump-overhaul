// Project the step that survived cable and cabin constraints. Both machines
// use the same eight sectors, with zero along the current body heading.
params ["_from","_to","_heading","_pace"];
private _dx = (_to # 0) - (_from # 0);
private _dy = (_to # 1) - (_from # 1);
if (abs _dx + abs _dy < 0.0001) exitWith {"SLPO_Idle"};
private _angle = (_dx atan2 _dy) - _heading;
// Split adjacent native cycles at their midpoint. Loaded speed, not packet
// cadence, drives the selection on both the owner and the receiving machine.
private _band = [0.49,0.595,0.71,0.835,0.985,1.165,1.38,1.64,1e6] findIf {_pace < _x};
(SLPO_steps # _band) # ((round (_angle / 45) + 16) % 8)
