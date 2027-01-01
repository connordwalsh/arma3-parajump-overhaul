// Use only native addAction and the player's own action bindings. Arma controls
// wheel navigation, confirmation, cancellation, placement and HUD visibility.
private _u = player;
private _r = _u getVariable ["SLPO_trip",[]];
private _a = _r param [0,vehicle _u];
if (!isNil {_u getVariable "SLPO_gesture"}) then {[_u,"update"] call SLPO_fnc_gesture};
private _target = if (alive _u && {[_a] call SLPO_fnc_supported} && {count _r > 0 || {[_u,_a] call SLPO_fnc_seat > 0}}) then {vehicle _u} else {objNull};
private _old = localNamespace getVariable ["SLPO_actions",[objNull,[]]];
private _ops = ["left","right","give","stand","sit","open","close","hook","off","jump","inside","lean"];
private _checks = ["inspectDoor","inspectKit","selfCheck","cancelCheck"];
private _reports = ["ready","waitStick"];
private _safety = ["safety","leaveSafety","aid","acceptAid","declineAid"];
private _hands = ["hand0","hand1","hand2","hand3","hand4","hand5","hand6","back"];
// Keep disabled drills out of the engine's action list as well as the wheel.
// Preserve the full index only for localised labels and priorities.
private _catalogue = _ops + _checks + _reports + _safety + ["signals"] + _hands;
if (SLPO_checks) then {_ops append _checks};
if (SLPO_readiness) then {_ops append _reports};
if (SLPO_safety) then {_ops append _safety};
if (SLPO_gestures) then {_ops pushBack "signals"};
private _menu = if (isNull _target) then {[]} else {if (SLPO_gestures) then {_ops + _hands} else {_ops}};
if (_target != _old # 0 || {_menu isNotEqualTo (_old param [2,[]])}) then {
    if (!isNull (_old # 0)) then {{(_old # 0) removeAction _x} forEach (_old # 1)};
    private _ids = [];
    if (!isNull _target) then {
        private _names = [localize "STR_SLPO_LEFT",localize "STR_SLPO_RIGHT",localize "STR_SLPO_GIVE",localize "STR_SLPO_STAND",localize "STR_SLPO_SIT",localize "STR_SLPO_OPEN",localize "STR_SLPO_CLOSE",localize "STR_SLPO_HOOK",localize "STR_SLPO_OFF",localize "STR_SLPO_JUMP",localize "STR_SLPO_INSIDE",localize "STR_SLPO_LEAN_OUTSIDE"];
        _names append [localize "STR_SLPO_INSPECT_DOOR",localize "STR_SLPO_INSPECT_KIT",localize "STR_SLPO_SELF_CHECK",localize "STR_SLPO_CANCEL_CHECK",localize "STR_SLPO_MARK_READY",localize "STR_SLPO_MARK_HOLD",localize "STR_SLPO_TAKE_SAFETY",localize "STR_SLPO_GIVE_SAFETY",localize "STR_SLPO_OFFER_HELP",localize "STR_SLPO_ACCEPT_HELP",localize "STR_SLPO_DECLINE_HELP",localize "STR_SLPO_SIGNALS"];
        _names append [localize "STR_SLPO_SIGNAL_0",localize "STR_SLPO_SIGNAL_1",localize "STR_SLPO_SIGNAL_2",localize "STR_SLPO_SIGNAL_3",localize "STR_SLPO_SIGNAL_4",localize "STR_SLPO_SIGNAL_5",localize "STR_SLPO_SIGNAL_6",localize "STR_SLPO_BACK"];
        {
            private _cond = format ["'%1' in (localNamespace getVariable ['SLPO_visible',[]]) && {_this == player}",_x];
            // Announce the next safe step using Arma's own action prompt.
            // Never give an exit, close or role handoff the default prompt.
            private _index = _catalogue find _x;
            private _priority = [4.5,4.4,-0.5,5,1.2,5.3,1.1,5.2,1.3,2.5,5.1,5.4,0.9,0.7,0.6,1.15,0.5,0.49,-1.1,-1,0.42,0.45,0.44,0.84,0.99,0.98,0.97,0.96,0.95,0.94,0.93,0.92] # _index;
            _ids pushBack (_target addAction [
                _names # _index,{
                    params ["_target","_caller","","_op"];
                    if (_caller != player || {_target != vehicle _caller}) exitWith {};
                    if (_op == "signals" || {_op == "back"} || {_op find "hand" == 0}) exitWith {
                        [_caller,_op] call SLPO_fnc_gesture;
                    };
                    if (_op in ["inspectDoor","inspectKit","selfCheck","cancelCheck"]) exitWith {
                        [_op,_caller,[_caller] call SLPO_fnc_plane] call SLPO_fnc_inspect;
                    };
                    // A replacement offer may arrive before the next menu refresh.
                    // Apply a reply only to the action that was actually displayed.
                    if (_op in ["acceptAid","declineAid"]) exitWith {
                        private _notice = localNamespace getVariable ["SLPO_notices",[]];
                        if (count _notice != 6 || {_notice # 1 != _caller} || {_notice # 2 != _target}) exitWith {};
                        private _live = ((_notice # 0) getVariable ["SLPO_board",SLPO_blank]) # 11;
                        if (_live isNotEqualTo [] && {_live isEqualTo (_notice # 5)}) then {[_op] call SLPO_fnc_send};
                    };
                    // A wheel lean has no key-up event. Clear any earlier key release
                    // so it stays braced until Return inside even with Hold enabled.
                    if ([_op] call SLPO_fnc_send && {_op == "lean"}) then {_caller setVariable ["SLPO_key",nil]};
                },_x,
                _priority,(_x in ["stand","hook","open","inside","lean"]),true,"",_cond,25,false,"",""
            ]);
        } forEach _menu;
    };
    localNamespace setVariable ["SLPO_actions",[_target,_ids,_menu]];
    localNamespace setVariable ["SLPO_notices",nil];
};
if (!isNil {localNamespace getVariable "SLPO_noticeState"}) then {[] call SLPO_fnc_notice};
private _visible = [];
if (!isNull _target) then {
    private _b = _a getVariable ["SLPO_board",SLPO_blank];
    private _local = _u getVariable ["SLPO_local",[]];
    private _ui = +_r;
    if (count _local > 0 && {(_r param [1,0]) == 1}) then {_ui set [2,_local # 4]};
    _visible = _ops select {[_u,_a,_x,_b,_ui] call SLPO_fnc_allowed};
    private _role = (_b # 0) find _u;
    // Compare two positions in the same aircraft frame. World-space distance
    // from attached passengers can be several metres out at flight speed.
    if (_role >= 0 && {"open" in _visible || {"close" in _visible}}) then {
        private _closing = "close" in _visible;
        private _control = (SLPO_doorControls # _role) # (parseNumber _closing);
        if (_control isNotEqualTo []) then {
            private _anchor = _a selectionPosition [_control # 0,"Memory"];
            // Neither jump door is at the origin returned for an absent point.
            if (_anchor isNotEqualTo [0,0,0] && {(_ui # 2) distance _anchor <= _control # 1}) then {
                _visible = _visible - [["open","close"] select _closing];
            };
        };
    };
    if ("signals" in _visible && {diag_tickTime < (_u getVariable ["SLPO_menu",0])}) then {
        _visible = (_visible - ["signals","inspectKit","selfCheck","ready","waitStick","inspectDoor"]) + _hands;
    } else {
        if (!isNil {_u getVariable "SLPO_menu"}) then {_u setVariable ["SLPO_menu",nil]};
    };
    private _ask = _b # 11;
    private _keys = (localNamespace getVariable ["SLPO_actions",[objNull,[]]]) # 1;
    // Update only when something changes, never per-frame on the action list.
    private _previous = localNamespace getVariable ["SLPO_notices",[]];
    private _current = [_a,_u,_target,_role,+(_b # 9),+_ask];
    if (_previous isNotEqualTo _current) then {
        if (_previous isNotEqualTo [] && {_previous # 0 == _a} && {_previous # 1 == _u} &&
            {_role >= 0} && {_previous # 3 == _role} && {SLPO_feedback}) then {
            private _other = 1-_role;
            private _new = (_b # 9) # _other;
            if (_new isNotEqualTo ((_previous # 4) # _other)) then {
                private _text = format [[localize "STR_SLPO_PEER_WAIT",localize "STR_SLPO_PEER_READY"] select _new,
                    [localize "STR_SLPO_PORT",localize "STR_SLPO_STARBOARD"] select _other];
                [_u,_a,_text,"ready",[_role,(_b # 0) # _other,_new]] call SLPO_fnc_notice;
            };
        };
        if (SLPO_safety && {_ask isNotEqualTo []} && {_previous isEqualTo [] || {_previous # 1 != _u} ||
            {_previous # 2 != _target} || {_previous # 5 isNotEqualTo _ask}}) then {
            if (_ask # 1 == _u) then {
                private _off = _ask # 3 == "off";
                _target setUserActionText [_keys # (_ops find "acceptAid"),[localize "STR_SLPO_ACCEPT_HOOK",localize "STR_SLPO_ACCEPT_OFF"] select _off];
                if (SLPO_feedback) then {
                    private _text = [localize "STR_SLPO_AID_HOOK",localize "STR_SLPO_AID_OFF"] select _off;
                    [_u,_a,_text,"aid",_ask] call SLPO_fnc_notice;
                };
            };
            if (_ask # 0 == _u && {SLPO_feedback}) then {
                [_u,_a,localize "STR_SLPO_OFFER_SENT","aid",_ask] call SLPO_fnc_notice;
            };
        };
        localNamespace setVariable ["SLPO_notices",_current];
    };
    // A release can precede the server's lean acknowledgement. Retry only for
    // an explicitly released key (false), never for a native action (nil).
    if (SLPO_hold && {(_r param [1,0]) == 2} && {!(_u getVariable ["SLPO_key",true])}) then {["inside"] call SLPO_fnc_send};
};
if (isNull _target) then {localNamespace setVariable ["SLPO_notices",nil]};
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
