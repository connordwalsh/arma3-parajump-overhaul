// Use only native addAction and the player's own action bindings. Arma controls
// wheel navigation, confirmation, cancellation, placement and HUD visibility.
private _u = player;
private _r = _u getVariable ["SLPO_trip",[]];
private _a = _r param [0,vehicle _u];
private _target = if (alive _u && {[_a] call SLPO_fnc_supported} && {count _r > 0 || {[_u,_a] call SLPO_fnc_seat > 0}}) then {vehicle _u} else {objNull};
private _old = localNamespace getVariable ["SLPO_actions",[objNull,[]]];
private _ops = ["left","right","give","stand","sit","open","close","hook","off","jump","inside","lean"];
if (_target != _old # 0 || {isNull _target && {count (_old # 1)>0}}) then {
    if (!isNull (_old # 0)) then {{(_old # 0) removeAction _x} forEach (_old # 1)};
    private _ids = [];
    if (!isNull _target) then {
        private _names = [localize "STR_SLPO_LEFT",localize "STR_SLPO_RIGHT",localize "STR_SLPO_GIVE",localize "STR_SLPO_STAND",localize "STR_SLPO_SIT",localize "STR_SLPO_OPEN",localize "STR_SLPO_CLOSE",localize "STR_SLPO_HOOK",localize "STR_SLPO_OFF",localize "STR_SLPO_JUMP",localize "STR_SLPO_INSIDE",localize "STR_SLPO_LEAN_OUTSIDE"];
        {
            private _cond = format ["'%1' in (localNamespace getVariable ['SLPO_visible',[]]) && {_this == player}",_x];
            // Announce the next safe step using Arma's own action prompt.
            // Never give an exit, close or role handoff the default prompt.
            private _priority = [4.5,4.4,-0.5,5,1.2,5.3,1.1,5.2,1.3,2.5,5.1,5.4] # _forEachIndex;
            _ids pushBack (_target addAction [
                _names # _forEachIndex,{
                    params ["_target","_caller","","_op"];
                    if (_caller != player || {_target != vehicle _caller}) exitWith {};
                    // A wheel lean has no key-up event. Clear any earlier key release
                    // so it stays braced until Return inside even with Hold enabled.
                    if ([_op] call SLPO_fnc_send && {_op == "lean"}) then {_caller setVariable ["SLPO_key",nil]};
                },_x,
                _priority,(_x in ["stand","hook","open","inside","lean"]),true,"",_cond,25,false,"",""
            ]);
        } forEach _ops;
    };
    localNamespace setVariable ["SLPO_actions",[_target,_ids]];
};
private _visible = [];
if (!isNull _target) then {
    private _b = _a getVariable ["SLPO_board",SLPO_blank];
    private _local = _u getVariable ["SLPO_local",[]];
    private _ui = +_r;
    if (count _local > 0 && {(_r param [1,0]) == 1}) then {_ui set [2,_local # 4]};
    _visible = _ops select {[_u,_a,_x,_b,_ui] call SLPO_fnc_allowed};
    // A release can precede the server's lean acknowledgement. Retry only for
    // an explicitly released key (false), never for a native action (nil).
    if (SLPO_hold && {(_r param [1,0]) == 2} && {!(_u getVariable ["SLPO_key",true])}) then {["inside"] call SLPO_fnc_send};
};
localNamespace setVariable ["SLPO_visible",_visible];
private _d = findDisplay 46;
if (!isNull _d && {isNil {_d getVariable "SLPO_handler"}}) then {
    private _id = _d displayAddEventHandler ["KeyDown",{
        params ["","_key","_shift","_ctrl"];
        if (_shift && {_ctrl} && {_key in [200,203,205,208]}) then {
            localNamespace setVariable ["SLPO_chord",diag_tickTime+0.28];
        };
        false
    }];
    _d setVariable ["SLPO_handler",_id];
};
