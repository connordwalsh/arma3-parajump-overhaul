# Compatibility and equipment

## Load order

| Component | Required | Reference installation |
|---|---|---|
| Arma 3 | Yes | 2.22.154089 |
| [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997) | Yes | 3.20.0.261124, settings, keybinding, XEH and per-frame handlers |
| [USAF Main](https://steamcommunity.com/sharedfiles/filedetails/?id=2397360831) and [Utility](https://steamcommunity.com/sharedfiles/filedetails/?id=2397376046) | Yes | 1.0.6.2, passenger C-130J |
| [ACE](https://steamcommunity.com/sharedfiles/filedetails/?id=463939057) | Optional | 3.21.4.117. Required for the tested chest integrations. |
| [BackpackOnChest](https://steamcommunity.com/sharedfiles/filedetails/?id=820924072) **or** [Redux](https://steamcommunity.com/sharedfiles/filedetails/?id=2372036642) | Optional | Original 1.2 or Redux 2.4.0.0. Load one. |
| [JH Parachutes](https://steamcommunity.com/sharedfiles/filedetails/?id=2805087811) | Optional | Native main mappings below. No ACE requirement for the tested T-11 path. |
| @staticline | Yes | Load last for this comparison. |

Use the same selection on the server, clients and headless peers. The above versions describe the reference configuration. Recheck actual class providers after updates.

## Mains

| Main | Worn backpack | Expected canopy |
|---|---|---|
| Vanilla | `B_Parachute` | `Steerable_Parachute_F` |
| T-11 | `J_e_J_backpack_t11` | `J_e_J_parachute_t11` |
| T-10 Olive | `J_e_J_backpack_t10_Old` | `J_e_J_parachute_t10_old` |
| T-10 Modern | `J_e_J_backpack_t10_35` | `J_e_J_parachute_t10_35` |
| MC6 | `J_e_J_backpack_mc6` | `J_e_J_parachute_mc6` |
| Intruder | `J_e_J_backpack_intruder` | `J_e_J_parachute_intruder` |
| Intruder Blue AFF | `J_e_J_backpack_intruder_Blue_AFF` | `J_e_J_parachute_intruder_blue` |

[Discovery](../source/addons/core/functions/fn_mains.sqf) checks `J_e_J_parachute_T10` and `J_e_J_Anims`, public backpack scope, inheritance, simulation, exact canopy mapping and both class providers at mission start. Vanilla stays available with JH present or absent. A changed JH mapping requires review. A supported class in the registry does not prove a particular player still has that object equipped.

Leave `SLPO_packs` blank for the listed mains. For additional tested native equipment, separate exact class names with commas, spaces or semicolons. The [validator](../source/addons/core/functions/fn_usable.sqf) still checks the physical bag, backpack flag, simulation and canopy inheritance. A listed reserve or failed known JH mapping cannot be promoted through the text field. Independently scripted deployment systems need a separate race test.

## Chest and medical integrations

Move the kitbag to the chest using the provider's action before equipping a back main. The drill detects `bocr_main` or `zade_boc`. Its Original load omits binoculars because the older inventory path had a problem with that item. Redux includes them. The local visual correction checks the provider's chest container function and preserves the actual inventory. Check pouch visibility and contents again after landing.

ACE unconsciousness affects cabin eligibility. Reserve mappings use `ace_reserveParachute`. A player may retain an `ACE_ReserveParachute` where an AI has no bag after landing. Neither result supplies a fresh main. The native Arma wheel remains the interaction surface. Test medical, voice, custom loadout and competing weapon or parachute scripts with the unit's actual preset.

## Passenger intercom

The server can enable **Carry passenger intercom** in CBA Addon Options before anyone stands. Leave this experiment off during ordinary operations until both directions of speech have been checked. Use one radio system across the group.

| Environment | What to expect |
|---|---|
| No radio mod | No voice adapter runs. Coordinate with the unit’s usual voice method. |
| [ACRE2](https://acre2.idi-systems.com/wiki/frameworks/vehicle-intercom) 2.15.0.1066 | A live cargo position supplies its own connected, unrestricted station settings. Limited slots and disconnected networks are excluded. The temporary station has no master privileges. It follows the aircraft’s passenger list locally. |
| [TFAR beta](https://github.com/michail-nikolaev/task-force-arma-3-radio) 1.-1.0.341 | A standard aircraft ID and the individual passenger’s current intercom channel carry over. External intercom overrides and custom shared aircraft identities are excluded. |
| Both providers, legacy TFAR or another version | No combined adapter. Check the native provider independently before field use. |

Install each provider and its required voice components separately through the provider’s own instructions. SLPO does not distribute these components. Radio presets, personal audio levels and TeamSpeak settings stay under user control. Internal provider data can change with updates. In particular, ACRE2 can report a missing previous station while the engine changes vehicles. Report the transition and versions without including anyone’s voice or private call details.

[Installation](Build.md) · [Regression tests](Testing.md) · [Credits and terms](../RIGHTS.md)


## Check passenger opt-out

Two local graphical clients on a signed dedicated server kept a deliberate ACRE2 disconnect across standing, hooking and reseating. Limiting the second network left neither available to the disconnected jumper. A TFAR client initially lost a choice made while standing during the native return. The current code carries that choice only for the same passenger and original aircraft. Both scripted clients retained the disconnect in a repeat. A new native setting takes precedence if the server changed it. Radio interoperability remains experimental pending live speech and interrupted-flight checks.

A jumpmaster or mission maker should treat the passenger’s original seat as the limit of the connection. If a connected ACRE2 network there becomes limited or unavailable, the bridge drops that network. Other eligible networks can stay connected. If the mission disconnects a TFAR slot, the carried slot follows it. A conflicting identity ends the temporary link. Turning the option off and back on in the air cannot silently restore the temporary link. To start a new connection, use a native seat on the ground, confirm the desired channels and stand again.

## Main appearance while standing

On the tested aircraft the cargo position can suppress a worn backpack even when Arma reports the correct item. The standing system locally displays the installed model of a recognized main. Vanilla and Intruder use one fit, T-11 and MC6 another, and T-10 variants their own webbing position. Other configured mains still require a separate visual check. Unusual uniforms and third-party attachments can clip.

A displayed model cannot supply a missing pack or open a second canopy. The underlying main must remain equipped. Chest-mounted equipment stays under its own provider's control. A native seated observer can still lose the whole standing jumper. Check that separately from a visible jumper missing their pack.

The personal check uses a single left-hand path. Different vests, slings or bulky chest bags can partly cover the glove. Use **Equipment movements** to hide this effect locally. A personal check never opens a chest container or changes its contents.

Backpack on Chest and Backpack on Chest Redux can keep a hidden container while a passenger is in cargo. A Redux peer can also report the last position of a detached container while it is in storage. In both cases SLPO can draw the bag without changing the stored object or its contents. A visible bag near the wearer takes precedence. Test each provider separately. Check the actual load after the jump and report any overlap with the uniform, reserve or harness.
