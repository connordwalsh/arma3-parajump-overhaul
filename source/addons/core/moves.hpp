// One left arm over the existing standing pose. The inspection does not
// change a weapon, camera, cargo animation or authoritative equipment.
class CfgGesturesMale {
    class States {
        class HandSignalRadio;
        class SLPO_Harness: HandSignalRadio {
            file = "\x\slpo\addons\core\art\harness.rtm";
            speed = 1.17647;
            looped = 0;
        };
        class SLPO_LowerCheck: SLPO_Harness {};
    };
};
class CfgMovesBasic {
    class Actions {
        class NoActions;
        class SLPO_IdleActions: NoActions {
            stop = "SLPO_Idle";
            default = "SLPO_Idle";
        };
        class SLPO_LeftActions: NoActions {
            stop = "SLPO_Left";
            default = "SLPO_Left";
        };
        class SLPO_RightActions: NoActions {
            stop = "SLPO_Right";
            default = "SLPO_Right";
        };
        class SLPO_BackActions: NoActions {
            stop = "SLPO_Back";
            default = "SLPO_Back";
        };
        class SLPO_ForwardActions: NoActions {
            stop = "SLPO_Forward";
            default = "SLPO_Forward";
        };
        class SLPO_ForwardLeftActions: NoActions {
            stop = "SLPO_ForwardLeft";
            default = "SLPO_ForwardLeft";
        };
        class SLPO_ForwardRightActions: NoActions {
            stop = "SLPO_ForwardRight";
            default = "SLPO_ForwardRight";
        };
        class SLPO_BackLeftActions: NoActions {
            stop = "SLPO_BackLeft";
            default = "SLPO_BackLeft";
        };
        class SLPO_BackRightActions: NoActions {
            stop = "SLPO_BackRight";
            default = "SLPO_BackRight";
        };
        class SLPO_BraceActions: NoActions {
            stop = "SLPO_Brace";
            default = "SLPO_Brace";
        };
    };
};
class CfgMovesMaleSdr: CfgMovesBasic {
    class States {
        // Use the installed infantry cycles without switching to rifle-ready on release.
        class AmovPercMstpSnonWnonDnon;
        class AmovPercMwlkSnonWnonDl;
        class AmovPercMwlkSnonWnonDr;
        class AmovPercMwlkSnonWnonDb;
        class AmovPercMwlkSnonWnonDf;
        class AmovPercMwlkSnonWnonDfl;
        class AmovPercMwlkSnonWnonDfr;
        class AmovPercMwlkSnonWnonDbl;
        class AmovPercMwlkSnonWnonDbr;
        class SLPO_Idle: AmovPercMstpSnonWnonDnon {
            actions = "SLPO_IdleActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_Left: AmovPercMwlkSnonWnonDl {
            actions = "SLPO_LeftActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_Right: AmovPercMwlkSnonWnonDr {
            actions = "SLPO_RightActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_Back: AmovPercMwlkSnonWnonDb {
            actions = "SLPO_BackActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_Forward: AmovPercMwlkSnonWnonDf {
            actions = "SLPO_ForwardActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_ForwardLeft: AmovPercMwlkSnonWnonDfl {
            actions = "SLPO_ForwardLeftActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_ForwardRight: AmovPercMwlkSnonWnonDfr {
            actions = "SLPO_ForwardRightActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_BackLeft: AmovPercMwlkSnonWnonDbl {
            actions = "SLPO_BackLeftActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_BackRight: AmovPercMwlkSnonWnonDbr {
            actions = "SLPO_BackRightActions";
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            enableDirectControl = 1;
            canBlendStep = 0;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        // Unarmed installed RTM travel measured with getUnitMovesInfo.
        // Cycle frequency = nominal metres per second / cycle displacement.
        // Use distinct local states. Leave unit, turn and medical rates alone.
        class SLPO_Forward_44: SLPO_Forward {speed = 0.0779785;};
        class SLPO_ForwardRight_44: SLPO_ForwardRight {speed = 0.0860300;};
        class SLPO_Right_44: SLPO_Right {speed = 0.1352854;};
        class SLPO_BackRight_44: SLPO_BackRight {speed = 0.0997258;};
        class SLPO_Back_44: SLPO_Back {speed = 0.0997258;};
        class SLPO_BackLeft_44: SLPO_BackLeft {speed = 0.0997258;};
        class SLPO_Left_44: SLPO_Left {speed = 0.1346871;};
        class SLPO_ForwardLeft_44: SLPO_ForwardLeft {speed = 0.0860300;};
        class SLPO_Forward_54: SLPO_Forward {speed = 0.0957009;};
        class SLPO_ForwardRight_54: SLPO_ForwardRight {speed = 0.1055822;};
        class SLPO_Right_54: SLPO_Right {speed = 0.1660321;};
        class SLPO_BackRight_54: SLPO_BackRight {speed = 0.1223907;};
        class SLPO_Back_54: SLPO_Back {speed = 0.1223907;};
        class SLPO_BackLeft_54: SLPO_BackLeft {speed = 0.1223907;};
        class SLPO_Left_54: SLPO_Left {speed = 0.1652979;};
        class SLPO_ForwardLeft_54: SLPO_ForwardLeft {speed = 0.1055822;};
        class SLPO_Forward_65: SLPO_Forward {speed = 0.1151955;};
        class SLPO_ForwardRight_65: SLPO_ForwardRight {speed = 0.1270897;};
        class SLPO_Right_65: SLPO_Right {speed = 0.1998535;};
        class SLPO_BackRight_65: SLPO_BackRight {speed = 0.1473222;};
        class SLPO_Back_65: SLPO_Back {speed = 0.1473221;};
        class SLPO_BackLeft_65: SLPO_BackLeft {speed = 0.1473222;};
        class SLPO_Left_65: SLPO_Left {speed = 0.1989696;};
        class SLPO_ForwardLeft_65: SLPO_ForwardLeft {speed = 0.1270897;};
        class SLPO_Forward_77: SLPO_Forward {speed = 0.1364624;};
        class SLPO_ForwardRight_77: SLPO_ForwardRight {speed = 0.1505525;};
        class SLPO_Right_77: SLPO_Right {speed = 0.2367495;};
        class SLPO_BackRight_77: SLPO_BackRight {speed = 0.1745201;};
        class SLPO_Back_77: SLPO_Back {speed = 0.1745201;};
        class SLPO_BackLeft_77: SLPO_BackLeft {speed = 0.1745201;};
        class SLPO_Left_77: SLPO_Left {speed = 0.2357025;};
        class SLPO_ForwardLeft_77: SLPO_ForwardLeft {speed = 0.1505525;};
        class SLPO_Forward_90: SLPO_Forward {speed = 0.1595015;};
        class SLPO_ForwardRight_90: SLPO_ForwardRight {speed = 0.1759704;};
        class SLPO_Right_90: SLPO_Right {speed = 0.2767202;};
        class SLPO_BackRight_90: SLPO_BackRight {speed = 0.2039846;};
        class SLPO_Back_90: SLPO_Back {speed = 0.2039845;};
        class SLPO_BackLeft_90: SLPO_BackLeft {speed = 0.2039846;};
        class SLPO_Left_90: SLPO_Left {speed = 0.2754964;};
        class SLPO_ForwardLeft_90: SLPO_ForwardLeft {speed = 0.1759704;};
        class SLPO_Forward_107: SLPO_Forward {speed = 0.1896296;};
        class SLPO_ForwardRight_107: SLPO_ForwardRight {speed = 0.2092093;};
        class SLPO_Right_107: SLPO_Right {speed = 0.3289895;};
        class SLPO_BackRight_107: SLPO_BackRight {speed = 0.2425150;};
        class SLPO_Back_107: SLPO_Back {speed = 0.2425149;};
        class SLPO_BackLeft_107: SLPO_BackLeft {speed = 0.2425150;};
        class SLPO_Left_107: SLPO_Left {speed = 0.3275346;};
        class SLPO_ForwardLeft_107: SLPO_ForwardLeft {speed = 0.2092093;};
        class SLPO_Forward_126: SLPO_Forward {speed = 0.2233021;};
        class SLPO_ForwardRight_126: SLPO_ForwardRight {speed = 0.2463586;};
        class SLPO_Right_126: SLPO_Right {speed = 0.3874082;};
        class SLPO_BackRight_126: SLPO_BackRight {speed = 0.2855784;};
        class SLPO_Back_126: SLPO_Back {speed = 0.2855783;};
        class SLPO_BackLeft_126: SLPO_BackLeft {speed = 0.2855784;};
        class SLPO_Left_126: SLPO_Left {speed = 0.3856950;};
        class SLPO_ForwardLeft_126: SLPO_ForwardLeft {speed = 0.2463586;};
        class SLPO_Forward_150: SLPO_Forward {speed = 0.2658358;};
        class SLPO_ForwardRight_150: SLPO_ForwardRight {speed = 0.2932840;};
        class SLPO_Right_150: SLPO_Right {speed = 0.4612003;};
        class SLPO_BackRight_150: SLPO_BackRight {speed = 0.3399743;};
        class SLPO_Back_150: SLPO_Back {speed = 0.3399742;};
        class SLPO_BackLeft_150: SLPO_BackLeft {speed = 0.3399743;};
        class SLPO_Left_150: SLPO_Left {speed = 0.4591607;};
        class SLPO_ForwardLeft_150: SLPO_ForwardLeft {speed = 0.2932840;};
        class SLPO_Forward_178: SLPO_Forward {speed = 0.3154585;};
        class SLPO_ForwardRight_178: SLPO_ForwardRight {speed = 0.3480304;};
        class SLPO_Right_178: SLPO_Right {speed = 0.5472910;};
        class SLPO_BackRight_178: SLPO_BackRight {speed = 0.4034361;};
        class SLPO_Back_178: SLPO_Back {speed = 0.4034360;};
        class SLPO_BackLeft_178: SLPO_BackLeft {speed = 0.4034361;};
        class SLPO_Left_178: SLPO_Left {speed = 0.5448707;};
        class SLPO_ForwardLeft_178: SLPO_ForwardLeft {speed = 0.3480304;};
        class SLPO_Brace: AmovPercMstpSnonWnonDnon {
            file = "\x\slpo\addons\core\art\brace.rtm";
            actions = "SLPO_BraceActions";
            speed = 0.55;
            looped = 1;
            useIdles = 0;
            canPullTrigger = 0;
            enableBinocular = 0;
            enableMissile = 0;
            disableWeapons = 1;
            disableWeaponsLong = 1;
            showWeapon = 0;
            showHandGun = 0;
            leftHandIKBeg = 0;
            leftHandIKEnd = 0;
            leftHandIKCurve[] = {0};
            rightHandIKCurve[] = {0};
            canBlendStep = 0;
            enableDirectControl = 1;
            interpolateTo[] = {};
            connectTo[] = {};
            interpolateFrom[] = {};
            connectFrom[] = {};
        };
        class SLPO_Rise: SLPO_Brace {
            file = "\x\slpo\addons\core\art\rise.rtm";
            speed = 2.42;
            looped = 0;
        };
        class SLPO_Hook: SLPO_Brace {
            file = "\x\slpo\addons\core\art\hook.rtm";
            speed = 1.22;
            looped = 0;
        };
        class SLPO_Exit: SLPO_Brace {
            file = "\x\slpo\addons\core\art\exit.rtm";
            speed = 1.7;
            looped = 0;
        };
    };
};
