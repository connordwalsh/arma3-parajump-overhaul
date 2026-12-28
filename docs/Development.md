# How the cabin works

The [HEMTT project](../source/.hemtt/project.toml) packs a single core at `x\slpo\addons\core`. [CfgPatches and CfgFunctions](../source/addons/core/config.cpp) register the provider, functions and initialization hooks. Find each function below under [functions](../source/addons/core/functions). The scenario has its own loadout and AI logic in [init.sqf](../missions/SLPO_Drill.Altis/init.sqf).

```text
wheel / key → allowed → send → request → ordered server queue → handle
                                                              ↓
   owner ← trip, board and pose snapshots ← publish / server → observer
     ↓                                                            ↓
transfer, motion, transition                                pivot and pose
     ↓
separation → valid physical main → one local timed action
```

## Roles and authority

- **Server.** `fn_request` is the only remote entry. It validates the sender against ownership, the supported plane and operation, finite movement values and queue bounds. `fn_handle` checks the ticket and the current physical conditions. A movement-only queue can drain each frame. The main server pass runs nominally every 50 ms. Listen hosts also have a local interface.
- **Aircraft.** `SLPO_board` contains roles, lamps, votes, revision, mode, busy flags and tracked occupants. Side 0 is port, 1 starboard. `fn_signal` is the pure light transition. Reservations and transition deadlines belong to the server. A green lamp does not send jump commands.
- **Passenger.** `SLPO_trip` is a snapshot, distinct from the private server row. Its fields are aircraft, stage, position, heading, hook, main class, ticket, seat, side, delay, physical backpack, support references and role index. A discrete change issues a new ticket. `SLPO_pose` carries movement for that ticket. Read the current snapshots after a late join. Never replay a log of past actions.
- **Owner.** `fn_owner` advances the local state, including equipment checks, transition timers and animation. `fn_controls` refreshes the wheel. `fn_present`, `fn_render` and `fn_chest` manage local presentation. `fn_observe` handles other occupants. A headless client can sample transforms but has no player camera.

| Stage | State | Permitted next steps |
|---|---|---|
| 0 | Native seat or no active trip | Stand when the entry space is available |
| 1 | Standing | Move, hook, claim, relinquish, operate, brace, jump or request an unhooked return |
| 2 | Braced | Signal, come inside or commit to the master's exit |
| 3 | Exit committed | Complete physical clearance and release or abort if invalid |
| 4 | Returning | Confirm native cargo or recover the interrupted transfer |

## Relative motion and animation

The aircraft moves many metres during a few network frames. Normal on-foot simulation lost contact with the deck in a moving control flight. `fn_profile` defines local metres with X right, Y forward and Z up. Deck height is 1.293. Doors run through Y −2.19. The waiting points are at X ±0.70, Y −1.76 and master stations at X ±1.07, Y −2.99.

The attachment chain is aircraft → root → tip → swivel → `SLPO_CabinPlace`. The snapshot array stores root, tip, place, swivel in that order. The passenger rides the original [cargo proxy](../source/addons/core/place.hpp). `fn_pivot` moves the support. `fn_motion` projects the view or body axes. `fn_advance` normalizes input, reduces pace for load, applies `fn_constrain`, chooses the step and sends movement at a nominal 50 ms cadence in the MVP. Check final placement independently of station eligibility.

Ordinary standing yaw is 180°. A master faces 0°. `fn_turn` chooses the mirrored arc and smooths it over 0.68 seconds. Ticket changes that preserve the role must preserve a turn in progress. The observer supplies a missed step once and initializes settled joins in place. [Move definitions](../source/addons/core/moves.hpp) combine native steps and the project's rise, hookup, brace and exit RTMs.

## Release and recovery

`fn_transition` moves toward the selected door. The ordinary exit turns through 0.63 s, a braced departure takes 0.39 s. At clearance the owner leaves the support, positions the actor outside and adds approximately 4.1 m/s outward and 1.9 m/s downward to aircraft velocity. Measure world simulation and visual transforms separately.

`fn_mains` discovers native mappings. `fn_usable` checks worn equipment. The owner captures life, ticket, pack object, class and delay. A valid hooked separation arms a single timer. The owner consumes it before invoking Arma's OpenParachute action. The provider supplies the canopy. Observe actual wing entry independently. `fn_publish` retires obsolete supports and `fn_server` waits for vacancy and locality. `fn_recover` handles stranded occupants. Check the [open issues](Testing.md) before relying on an interruption path.

## Extending the project

For a new pack verify both providers, backpack simulation, actual wing and reserve exclusions. Test with the dependency absent. For a new aircraft define measured seats, entry points, constraints, door sources, cable height and clearance in a separate profile. Test against the existing aircraft and a negative control. Expanding the class predicate alone is unsafe. For a network change trace the request, server row, snapshots, owner, observer, cleanup and mission consumers together. Preserve all unrelated player preferences and test on an unmodified packed build.
