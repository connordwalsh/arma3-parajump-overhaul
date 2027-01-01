// Personal effects channel. No network sounds, shared volume changes or
// continuous loops. The three short impacts decay on their own.
if (!hasInterface || {isRemoteExecuted}) exitWith {};
private _u = player;
private _trip = _u getVariable ["SLPO_trip",[]];
private _stage = _trip param [1,0];
private _air = if (_stage in [1,2]) then {_trip # 0} else {objectParent _u};
private _bench = if (_stage == 0 && {alive _air}) then {_air getCargoIndex _u} else {-1};
private _previous = localNamespace getVariable ["SLPO_sounds",[]];
private _live = (SLPO_wind > 0 || {SLPO_kitVolume > 0}) && {alive _u} && {local _u} &&
    {_stage in [0,1,2]} && {alive _air} && {[_air] call SLPO_fnc_supported} &&
    {lifeState _u != "INCAPACITATED"} && {!(_u getVariable ["ACE_isUnconscious",false])} &&
    {if (_stage == 0) then {SLPO_wind > 0 && {_bench > 0} && {_bench < count SLPO_seats}} else {[_u] call SLPO_fnc_plane == _air}};
private _stop = {
    {
        private _path = (soundParams _x) param [0,""];
        if ((toLower _path) find "slpo\addons\core\art\air.ogg" >= 0) then {stopSound _x};
    } forEach _this;
};
if (_previous isNotEqualTo [] && {!_live || {_previous # 0 != _u} || {_previous # 1 != _air}}) then {
    (_previous # 5) call _stop;
    localNamespace setVariable ["SLPO_sounds",nil];
    _previous = [];
};
if (!_live) exitWith {};
private _now = diag_tickTime;
private _controller = _u getVariable ["SLPO_local",[]];
private _ticket = _trip param [6,-1];
private _hook = _trip param [4,-1];
private _pack = _trip param [10,objNull];
private _pos = if (_stage == 0) then {SLPO_seats # _bench} else {_controller param [4,_trip # 2]};
if (_previous isEqualTo []) then {
    _previous = [_u,_air,_hook,_pack,0,[],_ticket,_pos,0,0,_now,_stage];
    localNamespace setVariable ["SLPO_sounds",_previous];
};
_previous params ["","","_oldHook","_oldBag","_next","_gusts","_key","_at","_travel","_foot","_last","_before"];
if (SLPO_kitVolume > 0 && {_stage == 1} && {_before == 1} && {_now-_last < 0.32}) then {
    // Never click for a rejected request, lost pack or late snapshot.
    if (_ticket != _key) then {
        if (_hook >= 0 && {_oldHook < 0} && {!isNull _pack} && {unitBackpack _u == _pack}) then {
            playSoundUI ["x\slpo\addons\core\art\clip.ogg",SLPO_kitVolume,1,true];
            if (SLPO_debug) then {diag_log "[SLPO] local clip"};
        };
        if (_hook < 0 && {_oldHook >= 0} && {!isNull _oldBag} && {unitBackpack _u == _oldBag} && {[_u] call SLPO_fnc_usable}) then {
            playSoundUI ["x\slpo\addons\core\art\release.ogg",SLPO_kitVolume,1,true];
            if (SLPO_debug) then {diag_log "[SLPO] local release"};
        };
        _travel = 0;
    } else {
        private _moved = _pos distance2D _at;
        private _anim = _controller param [13,""];
        if (_moved > 0.003 && {_moved <= SLPO_pace*(_now-_last+0.05)} &&
            {SLPO_steps findIf {_anim in _x} >= 0}) then {
            _travel = _travel + _moved;
            if (_travel >= 0.55) then {
                _travel = _travel - 0.55;
                _foot = 1 - _foot;
                playSoundUI ["x\slpo\addons\core\art\tread.ogg",SLPO_kitVolume*0.72,[0.97,1.03] # _foot,true];
                if (SLPO_debug) then {diag_log "[SLPO] local tread"};
            };
        } else {_travel = 0};
    };
} else {_travel = 0};
private _flow = 0;
if (SLPO_wind > 0 && {abs speed _air > 20}) then {
    {
        private _phase = (_air animationPhase _x) max 0 min 1;
        if (_phase > 0) then {
            private _door = [([-1,1] # _forEachIndex)*SLPO_jamb,SLPO_doorY,SLPO_deck];
            private _distance = _pos distance2D _door;
            _flow = _flow max (_phase * (0.13 + 0.87/(1+0.52*_distance*_distance)));
        };
    } forEach SLPO_sources;
};
if (_flow <= 0) then {
    if (_gusts isNotEqualTo []) then {_gusts call _stop; _gusts resize 0};
    _next = 0;
} else {
    if (_now >= _next) then {
        private _gain = SLPO_wind * _flow * ((abs speed _air / 270) min 1);
        private _id = playSoundUI ["x\slpo\addons\core\art\air.ogg",_gain,1,true];
        if (isNil "_id") then {_id = -1};
        if (_id >= 0) then {
            if (count _gusts >= 2) then {_gusts deleteAt 0};
            _gusts pushBack _id;
        };
        _next = _now + 2.50;
        if (SLPO_debug) then {diag_log format ["[SLPO] local airflow %1",[_gain,_stage,_id]]};
    };
};
_previous set [2,_hook]; _previous set [3,_pack]; _previous set [4,_next];
_previous set [6,_ticket]; _previous set [7,_pos]; _previous set [8,_travel];
_previous set [9,_foot]; _previous set [10,_now]; _previous set [11,_stage];
