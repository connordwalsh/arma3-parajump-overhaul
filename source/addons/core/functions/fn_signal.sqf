// Pure transition. Inputs are copied so a client view cannot mutate the board.
// 0 independent, 1 synchronized, 2 coordinated. Caller has authenticated the seat.
params ["_mode","_side","_go","_roles","_signals","_ready"];
private _lamps = +_signals;
private _votes = +_ready;
switch (_mode) do {
    case 0: {_lamps set [_side,_go]; _votes = [false,false]};
    case 1: {_lamps = [_go,_go]; _votes = [false,false]};
    case 2: {
        if (_go) then {_votes set [_side,true]} else {_votes = [false,false]};
        private _both = (_votes isEqualTo [true,true]) && {!(objNull in _roles)} && {(_roles # 0) != (_roles # 1)};
        _lamps = [_both,_both];
    };
};
[_lamps,_votes]
