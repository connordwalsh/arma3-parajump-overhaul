// Test an actual passenger index. C-130J cargo starts at one. An index
// missing from fullCrew is unavailable even if the cargo lock is clear.
params ["_a","_seat"];
alive _a && {_seat > 0} && {_seat < count SLPO_seats} && {!(_a lockedCargo _seat)} && {
    (fullCrew [_a,"cargo",true]) findIf {(_x # 2) == _seat && {isNull (_x # 0)}} >= 0
}
