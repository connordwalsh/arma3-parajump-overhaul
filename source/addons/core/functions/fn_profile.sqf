// USAF Utility 1.0.6.2, dedicated f562ff and paired visual LOD sample d582b9.
// X is starboard, Y forward, Z above the model origin. Port is station 0.
SLPO_type = "USAF_C130J";
SLPO_sources = ["door_2_1","door_2_2"];
// Read the two USAF open/close pairs once. A missing or unrelated action
// leaves its own slot empty. Never compile or invoke third-party statements.
SLPO_doorControls = [0,1] apply {
    private _source = SLPO_sources # _x;
    private _names = [["OpenLdoor","Closeldoor"],["OpenRdoor","Closerdoor"]] # _x;
    _names apply {
        private _cfg = configFile >> "CfgVehicles" >> SLPO_type >> "UserActions" >> _x;
        private _pos = getText (_cfg >> "position");
        private _range = getNumber (_cfg >> "radius");
        if (_range > 0 && {_pos != ""} && {getText (_cfg >> "displayName") != ""} &&
            {(toLower getText (_cfg >> "condition")) find _source >= 0} &&
            {(toLower getText (_cfg >> "statement")) find _source >= 0}) then {[_pos,_range]} else {[]}
    }
};
SLPO_deck = 1.293;
SLPO_origin = [-4,2.75,SLPO_deck];
SLPO_arm = 5;
SLPO_cable = 0.82;
// In the compiled anchor the straight run is 118 mm below the model centre.
// Stop short of the wider end ferrules. The snap centre sits 59.5 mm below
// a 12 mm wire when the inside of the sloped crown bears on it.
SLPO_top = 3.312;
SLPO_wireOffset = 0.118;
SLPO_snapDrop = 0.0595;
// Original 282 mm tiles, each sized for its own number of subdivisions.
// Signs choose the outgoing and returning arms of the fold.
SLPO_weave = [
    [1.63,0.37,-0.37,-1.63],
    [1.72,0.78,0,-0.78,-1.72],
    [1.72,1.08,0.20,-0.20,-1.08,-1.72]
];
SLPO_aftStop = -2.68;
SLPO_foreStop = 8.68;
SLPO_turnTime = 0.68;
SLPO_handSignals = ["HandSignalGetUp","GestureCover","HandSignalPoint","HandSignalRadio","HandSignalHold","HandSignalMoveForward","HandSignalFreeze"];
SLPO_gaits = ["SLPO_Forward","SLPO_ForwardRight","SLPO_Right","SLPO_BackRight","SLPO_Back","SLPO_BackLeft","SLPO_Left","SLPO_ForwardLeft"];
SLPO_steps = [44,54,65,77,90,107,126,150,178] apply {
    private _suffix = "_" + str _x;
    SLPO_gaits apply {_x + _suffix}
};
SLPO_exitTimes = [0.63,0.39];
SLPO_shortExitX = 1.39;
// The shorter arc begins outside the aisle. Omit only the part of the
// step that cannot fit before release. Read the actual clip rate once.
private _exitRate = getNumber (configFile >> "CfgMovesMaleSdr" >> "States" >> "SLPO_Exit" >> "speed");
SLPO_exitPhases = SLPO_exitTimes apply {if (_exitRate > 0) then {0 max (1 - _x * _exitRate)} else {0}};
SLPO_exitX = 2.89;
SLPO_doorY = -2.19;
SLPO_jamb = 1.57;
SLPO_stations = [[-1.07,-2.99,SLPO_deck],[1.07,-2.99,SLPO_deck]];
SLPO_first = [[-0.70,-1.76,SLPO_deck],[0.70,-1.76,SLPO_deck]];
// Independent fixtures above the rear jambs. The modelling source uses
// 175 mm between the top (stop) and bottom (go) lens centres.
SLPO_signs = [[-1.46,-2.88,3.065],[1.46,-2.88,3.065]];
SLPO_lensHeight = 0.0875;
SLPO_seats = [
    [], // index 0 is not a passenger seat
    [-1.5059,8.5813,1.8388],
    [-0.2793,8.5164,1.8386],
    [0.3789,8.4378,1.8445],
    [1.5088,8.6977,1.8386],
    [-1.5322,7.8869,1.8279],
    [-0.2959,7.8159,1.8445],
    [0.3652,7.7451,1.8388],
    [1.5068,8.0077,1.8388],
    [-1.5088,7.1864,1.8386],
    [-0.2842,7.1245,1.8385],
    [0.3691,7.0211,1.8389],
    [1.5215,7.2864,1.8331],
    [-1.4971,6.4778,1.8445],
    [-0.3066,6.4065,1.8504],
    [0.3672,6.3141,1.8387],
    [1.4971,6.5789,1.8447],
    [-1.5059,5.7571,1.8391],
    [-0.2813,5.6889,1.8389],
    [0.3564,5.6179,1.8333],
    [1.5098,5.8788,1.8392],
    [-1.5195,5.0674,1.8336],
    [-0.2725,4.9952,1.8333],
    [0.3633,4.9176,1.8389],
    [1.5078,5.1642,1.839],
    [-1.2422,4.3825,1.839],
    [1.2305,4.4257,1.8391],
    [-1.2432,3.6637,1.8391],
    [1.2275,3.7345,1.839],
    [-1.2441,2.9874,1.8389],
    [1.2168,3.0074,1.845],
    [-1.2334,2.2786,1.8447],
    [1.2178,2.3056,1.8448],
    [-1.2422,1.5572,1.8389],
    [1.2295,1.6046,1.839],
    [-1.2559,0.8675,1.8335],
    [1.2295,0.891,1.8391],
    [-1.459,0.1038,1.8448],
    [1.4717,0.2278,1.8391],
    [-1.4707,-0.5964,1.839],
    [1.4707,-0.4623,1.8389],
    [-1.4697,-1.311,1.839],
    [1.4844,-1.1837,1.8335]
];
// Forward pairs share a narrow step into each aisle. Keep a single
// measured entry point for standing, vacancy checks and returning to a seat.
SLPO_aisles = SLPO_seats apply {
    if (_x isEqualTo []) then {[]} else {
        private _sign = [-1,1] select ((_x # 0)>0);
        [_sign*([0.48,0.83] select ((_x # 1)>4.6)),_x # 1,SLPO_deck]
    }
};
// Roles, lamps, consent, revision, policy, occupied, people, spacing and green epochs.
SLPO_blank = [[objNull,objNull],[false,false],[false,false],0,-1,[false,false],[],[false,false],[0,0],[false,false],objNull,[]];
