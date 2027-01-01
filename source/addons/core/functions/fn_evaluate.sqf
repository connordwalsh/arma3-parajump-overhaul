// Optional instructor register. Server memory only, scoped to expressly
// enrolled aircraft. No network command, automatic scoring or authority.
if (!isServer || {isRemoteExecuted}) exitWith {[]};
params ["_air","_op",["_row",[]],["_since",-1]];
private _sheets = localNamespace getVariable ["SLPO_lessons",[]];
private _i = _sheets findIf {(_x # 0) isEqualTo _air};
if (_op == "stop" || {!alive _air} || {!SLPO_evaluation}) exitWith {
    if (_i >= 0) then {_sheets deleteAt _i};
    []
};
if (_op == "start") exitWith {
    if (_i < 0 && {[_air] call SLPO_fnc_supported}) then {
        _sheets pushBack [_air,[],[-1,-1],0,[],0];
        localNamespace setVariable ["SLPO_lessons",_sheets];
    };
    []
};
if (_i < 0) exitWith {[]};
private _sheet = _sheets # _i;
_sheet params ["","_records","_times","_order","_pending","_rev"];
if (_op == "read") exitWith {
    if (_since == _rev) then {[]} else {[_rev,+_records]}
};
private _now = diag_tickTime;
private _touch = {_sheet set [5,(_sheet # 5)+1]};
if (_op == "poll") exitWith {
    for "_n" from (count _pending - 1) to 0 step -1 do {
        (_pending # _n) params ["_u","_entry","_at","_until","_owner"];
        private _wing = objectParent _u;
        private _result = -1;
        if (!alive _u || {owner _u != _owner} || {(_u getVariable ["SLPO_trip",[]]) isNotEqualTo []}) then {
            _result = 4;
        } else {
            if (_wing isKindOf "ParachuteBase") then {
                _entry set [8,typeOf _wing];
                _entry set [9,_now-_at];
                _result = [3,2] select (typeOf _wing == _entry # 10);
            } else {
                if (_now >= _until || {isTouchingGround _u}) then {_result = 6};
            };
        };
        if (_result >= 0) then {
            _entry set [5,_result];
            _pending deleteAt _n;
            call _touch;
        };
    };
    []
};
if (count _row < 10) exitWith {[]};
_row params ["_u","","","","_hook","_pack","_ticket","","_side","_delay"];
if (_op in ["commit","changed"]) exitWith {
    if (_op == "changed") then {_side = _hook};
    if (_hook < 0) then {_pack = backpack _u};
    private _wing = getText (configFile >> "CfgVehicles" >> _pack >> "parachuteClass");
    // Ticket, participant, door, hookup, main, outcome, overall order,
    // elapsed on this door, observed canopy and delay, expected canopy.
    _records pushBack [_ticket,name _u,_side,_hook >= 0,_pack,[0,5] select (_op == "changed"),0,-1,"",-1,_wing];
    if (count _records > 64) then {_records deleteAt 0};
    call _touch;
    []
};
private _index = _records findIf {_x # 0 == _ticket && {_x # 5 == 0}};
if (_index < 0) exitWith {[]};
private _entry = _records # _index;
if (_op == "interrupt") exitWith {
    _entry set [5,4];
    call _touch;
    []
};
if (_op == "release" && {_side in [0,1]}) then {
    private _last = _times # _side;
    _entry set [5,1];
    _entry set [6,_order+1];
    if (_last >= 0) then {_entry set [7,_now-_last]};
    _sheet set [3,_order+1];
    _times set [_side,_now];
    // Approximate server measurement from receipt of separation to first
    // observed canopy. Never substitutes for a client opening-command trace.
    _pending pushBack [_u,_entry,_now,_now+_delay+4,owner _u];
    call _touch;
};
[]
