// Only explicit requests or a cancelled seat transfer may show a notice.
// Automatic approaches, walking packets and observer updates are silent.
params ["_u","_a","_op","_b","_r",["_checkOnly",false]];
if (!hasInterface || {_u != player} || {!local _u} || {!SLPO_feedback} || {isRemoteExecuted} ||
    {!alive _u} || {!alive _a} || {lifeState _u == "INCAPACITATED"} || {_u getVariable ["ACE_isUnconscious",false]} ||
    {!(_op in ["left","right","lean","open","close","hook","off","jump","green","red","sit","stand","aid","acceptAid","seatCancelled"])}) exitWith {};
private _role = (_b # 0) find _u;
private _stage = _r param [1,0];
private _point = _r param [2,[0,0,0]];
private _side = if (_stage == 2) then {_role} else {parseNumber ((_point # 0) > 0)};
private _line = _r param [4,-1];
private _door = if (_op in ["left","right"]) then {parseNumber (_op == "right")} else {_side};
private _crew = _op in ["lean","open","close","green"];
private _reason = switch true do {
    case (!SLPO_context): {"STR_SLPO_DENIED"};
    case (_op == "seatCancelled"): {"STR_SLPO_SEAT_CANCELLED"};
    case (_op == "sit" && {_line >= 0}): {"STR_SLPO_UNCLIP_FIRST"};
    case (_op == "sit" && {_stage == 1}): {"STR_SLPO_SEAT_FULL"};
    case (_op == "stand"): {"STR_SLPO_AISLE_FULL"};
    case ((_crew || {_op == "red"}) && {_role < 0}): {"STR_SLPO_NEED_MASTER"};
    case (_op == "close" && {_stage == 2}): {"STR_SLPO_COME_INSIDE"};
    case (_op in ["jump","lean","left","right"] && {_line >= 0} && {_line != _door}): {"STR_SLPO_LINE_SIDE"};
    case (_op in ["left","right"] && {_role >= 0}): {"STR_SLPO_ALREADY_MASTER"};
    case (_op in ["left","right"] && {!isNull ((_b # 0) # _door)}): {"STR_SLPO_STATION_TAKEN"};
    case (_op in ["left","right"]): {"STR_SLPO_NEED_FRAME"};
    case (_crew && {_stage != 2} && {_point distance2D (SLPO_stations # _role) > SLPO_controlRange}): {"STR_SLPO_NEED_FRAME"};
    case (_op == "hook" && {_line >= 0}): {"STR_SLPO_ALREADY_HOOKED"};
    case (_op == "hook" && {!([_u] call SLPO_fnc_usable)}): {"STR_SLPO_NO_MAIN"};
    case (_op == "hook"): {"STR_SLPO_NEED_CABLE"};
    case (_op in ["aid","acceptAid"]): {"STR_SLPO_NEED_PEER"};
    case (_op == "jump" && {isTouchingGround _a}): {"STR_SLPO_GROUNDED"};
    case (_op == "jump" && {_line >= 0} && {unitBackpack _u != (_r param [10,objNull]) || {!([_u,_r # 5] call SLPO_fnc_usable)}}): {"STR_SLPO_KIT_CHANGED"};
    case (_op in ["lean","open","close"] && {(_b # 5) # _role}): {"STR_SLPO_WAIT"};
    case (_op == "lean" && {[_a,_role] call SLPO_fnc_phase != 1}): {"STR_SLPO_NEED_OPEN"};
    case (_op == "lean" && {_stage == 1}): {"STR_SLPO_LEAN_SPACE"};
    case (_op == "jump" && {_side >= 0} && {[_a,_side] call SLPO_fnc_phase != 1}): {"STR_SLPO_NEED_OPEN"};
    case (_op == "jump" && {_side >= 0} && {_role != _side} && {((((_b # 0) # _side) getVariable ["SLPO_trip",[]]) param [1,0]) == 2}): {"STR_SLPO_MASTER_OUT"};
    case (_op == "jump" && {_side >= 0} && {(_b # 5) # _side}): {"STR_SLPO_WAIT"};
    case (_op == "jump" && {_side >= 0} && {_role != _side} && {(_b # 7) # _side}): {"STR_SLPO_INTERVAL"};
    case (_op == "jump" && {_side >= 0} && {_role != _side} && {SLPO_strict} && {!((_b # 1) # _side)}): {"STR_SLPO_RED_HOLD"};
    case (_op in ["jump","green","lean"]): {"STR_SLPO_NEED_FRAME"};
    default {"STR_SLPO_DENIED"};
};
if (_checkOnly) exitWith {_reason};
private _last = localNamespace getVariable ["SLPO_reason",["",0]];
if (_last # 0 == _reason && {diag_tickTime < _last # 1}) exitWith {};
localNamespace setVariable ["SLPO_reason",[_reason,diag_tickTime+2]];
[_u,_a,localize _reason,"reason",[_op,SLPO_context,_reason]] call SLPO_fnc_notice;
