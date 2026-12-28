// Standing half-turn, shared by the owner and observers. Turn via the aisle
// and retrace the same arc on handover. Resume a partial turn from its real angle.
params ["_from","_to","_xPos","_t"];
if (_t >= 1) exitWith {_to};
private _arc = ((_to-_from+540)%360)-180;
if (abs _arc >= 179.99) then {
    _arc = [-180,180] select ((_xPos > 0) != (_to == 180));
};
_from + _arc*_t*_t*(3-2*_t)
