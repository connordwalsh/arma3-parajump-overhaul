// Unit owner. Poll from the same single PFH as walking. No suspension or deferred
// anonymous timers. A timer only exists after an observed, successful release.
params ["_u","_r","_local","_age"];
_r params ["_a","_stage","_p","_yaw","_hook","_bag","_ticket","_seat","_side","_delay","_object"];
_local params ["","","_start","_heading"];
private _dir = [-1,1] select (_side max 0);
private _end = +_p;
private _total = 0.31;
private _bearing = _yaw;
private _turn = _local param [20,false];
if (_turn) then {_end = +_start; _total = SLPO_turnTime};
if (_stage == 2) then {
    _end = [_dir*SLPO_jamb,SLPO_doorY,SLPO_deck];
    _total = 0.48; _bearing = _dir * 90;
};
if (_stage == 3) then {
    _end = [_dir*SLPO_exitX,SLPO_doorY,SLPO_deck - 0.25];
    _total = SLPO_exitTimes select (abs (_start # 0) > SLPO_shortExitX);
    _bearing = _dir * 90;
};
if (_stage == 4) then {_end = +(SLPO_seats # _seat); _end set [2,SLPO_deck]};
private _t = (1 min (_age/_total)) max 0;
private _blend = _t*_t*(3-2*_t);
private _pos = if (_stage == 3) then {
    [_start,_dir,_t] call SLPO_fnc_exitArc
} else {_start vectorAdd ((_end vectorDiff _start) vectorMultiply _blend)};
private _angle = if (_turn) then {
    [_heading,_bearing,_start # 0,_t] call SLPO_fnc_turn
} else {_heading + (((_bearing-_heading+540)%360)-180)*_blend};
if (_age >= (_local # 6) || {_t == 1}) then {
    [_u,_r # 11,_pos,_angle] call SLPO_fnc_pivot;
    _local set [4,_pos]; _local set [5,_angle]; _local set [6,_age];
};
if (_t < 1) exitWith {};
_local set [7,true];
if (_turn) exitWith {
    _local set [10,diag_tickTime];
    _local set [12,_p];
    _local set [15,[_pos,_yaw]];
    _local set [16,_yaw];
    _local set [20,false];
    if (_pos distance2D _p > 0.008) then {_local set [22,diag_tickTime+0.15]};
};
if (_stage == 4) exitWith {
    private _status = [_u,_ticket,(_r # 11) # 2,_a,_seat] call SLPO_fnc_transfer;
    if (_status == 0) exitWith {_local set [7,false]};
    if (_status == 2) exitWith {
        // Retain the current point. Stage one blends back to the previous
        // stand when the server accepts the cancellation.
        ["resumeStand",[],_u] call SLPO_fnc_send;
        [_u,_a,"seatCancelled",_a getVariable ["SLPO_board",SLPO_blank],_r] call SLPO_fnc_reason;
    };
    if (_status == 1) then {
        _u enableCollisionWith _a;
        ["seated",[],_u] call SLPO_fnc_send;
    } else {
        if (isNull objectParent _u && {isNull attachedTo _u}) then {_u moveInCargo [(_r # 11) # 2,0]};
        [_u,_r # 11,_p,_yaw] call SLPO_fnc_pivot;
        ["abort",[],_u] call SLPO_fnc_send;
    };
};
if (_stage != 3) exitWith {};
private _place = (_r # 11) # 2;
private _here = _a worldToModel ASLToAGL getPosASL _place;
private _pending = ((_u getVariable ["SLPO_transfer",[]]) param [0,-1]) == _ticket;
if (_dir * (_here # 0) < 2.47 && {_age < _total+0.12} && {alive _a}) exitWith {_local set [7,false]};
if (!_pending && {([_u] call SLPO_fnc_plane) != _a || {_dir * (_here # 0) < 2.47} || {!alive _a}}) exitWith {["abort",[],_u] call SLPO_fnc_send};
// Even an aircraft piloted on this machine can draw behind its simulation.
// Check the last rendered foot for the actual player on either owner.
// Use only the existing clearance window, never hold an unparented actor.
private _out = SLPO_exitX;
if (!_pending && {hasInterface} && {_u == player}) then {
    private _seen = _a worldToModelVisual (_u modelToWorldVisual [0,0,0]);
    _out = _dir * (_seen # 0);
};
if (_out < SLPO_exitX - 0.02 && {_age < _total+0.12}) exitWith {_local set [7,false]};
if (SLPO_debug && {!_pending}) then {diag_log format ["[SLPO] exit edge %1",[_ticket,_age,_total,_out]]};
private _world = _a modelToWorldWorld _end;
private _speed = (velocity _a) vectorAdd (_a vectorModelToWorld [_dir*4.1,0,-1.9]);
private _status = [_u,_ticket,_place,objNull,-1] call SLPO_fnc_transfer;
if (_status == 0) exitWith {_local set [7,false]};
if (_status == -1) exitWith {["abort",[],_u] call SLPO_fnc_send};
// A local or remote aircraft can draw well behind its simulation transform.
// Keep the owner beside the rendered door when the support leaves cargo.
// Use the real simulation frame to bound the candidate. Fall back on a turn,
// an exceptional time gap or an obstruction. Never move or accelerate the plane.
if (hasInterface && {_u == player} && {alive _a}) then {
    private _draw = _a modelToWorldVisualWorld _end;
    private _check = _a worldToModel ASLToAGL _draw;
    private _diff = _check vectorDiff _end;
    if (_dir * (_check # 0) >= 2.47 && {abs (_diff # 0) < 0.34} &&
        {(_diff # 1) < 0} && {(_diff # 1) >= -12} && {abs (_diff # 2) < 0.65}) then {
        private _inside = _draw vectorAdd (_a vectorModelToWorld [-0.38*_dir,0,0]);
        private _outside = _draw vectorAdd (_a vectorModelToWorld [0.60*_dir,0,0]);
        if ([0.18,0.95,1.55] findIf {
            private _up = _a vectorModelToWorld [0,0,_x];
            lineIntersects [_inside vectorAdd _up,_outside vectorAdd _up,_u,_place]
        } < 0) then {_world = _draw};
    };
    if (SLPO_debug) then {diag_log format ["[SLPO] exit origin %1",[_ticket,_check,_world isEqualTo _draw]]};
};
_u setPosASL _world;
_u setDir ((getDir _a) + _dir*90);
_u setVelocity _speed;
// moveOut can insert a standing rifle pose here. Finish the authored
// pitch on the last supported frames, then enter native flight at full weight.
_u switchMove ["HaloFreeFall_non",0,1,false];
_u setVariable ["SLPO_collision",[_a,diag_tickTime + 1.1]];
if (isNull attachedTo _u && {isNull objectParent _u} && {alive _u} && {!isTouchingGround _u}) then {
    if (_hook == _side && {[_u,_bag] call SLPO_fnc_usable} && {unitBackpack _u == _object}) then {
        if (SLPO_debug) then {diag_log format ["[SLPO] armed %1",[_ticket,_side,_bag,diag_tickTime,_delay]]};
        _u setVariable ["SLPO_timer",[_u,_a,_side,_ticket,_object,_bag,diag_tickTime,_delay]];
    };
    if (SLPO_debug) then {diag_log format ["[SLPO] release %1 %2 %3 %4 %5",_ticket,_side,_hook,diag_tickTime,_here]};
    ["released",[],_u] call SLPO_fnc_send;
} else {["abort",[],_u] call SLPO_fnc_send};
