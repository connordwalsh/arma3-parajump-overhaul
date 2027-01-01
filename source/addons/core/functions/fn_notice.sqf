// A single short, local message. Do not replace mission hints, use dialogs
// or keep a second update loop. The existing action refresh retires it.
params [["_u",objNull],["_a",objNull],["_message",""],["_kind",""],["_guard",[]]];
if (!hasInterface || {isRemoteExecuted}) exitWith {};
disableSerialization;
private _key = "SLPO_noticeState";
private _draw = _message != "";
private _state = localNamespace getVariable [_key,[]];
if (!_draw && {_state isEqualTo []}) exitWith {};
if (!_draw) then {
    _u = _state # 0;
    _a = _state # 1;
    _kind = _state # 5;
    _guard = _state # 6;
};
private _clear = {
    if (_state isNotEqualTo []) then {
        "SLPO_Notice" cutFadeOut 0;
        localNamespace setVariable [_key,nil];
    };
};
if (_u != player || {!local _u} || {!alive _u} || {!alive _a} || {!SLPO_feedback} ||
    {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]} ||
    {!(shownHUD param [0,true])} || {visibleMap} || {dialog} || {isNull findDisplay 46} ||
    {!isNull findDisplay 602}) exitWith {call _clear};
private _r = _u getVariable ["SLPO_trip",[]];
private _ticket = _r param [6,-1];
if ((_r param [0,vehicle _u]) != _a || {(_r param [1,0]) == 3}) exitWith {call _clear};
if (!_draw) exitWith {
    if (diag_tickTime >= _state # 4 || {vehicle _u != _state # 2} || {_ticket != _state # 3} ||
        {isNull (uiNamespace getVariable ["SLPO_noticeHint",displayNull])}) exitWith {call _clear};
    private _b = _a getVariable ["SLPO_board",SLPO_blank];
    private _keep = switch (_kind) do {
        case "aid": {SLPO_safety && {_guard isEqualTo (_b # 11)}};
        case "ready": {
            _guard params ["_side","_peer","_ready"];
            SLPO_readiness && {(_b # 0) # _side == _u} && {(_b # 0) # (1-_side) == _peer} &&
                {(_b # 9) # (1-_side) isEqualTo _ready}
        };
        case "reason": {
            _guard params ["_op","_detail","_reason"];
            if (_detail != SLPO_context) exitWith {false};
            if (_op == "seatCancelled") exitWith {true};
            private _ui = +_r;
            private _pose = _u getVariable ["SLPO_local",[]];
            if ((_r param [1,0]) == 1 && {count _pose > 0}) then {_ui set [2,_pose # 4]};
            !([_u,_a,_op,_b,_ui] call SLPO_fnc_allowed) &&
                {([_u,_a,_op,_b,_ui,true] call SLPO_fnc_reason) isEqualTo _reason}
        };
        default {false};
    };
    if (!_keep) then {call _clear};
};
"SLPO_Notice" cutRsc ["SLPO_Notice","PLAIN",0,false];
private _box = (uiNamespace getVariable ["SLPO_noticeHint",displayNull]) displayCtrl 100;
if (isNull _box) exitWith {"SLPO_Notice" cutFadeOut 0; localNamespace setVariable [_key,nil]};
private _width = (safeZoneH*0.57) min (safeZoneW*0.78);
private _pos = [safeZoneX+(safeZoneW-_width)/2,safeZoneY+safeZoneH*0.18,_width,0.18*safeZoneH];
_box ctrlSetPosition _pos;
_box ctrlSetText _message;
_box ctrlShow true;
_box ctrlCommit 0;
_pos set [3,((ctrlTextHeight _box + 0.012*safeZoneH) max (0.037*safeZoneH)) min (_pos # 3)];
_box ctrlSetPosition _pos;
_box ctrlCommit 0;
localNamespace setVariable [_key,[_u,_a,vehicle _u,_ticket,diag_tickTime+3.2,_kind,+_guard]];
