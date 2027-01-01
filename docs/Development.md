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
- **Aircraft.** `SLPO_board` contains roles, lamps, votes, revision, mode, busy flags, tracked occupants, ordinary spacing flags and per-door green revisions. Side 0 is port, 1 starboard. `fn_signal` is the pure light transition. Reservations and transition deadlines belong to the server. A green lamp does not send jump commands.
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

The attachment chain is aircraft → root → tip → swivel → `SLPO_CabinPlace`. The snapshot array stores root, tip, place, swivel in that order. The passenger rides the original [cargo proxy](../source/addons/core/place.hpp). `fn_pivot` moves the support. `fn_motion` projects the view or body axes. `fn_advance` normalizes input, reduces pace for load, applies `fn_constrain`, chooses the step and sends movement at nominal intervals of 40 ms while walking, compared with 50 ms in the MVP. A stopped owner checks the final published position once after 300 ms. The server allows one interval of timing jitter within a sustained 35 ms budget. No predicted distance is added to a stop. Check final placement independently of station eligibility.

Ordinary standing yaw is 180°. A master faces 0°. `fn_turn` chooses the mirrored arc and smooths it over 0.68 seconds. Ticket changes that preserve the role must preserve a turn in progress. The observer supplies a missed step once and initializes settled joins in place. [Move definitions](../source/addons/core/moves.hpp) combine native steps and the project's rise, hookup, brace and exit RTMs.

### Walking on another machine

The [gait selector](../source/addons/core/functions/fn_gait.sqf) takes a starting point, an accepted destination and a body heading. It resolves the deck displacement into eight 45° sectors. The owner uses the position after cabin and cable limits. Each graphical witness uses two consecutive accepted poses with the same trip and heading. The first snapshot, a blocked input, a position correction and a role transfer cannot start a fresh walk.

The remote client maintains a step for up to 110 ms after the last accepted sample. This bridges publication gaps while the support follows its existing, unpredicted position. A turn takes precedence. Carrying cycle progress across direction changes reduces repeated starts. The [native move command](https://community.bistudio.com/wiki/switchMove) can be temporary on a remote man, so check the actual state during movement. Never start another turn for a settled join.

## Release and recovery

`fn_transition` moves toward the selected door. The ordinary exit turns through 0.63 s, a braced departure takes 0.39 s. The owner and passenger use the same [outward path](../source/addons/core/functions/fn_exitArc.sqf). A remote aircraft may finish its visible step after its simulated one. Within the existing 120 ms clearance window, the owner waits for the rendered foot to be within 2 cm of its outward target. The check ends before removal from cargo. At clearance the owner leaves the support, positions the actor outside and adds approximately 4.1 m/s outward and 1.9 m/s downward to aircraft velocity. Measure world simulation and visual transforms separately.

`fn_mains` discovers native mappings. `fn_usable` checks worn equipment. The owner captures life, ticket, pack object, class and delay. A valid hooked separation arms a single timer. The owner consumes it before invoking Arma's OpenParachute action. The provider supplies the canopy. Observe actual wing entry independently. `fn_publish` retires obsolete supports and `fn_server` waits for vacancy and locality. `fn_recover` handles stranded occupants. Check the [open issues](Testing.md) before relying on an interruption path.

## How to follow a return to cargo

1. Follow the native action through `fn_send`, `fn_request`, `fn_handle` and `fn_seat`. The server checks the role, current ticket, reach, hook and vacant cargo indices. Its stage 4 row reserves only one seat on this aircraft.
2. `fn_transition` brings the user back to the bench. The unit owner installs a short-lived [seat handoff](../source/addons/core/functions/fn_seatLink.sqf). The owner registers GetOutMan before leaving. If moveOut already cleared the parent, the owner makes the link immediately. Otherwise the event makes it. Both paths verify the same actor, ticket and support. GetInMan, death or loss of locality clears only this temporary link. No damage handler or immunity is used.
3. While a remote passenger has no cargo parent, the server offers the reserved index and watches it for up to 1.32 seconds. The owner waits 40 ms before requesting confirmation and 140 ms after the positive reply. The server rejects repeated or expired challenges. An intervening veto cancels the return. [Transfer](../source/addons/core/functions/fn_transfer.sqf) rechecks the index and submits at most one native request for that ticket. A server-local unit has no network wait. The server accepts `resumeStand` only on the original support. Arma can still choose a different seat if an external action races an in-flight request. The owner verifies the resulting index and attempts to recall only its own request.
4. [Life tracking](../source/addons/core/functions/fn_life.sqf) watches the active unit until its trip, collision grace and pending opening are over. Losing locality or the controlled body cancels local work. The authority recovers an abandoned passenger when locality allows. Disposable local data must never become a join-in-progress instruction.

[Seat selection](../source/addons/core/functions/fn_seat.sqf) has three uses. Two arguments read the actual native index. A cabin point requests a reachable open seat. The recovery form `[_unit,_aircraft,[],[],true] call SLPO_fnc_seat` can use an open seat outside walking range. The latter two exclude other pending returns in this aircraft. The server uses its current rows for a voluntary return. Recovery checks the replicated roster again before entry. A cargo lock or absent fullCrew entry makes a seat unavailable.

On a full aircraft, remove the trip and role as usual. The occupied carrier retains a recovery marker for this unit and aircraft only. The server retries eligible local AI at intervals of at least 0.45 s. Clients check for a compatible local owner. The marker never gives the unit a role, jump order or deployment timer. The distinction between an occupied support and an empty one matters for cleanup.

A local player can inherit a former AI's retired support after the trip has disappeared. Recovery requires the same occupant, exact support chain, matching aircraft, an unused cargo seat and no active trip, transfer or deployment. The server starts a single 2.1 second limit on an empty retired support. Once the server sees cargo entry, the remaining delay is capped at 550 ms so the client can receive its new parent. A reconnect never grants authority to use a prior owner's ticket.

## Why the first freefall frame differs from the physical exit

An aircraft can appear several metres behind the simulation even on the machine running the pilot. The owner's first-person and external views use the same physical release. While the player is still supported, the last drawn body origin must approach the outward endpoint within 2 cm or the existing 120 ms allowance must expire. At release the owner computes the door point in both frames. [Transition code](../source/addons/core/functions/fn_transition.sqf) permits the drawn point only behind the simulated point by at most 12 m, within 34 cm laterally and 65 cm vertically, with at least 2.47 m lateral distance from the centreline. It checks obstruction at three heights. A failed guard retains the simulated release. The chosen physical point can therefore be aft of the simulated doorway. This is a positional adjustment. The inherited velocity and opening delay are unchanged.

Compare the last attached camera to the first free camera, the body to the plane in both coordinate frames and the passenger view independently. A small forward step does not imply a smooth change in head height.

## Extending the project

For a new pack verify both providers, backpack simulation, actual wing and reserve exclusions. Test with the dependency absent. For a new aircraft define measured seats, entry points, constraints, door sources, cable height and clearance in a separate profile. Test against the existing aircraft and a negative control. Expanding the class predicate alone is unsafe. For a network change trace the request, server row, snapshots, owner, observer, cleanup and mission consumers together. Preserve all unrelated player preferences and test on an unmodified packed build.

## Stride and door stance

The configured pace is reduced by 24% of the engine load value, capped at a 27% reduction. The owner measures distance along the deck after cable and cabin limits, divides by the elapsed step time and caps the result at that loaded pace. Differences below 0.01 m/s near full pace count as normal travel. The direction comes from the same step. The owner and observer choose the nearest of nine nominal rates. A reversal carries the current cycle phase. Turning and medical animations keep their own rates.

The usual `move` request has three values for position and heading. A slower step adds one optional rate in m/s. The server checks the payload and validates travel as before. Only an accepted move reaching its requested position can pass a reduced rate to the observer in `SLPO_pose`. The value affects animation alone. The observer matches the current trip and uses the rate with that step, without estimating a stride from the time between packets. There is no additional event. Older servers reject the longer payload, so update the server and all participants together. Very short steps and speeds below the slowest cycle can still show imperfect foot placement.

The brace recipe in [motion.py](../authoring/motion.py) solves hips, knees and arms against the original doorway pivot. The ankle offset puts weight inboard of the raised sill. The rendered boot includes a toe beyond that ankle. Inspect the full mesh at floor level and repeat the check when changing uniforms or packs.

## Green-light departures

The owner tracks a movement edge on each hook ticket and signal revision. Entering the smaller automatic trigger while moving toward the opening is distinct from waiting inside. A waiting player can press toward the door even at a constraint. A new green does not reuse held input. The local intent expires quickly.

The ordered server queue validates the owner, active ticket, automatic mode, current green revision, role, hooked side, original main object, published position, attached support, open door, nearby occupants and spacing. The shared commit changes the ticket before another request can enter. The per-door spacing period starts at the ordinary jumper’s separation acknowledgement. Master departures still require physical clearance. Closing a door can apply the same red transition used for manual stops.

## Optional intercom adapter

The warm-up before a passenger leaves cargo is the last reliable place to read native permissions. `fn_intercom.sqf` uses the actual cargo index and vehicle identity. TFAR’s identity lives on the temporary support, keyed to the passenger. ACRE2’s copied seat has its own role and no master access. `fn_listen.sqf` maintains a local list of extra speaker positions for that listener’s aircraft. It removes only entries created for this purpose. A seat owner, live trip, physical attachment chain and current aircraft must agree.

No provider function is replaced. The version checks are deliberate because the ACRE2 station layout is internal. Recheck access, per-channel transmit and receive, termination, volume and push-to-talk against an updated provider before extending the allowlist. Confirm audible results with independent listeners.

## Crew interactions

The aircraft board keeps two advisory flags, a single optional safety role and a pending offer apart from consent and light state. The client asks to help a specific nearby jumper. The server independently finds the closest eligible participant on that line in simulation space. The `aid` request carries the target, their current ticket and the physical backpack object. The server rejects a mismatch with the current participant, ticket or main. The entry in `SLPO_board` at index 11 holds the helper, jumper, ticket, operation, expiry, revision, pack and cable side. Walking can change sides without issuing a new ticket. The server checks the matching pose and retires an offer if the pack or side changes.

The reply on the wheel refers to the displayed offer. A changed revision requires another choice. Acceptance still has to pass the regular hook or unhook checks. Both the packet and the board entry have changed shape, so update all peers together. Assistance remains optional and disabled by default.

[Inspection](../source/addons/core/functions/fn_inspect.sqf) is local. Each attempt binds the initiator, aircraft, both trip tickets, role and subject to a unique local number. The temporary CBA handler checks at 50 ms intervals during the 0.85 s action. It reuses the action eligibility rules and keeps the nearest person fixed. Kit checks remember whether a pack was present when the examination started. If there was one, the same physical object must still exist on that person. If the slot was empty, it must remain empty. This catches removal even if the saved object has since been deleted. A change of subject or replacement of the same class also cancels the result. Only a supported main is identified by display name. On completion the door report still uses live lights and door travel. After cancellation the retiring handler checks the attempt number before clearing anything, so an immediate retry survives. There is no extra inventory view or camera.

The native upper-body signal plays on its owner immediately. An ordinary request carries a fixed numeric index, with no client-supplied state name. The server checks the current standing station and samples one cue per accepted change. A graphical observer consumes a new cue only on the matching ticket, from a standing pose, within a short freshness window. The first snapshot seeds its history. No queued remote call replays a completed order.


## Instructor register

The addon never enrolls aircraft on its own. Only the server may call `SLPO_fnc_evaluate`. The Altis mission demonstrates how to start an opt-in sheet, poll it and share updates only with crew slots. The ordinary jump authority never consumes the review. For another training scenario use this sequence in server code with the CBA option enabled.

```sqf
[_air, "start"] call SLPO_fnc_evaluate;
// In a short server callback while training, roughly ten times a second
[_air, "poll"] call SLPO_fnc_evaluate;
private _update = [_air, "read", [], _lastRevision] call SLPO_fnc_evaluate;
// Once, at the end of training, then remove the callback
[_air, "stop"] call SLPO_fnc_evaluate;
```

Initialize `_lastRevision` to -1. An empty response means no change or no enrollment. A new response contains the revision and the bounded rows. Each row contains the trip ticket, name, zero-based side, hook state, pack, outcome, overall order, same-side gap, observed wing, delay and expected wing. Negative seconds mean unavailable. Outcome values 0 to 6 mean committed, separated, matching wing, unexpected wing, interrupted, changed main and unconfirmed, respectively. Main replacement before exit can be reported even without a later commitment. Rejected input without a trip produces no row.

The owner still schedules deployment from physical separation. This independent register measures from the acknowledgement on the server to the first observed canopy parent. A pending observation ends on replacement, loss of ownership, another trip, landing or four seconds beyond the configured delay. Keep names within the exercise. Send only changed rows or snapshots to explicitly assigned instructors and clear recipient state at the end of the session.

## Local equipment and airflow

[Equipment presentation](../source/addons/core/functions/fn_chest.sqf) uses a client-only simple object tied to the wearer, actual backpack and physical cargo support. A changed main, new parent, death or retired scene deletes that representation. The shoulder line, neck and pelvis supply the torso frame. The display carries neither inventory nor deployment authority. Compare the same pose on foot, in the aisle and in the lean before changing a fit.

[Webbing](../source/addons/core/functions/fn_render.sqf) uses the presented harness point when available. The snap follows measured fore-and-aft movement with bounded decay. Only a settled shape is cached. Reproject its coordinates into the rendered aircraft transform. Attaching those parts to the simulated aircraft instead produced metres of apparent drift at flying speed. Keep cable reach and server validation independent of local detail.

Each link of the yellow strap is one local simple object. Arma scales the length, width and thickness together. Sampling a bent curve at equal time steps once made the link at the turn much narrower than the section near the snap. [The cabin profile](../source/addons/core/functions/fn_profile.sqf) now pairs the outward and return bends. Every link has the same length. The two transverse components cancel and the longitudinal components add up to the distance from hook to riser. A short overlap covers the joins.

[The hardware generator](../authoring/hardware.py) sizes the cross section of each model for a nominal one-metre exposed length. A 19.05 mm strap at that length has the same nominal width with four, five or six pieces. Very short or taut runs can still vary as a whole. This is a visual approximation of the exposed webbing. The server checks the actual movement boundary separately.

[Cabin audio](../source/addons/core/functions/fn_cabinAudio.sqf) samples the local participant every tenth of a second. A new accepted connection or release of the same main can play a short impact. Actual travel in a walking state accumulates toward a footstep. Door travel, speed and distance shape the short airflow layer. Effects use the Arma effects mixer and local sliders. They do not replace provider speech, aircraft audio or game volume settings. Removing a passenger or closing the doors stops the wind instances after checking the sound paths.

A provider may keep a hidden, detached chest container or present a visible attached one. Keep these cases separate. Only restore visibility if this client hid the attached item. The provider owns the chest loadout throughout. At separation hide local representations before scheduling their deletion. Check the first free frame for visibility and the following frame for surviving objects.

When checking whether a chest container has a parent, use `isNull attachedTo _item`. Comparing its parent to `objNull` with an equality operator can give the wrong answer. In the parked-item control the parent passed `isNull` and also compared unequal to `objNull`, causing an immediate removal every time the display was created.


### Distinguish storage from attachment

Resolve each chest container through the active provider. Verify its class and identity. A hidden, detached object can represent stored equipment. On Redux, a remote observer can see the same detached object with its hidden flag clear and a stale position far from the player. Never assume all clients see a single storage coordinate. For that case require both simulation and rendering to place the object more than three metres from its wearer. Drop the local display if the visible original comes close or acquires a parent. Preserve the real container on every machine.

For gait checks, line up the original input time with observed cabin displacement and the last walking frame. An animation name can change before the observer sees the final step. Count fresh starts after the stop separately and keep the station target error independent of the station claim radius.

### Signal rendering

The server holds two signal states. A client creates one local two-lens fixture per door and one point light per fixture. The rendered state changes only when the corresponding board entry changes. The old mesh is hidden before deferred engine deletion. The new light source moves to the upper or lower opening. Neither illumination settings nor a missing display can grant permission to jump.

The model recipe uses 175 mm between lens centres. Keep the two states on the same origin. If you change the centres, update `SLPO_lensHeight` in `fn_profile.sqf` and recheck the spill from inside and outside. The support and the light have separate lifetimes. Check that both lights and housings disappear when the scene leaves range.

### Eligibility and equipment identity

The shared eligibility check reads the physical main captured on hookup. A public trip starts with the aircraft and stores the object at index 10. An authoritative row starts with the unit and keeps that object at 13. Index 10 in that row is a timestamp. Test both representations with a second object of the same class. The final server check at commitment, the separation check and the deployment timer remain independent safeguards. A disconnected manual jump is a different path.

The client explains a rejected explicit request using its latest snapshot. It does not wait for a message from the server, so a later change on the server can still cause a silent refusal. An owner restored to the standing support after a cancelled seat transfer receives a separate one-time hint. That hint cannot guarantee that a different seat was never entered.

### Fitting the braced pose

The [original motion generator](../authoring/motion.py) positions each wrist with a two-link arm solve. A single direction to the index finger leaves the roll of the palm undetermined. The brace now uses the direction along the middle finger and the span across the knuckles. Each side has its own signed basis. That keeps the wrists turned toward the jamb during the small breathing movement. The leg targets and ordinary exit are unchanged by this adjustment.

To adjust a new airframe, check the width and depth at hand height. Keep shoulder-to-elbow and elbow-to-wrist lengths fixed. Reject a reach that the solver has to shorten substantially or a pose that works at only one door. Use the [visual checks](Testing.md#check-the-jumpmasters-stance) before changing the approach lane.

### Matching the step to freefall

The [aircraft profile](../source/addons/core/functions/fn_profile.sqf) defines two exit times. An ordinary jumper travels for 0.63 s. A jumper already out at the jamb has 0.39 s. The exit clip runs at 1.7 cycles per second. Start each case at the larger of zero and `1 − duration × rate`. That skips the approach portion for the short path. Both the unit owner and an observer who saw the previous role use the same calculation. A late observer still skips any completed exit.

The [path](../source/addons/core/functions/fn_exitArc.sqf) starts at the deck, then lowers the support gradually by 25 cm. The [pose](../authoring/motion.py) draws the elbows in, lifts the trailing toes, then spreads the arms as the body pitches outward. The neck and head rotate less than the torso. Native seat release can insert a standing rifle pose. Switch to the native freefall state at full weight so that standing pose cannot pull the head back up for a frame.

The transition uses the animated character and the normal game camera. Aircraft velocity, lateral clearance checks, backpack identity and the separation-based deployment clock are unchanged. Check the phase of the last attached draw when changing either the animation or the two durations. Test the shorter path even when the ordinary exit looks smooth.

### Movement input compatibility

The [live input adapter](../source/addons/core/functions/fn_motion.sqf) calls [advance](../source/addons/core/functions/fn_advance.sqf) with the actor, trip, local controller state, tick time, elapsed time, forward and lateral axes, then a Boolean indicating whether input is blocked. Omission of the last argument means ordinary unblocked movement. Use the game controls for normal play.

Older fixtures passed a numeric heading at the end. The controller ignores that heading for travel. Only Boolean false, including the default, is eligible to feed automatic departure. Other values clear pending intent for that sample. The authority still makes the final decision. Do not use an old numeric argument to test intentional green-light exits.

### When a seat confirmation arrives first

The client can report `resumeStand` or `seated` before Arma tells the server which object now carries the passenger. While the player has no vehicle parent, [the request handler](../source/addons/core/functions/fn_handle.sqf) stores one confirmation on the current return. The record stays on the server. It carries the ticket and operation, with no new timer or client permission.

[The server](../source/addons/core/functions/fn_server.sqf) consumes that receipt when a parent arrives. It checks the actor, owner and ticket again through the same request handler. Standing requires the original passenger support and the same aircraft. Seated status requires the reserved cargo index. A mismatched parent cannot authorize completion. The normal expiry and interruption checks still apply.

For a cancellation, the existing transition starts from the last cabin position. If the same passenger is already playing the standing idle on that support, the owner leaves it playing. An actual change of pose still uses the normal animation path.

This handles message order. It cannot reserve an Arma cargo position against another script force-boarding a unit between the last vacancy check and the engine’s admission decision.

### Vacancy checks before leaving the standing support

For a remote return the server offers a specific cargo index and checks it again on the same ticket. Both checks take place with the original support still under the passenger. The server verifies that support belongs to the requested aircraft. The owner rechecks the index locally, including after the reply. A refusal during this step returns the passenger to standing without issuing a native exit or attaching a bridge. A change of parent during the challenge invalidates the request.

A positive response from the seated phase only allows the jumper to leave the support. During the temporary attachment the server must see the passenger leave native cargo, verify the same ticket and check the exact destination again. It sends the owner a single positive post-release receipt for that ticket while the seat is still empty. The owner can request native entry only while its temporary link is intact. A missing receipt reaches the original timeout, and a local or server occupancy change can still cancel the request. A foreign attachment belongs to its creator and ends this transfer.

Only a confirmed, still-vacant destination can start the usual native transfer. The last vacancy observation and Arma’s acceptance of a cargo position are separate events. A mission script can still change occupancy between them. Inspect actual seat indices on both machines through the whole operation. Keep the in-flight warning in effect.

### Inspection display lifetime

A completed local check uses a named, non-interactive Arma title layer. It leaves the shared hint channel available for other messages. The summary uses plain text so player names cannot supply formatting. The inspection callback rechecks the ticket, person, role, pack and current message while visible. It retires the result on invalidation, expiry or a new check. The title also has a bounded native lifetime. No additional network message or permanent input handler is needed.

### Passenger channel changes in flight

The opt-in listener checks the original seat, passenger and aircraft on its existing update cycle. ACRE2 grants can shrink. The temporary station clears a withdrawn occupant, connection and access flag together. A TFAR choice can pass back only while the support and original identity agree and the last known native selection is still current. The bridge removes its own override on loss of eligibility. It never replaces provider functions. Test provider updates separately because station structures can change.

### Short crew notices

`fn_notice.sqf` owns one named local title layer above the sight line. `fn_reason.sqf` can recompute the reason for a refusal without sending a message or repeating the action. During the existing menu refresh, a live notice expires when its actor, aircraft, parent, trip ticket or condition changes. Safety offers refer to the exact proposal. Readiness checks use the two current station occupants. The notice takes no input and sends no network calls. Inspection results and ordinary mission hints use separate layers.

### Keep the cabin scale stable

The single passenger support has its own `ViewCargo` in [place.hpp](../source/addons/core/place.hpp). Its speed-dependent field of view now ends at the same value as `initFov` (0.75). The manual range remains 0.375 to 1.10. This uses a [native view setting](https://dev.arma3.com/post/spotrep-00067) and requires no per-frame camera or velocity changes. Pilot controls, the aircraft config and native passenger seats are untouched. The aircraft can still render the interior in front of people outside its native seats. The third-person camera origin and the change to native freefall remain separate issues.

### Readiness and head movement

A native gesture on the player can shift the first-person eye while leaving a second cargo proxy stationary. The observer reconstructs the acknowledgement in [fn_observe.sqf](../source/addons/core/functions/fn_observe.sqf). It compares the current stick mark on the server board with its last value for the same role and ticket. A first snapshot, new trip or new station establishes a baseline. A change to ready can play `GestureYes` once on an idle proxy. The local player does not run the nod. The shared gesture option controls the effect.

The existing readiness mark remains authoritative. There is no extra remote request, vote or delayed replay. A hand signal can replace a nod immediately. Cancellation clears only an overlay the addon still recognizes. Check the arm, head and first-person camera separately when changing this path.

### Personal harness check

[The inspection](../source/addons/core/functions/fn_inspect.sqf) keeps its original 0.85 second validation period and local result. An idle wearer with a free gesture slot can start a separate, non-looping left-arm movement. The native mask leaves the head, weapon arm and legs available. The [original motion keys](../authoring/motion.py) bring the hand out around a chest bag and back to the left shoulder. The hand position is approximate and does not use a different grip for every vest.

The existing owner request path sends `checkMotion` with an attempt number and a start flag. The server checks the sender, aircraft, ticket, standing state and shared rule. The visual contains a fixed cue number, server time and attempt number on the current ticket. It carries no equipment report or inventory. A cancellation matches the attempt. It cannot retract an unrelated hand signal. A new ticket clears the cue.

A remote observer consumes each change once. The initial snapshot, a late packet, a disabled preference or a busy pose can skip it. Walking takes priority. Cancelling or losing the main can drop the arm before the check finishes. The report still depends on the same person, physical backpack, line and permission. Keep the original gesture option separate from the shared jumpmaster signals. Deploy the addon on all peers together.

A cancelled gesture needs a separate return path. Clearing to the generic empty gesture can take the wrist from shoulder to hip in one frame. [The gesture handler](../source/addons/core/functions/fn_gesture.sqf) samples the local left hand in model coordinates and selects a matching outgoing phase of the same motion. The wearer sends a manual cancellation immediately. A second player can see it later because the message goes through the server. Keep attempt identity and the age limit when adjusting the visual. The second client must never receive the personal report.

## Door action ownership

The USAF aircraft supplies the left and right jump-door controls. The aircraft profile caches each action's position and radius independently. At the station the addon compares the current deck point with the matching memory point in aircraft coordinates. A world-space test mixed frames at flight speed and made the duplicate fallback appear intermittently. Keep the server's role checks for addon requests. Read the physical door phase for lean, release and red-on-closure even when someone operates an aircraft action outside SLPO. Aircraft actions have their own permissions.

Optional drills are independent. The wheel registers only enabled groups, with the original label and priority index for each entry. A setting change removes obsolete handles even if the passenger remains on the same support.

## Movement at the cable end

[The shared constraint function](../source/addons/core/functions/fn_constrain.sqf) runs on both the owner and the server. The snap follows the jumper along the cable until it reaches an end stop. The height difference already consumes part of the working length. For a line of length L with a vertical distance h from the pack connection, the squared horizontal reach is L² − h².

When the proposed step would exceed that reach, project the original horizontal request back onto the circle about the stop. Scale both horizontal components together. Reapply the cabin bounds and keep the jumper on the connected side. A directly outward step then stays put, while a glancing step can still move along the arc. Solving only for the lateral component previously made some aft inputs move the jumper farther than the requested step.

Retain the collision and occupancy checks after the projection. Reapplying the same constraint to the accepted point must reproduce it. Test the short end of the shared slider as well as the default, where the aisle often limits motion first.

## Measuring a turn

Use the [ground and cabin comparison](Testing.md#compare-a-patrol-with-cabin-movement) before changing the movement system. Transform the body forward vector and the rendered view direction into the same aircraft frame. Project each onto the deck, then compare with the direction of actual travel. Skip the travel angle when stationary. Use the shortest signed angle across north.

Sample both sides of a role or line change. An unchanged body direction can coexist with a one-frame jump in the view. Measure the largest consecutive change during a held glance separately from the return to centre after release. Include a small turn immediately after release to catch dropped or doubled input. At separation, compare the picture with the aircraft's rendered position and measure collision clearance against simulation geometry.
