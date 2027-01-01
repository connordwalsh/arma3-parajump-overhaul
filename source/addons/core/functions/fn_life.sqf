// Only the current owner may carry a live action across frames. The server
// separately revokes the old ticket and recovers an abandoned support.
params ["_u","_mode"];
if (isNull _u || {isRemoteExecuted}) exitWith {};
private _hooks = _u getVariable ["SLPO_life",[]];
if (_mode == "watch") exitWith {
    if (_hooks isNotEqualTo [] || {!local _u}) exitWith {};
    private _lost = _u addEventHandler ["Local",{
        if !(_this # 1) then {[_this # 0,"lost"] call SLPO_fnc_life};
    }];
    private _killed = _u addEventHandler ["Killed",{[_this # 0,"lost"] call SLPO_fnc_life}];
    _u setVariable ["SLPO_life",[["Local",_lost],["Killed",_killed]]];
};
if (_hooks isEqualTo []) exitWith {};
_u setVariable ["SLPO_life",nil];
_u setVariable ["SLPO_clasp",nil];
{_u removeEventHandler _x} forEach _hooks;
_u setVariable ["SLPO_key",nil];
_u setVariable ["SLPO_vacancy",nil];
if (_mode != "lost") exitWith {};
private _timer = _u getVariable ["SLPO_timer",[]];
private _flight = _u getVariable ["SLPO_collision",[]];
private _controller = _u getVariable ["SLPO_local",[]];
private _a = _flight param [0,_controller param [8,objNull]];
if (!isNull _a) then {_u enableCollisionWith _a};
if (!isNil {_u getVariable "SLPO_seatLink"}) then {[_u] call SLPO_fnc_seatLink};
if (SLPO_debug && {_timer isNotEqualTo []}) then {
    diag_log format ["[SLPO] cancelled at owner boundary %1",[_timer # 3,alive _u,local _u]];
};
{_u setVariable [_x,nil]} forEach ["SLPO_timer","SLPO_collision","SLPO_local","SLPO_warm","SLPO_transfer","SLPO_aborted","SLPO_view","SLPO_intent","SLPO_check","SLPO_menu","SLPO_gesture"];
