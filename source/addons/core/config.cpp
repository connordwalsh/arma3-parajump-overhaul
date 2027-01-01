class CfgPatches {
    class SLPO_Core {
        name = "Static-Line Parajumping Overhaul";
        author = "Static-Line project";
        versionStr = "0.6.0.0";
        versionAr[] = {0,6,0,0};
        slpoBuild = "SLPO-0.6.0-work";
        requiredVersion = 2.22;
        requiredAddons[] = {"A3_Functions_F","A3_Anims_F_Config_Sdr","A3_Weapons_F_Ammoboxes","cba_settings","cba_keybinding","cba_xeh","USAF_C130J","USAF_C130J_C"};
        units[] = {};
        weapons[] = {};
    };
};
#include "moves.hpp"
#include "place.hpp"

// Static inspection result. No input, selectable rows or inventory access.
// Its own named layer leaves mission hints and radio notices alone.
class RscTitles {
    class SLPO_Inspection {
        idd = -1;
        duration = 5;
        fadeIn = 0;
        fadeOut = 0;
        movingEnable = 0;
        onLoad = "uiNamespace setVariable ['SLPO_inspectionHint',_this # 0]";
        onUnload = "if ((_this # 0) isEqualTo (uiNamespace getVariable ['SLPO_inspectionHint',displayNull])) then {uiNamespace setVariable ['SLPO_inspectionHint',nil]}";
        class controls {
            class Summary {
                idc = 100;
                type = 0;
                style = 528;
                x = 0;
                y = 0;
                w = 0;
                h = 0;
                text = "";
                font = "RobotoCondensed";
                sizeEx = "0.024 * safeZoneH";
                shadow = 1;
                lineSpacing = 1;
                colorText[] = {1,1,1,1};
                colorBackground[] = {0.03,0.04,0.035,0.84};
            };
        };
    };
    class SLPO_Notice: SLPO_Inspection {
        duration = 3.5;
        onLoad = "uiNamespace setVariable ['SLPO_noticeHint',_this # 0]";
        onUnload = "if ((_this # 0) isEqualTo (uiNamespace getVariable ['SLPO_noticeHint',displayNull])) then {uiNamespace setVariable ['SLPO_noticeHint',nil]}";
    };
};
class CfgFunctions {
    class SLPO {
        class Operations {
            file = "\x\slpo\addons\core\functions";
            class profile {};
            class settings {};
            class intercom {};
            class listen {};
            class peer {};
            class inspect {};
            class reason {};
            class notice {};
            class gesture {};
            class evaluate {};
            class cabinAudio {};
            class init {postInit = 1;};
            class supported {};
            class seat {};
            class vacant {};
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
            class life {};
            class transition {};
            class exitArc {};
            class turn {};
            class transfer {};
            class seatLink {};
            class motion {};
            class controls {};
            class present {};
            class render {};
            class clear {};
            class recover {};
            class advance {};
            class gait {};
            class depart {};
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
