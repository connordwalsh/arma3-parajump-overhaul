// The approved owner path, also used by seated witnesses. The first
// part centres the jumper on the jamb before the outward step finishes.
params ["_from","_sign","_t"];
[
    (_from # 0) + ((_sign * SLPO_exitX) - (_from # 0)) * _t,
    SLPO_doorY + ((_from # 1) - SLPO_doorY) * (1 - ((_t * 2.5) min 1)),
    SLPO_deck - 0.10 - 0.15 * _t^3 + 0.06 * sin (180 * _t)
]
