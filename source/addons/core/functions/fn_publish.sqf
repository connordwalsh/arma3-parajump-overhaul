// Server-only mutation. New token for discrete state changes, never for walking samples.
if (!isServer || {isRemoteExecuted}) exitWith {};
params ["_f",["_row",[]],["_forget",false]];
_f params ["_a","_b","_rows","_locks"];
if (_row isNotEqualTo []) then {
    private _u = _row # 0;
    if (!isNull _u && {!isNil {_u getVariable "SLPO_cue"}}) then {_u setVariable ["SLPO_cue",nil,true]};
    if (_forget || {(_row # 1) == 0}) then {
        private _pair = _row param [14,[]];
        if (count _pair == 4) then {
            // Retire the role immediately. If a living passenger still
            // occupies this exact support, keep one recovery record until
            // a seat opens or control moves to another machine.
            private _place = _pair # 2;
            if (_forget && {alive _u} && {alive _a} && {!isNull _place} && {objectParent _u == _place} &&
                {([_u] call SLPO_fnc_plane) == _a}) then {
                _place setVariable ["SLPO_retiring",[_u,_a],true];
                private _returns = localNamespace getVariable ["SLPO_returns",[]];
                _returns pushBackUnique [_u,_a,_place];
                localNamespace setVariable ["SLPO_returns",_returns];
            };
            private _retired = localNamespace getVariable ["SLPO_retired",[]];
            _retired pushBack [_u,_pair,diag_tickTime+0.55,0,0];
            localNamespace setVariable ["SLPO_retired",_retired];
            _row set [14,[]];
        };
        if (!isNull _u) then {_u setVariable ["SLPO_pose",nil,true]};
    };
    if ((_b # 10) == _u && {_forget || {_row # 1 != 1} || {_u in (_b # 0)}}) then {
        _b set [10,objNull];
    };
    // Any new trip ticket invalidates the old, one-use offer.
    private _ask = _b # 11;
    if (_ask isNotEqualTo [] && {_u in [_ask # 0,_ask # 1]}) then {_b set [11,[]]};
    if (_forget) then {
        if (SLPO_evaluation && {_row # 1 == 3}) then {[_a,"interrupt",_row] call SLPO_fnc_evaluate};
        if ((_row # 1) == 3 && {_row # 8 >= 0} && {((_locks # (_row # 8)) # 1) == -2}) then {
            _locks set [_row # 8,[0,-1]];
        };
        private _idx = _rows findIf {(_x # 0) isEqualTo _u};
        if (_idx >= 0) then {_rows deleteAt _idx};
        if (!isNull _u) then {_u setVariable ["SLPO_trip",[],true]};
    } else {
        private _ticket = 1 + (localNamespace getVariable ["SLPO_serial",0]);
        localNamespace setVariable ["SLPO_serial",_ticket];
        _row set [6,_ticket];
        _row set [10,diag_tickTime];
        private _snapshot = _row select [0,11];
        _snapshot set [0,_a];
        _snapshot set [10,_row # 13];
        _snapshot set [11,_row param [14,[]]];
        // Role and support share a ticket. The engine replicates the standing proxy.
        _snapshot set [12,(_b # 0) find _u];
        _u setVariable ["SLPO_trip",_snapshot,true];
    };
};
_b set [3,(_b # 3) + 1];
_b set [5,_locks apply {(_x # 0) > 0}];
_b set [6,(_rows select {(_x # 1) > 0}) apply {_x # 0}];
if (!isNull _a) then {_a setVariable ["SLPO_board",+_b,true]};
