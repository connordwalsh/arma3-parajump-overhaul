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
