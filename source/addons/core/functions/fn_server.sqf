// Server PFH. Keep only active aircraft. Clean invalid rows before processing new claims.
if (!isServer || {isRemoteExecuted}) exitWith {};
private _world = localNamespace getVariable "SLPO_world";
private _now = diag_tickTime;
// A client can vanish after commitment, before locality returns. A deletion
// request only starts removal. Keep the original references until Arma has
// actually cleared every object. A retired chain never enters a new trip.
private _retired = localNamespace getVariable ["SLPO_retired",[]];
for "_i" from (count _retired - 1) to 0 step -1 do {
    private _job = _retired # _i;
    _job params ["_body","_pair","_time",["_tries",0]];
    if ((_pair findIf {!isNull _x}) < 0) then {
        _retired deleteAt _i;
    } else {
        if (_now >= _time) then {
            private _place = _pair # 2;
            if (!isNull _place && {!isNull _body} && {objectParent _body == _place} && {local _body} && {!alive _body || {isNull attachedTo (_pair # 0)}}) then {
                moveOut _body;
            };
            // An empty support can still be the passenger's physical link.
            // The server can see arrival before the new owner receives the
            // cargo parent. Keep the marked carrier through that final gap.
            // Start once at first vacancy and only ever shorten the deadline.
            private _lost = if (isNull _place) then {[]} else {_place getVariable ["SLPO_retiring",[]]};
            private _pending = !isNull _place && {alive _body} &&
                {(_lost param [0,objNull]) == _body} &&
                {(_body getVariable ["SLPO_trip",[]]) isEqualTo []} &&
                {isNull objectParent _body || {objectParent _body == (_lost param [1,objNull])}};
            if (_pending) then {
                if ((_job # 4) == 0) then {_job set [4,_now+2.1]};
                if (!isNull objectParent _body) then {_job set [4,(_job # 4) min (_now+0.55)]};
            };
            if ((!_pending || {_now >= _job # 4}) && {isNull _place || {crew _place isEqualTo []}}) then {
                private _axis = _pair # 3;
                // The only simple object handed to a client during play.
                // Request it back once the carrier is empty. Do not change
                // ownership of the aircraft, passenger, group or equipment.
                if (!isNull _axis && {!local _axis} && {isSimpleObject _axis} && {_tries < 3}) then {
                    _axis setOwner clientOwner;
                };
                {
                    private _part = _pair # _x;
                    if (!isNull _part && {local _part || {_tries >= 2}}) then {deleteVehicle _part};
                } forEach [2,3,1,0];
                if (SLPO_debug && {_tries in [1,3,6]}) then {
                    diag_log format ["[SLPO] retirement retry %1 owners %2",_tries,_pair apply {if (isNull _x) then {-1} else {owner _x}}];
                };
                _job set [3,_tries+1];
                _job set [2,_now+([0.20,0.45,1,2,4] # (4 min _tries))];
            };
        };
    };
};
// Follow an abandoned passenger only until the handoff, the next trip or
// a safe recovery on the authority that now controls the passenger.
private _returns = localNamespace getVariable ["SLPO_returns",[]];
for "_i" from (count _returns - 1) to 0 step -1 do {
    private _entry = _returns # _i;
    _entry params ["_u","_a","_place",["_retry",0]];
    if (!alive _u || {!alive _a} || {isNull _place} || {objectParent _u != _place} ||
        {([_u] call SLPO_fnc_plane) != _a} || {(_u getVariable ["SLPO_trip",[]]) isNotEqualTo []}) then {
        _returns deleteAt _i;
    } else {
        if (_now >= _retry && {local _u} && {!isPlayer _u} && {isNull attachedTo _u} &&
            {isNil {_u getVariable "SLPO_transfer"}} && {isNil {_u getVariable "SLPO_seatLink"}} &&
            {isNil {_u getVariable "SLPO_timer"}}) then {
            _entry set [3,_now+0.45];
            [_u,_a,true] call SLPO_fnc_recover;
        };
    };
};
for "_fi" from (count _world - 1) to 0 step -1 do {
    private _f = _world # _fi;
    _f params ["_a","_b","_rows","_locks"];
    private _roles = _b # 0;
    private _dirty = false;
    if (!SLPO_readiness && {true in (_b # 9)}) then {_b set [9,[false,false]]; _dirty = true};
    private _helper = _b # 10;
    if (!isNull _helper && {!SLPO_safety || {!alive _helper} || {lifeState _helper == "INCAPACITATED"} ||
        {_helper getVariable ["ACE_isUnconscious",false]} || {_helper in _roles} ||
        {((_helper getVariable ["SLPO_trip",[]]) param [1,0]) != 1}}) then {
        _b set [10,objNull]; _dirty = true;
    };
    private _ask = _b # 11;
    if (_ask isNotEqualTo []) then {
        _ask params ["_offeredBy","_for","_key","","_expires","","_pack","_line"];
        private _trip = _for getVariable ["SLPO_trip",[]];
        // Walking can change cable sides without issuing a new trip ticket.
        private _pose = _for getVariable ["SLPO_pose",[]];
        private _at = if ((_pose param [0,-1]) == _key) then {_pose # 1} else {_trip param [2,[0,0,0]]};
        if (serverTime >= _expires || {isNull _offeredBy} || {_offeredBy != _b # 10} || {!alive _for} ||
            {(_trip param [6,-1]) != _key} || {_trip # 1 != 1} || {(_b # 1) # _line} ||
            {parseNumber ((_at # 0) > 0) != _line} || {isNull _pack} || {unitBackpack _for != _pack} ||
            {[_offeredBy,_a,_b] call SLPO_fnc_peer != _for}) then {
            _b set [11,[]]; _dirty = true;
        };
    };
    if ((_b # 4) != SLPO_mode) then {
        _b set [4,SLPO_mode]; _b set [9,[false,false]]; _b set [1,[false,false]]; _b set [2,[false,false]]; _dirty = true;
    };
    {
        _x params ["_until","_goal"];
        private _actual = [_a,_forEachIndex] call SLPO_fnc_phase;
        private _side = _forEachIndex;
        if ((_b # 7) # _side && {_now >= (_f # 4) # _side}) then {
            (_b # 7) set [_side,false]; _dirty = true;
        };
        private _prior = (_f # 5) # _side;
        if (_actual == 0 && {_prior != 0} && {_prior != -1} && {(_b # 9) # _side}) then {
            (_b # 9) set [_side,false]; _dirty = true;
        };
        if (SLPO_closeRed && {_actual == 0} && {_prior != 0} && {_prior != -1}) then {
            private _red = [_b # 4,_side,false,_roles,_b # 1,_b # 2] call SLPO_fnc_signal;
            _b set [1,_red # 0]; _b set [2,_red # 1]; _dirty = true;
        };
        (_f # 5) set [_side,_actual];
        if (_until > 0 && {_now > _until || {_goal >= 0 && {_actual == _goal}}}) then {
            _locks set [_forEachIndex,[0,-1]]; _dirty = true;
        };
        // A deleted actor may already compare equal to objNull. Invalidate its vote too.
        if (isNull (_roles # _forEachIndex) && {(_b # 2) # _forEachIndex || {(_b # 9) # _forEachIndex}}) then {
            [_f,_forEachIndex] call SLPO_fnc_clear; _dirty = true;
        };
    } forEach _locks;
    for "_i" from (count _rows - 1) to 0 step -1 do {
        private _r = _rows # _i;
        _r params ["_u","_stage","_p","","_hook","_bag","","","_side","","_since","","_peer","_object"];
        private _age = _now - _since;
        private _lost = !alive _a || {!alive _u} || {isMultiplayer && {owner _u != _peer}} ||
            {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]} ||
            {_stage == 0 && {[_u,_a] call SLPO_fnc_seat < 1}} ||
            {_stage in [1,2] && {_age > 2.4} && {([_u] call SLPO_fnc_plane) != _a}} ||
            {_stage >= 3 && {_age > 4}};
        if (_lost) then {
            private _role = _roles find _u;
            if (_role >= 0 && {!isNull _u}) then {[_f,_role] call SLPO_fnc_clear};
            if (isNull _u) then {
                {if (isNull _x) then {[_f,_forEachIndex] call SLPO_fnc_clear}} forEach _roles;
            };
            if (!isNull _u && {!isNull _a} && {([_u] call SLPO_fnc_plane) == _a}) then {
                if (local _u && {!isPlayer _u}) then {[_u,_a] call SLPO_fnc_recover};
            };
            [_f,_r,true] call SLPO_fnc_publish;
        } else {
            if (_stage > 0 && {!local _u}) then {[_u,_a] call SLPO_fnc_observe};
            // Retain the ownership handoff for the zero-offset pivot.
            // The server owns the stance target and both position links.
            private _handoff = _r param [15,[]];
            if (count _handoff == 2 && {_stage in [1,2]} && {_now >= _handoff # 0}) then {
                private _pair = _r # 14;
                private _axis = _pair # 3;
                if (isNull _axis || {local _u} || {owner _axis == _peer} || {_handoff # 1 >= 3}) then {
                    _r set [15,[]];
                } else {
                    if (objectParent _u == _pair # 2 && {attachedTo _axis == _pair # 1}) then {
                        private _sent = _axis setOwner _peer;
                        _r set [15,[_now+0.55,(_handoff # 1)+1]];
                        if (SLPO_debug) then {diag_log format ["[SLPO] swivel transfer %1 to peer %2 age %3",_sent,_peer,_age]};
                    };
                };
            };
            // Start the challenge on the original support. Keep watching the
            // reserved index through release, without extending the deadline.
            if (_stage == 4 && {!local _u} && {
                if ((_r param [17,-1]) != (_r # 6)) then {
                    objectParent _u == (_r # 14) # 2 && {([_u] call SLPO_fnc_plane) == _a}
                } else {
                    _now < (_r param [18,0]) && {objectParent _u == (_r # 14) # 2 || {isNull objectParent _u}}
                }
            }) then {
                private _index = _r # 7;
                private _empty = [_a,_index] call SLPO_fnc_vacant;
                if ((_r param [17,-1]) != (_r # 6) || {!_empty}) then {
                    _r set [17,_r # 6];
                    _r set [18,[0,_now+1.32] select _empty];
                    _u setVariable ["SLPO_vacancy",[_r # 6,_empty],_peer];
                    if (SLPO_debug) then {diag_log format ["[SLPO] return vacancy %1",[_r # 6,_index,_empty]]};
                } else {
                    // The native GetOut can itself cause a competing boarding.
                    // Issue one new receipt only after seeing this passenger leave
                    // the original support. Keep watching for a veto until entry.
                    if (isNull objectParent _u && {(_r param [19,-1]) == _r # 6} &&
                        {(_r param [22,-1]) != _r # 6} && {!isNull ((_r # 14) # 2)}) then {
                        _r set [22,_r # 6];
                        _u setVariable ["SLPO_vacancy",[_r # 6,true,true,true],_peer];
                        if (SLPO_debug) then {diag_log format ["[SLPO] clear after release %1",[_r # 6,_index,systemTimeUTC]]};
                    };
                };
            };
            // Once an actual parent arrives, run the same ticket, owner and
            // seat checks as a timely receipt. Consume it even on a mismatch.
            if (_stage == 4 && {!isNull objectParent _u}) then {
                private _receipt = _r param [21,[]];
                if ((_receipt param [0,-1]) == _r # 6) then {
                    _r set [21,[]];
                    (localNamespace getVariable "SLPO_queue") pushBack [_u,_a,_receipt # 1,_r # 6,[],_peer];
                };
            };
            private _update = false;
            if (_stage in [1,2] && {_hook >= 0} && {unitBackpack _u != _object || {!([_u,_bag] call SLPO_fnc_usable)}}) then {
                if (SLPO_evaluation) then {[_a,"changed",_r] call SLPO_fnc_evaluate};
                _r set [4,-1]; _r set [5,""]; _r set [13,objNull]; _update = true;
            };
            if (_stage == 2 && {[_a,_side] call SLPO_fnc_phase != 1}) then {
                _r set [1,1]; _r set [3,0]; _update = true;
            };
            if (_update) then {[_f,_r] call SLPO_fnc_publish};
        };
    };
    if (_dirty) then {[_f] call SLPO_fnc_publish};
    if (count _rows == 0 && {_locks findIf {(_x # 0)>0} < 0} && {!(true in (_b # 7)) || {!alive _a}}) then {
        if (!isNull _a) then {_a setVariable ["SLPO_board",nil,true]};
        _world deleteAt _fi;
    };
};
private _queue = localNamespace getVariable "SLPO_queue";
localNamespace setVariable ["SLPO_queue",[]];
{_x call SLPO_fnc_handle} forEach _queue;
