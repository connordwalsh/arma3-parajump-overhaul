# Development history

## Unreleased · 0.6.0-work

- At the aft end of a short static line, pushing directly against the line now stops the jumper. Walking along the limit no longer adds a sideways step. The default working length and the existing station and exit rules stay the same.

- The default wheel now keeps voice-led operations simple. Optional drills group checks, hand signals, safety assistance and readiness. All four start off. Existing server preferences still apply.
- Use the aircraft's own left and right door actions at the frame. The training flight names the appropriate door. SLPO offers its matching action only as a fallback.
- Continuous body turning and body-relative walking move to the second phase. The historical plan remains available.

- **Check my main and line** now includes a short left-handed pull at the shoulder when standing still. Each player can hide the movement in Presentation. The inspection result stays on the inspecting player’s screen.

- A stationary jumpmaster gives a visible nod to observers when reporting the stick ready. A hand signal can take over immediately. Joining a crew with an existing ready mark does not trigger a new gesture.

- Standing no longer widens the default first-person view with aircraft speed. Normal manual zoom limits are unchanged. Native seats can still hide people in the aisle.

- Blocked actions, safety offers and the other stick’s readiness now use a brief HUD notice. Mission hints and requested inspection results remain separate. Changing the equipment or ending a role clears outdated information.

- The optional intercom bridge checks the original passenger position while standing. A withdrawn ACRE2 network or TFAR slot can no longer linger through a change of policy. Disabling the option removes carried access.

- A remote passenger now waits for the server to confirm the seat is still free after leaving the standing support. If another passenger has boarded, the return can cancel before Arma picks another seat. **Avoid airborne reseating.** A large camera jump during the handoff and late external boarding remain release concerns.

- Requested equipment and door checks have a short, read-only display of their own. A mission hint can arrive without replacing the report. Changing the checked equipment or starting another inspection clears the old result.

- A remote jumper stays on the standing support during both checks for a free seat. If a passenger has taken that seat, the jumper can remain in place without starting a seat change. An external boarding request can still race the native transfer. **Avoid returning to a seat in flight.**

- The server can now match a return confirmation that arrives before the passenger’s vehicle updates. A cancelled return blends back to standing without restarting an idle pose that is already playing. A competing native seat request can still put a jumper in the wrong seat. **Avoid returning to a seat in flight.**

- The yellow static line now bends through pieces of equal length. It keeps a more consistent width through the fold when walking or changing the webbing detail setting. Cable reach, hooking, release and deployment rules are unchanged.

- Older scripted movement calls that pass a numeric heading no longer interrupt the automatic-jump check. These calls can move a jumper but cannot supply consent for automatic departure.

- Ordinary jumpers and jumpmasters now pitch into freefall as they leave. A jump from the lean begins later in the step, keeping the shorter departure time. The initial downward step through the floor has been removed. The seated observer can still see a delayed correction.

- Both jumpmasters now brace with the broad part of the gloves facing the frame. The stance, positions of the waiting jumpers and door controls stay the same.

- The departing player's view now uses the same clearance checks whether the aircraft runs on that player's machine or another computer. This includes an AI flight in single-player. The first-person change in height and the delayed motion seen by a passenger remain under investigation.

- Equipment checks now report an empty back. They distinguish a missing main from an unsupported pack without identifying unrelated gear. Adding, removing or replacing a pack during a check still cancels it.

- An optional safety assistant’s offer now applies only to the jumper, main and side selected when help was requested. Changing packs, even for another of the same type, requires a new offer. Use matching builds on the server and all clients.

- The stride now follows partial movement and sliding along a bench. This changes the walking animation on the player and observers. It leaves speed limits, turning and stopping positions alone. Use matching server and client builds.

- An inspection now stops when its subject leaves reach, a different jumper becomes nearest, the relevant role or trip changes, or the equipment being checked is replaced. A cancelled attempt cannot complete a newer check.

- The Altis drill now keeps detailed RPT diagnostics off by default. Choosing Off also skips loadout snapshots and HUD logging. The instructor sheet remains an independent server option.
- Training reviews show three attempts per page, short main names, mismatched canopies and separate timings for spacing and canopy observation.

- A hooked exit now checks the original pack before showing **Jump** and before requesting an automatic departure. Swapping to another pack of the same type also cancels the connection. The server retains its final check.
- Added brief explanations for an occupied station, the wrong cable, a second hookup, a blocked lean, closing while leaning, a pending jump interval and a return to the aisle after a cancelled seat transfer.

- Enlarged the two door lights and separated the lenses. The upper lens means stop and the lower lens means go. The old lens is hidden when a signal changes. Each light now illuminates the area around its active lens. No change to release rules.

- Fixed missing chest kit when a provider stores its container in cargo. With Redux, another client could see an empty harness even when the wearer saw the bag. SLPO now checks both the drawn and simulated position before supplying a local display. The provider keeps the real loadout throughout the jump.
- Restored the appearance of supported worn mains in the standing system. The display uses the installed model. Gear identity and deployment still come from the actual backpack.
- Added local controls for the connection and release animation, snap and footstep sounds, and door-dependent wind. These effects do not transmit on voice channels.
- Cached the shape of resting webbing in aircraft coordinates. A moving snap follows actual travel with a short delay. Reduced repeat work for settled observers.

- Added an [opt-in training review](docs/Missions.md#review-a-training-flight) for the pilot and assigned jumpmaster slots. It tracks exit order, door intervals, main changes, interrupted commitments and observed canopies.
- Kept a TFAR disconnect made while standing through a return to the same aircraft. Voice support remains experimental.

- Added voluntary stick readiness, seven hand signals, short door and equipment checks, optional safety assistance and contextual feedback. Voice remains primary.
- Added an optional passenger intercom experiment for ACRE2 and TFAR beta. It starts disabled. See the [provider limits and test](docs/Compatibility.md#passenger-intercom).
- Updated the Altis briefing to explain each green-light policy. Corrected the settings list order in the language table.
- The current branch tracks work by commit. Use a numbered beta when a distinct playable candidate needs prerelease feedback. A qualified compatible fix can ship as a patch. A validated feature set such as automatic exits warrants one minor release. Stable increments carry a tag, a GitHub Release, eligibility notes, upgrade instructions and integrity information. The original v0.5.0 tag stays fixed.

Airborne reseating, remote movement, freefall presentation, forced replacement and interrupted actions remain under test. Keep the server and all clients on one build.

## 0.5.1-dev.21 · green-light departures

Ordinary hooked jumpers can walk into an open green door. The default requires a fresh step from a waiting jumper. Immediate and manual modes, a per-door spacing option and red on closure are shared settings. Jumpmasters retain manual control. Stable v0.5.0 is unchanged.

## 0.5.1-dev.20 · stride and door stance

Adjusted eight unarmed walking cycles for the configured speed and carried load. Rebuilt the braced pose with both feet set back from the sill, a lower centre of mass and closer hand targets. Jump timing, station anchors, the first jumper’s waiting point and personal controls are unchanged. Visual and multiplayer acceptance remain open.

## 0.5.1-dev.19 · cabin animation preview

- Drive the observer's walking animation from accepted cabin displacement. A moving passenger previously remained in the idle pose on a second graphical client.
- Use Arma's four diagonal walking cycles alongside forward, backward and side steps. Preserve the native movement bindings, cable limits, deck speed and turn timing.
- Document a separate first-person issue affecting the view from native cargo seats. No replacement camera, new dependency, key or server setting. Restart all peers on matching builds. Keep the airborne return warning.

## 0.5.1-dev.18 · reliability preview

- Protect another passenger’s pending cargo place during recovery. Prefer the original bench if it is available. Ordinary returns still require walking within range.
- Release the station and retain the occupied support if no passenger seat is free. Resume on the current authority when a place opens.
- Cover either order of native cargo release and the exit event. This corrects an interrupted transfer in the full-cabin test from dev.16 and a frame without support in dev.17.
- Keep the warning for last-moment external seat changes. No new dependencies, controls, settings or save migration. Use a fresh mission when upgrading. [Rebuild the previous version](docs/Build.md) to roll back.

## 0.5.1-dev.15 · development preview

- Split the existing seat wait around server confirmation so that a late revocation can reach the passenger before native entry. The airborne reseating warning remains.
- Dev.14 rejected stale ownership on the fast movement path and kept the old support through the final parent change.
- Dev.13 recovered playable AI takeovers, rejected expired seat offers and checked the visible step before leaving the aircraft.
- Dev.12 eliminated repeated indexed entry requests and matched the observer's exit arc to the jumper.
- Dev.11 retained abandoned supports during recovery on the new machine that controls the unit.
- Dev.10 introduced ticket-specific cargo confirmation, including a check for occupied or locked destinations.

The permanent baseline remains **v0.5.0**. [Read the evidence and limitations](docs/Testing.md#reliability-preview).

## 0.5.1-dev.9 · seat confirmation

- Keep the passenger linked for another 180 ms after receiving a positive vacancy response. The server watches the selected cargo index for up to 320 ms and can withdraw its offer. Other seats remain available.
- Reproduce the late contest from the previous preview. In a controlled repeat, the original occupant kept the contested seat and the returning jumper reached a different, deliberately selected seat after resuming their station.
- Preserve the warning. An external script can still take the seat during a native request. The owner still checks the actual seat on arrival.

## 0.5.1-dev.8 · reliability preview

- Keep the actor on a temporary physical link while the engine changes native parents. Recheck occupancy on the server and verify the final index. Recover an interrupted seat change without transferring station authority to someone else.
- Allow closely spaced server frames to consume one interval of walking credit. Increase the active sample ceiling from 20 to 25 messages per second per moving owner. Idle checks retain their existing interval.
- Use the last rendered doorway when the physical clearance checks allow it. The native freefall view still lowers as the body rotates into freefall.
- Cancel the old owner's pending action when control changes. Keep the physical backpack check through deployment.
- Reproduce rapid replacement diagnostics with the addon absent. Preserve server integrity checks. See [test evidence and outstanding work](docs/Testing.md#reliability-preview).

No new dependency, animation, control, version tag or public license accompanies this preview.

## 0.5.0 · SLPO-MVP-0.5.0

Permanent reference for approved gameplay. Version and presentation metadata changed in the addon and Altis exercise. The gameplay scripts, animation definitions, mission logic and editable art match 0.1.0.10. The tag stays fixed. Corrections use subsequent versions. [Acceptance is incomplete](docs/Testing.md).

## 0.1.0.10 · historical restoration

Reinstated the earlier passenger view, fixed aft jumpers, mirrored jumpmaster steps and outward turn after commitment. Retained aisle, occupancy, ownership, stop and cleanup improvements made after the original station model. Removed experimental mouse steering and vehicle turning. Added automatic detection of six optional JH mains, training selection and observer recovery of a missed step or exit.

## Earlier development

- The initial airborne footing test lost the actor from a moving deck. A constrained native cargo support kept the character in the real aircraft frame.
- Native wheel and head movement replaced an experimental action list. Two independent stations, hook alignment and a player-driven approach followed.
- Experiments with free body turning and an alternate vehicle position changed how the cabin felt. The project restored the earlier handling while retaining independent fixes.
- Shared entry points, seat reservations and earlier movement publication reduced conflicts. Dedicated observer lag and cargo-transfer deaths remained reproducible.

The public history starts with a reviewed source snapshot. Earlier changes are summarized here to protect private test records. See the [roadmap](ROADMAP.md).
