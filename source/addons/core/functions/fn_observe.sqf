// Reconstruct accepted cabin transforms on the authority and on every
// observer. A first snapshot adopts the current target without replaying a turn.
params ["_u","_a"];
if (local _u || {isNull _u}) exitWith {};
private _r = _u getVariable ["SLPO_trip",[]];
if ((_r param [1,0]) < 1 || {(_r # 0) != _a}) exitWith {};
private _previous = _u getVariable ["SLPO_view",[]];
private _now = diag_tickTime;
// Settled ordinary observers need no pose or animation work between checks.
// Compare the current ticket and accepted pose on every update, including the
// first stride after rest. Skip no moving, bracing, gesturing or exiting body.
if (count _previous >= 23 && {_r # 1 == 1} && {_r # 12 < 0} &&
    {_previous # 1 == _r # 6} && {_now >= (_previous # 6)+(_previous # 9)} &&
    {_previous # 7 isEqualTo _previous # 2} && {_now >= _previous # 16} && {_now < _previous # 10} &&
    {isDedicated || {_now < _previous # 11}} && {_previous # 14 == ""} &&
    {_previous # 18 isEqualTo []} && {!hasInterface || {(_u getVariable ["SLPO_cue",[]]) isEqualTo _previous # 17}} &&
    {_previous # 22 == 0} && {_previous # 0 isEqualTo _r # 11} && {
        private _sample = _u getVariable ["SLPO_pose",[]];
        if ((_sample param [0,-1]) == _r # 6) then {
            _previous # 2 isEqualTo _sample # 1 && {_previous # 3 == _sample # 2}
        } else {
            _previous # 2 isEqualTo _r # 2 && {_previous # 3 == _r # 3}
        }
    }) exitWith {};
private _pair = _r param [11,[]];
if (count _pair != 4 || {isNull (_pair # 0)} || {isNull (_pair # 1)} || {isNull (_pair # 2)} || {objectParent _u != _pair # 2} || {isNull (_pair # 3)} || {attachedTo (_pair # 2) != _pair # 3} || {attachedTo (_pair # 3) != _pair # 1} || {attachedTo (_pair # 1) != _pair # 0} || {attachedTo (_pair # 0) != _a}) exitWith {};
_r params ["","_stage","_p","_yaw","","","_ticket","_seat","_side"];
private _pose = _u getVariable ["SLPO_pose",[]];
if (_stage == 1 && {(_pose param [0,-1]) == _ticket}) then {_p = _pose # 1; _yaw = _pose # 2};
private _sign = [-1,1] select (_side max 0);
if (_stage == 2) then {_p = [_sign*SLPO_jamb,SLPO_doorY,SLPO_deck]; _yaw = _sign * 90};
if (_stage == 3) then {_p = [_sign*SLPO_exitX,SLPO_doorY,SLPO_deck-0.25]; _yaw = _sign * 90};
if (_stage == 4) then {_p = +(SLPO_seats # _seat); _p set [2,SLPO_deck]};
if (count _previous == 0 || {(_previous # 0) isNotEqualTo _pair}) then {
    _previous = [_pair,-1,_p,_yaw,_p,_yaw,_now,_p,_yaw,0,0,0,false,_stage,"","",0,_u getVariable ["SLPO_cue",[]],[],serverTime,_r # 4,_r # 10,0,[]];
    _u setVariable ["SLPO_view",_previous];
};
if (_previous # 1 != _ticket || {_p isNotEqualTo (_previous # 2)} || {_yaw != (_previous # 3)}) then {
    // Same heading during a position refresh cannot start a second half-turn.
    if (_stage == 1 && {_previous # 12} && {_previous # 3 == _yaw} &&
        {_now < (_previous # 6)+(_previous # 9)} && {_p distance2D (_previous # 2) <= 0.27}) exitWith {
        _previous set [1,_ticket]; _previous set [2,_p];
    };
    private _new = _previous # 1 != _ticket;
    // Mirror only a change seen on this support. Never replay a hookup for
    // an initial snapshot, a dropped main or a role change.
    if (_new && {hasInterface}) then {
        private _oldHook = _previous # 20;
        private _item = _previous # 21;
        private _on = _r # 4 >= 0 && {_oldHook < 0} && {!isNull (_r # 10)} && {unitBackpack _u == _r # 10};
        private _off = _r # 4 < 0 && {_oldHook >= 0} && {!isNull _item} && {unitBackpack _u == _item};
        _previous set [20,_r # 4]; _previous set [21,_r # 10];
        if (SLPO_kitMotion && {_stage == 1} && {_previous # 13 == 1} && {_previous # 1 > 0} &&
            {_yaw == _previous # 3} && {_on || {_off}} && {alive _u} &&
            {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])} &&
            {animationState _u in ["slpo_idle","passenger_quadbike"]}) then {
            _u switchMove ["SLPO_Hook",0,0.18,false];
            _previous set [22,_now+0.79];
        };
    };
    private _turn = _new && {_stage == 1} && {_previous # 13 == 1} &&
        {abs (((_yaw-(_previous # 8)+540)%360)-180) > 0.1};
    // The engine already interpolates the linked support in render time.
    // Apply a small accepted stride once. Never predict beyond a stop.
    // Keep explicit blends for turns, discrete tickets and corrections.
    private _step = _stage == 1 && {!_new} && {_yaw == (_previous # 3)} &&
        {_p isNotEqualTo (_previous # 2)} && {_p distance2D (_previous # 2) <= 0.20};
    // Cargo animation replication can leave a moving passenger in idle.
    // Animate only accepted, consecutive walking samples. A snapshot, role
    // change, correction or blocked input cannot start a step. Bridge the
    // gap between publications without extrapolating the passenger.
    if (hasInterface) then {
        if (_step && {_p distance2D (_previous # 2) > 0.001}) then {
            private _pace = SLPO_pace * (1 - (0.27 min ((load _u) * 0.24)));
            // Accepted speed comes from the same step. Packet spacing,
            // including coalesced updates, must not drive the foot cycle.
            if ((_pose param [0,-1]) == _ticket) then {_pace = _pace min (_pose param [3,_pace])};
            _previous set [15,toLower ([_previous # 2,_p,_yaw,_pace] call SLPO_fnc_gait)];
            _previous set [16,_now+0.11];
        } else {
            _previous set [16,0];
        };
    };
    _previous set [1,_ticket]; _previous set [2,_p]; _previous set [3,_yaw];
    _previous set [4,_previous # 7]; _previous set [5,_previous # 8];
    _previous set [6,_now];
    private _seconds = [0,0.025,0.48,0,0.31] # _stage;
    if (_new && {_stage == 1}) then {_seconds = 0.30};
    if (_stage == 3) then {
        _seconds = SLPO_exitTimes select (abs ((_previous # 4) # 0) > SLPO_shortExitX);
        // A new witness starts at the current endpoint. Never replay a
        // departed passenger's initial step from a fresh snapshot.
        if ((_previous # 13) == 3 && {_new}) then {_seconds = 0};
    };
    if (_turn) then {_seconds = SLPO_turnTime};
    // A seated proxy can also miss a short exit completely. Once per new
    // departure, while still attached, mirror the owner's animation locally.
    // An initial late snapshot has no prior ticket and must never replay it.
    if (_stage == 3 && {_new} && {_previous # 13 in [1,2]} && {!isDedicated} &&
        {alive _u} && {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])} &&
        {animationState _u != "slpo_exit"}) then {
        private _phase = SLPO_exitPhases select (abs ((_previous # 4) # 0) > SLPO_shortExitX);
        _u switchMove ["SLPO_Exit",_phase,0.18,false];
    };
    _previous set [12,_turn]; _previous set [13,_stage];
    // Hosts are also observers. Only a headless authority can skip the visual turn.
    if (isDedicated && {_stage == 1}) then {_seconds = 0.001};
    if (_step) then {_seconds = 0; _previous set [10,0]};
    _previous set [9,_seconds];
};
private _t = if (_previous # 9 == 0) then {1} else {(1 min ((_now - (_previous # 6))/(_previous # 9))) max 0};
// Mirror only the currently visible step. A half-turn takes priority.
// Remote switchMove is temporary. Repair a lost state and carry phase on reversal.
if (!isDedicated && {alive _u} && {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])}) then {
    private _priorStep = _previous param [14,""];
    private _stepAnim = "";
    if (_stage == 1 && {_previous # 12} && {_t < 1}) then {
        private _begin = _previous # 5;
        private _mid = [_begin,_yaw,(_previous # 4) # 0,0.5] call SLPO_fnc_turn;
        _stepAnim = ["slpo_left","slpo_right"] select (_mid > _begin);
    } else {
        if (_stage == 1 && {_now < _previous # 16}) then {_stepAnim = _previous # 15};
    };
    if ((_previous # 22)>0 && {_now >= _previous # 22 || {_stage != 1} || {_stepAnim != ""} || {!SLPO_kitMotion}}) then {
        if (_stepAnim == "" && {_stage == 1} && {animationState _u == "slpo_hook"}) then {
            _u switchMove ["SLPO_Idle",0,0.18,false];
        };
        _previous set [22,0];
    };
    if (_stepAnim != "") then {
        private _state = animationState _u;
        if (_state != _stepAnim) then {
            private _phase = if (_priorStep != "" && {_state == _priorStep}) then {(getUnitMovesInfo _u) # 0} else {0};
            _u switchMove [_stepAnim,_phase,0.17,false];
        };
        _previous set [14,_stepAnim];
    } else {
        if (_priorStep != "") then {
            if (animationState _u == _priorStep && {_stage in [1,2,4]}) then {
                _u switchMove [["SLPO_Idle","SLPO_Brace"] select (_stage == 2),0,0.19,false];
            };
            _previous set [14,""];
        };
    };
};
// The engine may initialize a newly streamed cargo proxy in its base passenger
// animation, even when the replicated stage is already braced. Repair only a
// remote representation. Never reset an owner's head, stride, hook or rise.
if (!isDedicated && {_now >= (_previous param [11,0])} && {alive _u} && {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])}) then {
    _previous set [11,_now+0.24];
    private _state = animationState _u;
    private _base = _state == "passenger_quadbike";
    if (_stage == 2 && {_base || {_state == "slpo_idle"}}) then {_u switchMove ["SLPO_Brace",0,0.18,false]};
    if (_stage == 1 && {_base || {_state == "slpo_brace"}}) then {_u switchMove ["SLPO_Idle",0,0.18,false]};
};
// Arma can omit upper body overlays for a remote cargo proxy. Play only
// one new, validated signal on this exact standing ticket. A late passenger
// adopts the current snapshot, even if the previous cue is still in scope.
if (hasInterface && {_r # 12 >= 0 || {_previous # 18 isNotEqualTo []} ||
    {(_u getVariable ["SLPO_cue",[]]) isNotEqualTo _previous # 17}}) then {
    // Only observers see the acknowledgement. The native owner gesture moves
    // the player's eye and can fail to reach a second cargo proxy. Use the
    // already confirmed stick mark, without a new packet or a queued command.
    private _role = _r # 12;
    private _board = _a getVariable ["SLPO_board",SLPO_blank];
    private _assigned = _role >= 0 && {(_board # 0) # _role == _u};
    private _ready = _assigned && {(_board # 9) # _role};
    private _mark = _previous param [23,[]];
    private _same = _mark isNotEqualTo [] && {_mark # 0 == _ticket} && {_mark # 1 == _role};
    private _rise = _same && {_ready} && {!(_mark # 2)};
    if (!_assigned) then {
        _previous set [23,[]];
    } else {
        if (!_same || {_ready isNotEqualTo (_mark # 2)}) then {_previous set [23,[_ticket,_role,_ready]]};
    };
    private _active = _previous # 18;
    private _nod = (_active param [0,""]) == "gestureyes" && {gestureState _u == "gestureyes"};
    private _cue = _u getVariable ["SLPO_cue",[]];
    private _checking = (_active param [0,""]) == "slpo_harness";
    private _rest = _stage == 1 && {alive _u} && {alive _a} &&
        {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])} &&
        {animationState _u == "slpo_idle"};
    private _show = _rest && {_assigned} && {SLPO_gestures};
    private _equipment = _rest && {SLPO_checks} && {SLPO_kitMotion};
    private _keep = if (_checking) then {_equipment && {_cue isEqualTo _previous # 17}} else {_show};
    if (_active isNotEqualTo [] && {
        _active # 1 != _ticket || {!_keep} || {_nod && {!_ready || {!SLPO_readiness}}} ||
        {gestureState _u != _active # 0} || {_now > _active # 2}
    }) then {
        if (alive _u && {gestureState _u == _active # 0}) then {
            if (_checking) then {
                [_u,"lowerCheck"] call SLPO_fnc_gesture;
            } else {
                _u switchGesture ["GestureEmpty",0,0.24,false];
            };
        };
        _previous set [18,[]];
    };
    if (_cue isNotEqualTo _previous # 17) then {
        _previous set [17,_cue];
        // A new, fixed check can play on an ordinary passenger as well as
        // a jumpmaster. Consume skipped checks, including stale arrivals.
        if (_equipment && {_cue isEqualTypeParams [0,0,0,0]} && {_cue # 0 == _ticket} &&
            {_cue # 1 == 7} && {_cue # 2 >= _previous # 19} && {abs (serverTime - (_cue # 2)) < 0.50} &&
            {gestureState _u in ["","<none>","gestureempty"]}) then {
            _u switchGesture ["SLPO_Harness",0,0.28,false];
            _previous set [18,["slpo_harness",_ticket,_now+1.25]];
        };
        if (_show &&
            {_cue isEqualTypeParams [0,0,0]} && {_cue # 0 == _ticket} && {_cue # 1 in [0,1,2,3,4,5,6]} &&
            {_cue # 2 >= _previous # 19} && {abs (serverTime - (_cue # 2)) < 1} &&
            {_nod || {gestureState _u in ["","<none>","gestureempty","slpo_lowercheck"]}}) then {
            private _action = SLPO_handSignals # (_cue # 1);
            _u switchGesture [_action,0,0.28,false];
            _previous set [18,[toLower _action,_ticket,_now+4.1]];
        };
    };
    // An explicit hand signal always has priority. Do not play an old nod
    // after a walk, equipment action, setting change or initial snapshot.
    if (_rise && {_show} && {SLPO_readiness} && {_previous # 18 isEqualTo []} &&
        {gestureState _u in ["","<none>","gestureempty"]}) then {
        _u switchGesture ["GestureYes",0,0.35,false];
        _previous set [18,["gestureyes",_ticket,_now+1.30]];
    };
};
if (_t >= 1 && {(_previous param [10,-1]) > _now}) exitWith {};
private _from = _previous # 4;
private _hdg = _previous # 5;
private _pos = if (_stage == 3 && {_t < 1}) then {
    [_from,_sign,_t] call SLPO_fnc_exitArc
} else {_from vectorAdd ((_p vectorDiff _from) vectorMultiply _t)};
private _turnProgress = if (_stage == 3) then {_t*_t*(3-2*_t)} else {_t};
private _angle = if (_previous # 12) then {
    [_hdg,_yaw,_from # 0,_t] call SLPO_fnc_turn
} else {_hdg + (((_yaw-_hdg+540)%360)-180)*_turnProgress};
[_u,_pair,_pos,_angle] call SLPO_fnc_pivot;
_previous set [7,_pos]; _previous set [8,_angle];
_previous set [10,_now+([0,0.5] select (_t >= 1))];
