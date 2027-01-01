// One listener's local view. Never broadcast a changed aircraft roster or
// overwrite a native role. Keep the provider's own receive, transmit and
// voice activation tests. Only this player's current airframe is traversed.
if (!hasInterface || {isRemoteExecuted}) exitWith {};
// When the option is off there is normally no work, even with a provider
// loaded. Leave one cleanup pass for previously carried or visible stations.
if (!SLPO_intercom && {isNil {localNamespace getVariable "SLPO_receiver"}} &&
    {isNull (localNamespace getVariable ["SLPO_tfarPlace",objNull])} &&
    {isNull player || {isNil {(objectParent player) getVariable "SLPO_link"}}}) exitWith {};
private _listener = player;
private _here = objectParent _listener;
private _aboard = !isNull _listener && {local _listener} && {alive _listener} && {alive _here};
private _standing = _aboard && {typeOf _here == "SLPO_CabinPlace"};
private _air = if (_standing) then {[_listener] call SLPO_fnc_plane} else {_here};
private _valid = SLPO_intercom && {_aboard} && {alive _air} && {[_air] call SLPO_fnc_supported};
private _own = if (_standing) then {_here getVariable ["SLPO_link",[]]} else {[]};
if (_standing && {(_own param [1,objNull]) != _listener || {(_own param [0,objNull]) != _air}}) then {_valid = false};
if (localNamespace getVariable ["SLPO_tfar",false]) exitWith {
    private _previous = localNamespace getVariable ["SLPO_tfarPlace",objNull];
    // The unit has no native parent during the seat handoff. Preserve this
    // exact support for a possible rollback, never a lost life or another trip.
    if (SLPO_intercom && {!isNull _previous} && {isNull _here} && {alive _listener} && {local _listener} && {
        private _return = _listener getVariable ["SLPO_trip",[]];
        (_return param [1,0]) == 4 && {alive (_return # 0)} &&
        {((_return param [11,[]]) param [2,objNull]) == _previous}
    }) exitWith {};
    if (_standing && {count _own == 4} && {_own # 1 == _listener}) then {
        private _key = "TFAR_IntercomSlot_"+netId _listener;
        private _slot = _here getVariable [_key,_own # 3];
        private _prior = _here getVariable ["SLPO_tfarLast",_own # 3];
        private _plane = _own # 0;
        private _native = if (_valid) then {[_plane,_listener] call TFAR_fnc_getIntercomChannel} else {-1};
        private _sameId = (_here getVariable ["TFAR_vehicleIDOverride",""]) == netId _plane;
        // Only copy a deliberate change from a known starting point. A
        // mission withdrawing the original slot wins, even when the support
        // still has a previously valid choice.
        private _retained = _valid && {_sameId} &&
            {(_plane getVariable ["TFAR_vehicleIDOverride",netId _plane]) == netId _plane} &&
            {isNil {_listener getVariable "TFAR_vehicleIDOverride"}};
        if (_retained && {_native isEqualTo -1} && {_native != _prior}) exitWith {
            _here setVariable [_key,-1,true];
            _here setVariable ["SLPO_tfarLast",-1];
        };
        if (!_retained || {_native isNotEqualTo _prior}) then {
            _here setVariable ["SLPO_tfarLast",nil];
            _here setVariable [_key,nil,true];
            if (_sameId) then {_here setVariable ["TFAR_vehicleIDOverride",nil,true]};
            _here setVariable ["SLPO_link",nil,true];
            _valid = false;
        } else {
            if (_slot isEqualType 0 && {_slot != _prior} && {finite _slot}) then {
                _air setVariable [_key,_slot,true];
                _here setVariable ["SLPO_tfarLast",_slot];
            };
        };
    };
    if (!isNull _previous && {_previous != _here || {!_valid}}) then {
        private _link = _previous getVariable ["SLPO_link",[]];
        if (count _link == 4 && {local (_link # 1)} && {objectParent (_link # 1) != _previous || {!alive (_link # 0)} || {!alive (_link # 1)}}) then {
            _link params ["_plane","_owner","","_old"];
            private _key = "TFAR_IntercomSlot_"+netId _owner;
            _old = _previous getVariable ["SLPO_tfarLast",_old];
            private _last = _previous getVariable [_key,_old];
            // A selection made while standing belongs to the same unit only.
            // Do not replace an intervening change on the native aircraft.
            if (_valid && {_here == _plane} && {_listener == _owner} &&
                {_last != _old} && {([_plane,_owner] call TFAR_fnc_getIntercomChannel) == _old}) then {
                _plane setVariable [_key,_last,true];
            };
            _previous setVariable ["SLPO_tfarLast",nil];
            _previous setVariable [_key,nil,true];
            _previous setVariable ["TFAR_vehicleIDOverride",nil,true];
            _previous setVariable ["SLPO_link",nil,true];
        };
    };
    localNamespace setVariable ["SLPO_tfarPlace",if (_valid && _standing) then {_here} else {objNull}];
};
if !(localNamespace getVariable ["SLPO_acre",false]) exitWith {};
private _stations = "acre_sys_intercom_intercomStations";
private _names = "acre_sys_intercom_intercomNames";
private _broadcast = "acre_sys_intercom_broadcasting";
private _cargo = "acre_sys_intercom_station_cargo_0";
// Native station policy can change in flight. Intersect the original grant
// with the current permissions, on the standing listener as well as peers.
// A removed grant stays removed until the next native seating and Stand.
if (_standing && {count _own == 4} && {_own # 1 == _listener}) then {
    private _native = format ["acre_sys_intercom_station_cargo_%1",_own # 2];
    private _source = _air getVariable [_native,[]];
    private _grants = +(_own # 3);
    private _current = _here getVariable [_cargo,[]];
    private _layout = _valid && {count _source == count _grants} && {count _current == count _grants} &&
        {(_air getVariable [_names,[]]) isEqualTo (_here getVariable [_names,[]])} &&
        {_native in (_air getVariable [_stations,[]])};
    private _changed = false;
    {
        if (_x > 0 && {!_layout || {
            private _base = _source # _forEachIndex;
            !(([_base,"hasAccess"] call CBA_fnc_hashGet) isEqualTo true) ||
                {!(([_base,"isLimited"] call CBA_fnc_hashGet) isEqualTo false)}
        }}) then {
            _changed = true;
            _grants set [_forEachIndex,0];
        };
    } forEach _grants;
    if (_changed) then {
        private _rows = +_current;
        {
            if ((_grants param [_forEachIndex,0]) == 0) then {
                [_x,"unit",objNull] call CBA_fnc_hashSet;
                [_x,"connection",0] call CBA_fnc_hashSet;
                [_x,"hasAccess",false] call CBA_fnc_hashSet;
            };
        } forEach _rows;
        _here setVariable [_cargo,_rows,true];
        if (_grants findIf {_x > 0} < 0) then {
            _here setVariable ["SLPO_link",nil,true];
            _valid = false;
        } else {
            _here setVariable ["SLPO_link",[_air,_listener,_own # 2,_grants],true];
        };
    };
};
private _last = localNamespace getVariable ["SLPO_receiver",[]];
private _prior = _last param [0,objNull];
private _keys = _last param [1,[]];
if (_prior != _here || {!_valid}) then {
    if (!isNull _prior && {_keys isNotEqualTo []}) then {
        _prior setVariable [_stations,(_prior getVariable [_stations,[]]) - _keys];
        {_prior setVariable [_x,nil]} forEach _keys;
    };
    localNamespace setVariable ["SLPO_receiver",nil];
    _keys = [];
};
if (!_valid) exitWith {};
if (!_standing && {(_air getVariable ["SLPO_board",SLPO_blank]) # 6 isEqualTo []} && {_keys isEqualTo []}) exitWith {};
private _networks = _air getVariable [_names,[]];
private _n = count _networks;
private _new = [];
private _append = {
    params ["_rows"];
    private _key = format ["SLPO_receiver_%1",count _new];
    _here setVariable [_key,_rows];
    _new pushBack _key;
};
if (_n > 0 && {!_standing || {_networks isEqualTo (_here getVariable [_names,[]])}}) then {
    if (_standing) then {
        private _bc = _air getVariable [_broadcast,[]];
        if (count _bc == _n) then {_here setVariable [_broadcast,_bc]};
        {
            private _slot = _air getVariable [_x,[]];
            if (count _slot == _n && {_slot findIf {
                private _speaker = [_x,"unit"] call CBA_fnc_hashGet;
                !isNull _speaker && {alive _speaker} && {vehicle _speaker == _air}
            } >= 0}) then {[_slot] call _append};
        } forEach (_air getVariable [_stations,[]]);
    };
    {
        private _speaker = _x;
        private _support = objectParent _speaker;
        private _link = _support getVariable ["SLPO_link",[]];
        private _trip = _speaker getVariable ["SLPO_trip",[]];
        if (_speaker != _listener && {alive _speaker} && {isPlayer _speaker} &&
            {count _link == 4} && {_link # 0 == _air} && {_link # 1 == _speaker} &&
            {(_trip param [1,0]) in [1,2,3,4]} && {_trip # 0 == _air} &&
            {[_speaker] call SLPO_fnc_plane == _air}) then {
            private _rights = _link # 3;
            private _slot = _support getVariable [_cargo,[]];
            private _original = _air getVariable [format ["acre_sys_intercom_station_cargo_%1",_link # 2],[]];
            if (_rights isEqualType [] && {count _rights == _n} && {count _slot == _n} && {count _original == _n}) then {
                private _visible = +_slot;
                private _any = false;
                {
                    private _grant = _rights # _forEachIndex;
                    private _base = _original # _forEachIndex;
                    private _mode = [_x,"connection"] call CBA_fnc_hashGet;
                    if (_grant in [1,2,3] && {_mode > 0} && {(_grant == 3) || {_grant == _mode}} &&
                        {([_x,"unit"] call CBA_fnc_hashGet) isEqualTo _speaker} &&
                        {([_base,"hasAccess"] call CBA_fnc_hashGet) isEqualTo true} &&
                        {([_base,"isLimited"] call CBA_fnc_hashGet) isEqualTo false}) then {
                        _any = true;
                    } else {
                        [_x,"unit",objNull] call CBA_fnc_hashSet;
                    };
                } forEach _visible;
                if (_any) then {[_visible] call _append};
            };
        };
    } forEach ((_air getVariable ["SLPO_board",SLPO_blank]) # 6);
};
if (_keys isNotEqualTo _new) then {
    _here setVariable [_stations,((_here getVariable [_stations,[]]) - _keys) + _new];
    {_here setVariable [_x,nil]} forEach (_keys - _new);
    localNamespace setVariable ["SLPO_receiver",[_here,_new]];
};
