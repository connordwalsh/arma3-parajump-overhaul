// Read the actual index, choose a reachable place, or recover a passenger
// who cannot walk. All new entries respect other pending returns.
params ["_u","_a",["_p",[]],["_held",[]],["_recover",false]];
private _index = -1;
if (!_recover && {_p isEqualTo []}) exitWith {
    if (vehicle _u != _a) exitWith {-1};
    {if ((_x # 0) == _u) exitWith {_index = _x # 2}} forEach fullCrew [_a,"cargo",false];
    _index
};
private _trip = _u getVariable ["SLPO_trip",[]];
private _home = if ((_trip param [0,objNull])==_a) then {_trip param [7,-1]} else {-1};
if (_recover || {count _this < 4}) then {
    _held = [];
    {
        private _other = _x getVariable ["SLPO_trip",[]];
        if (_x != _u && {(_other param [1,0])==4} && {(_other # 0)==_a}) then {_held pushBack (_other # 7)};
    } forEach ((_a getVariable ["SLPO_board",SLPO_blank]) # 6);
};
private _distance = SLPO_seatRange;
private _beside = -1;
{
    private _i = _x # 2;
    if (_i > 0 && {_i < count SLPO_seats} && {!(_i in _held)} && {isNull (_x # 0)} && {!(_a lockedCargo _i)}) then {
        if (_recover) then {
            if (_i == _home) then {_beside = _i};
            _index = _index max _i;
        } else {
            private _d = _p distance2D (SLPO_seats # _i);
            if (_i == _home && {_d < SLPO_seatRange} && {_p distance2D (SLPO_aisles # _i) <= 0.24}) then {_beside = _i};
            if (_d < _distance) then {_index = _i; _distance = _d};
        };
    };
} forEach fullCrew [_a,"cargo",true];
[_index,_beside] select (_beside > 0)
