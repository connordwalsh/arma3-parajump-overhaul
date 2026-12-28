// 0 shut, 1 clear, 2 opening, 3 closing, -1 between endpoints without
// measured motion yet. Only a physically open animation permits a normal exit.
params ["_a","_side"];
if (isNull _a) exitWith {-1};
private _p = _a animationPhase (SLPO_sources # _side);
private _name = ["SLPO_portTravel","SLPO_starboardTravel"] select _side;
private _prev = _a getVariable [_name,[-1,-1]];
if (_p == _prev # 0) exitWith {_prev # 1};
private _value = switch true do {
    case (_p < 0.005): {0};
    case (_p > 0.995): {1};
    case (_prev # 0 < 0): {-1};
    case (_p > _prev # 0): {2};
    default {3};
};
_a setVariable [_name,[_p,_value]];
_value
