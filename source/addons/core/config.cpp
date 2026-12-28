class CfgPatches {
    class SLPO_Core {
        name = "Static-Line Parajumping Overhaul";
        author = "Static-Line project";
        versionStr = "0.5.0.0";
        versionAr[] = {0,5,0,0};
        slpoBuild = "SLPO-MVP-0.5.0";
        requiredVersion = 2.22;
        requiredAddons[] = {"A3_Functions_F","A3_Anims_F_Config_Sdr","A3_Weapons_F_Ammoboxes","cba_settings","cba_keybinding","cba_xeh","USAF_C130J","USAF_C130J_C"};
        units[] = {};
        weapons[] = {};
    };
};
#include "moves.hpp"
#include "place.hpp"
class CfgFunctions {
    class SLPO {
        class Operations {
            file = "\x\slpo\addons\core\functions";
            class profile {};
            class settings {};
            class init {postInit = 1;};
            class supported {};
            class seat {};
            class mains {};
            class usable {};
            class signal {};
            class phase {};
            class constrain {};
            class allowed {};
            class send {};
            class request {};
            class publish {};
            class handle {};
            class server {};
            class owner {};
            class transition {};
            class turn {};
            class transfer {};
            class motion {};
            class controls {};
            class present {};
            class render {};
            class clear {};
            class recover {};
            class advance {};
            class plane {};
            class pivot {};
            class observe {};
            class chest {};
        };
    };
};
class Extended_PreInit_EventHandlers {
    class SLPO_Core {
        init = "call SLPO_fnc_settings";
    };
};
