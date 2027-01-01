// A cargo position parented to the real aircraft. No driver, gear, weapons or wheels.
class CfgVehicles {
    class Car;
    class SLPO_CabinPlace: Car {
        scope = 1;
        scopeCurator = 0;
        displayName = "Static Line";
        model = "\x\slpo\addons\core\art\slpo_place.p3d";
        simulation = "car";
        // TFAR reads its capability from the actual vehicle. A separate
        // support receives the aircraft identity only after an eligible stand.
        TFAR_hasIntercom = 1;
        TFAR_defaultIntercomSlot = -1;
        hasDriver = 0;
        hasGunner = 0;
        hasCommander = 0;
        transportSoldier = 1;
        cargoAction[] = {"passenger_quadbike"};
        cargoProxyIndexes[] = {1};
        cargoIsCoDriver[] = {0};
        cargoCanEject = 0;
        getInRadius = 0;
        getInAction = "GetInLow";
        getOutAction = "GetOutLow";
        memoryPointsGetInCargo = "pos cargo";
        memoryPointsGetInCargoDir = "pos cargo dir";
        hideUnitInfo = 1;
        vehicleClass = "Static";
        typicalCargo[] = {};
        crew = "";
        side = 3;
        icon = "";
        mapSize = 0;
        transportMaxWeapons = 0;
        transportMaxMagazines = 0;
        transportMaxBackpacks = 0;
        maximumLoad = 0;
        armor = 1;
        fuelCapacity = 0;
        cost = 0;
        accuracy = 0;
        class ViewCargo {
            initAngleX = 0;
            minAngleX = -85;
            maxAngleX = 85;
            initAngleY = 0;
            minAngleY = -179;
            maxAngleY = 179;
            initFov = 0.75;
            // Airspeed changes neither the passenger's focal length nor the
            // distance to the opposite bench. Leave manual zoom available.
            speedZoomMaxFOV = 0.75;
            minFov = 0.375;
            maxFov = 1.1;
        };
        class Turrets {};
        class TransportWeapons {};
        class TransportMagazines {};
        class TransportItems {};
        class TransportBackpacks {};
    };
};
