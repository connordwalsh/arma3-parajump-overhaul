# Testing and troubleshooting

Use a disposable test mission, clean profiles, matching providers and a separate server. Log the Git revision, hashes of both PBOs, difficulty, FPS, network conditions, roles and provider versions. Keep original logs and recordings private. Report a brief, redacted reproduction.

## Compare a patrol with cabin movement

**Phase Two test plan.** The current public build still sets facing by role. Record that behavior as the reference. The checks below describe the target for a movement candidate. Only a human playtest can establish how the mouse controls feel.

Use the same character, helmet, main, load, bindings, sensitivity, field of view, frame-rate cap and difficulty in both runs. Start on level ground. Pick an obvious line and two landmarks at right angles. Then use the aisle, a bench edge and a doorframe in the USAF Utility C-130J. Keep the jump lights red until the departure test. Do not use **Return to seat** in flight. Start another run from a seat if needed.

Use one jumper and a graphical witness. Try the witness in a seat and then standing where the boots are visible. If the seated view hides the jumper, record the visibility failure separately. Use a human pilot or the [AI training exercise](Missions.md). Repeat the multiplayer checks on a listen host and a dedicated server. Finish the straight flight before changing speed or banking.

| # | Do this | What to watch |
|---|---|---|
| 1 | Walk forward along the line and release. | Note the last moving frame, final foot placement and stopping point. |
| 2 | Back up and stop on the same line. | Feet should move backward and settle without a forward correction. |
| 3 | Step left, then right. | Look for the correct leading foot and sideways drift after release. |
| 4 | Walk all four diagonals. | Compare equal time at full input. The diagonal should cover the same distance as the straight walk. |
| 5 | Turn 90° at rest and press forward. | The new body heading should define the path. Check for a second turn on the next frame. |
| 6 | Turn 180° while walking. | The path should bend with the body. Check for a lurch or a reversal of input. |
| 7 | Make two complete turns each way. | Cross north slowly and quickly. Watch for a stop, jump or change in sensitivity. |
| 8 | Reverse forward and lateral movement several times. | Check footwork and timing on both screens. Hold against a cabin boundary and check for walking in place. |
| 9 | Look well above and below level at rest and in motion. | Compare the actual picture, useful vertical range and any helmet obstruction. |
| 10 | Hold free look and look 70° sideways while continuing forward. | Watch the original ground or deck line. Only the view should turn. |
| 11 | Release free look and immediately turn the mouse a little. | The first new movement should register exactly once, with no leftover sideways input. |
| 12 | Repeat with toggled free look, then with existing alternate bindings. | Check entry, exit and a change of view mode. Log head tracking separately when available. |
| 13 | Repeat turns and glances with a loaded chest bag. | Check both shoulders and steep views. Verify the contents after landing for each provider. |
| 14 | Hook on and walk to the line limit. | Try directly outward, then along the arc. Repeat the [short-line control](#working-length-at-the-aft-stop). |
| 15 | Face obliquely. Claim a station, glance sideways, give it up, unhook and reconnect the line. | Record the body and the horizon separately at each action, including the very first frame. |
| 16 | Enter the lean, look fore and aft and return inside. | Check the first jumper’s space, the view through the opening and restoration of the chosen standing direction. |
| 17 | Approach each door from an angle. Repeat a departure during a glance. | Check green eligibility, outward alignment, physical clearance, the first freefall view and one correct canopy. |
| 18 | Repeat the route through a speed change and gentle turns both ways. | Measure travel relative to the deck. Note the instant of any unwanted yaw or camera pull. |
| 19 | Join from another graphical client after a completed turn and again during movement. | Check the first visible pose, stride, stops, role and equipment. A completed turn must stay complete. |

For the green-light case use an ordinary hooked jumper. Arrive on red and keep the same input held while the light changes. In deliberate mode the jumper already waiting at the door must stay aboard. Release and take one fresh step toward the opening. A jumpmaster must remain in control of their own exit. Repeat in immediate and manual modes with both doorways clear.

### Record the disagreement

* Give each run a build, role, side, pack, provider, camera mode and network type. Include the input that triggered the first difference and whether a second player could see it.
* Compare positions at the same instant in aircraft coordinates. Keep the owner, graphical witness, headless peer and server separate. A headless transform provides no picture. Report peak separation, number and duration of excursions above 25 cm, and sample age. Check each settled stop against 7.5 cm.
* On a turn, record body direction, screen direction and direction of travel. A change from 359° to 1° is a 2° turn. Check the frames before, during and after the action. Compare jumps in camera direction against the body turning or staying still.
* At departure record clearance and vertical and forward camera movement separately. Time the opening from actual separation. Verify the canopy class, main, reserve and bag contents. Repeat the manual opening control.
* Record pass, fail, blocked, untested or inapplicable per check. Note which turns came from a person and which were scripted. Keep recordings and private identifiers out of public reports.

## Reliability preview

**0.6.0-work is an unreleased development snapshot.** The measured behavior below covers separate builds and local scripted clients. Keep the airborne reseating warning in place.

### Cabin visibility and stride

1. Use a passenger C-130J with one observer in cargo 37. Have a second person in bright clothing enter the cabin on foot, sit in 38, choose **Stand** and **Hook up**. Repeat on a provider-only aircraft without SLPO through the seating step. Compare the same fixed first-person view and a separate interior viewpoint.
2. Repeat in flight from 41, with 42 occupied, using the right door. With the doorway open, compare a person on the deck against a person beyond the opening. The wall and bench can cover people who should appear in front. A near person seen only through a window may look enormous. This also occurred on foot with the providers alone. See the [engine report](https://feedback.bistudio.com/T73659).
3. For a separate gait check, position a standing witness where they can actually see the jumper's boots. Walk in eight directions, reverse, stop, then press into a blocked edge. Repeat with a main, a loaded chest pack and an attached line. Compare both feet with the floor, including the first step after hooking and the last step at a stop. Join after a completed turn and verify the turn stays complete.
4. If recording diagnostics, separate owner input, accepted position, rendered feet and actual visibility. Record the aircraft-relative position and orientation of each subject every frame. Group by life and trip, then match on a common clock. A named animation or projected point alone cannot establish visibility or a convincing stride.

In the dev.19 dedicated loopback exercise, a graphical observer recorded a walking pose in 1,304 of 1,356 consecutive samples with more than 4 mm of rendered travel in the same trip. An earlier comparison recorded idle in all 1,335 such samples. Some movement still coincides with idle. The native forward cycle also covers ground faster than the loaded test subject. Verify cadence and visible foot placement independently.

The same flight matched 3,576 owner and graphical observer samples across both doors. The largest rendered separation was 16.21 cm. The largest settled stop error on that observer was 8.83 mm. A headless peer exceeded 25 cm in 47 of 3,579 matches, for up to 86 ms continuously. Separate simulation callbacks also showed large outliers. These results cover two scripted local clients, a headless client and a dedicated server. The seated depth defect and human network acceptance stay open.

### Recovery checks added in dev.18

1. Start two loaded jumpers in cargo 41 and 42. Stand both. Request 42 for the second jumper, then incapacitate the first while the second is in the seated-return phase. Watch **every** native index, even if the result looks right. The original failure gave the first jumper 42. In the corrected test they reached 41 and 42 respectively, without damage or pack loss.
2. In a disposable test mission, make all passenger places except 42 unavailable before the request. Confirm the first passenger remains on their own support with no active role and the second reaches 42. Reopen 41. Confirm the first passenger reaches it, keeps their medical state and has no old handler, attachment or support left. Check attachment on every frame that lacks a vehicle parent. The dev.18 server test had no unsupported sample.
3. Repeat with an ownership change after jump commitment. Hold every place unavailable for 5.5 s, then return authority and open 41. The signed headless test recovered to 41 with the same backpack and no stale support. This check covers an interrupted jump. It does not establish exclusivity against unrelated mission scripts.

### Earlier reference flights and outstanding checks

| Check | Result | Reproduction |
|---|---|---|
| Seat transfer | Ten healthy loaded cycles on the right with the T-11 and Redux. A separate replacement jumper returned on the left. | Stand, take a station, return to a bench unhooked, sit, check health, kit, exact index and ownership, then repeat. |
| Last-moment seat contention | **Failed.** The server saw seat 1 for 123 ms and the owner for 213 ms instead of 39, even though recall and a separate request for 41 succeeded. | In a private AI-piloted training flight, have a second passenger take 39 near the end of the final 140 ms. In the failing run the seat was occupied about 12 ms before native entry was requested. Record every cargo transition. |
| Earlier seat contention | No unwanted entry when 39 was taken about 155 ms after the initial offer or 30 ms after the final approval. | Keep the conflicting passenger seated. Check that the first jumper retains the station, resumes standing and deliberately requests another available seat. |
| Ownership and kit | Recovery passed on a retained headless peer. Death and loss of locality cancelled pending T-11 timers. | Interrupt during a return and after an armed release. Keep another jumper active. Inspect the original pack object, handlers, attachments and unrelated station. |
| Reconnection | Orderly departure and rejoin passed. Rapid forced replacement still needs investigation. | Compare orderly exit, forced close before server removal and a replacement started after confirmed removal. Repeat on vanilla and on the provider stack. Keep signature checking enabled. |
| Remote movement | Dev.15 recorded 3,610 matched graphical walking frames within 25 cm. Peak 21.85 cm. Worst observed stop error 9.02 mm. Headless failed for 1.66 s, peaking at 32.65 cm. | Use a separate graphical passenger and measure the actual drawn feet during starts, stops and reversals. Record the headless simulation and visual transforms separately. |
| Mixed flight | Both scripted graphical clients landed with their loaded chest packs. The two opening commands occurred once per person at 2.410 s for T-11 and 2.407 s for vanilla. | Use an AI pilot, separate doors, ACE and Backpack on Chest Redux. Start the graphical owner before the headless peer and the second graphical player. Verify the two native canopies and both inventories. Other join orders sometimes stalled before the mission. |
| AI landings | A scripted jumper died after canopy release at ground level in two runs with original Backpack on Chest. A stock game control with AI disabled also produced one fatality in twelve drops. | Compare active and disabled AI over the same ground. Capture parent, terrain height, velocity, injury and actual ground contact. These tests cannot establish the risk for a human pilot or jumper. |

### Reading the exit traces

With the same vanilla equipment and AI flight, measure the last attached and first free draws in aircraft coordinates. Positive Y is forward. Positive Z is up. The values describe the opening frame of freefall. They do not measure the whole descent.

| Build and view | Door | Camera Y | Camera Z | Minimum physical distance from centreline | Opening command |
|---|---|---:|---:|---:|---:|
| dev.13 first person | Left | −0.032 m | −1.373 m | 2.967 m | 2.404 s |
| dev.13 first person | Right | +0.039 m | −1.378 m | 2.821 m | 2.408 s |
| dev.15 first person | Left | −0.042 m | −1.355 m | 3.076 m | 2.409 s |
| dev.15 first person | Right | +0.034 m | −1.396 m | 2.713 m | 2.402 s |
| dev.15 third person | Left | −0.076 m | +0.873 m | 3.067 m | 2.402 s |
| dev.15 third person | Right | −0.209 m | +0.929 m | 2.693 m | 2.402 s |

In separate right-side controls, a seated passenger saw a 16.82 m step 200 ms after observing the jumper leave. Direct native cargo departure without any standing support produced 16.80 m at 196 ms. Letting the game select the freefall animation produced 16.89 m at 193 ms. All used a scripted release position and inherited aircraft speed. The delay can occur without the custom support or explicit animation call. A further control used native Eject at about 290 km/h from cargo 41, observed from 38, without adjusting position, velocity or animation. The observer saw a 16.62 m forward step at 201 ms as the animation changed to freefall. The same step appeared in simulated and rendered positions. These are passenger measurements, separate from the jumper’s first frame and from physical clearance.

Each pair used the same camera setting on both doors. All six runs cleared the sampled geometry and opened once. The third-person camera moved upward and the first-person camera moved downward. **The seated observer still saw a delayed correction.** In the dev.13 first-person pair, the largest forward steps were 16.83 m and 16.92 m at 195 ms and 194 ms after the observer first saw separation. In the right-door trace, the remote jumper's world Y stayed unchanged at log precision for 87 ms while the plane covered 7.4 m. The owner moved continuously. Measure this independently of cabin walking. In the separate dev.15 mixed flight, the T-11 jumper saw a 16.84 m step in the vanilla jumper at 197 ms. The other view showed a 4.29 m step at 57 ms. Both observers were leaving the aircraft in this test.

### Earlier controls

The historical seat checks below use dev.9. The earlier camera, two-player, walking and replacement samples use dev.8.

These are observations from local, scripted flights. They use the actual addon and aircraft with separate Arma processes on one machine. The server verified signatures. They do not establish hosted play, a particular Internet latency, human mouse feel or unit acceptance.

### Testing seat confirmation

1. On a moving flight, take the left station from cargo 39. Return toward the bench unhooked. Have a second passenger take index 39 after the server first reports it vacant.
2. On both the server and owner, record each GetInMan, GetOutMan and exact cargo index. A frame that enters the wrong seat fails this test even if it later recovers. Confirm the competing actor stays in 39.
3. Confirm the original jumper is standing again with the same station, health and physical pack. Select an available alternate seat and verify that exact index on both machines.

The earlier preview temporarily put the original jumper in seat 1. With the confirmation period, the server withdrew clearance and both views recorded a return to standing followed by correct entry into seat 41. This is one race timing. Vary the competing request around the end of the hold under latency and ownership changes. **Avoid airborne reseating outside controlled tests.**

### Matched first-person exits

Use a vanilla `B_Parachute`, the same gear, an AI-piloted passenger C-130J, zero wind, both doors on separate runs and the same internal view. Approach the door on foot, hook on, then jump as an ordinary jumper. Subtract the last attached camera position from the first free camera position in aircraft coordinates. Positive Y is forward. Negative Z is down. Verify the render callback is active before the jump. A recording with no rendered handoff cannot answer a camera question.

| Door | MVP Y | Preview Y | MVP Z | Preview Z | Preview opening |
| --- | ---: | ---: | ---: | ---: | ---: |
| Left | +7.519 m | −0.035 m | −1.442 m | −1.396 m | 2.401 s |
| Right | +7.439 m | +0.043 m | −1.460 m | −1.452 m | 2.403 s |

Speeds were 289.7–289.8 km/h on all four flights. The preview changed the longitudinal handoff. About 1.36–1.40 m of the vertical step came from changing camera height relative to the body. The preview's rendered body moved down just 4–6 cm at that boundary. The native switch to freefall remains visible.

For clearance, measure the actual free actor against the simulated fuselage, test cross-sections at ankle, torso and head heights for approximately half a second, check for a vehicle parent or re-entry and compare velocities. The two preview traces stayed at least 2.70 m to the side of the centreline. No aircraft intersection was detected across 432 sample segments, the plane and jumper stayed healthy and the correct canopy opened once on each flight. The first free-frame velocity relative to the aircraft was 4.1 m/s outward and 1.9 m/s downward, with less than 0.001 m/s added forward. These finite probes do not guarantee clearance throughout the flight envelope. See [the physical compromise](Development.md#why-the-first-freefall-frame-differs-from-the-physical-exit).

### Observing a second jumper

Use two graphical clients and watch each body from both perspectives. The preview's simultaneous T-11 and vanilla flight recorded about 200 consecutive rendered frames on each client. Both owners saw less than 4 mm of longitudinal body movement at separation. The opposing bodies stepped back 54 cm and 73 cm. The largest subsequent single-frame changes in aircraft coordinates reached 16.65 m and 4.08 m. The same observer test on the MVP produced later peaks of about 16.60 m and 7.09 m. These values include changes in the rendered aircraft transform. The two builds show different contributions from aircraft and body movement. Both jumpers retained their equipment, received one correct canopy at 2.4 s and landed. Do not infer observer continuity from an owner's camera trace.

On a dedicated server, load a separate flight for each JH main alongside a vanilla control. Check actual wings, landing, reservations and equipment. Two four-person flights covered all six JH mains, with a vanilla jumper in the first flight and a T-11 control in the second. A separate all-vanilla crew flew without JH. The crew logic requires forward-facing masters and aft-facing waiting jumpers.

### Movement and stopping

Compare a walking owner and a passenger on two graphical clients. Use the same aircraft axes and nearest matching state ticket within 60 ms. Log the requested position, accepted position, simulated body, rendered support and rendered actor separately. Examine the half-turn only during the role transition. Measure unwanted heading drift while the role is stable. Compare each stop with its intended point after the owner releases input. A station becoming available says little about the actual stop error.

The complete preview trial recorded 3,945 graphical comparisons, with a peak of 17.90 cm and no excursions above 25 cm. The 16 settled graphical stops stayed within 0.93 cm of the requested positions. The largest measured reversal step was 4.44 mm and overshoot was 3.91 mm. The remote headless peer still exceeded 25 cm in 389 of 3,944 comparisons, with a 29.36 cm peak and a longest excursion of 286 ms. Its visual transform is an engine measurement. It has no rendered view. Check the sequence on several machines before drawing conclusions about network readiness.

One intermediate server-timing change reduced graphical excursions above 25 cm to 1 of 3,527 pairs, with a 25.12 cm peak. The headless observer still exceeded the threshold continuously for 2.06 s. A faster active cadence subsequently reduced that headless interval to 0.354 s in one run, but a missing passenger recording invalidated the full comparison. Neither result grants multiplayer acceptance. Check a [render callback](https://community.bohemia.net/wiki/Arma_3%3A_Event_Handlers/addMissionEventHandler) alongside the simulation heartbeat. Never fill a missing draw with a simulated sample.

### Return, interruption and reconnection

Use an expendable private session for these tests. Start with the [left return scenario](../tests/LineReturnFirst.Altis/init.sqf). Check the actual native index, health, gear, support, authority and passenger at both ends. The preview completed eleven left-side returns at index 39. Have a second passenger take 39 during the return. Verify the actor can resume standing with the same station, then reach vacant seat 41. Repeat just after the server confirms vacancy. One such late race briefly entered another seat before automatic recall. Keep the in-flight warning.

Change ownership while a hooked opening is pending. Return control after the delay. Earlier code issued a stale command when the old owner resumed. In preview testing, the old command expired on ownership loss, an unaffected jumper opened normally and manual recovery remained available. Also repeat with death, incapacitation before release and a different physical pack of the same class.

For disconnect tests, distinguish ordinary mission exit from terminating an isolated test client. Log the server's disconnect event independently of the client process closing. Compare immediate replacement against waiting for confirmed removal. Repeat with the same aircraft providers and no SLPO. A rapid replacement has produced a client-data verification diagnostic without the addon. Treat any such diagnostic as a failed verification check even if the mission itself reports success. The preview also failed a four-second forced replacement. An orderly exit and two successive replacements gated on actual server removal completed cleanly. Waiting for disconnection is a test control. It does not resolve the rapid replacement failure. Keep normal signing and verification enabled.

## What the baseline proves

The approved implementation was restored to the historical movement model before v0.5.0. Its 145-case review recorded 82 passes, 52 partial or blocked checks, four failures and seven untested cases. Those numbers describe the historical build. The MVP rebuild preserved all gameplay scripts and original model bytes in the reference kit. A fresh packed solo drill boarded a passenger in seat 41 and a signed dedicated instance started its AI flight. These boot checks cover neither a crew flight nor multiplayer acceptance.

| Open defect | Reproduction and current evidence |
|---|---|
| Airborne return | **Do not try this in a normal flight.** A scripted client on dedicated stood from index 39, claimed the left door, walked back unhooked and chose Return to seat. A first transfer can succeed and a repeat can kill the character before native cargo ownership is confirmed. Also reproduced after respawn and without JH. |
| Movement lag | On the approved implementation, 17 of 3,532 time-matched graphical comparisons exceeded 25 cm, peaking at 26.72 cm. A headless witness exceeded the threshold continuously for about 2.4 s. The tests used scripted local clients. |
| Stopping | A 35 cm miss in an earlier build still allowed a station claim. Subsequent close stops did not establish the cause. Measure actual position with a 7.5 cm limit even when the action appears. |
| First freefall frame | Rendered body and camera moved forward roughly 7.4 m relative to the drawn fuselage. The simulated release was outside the door. Verify both independently. |
| Reconnect | Ordinary late clients received state. Forced headless replacement produced a client-data verification diagnostic even when mission assertions succeeded. Keep normal verification enabled. |
| Recovery | Test deaths, incapacitation, swaps, ownership migration, replacement, disconnect, aircraft loss and equipment changes across every transition. No new life may inherit an earlier commitment or timer. |

## Reproduce the checks

1. **Offline.** Run [check and build](Build.md) twice in fresh stages. Verify the HEMTT prefix, version, required patches, function count, mission prefix, entries and signatures. Compare the source manifests. A build is a packaging result.
2. **Single player.** In an isolated editor profile use [LineSingle.Altis](../tests/LineSingle.Altis) to script both stations and transitions. Start a preview, leave inputs untouched and inspect the RPT for `[A3TEST] PASS stations and turns` or failure. Check actual direction, footstep count and stance on screen. No script measures mouse feel.
3. **Dedicated.** Stage [MainSafety.Altis](../tests/MainSafety.Altis) as a private mission with the tested addon. Run with and without JH. Inspect the server's individual assertions before accepting `PASS release safeguards`. The [first-life return](../tests/LineReturnFirst.Altis) needs a graphical participant on a dedicated server. It drives the participant programmatically and can kill the test character. Use a disposable session only.
4. **Hosted.** Launch the packed Altis drill in a LAN lobby. Take a nonpilot slot and join a second player after takeoff. Test immediate and delayed Stand, lobby parameters, responsibility on the host, real mouse and wheel input, respawn, leave and rejoin. Repeat on dedicated. An unattended lobby wait gives no hosted result.
5. **Network.** Pair an owner with an independent graphical passenger. Add a headless witness and retain a separate server trace. Align timestamps and tickets without subtracting estimated lag. Record rendered and simulated aircraft-relative positions through starts, stops and reversals. Report median, p95, peak, every excursion above 0.25 m and longest continuous duration. Require under 0.10 m idle drift and no sustained excess, unsafe correction or visible reversal. Check stops after 0.65 and 1.25 s. Compare headings only within fixed roles. A settled join must see no replay.
6. **Replacement.** Compare clean provider-only sessions, normal join, orderly disconnect, forced test-client replacement and repeated reconnect during walking, turning, leaning and exit. Record every verification message. Inspect station ownership, visible props, steps, release consent and cleanup after each event.

## Two-door acceptance flight

Use an AI or human pilot, two masters and four jumpers. Test day and night, first and third person, procedural and strict red, each coordination mode and both chest providers separately. Apply actual unit kit. At **each door** repeat ten brace cycles and score these six observations independently.

- First jumper stays at the ready point, facing aft.
- Master can identify a passing landmark and look forward, aft and down.
- An independent observer sees arms and hands at the correct frame.
- Red and green remain usable outside.
- Neither body displaces the other during lean or return.
- The same waiting jumper exits through that opening and deploys successfully.

Use voice, test manual and automatic departures separately and compare a T-11 and a vanilla main in the same flight. Verify one command at the configured delay within 0.15 seconds plus one frame, actual matching wing entry, control and dry landing. Compare weapons, chest contents, attachments and reserve. Manual opening must pre-empt the timer. Unhooked exits must receive no addon opening. Repeat with every listed main, then reload without JH. Verify the aircraft remains operational.

Interrupt stand, walk, hook, claim, turn, lean, door travel, seat transfer, committed exit and deployment separately. Follow both the old and new body. Check the camera, controls, gear, local straps, supports, locks, votes, handler counts and unaffected passengers. Repeat under realistic load, latency and loss. Human mouse travel, comfort, real voice and Internet testing remain separate acceptance work.

## Diagnose a failure

Start with the earliest new RPT error on each machine. Compare a provider-only run before attributing model warnings. For a missing class inspect load order. For a failed action compare the [crew checks](Player.md), assigned side, physical position, ticket and server authorization. For a wrong canopy compare the [actual class pair](Compatibility.md) and physical bag at hookup and separation. Report pass, fail, blocked, untested or an explained inapplicable case per observation. Preserve adverse runs.

## 0.5.1-dev.20 · stride and door stance

Use a stock soldier in the drill. Record the configured deck pace and load. Check walking in all eight directions with a second graphical client, including a short reverse and input against a wall. In a controlled run, the 1.07 m/s forward cycle covered 5.643 m in 5.273 s. Check the feet against a floor seam for several steps even when the state name is correct.

At each door, have a second hooked participant remain at the first waiting point. Inspect both heels and toes at floor height and palms from above the frame. Repeat with no pack, vanilla, T-11 and a loaded chest bag. Check entry, sustained lean and return as well as a direct outward jump. Do not use a seated passenger’s obstructed first-person view as the only camera.

## 0.5.1-dev.21 · green-light departures

Use an AI pilot, two masters and a seated observer. In deliberate mode, let the first jumper wait on red. Signal green and watch without moving. Take a short step aft. Repeat with movement held from red, then release and tap again. Repeat in immediate mode with no input. In manual mode verify that crossing the mark waits for Jump.

Repeat at each door with the master leaning, the previous person still committed, the wrong cable, a removed or replaced main and red immediately before a request. Issue manual and automatic requests together. Require at most one commitment. A red after commitment leaves the jumper on the original path. Time the same door separately from the opposite door. Compare zero and four seconds of extra spacing. Close each door through all three light policies and check votes as well as visible lamps.

A local scripted two-door run confirmed a fresh step on port, an immediate departure on starboard, both actual canopy classes and one opening command per person at 2.404 and 2.409 seconds. This is a controller and equipment check. Human timing, visibility and network races require separate acceptance.

## Passenger communications exercise

1. Use separate flights for the two supported providers and a third with neither. Start with the shared option off. Establish normal radio and intercom operation, including a deliberately disconnected passenger and a crew-only network.
2. Enable the experiment before standing. Use the same aircrew and equipment. Check each listener’s outgoing and incoming test phrases separately while seated, after Stand, walking, hooked, at the frame and leaning. Try voice activation and push-to-talk separately. Confirm that a disconnected passenger stays disconnected.
3. Put two passengers on their feet. Check that neither gains a restricted crew channel. Change one allowed channel. Compare speech, direct voice and normal radio behavior before and after the change.
4. Repeat with a second airframe nearby. A transmission on the first aircraft’s intercom must stay there. Leave by the door and check for silence on that network, continued radio access and clean membership on a new life. Test seat return on the ground.
5. Record versions, configuration, the direction of each test and pass or fail. Do not record voice. Scripted clients can check provider data only.

### Measured departure checks

Two local graphical clients on a dedicated server each made a fresh step from a waiting position after their own light went green. Both began facing aft and rotated outward. Each entered one correct canopy. The T-11 and vanilla commands came 2.403 and 2.402 seconds after separation. A separate controlled flight held forward from red through green, released it, and paired a fresh step with manual Jump. Each jumper received one opening. These exercises used scripted input.

## Crew interaction checks

1. From the native wheel, stand two masters and two jumpers on opposite sides. Mark both sticks ready and verify lamps and coordinated votes have stayed clear. Withdraw one, then call red and inspect again. Repeat with readiness disabled.
2. Check a main, cancel, inspect a nearby jumper, then change distance or role before completion. The report must not reveal unrelated kit or a different subject. Repeat with feedback and checks off.
3. Enable one safety volunteer, offer on red, decline once, then accept a fresh offer. A delayed response to the old offer must do nothing. Interrupt with green, distance, timeout, incapacitation and seat recovery. Check both the actual pack and the other jumper’s hook.
4. Use the seven voluntary signals from a stationary station. Check both arms and the slung rifle on another graphical client. Interrupt one by walking. A late observer must see no completed signal replay. Record the host, observer, aircraft and equipment separately.

**Current scope of evidence.** A stationary dedicated test used two local graphical clients with scripted actions and a headless peer. The owner and standing observer each showed all seven native gestures and measured hand movement. Separate controls without the observer correction showed zero on the observer. Captured views showed no rifle raised during the corrected signals. This does not establish seated visibility, recognition under real network delay, or human interpretation of the cues. A separate airborne drill used five scripted passengers to check advisory status, recipient choice, distance, stale replies and interruption. It used a simulated incapacitation flag. Continue testing with actual ACE treatment, equipment changes and distinct human players.


## Instructor checks

- Run the drill with **Write detailed movement, view and equipment data to RPT** off. Check that the mission still boards you. The new portion of the log should contain no `[SLT] view`, `trace`, `assigned`, `hud` or `landed` details. A short boarding receipt can still appear. Repeat in a private test with logging on and confirm the sampler returns. This switch has no effect on the addon’s separate debug option.

- With **Training evaluation** off, confirm that nobody receives a sheet. Turn it on in the Altis drill. Inspect the two master slots and pilot, then an ordinary jumper. Only the first three should get the wheel action.
- Follow a left T-11 with a right vanilla main and a second left jumper. Expect overall order 1, 2, 3 and a same-door gap on entry 3 alone. Check actual canopies separately. Compare observations with the opening command on each owner.
- Replace the main after hookup, interrupt a committed exit, and exercise two pages. A late participant in an instructor slot should receive the current sheet. Disable the option and check that both data and action disappear.
- A local test using scripted characters observed three correct wings on a dedicated server. A solo control exposed a missing offline slot because the local owner ID was zero. Rechecking local ownership restored the report and exercised two pages. This does not establish human readability.

## Contested native cargo

On the ground, compare a passenger and aircraft owned by different peers. Log every actual entry as well as final occupancy. In separate runs with position 39 or 42 occupied, an ordinary native entry request still placed the passenger in position 1. A request disabling automatic reassignment could leave an empty target unused. Matching assignments on both owners did not guarantee entry. With position 3 taken and position 1 free, even locking 1 on the aircraft did not reliably prevent fallback into it. A graphical passenger and a separate headless control both reproduced this. Keep the airborne warning. A human listen-host flight is also outstanding. Scripted host selection failed before gameplay, so those results cannot establish a gameplay failure on a normal host.

## Harness, sound and full cabins

1. Compare the same character and worn main on foot and in a supported stand. Photograph from the side and behind, then inspect a lean and the waiting jumper at both doors. Check both the worn model and the actual item in inventory. Repeat with each supported main and separately with each chest provider.
2. Walk hooked, stop and reverse. Check the snap on the cable, the free end at the pack and every joint. Turn the new presentation options off and repeat. A rejected action, changed pack or join snapshot should produce no false closure sound. Only real steps should sound.
3. On two clients observe a T-11 and a vanilla departure. Count local presentations throughout, including the first free frame, and record actual canopy entrances separately from opening commands. Change the main on the next attempt. Do not reuse its previous hookup.
4. Open and close the doors at different speeds. Compare near and forward seats. Test complete sentences over each voice provider separately with the wind high, low and disabled. Keep voices out of recordings.
5. Fill two aircraft with 42 cargo participants each. Shared aisle space can leave passengers seated. Let the people blocking the next place clear it and retry **Stand**. Check health, exact seat events, hook state, unchanged permissions on the other aircraft and disappearance of supports and local props after cleanup. Do not use an airborne seat return for a human test.

In a server-controlled rotation all 12 initially held passengers could take their turn while a second aircraft remained occupied. This exercised ordered reuse with synthetic passengers. Simultaneous contention for a native seat remains a separate failure.

Two scripted graphical clients on a dedicated server tracked a T-11 and a vanilla jumper from the waiting positions into freefall. Each client found one matching main display per jumper. The display was hidden on the first free frame. Its object reference survived that frame and was gone on the next. Each jumper entered the intended canopy after one opening command with the default delay. This covers those two loadouts in the lab. Repeat with an independent exterior observer and a seated passenger. Native seated visibility remains unresolved.

For a chest-pack check, equip a kitbag with a green smoke grenade and an optic. Use one provider to put it on the chest before equipping the main. Keep two jumpers in line while both jumpmasters lean, return and release their stations. Check each person from the aisle and through their door. In separate scripted tests with each provider, all four people had one local chest display and one main display. The original chest containers stayed hidden in cargo. The kitbag can still overlap the person’s legs in a deep crouch. Inspect the load again after landing.


### Check a late join with two loaded kitbags

1. On a dedicated server, have the first participant stand, hook on and approach the left door with a T-11 and a loaded front kitbag. Keep the light red. Join with a second graphical client carrying a vanilla main and the same kitbag. Take the other side.
2. Check the front of **each** jumper on both machines. The T-11 reserve is separate from the green kitbag at the belt. A visible reserve by itself does not establish that the kitbag is present. Look for a second bag at the boarding point, on the aircraft or on the jumper.
3. Observe both exits. Check the first free frame and the following frame, then verify the deployed wings and the actual contents. Repeat with the other chest-pack provider on a clean start.

In a scripted Redux exercise each client tracked one local display per wearer after startup. A front view showed the green bags on both jumpers. The T-11 and vanilla main each opened once at the default delay. This exercise used two local clients on one computer. A passenger in a native seat can still lose sight of the entire jumper.

### Check both jump lights

1. Place one observer in each aisle. Start with a view from the forward row, then move to the middle and the first-jumper positions. With both doors open, select independent signals. Set port green and starboard red. Each observer should identify their own door and the other signal. Swap sides and repeat.
2. Repeat in daylight, at night and with night vision. Look for the upper red and lower green lens positions. From the forward row, seats, straps or people may block part of a view. Record obscured views separately. Never treat a bright doorway as a release signal.
3. Change local lamp spill from zero to the maximum and back to its default. Neither the lit lens nor another player's view should change with that setting. Call stop during a green sequence. Look for any frame showing both lenses lit on the same housing. Check a late join and a return after leaving visual range.
4. Repeat synchronized and coordinated release checks. Confirm permission at the server, including red interruption and renewed consent. A correct display alone cannot establish functional release control.

A controlled 960 × 540 camera comparison placed the upper and lower lens centres about 7.8 pixels apart at the forward row, up from 6.0. All ten observed fixture changes retired the previous lens without visible overlap. This measures one scripted setup. Human recognition in crowded aircraft, different fields of view and actual goggles still require confirmation.

### Replacement of the same pack

1. On a private flight with automatic jumping set to manual, hook on with a vanilla main at red. Have a second participant confirm the visible connection.
2. Replace the main with another instance of the same type using a controlled equipment change. Watch the line disappear. Check that the old hookup cannot authorize deployment. Keep clear of the door during changes.
3. Switch to deliberate mode on a fresh run. Without hooking again, move to a clear green door under supervision. Expect no automatic exit. Step away, hook again under red, then repeat the deliberate green approach. Expect one exit and one matching canopy.
4. Repeat with a supported T-11 and a chest pack. Verify chest contents and check the other door stayed independent. For refusals try Jump twice under a strict red, repeat with brief feedback, then with feedback disabled. Automatic approaches must stay silent.

### Interrupting inspections

1. Start a personal check, cancel it and start a new one immediately. Expect one result for the second attempt. Hook on while another check is in progress and repeat after it finishes. The old result must stay silent.
2. Swap the main for a different instance of the same class during a personal check. Repeat with checks temporarily disabled on a test server. The first attempt in each case should end without a report. Confirm that a fresh check works.
3. Put a jumpmaster beside a hooked jumper. Begin **Check nearest jumper**, have the jumper unhook during the check and then hook on again. Verify that the next check reports the new connection. Repeat with a different jumper walking between them. A report must never silently switch people.
4. Try leaving the station during door inspection, an incapacitation and a fresh playable character. Confirm the old body has no pending action or display. Test light changes separately. A valid door report should use the current signal.

### Walking slowly and beside a bench

1. Use matching builds on a server and two graphical clients. Keep one player standing where they can see the other’s boots. Start with a full forward and backward walk. Repeat with a partial movement axis if available.
2. Walk diagonally into a straight section of bench while the aisle ahead is clear. Once sideways travel stops, the remaining movement along the bench should use shorter, slower steps. Push directly against the bench and check that the feet settle. Walk clear and reverse.
3. Repeat with a main and loaded chest pack, then with the line attached. Compare deck travel, visible boot motion, stop position and late animation restarts on both machines. Check the player at rest after a late join. A clip name alone cannot confirm natural foot placement.

### Check an offer after a change of main

1. Enable safety assistance on a private server with two players. Stand near one another on the same side under red. Give the recipient a main before standing. Have the other player volunteer and offer help. Only the recipient should see the reply actions.
2. Decline once. Take a second offer, remove the main and equip another of the same type before answering. Check both players’ menus and the visible line. The old offer should disappear. No line should attach. Repeat with a different supported main. Use a controlled equipment change in the test mission if necessary.
3. With the replacement in place, ask for help again. Accept and check the connection on both screens. Repeat to disconnect. End safety duty and verify the normal jumper actions return. Recheck the same sequence with no parachute addon loaded.

### Distinguish an empty slot from an interrupted inspection

1. With inspections enabled, put a jumper within 1.65 m of a jumpmaster on the same side. Have the jumper leave the backpack slot empty. Use **Check my main and line** and **Check nearest jumper**. Both should name the same jumper, show **None equipped** and give the actual line status.
2. Repeat with an ordinary kitbag on the back. Both reports should say **Unsupported pack** without revealing the kitbag’s contents. Equip a supported main and repeat. Both reports should give its display name.
3. During separate checks, add a pack, remove a pack and exchange two packs of the same model. No old result should arrive. Check again, hook on, then verify the line side. Verify a chest-mounted kitbag alone never counts as the main.

### Compare an aircraft on the jumper’s machine and one on another client

1. Fly the same course with an AI pilot and a vanilla main in the solo drill. Repeat with a dedicated server running the pilot. Confirm which machine owns the aircraft at the instant of release. Match equipment, speed, weather, camera and controls on the two doors.
2. In the moving aircraft's coordinate frame, compare the last attached draw, first detached draw and next draw. Measure the simulation position, drawn body origin, head, camera and aircraft separately. Report the forward and vertical changes and the elapsed milliseconds. Check the full committed step as well as the last two frames. A downward movement at commitment can be missed if you measure only the handoff.
3. Test for an aircraft hit across the simulated clearance path at 0.18, 0.95 and 1.55 m above the model origin. Check the parent, health, outward velocity, actual canopy and command count. A successful opening alone cannot rule out an obstruction.
4. Repeat in third person and with a seated observer. Continue the observer trace for at least half a second after separation. Keep any delayed jump in that view separate from the departing player's first two frames.

### Check the jumpmaster’s stance

Run the same check on port and starboard with a waiting jumper already in place. Watch from an independent client. If a seated view masks the actor, keep that as a separate failure and add a clear view from the aisle.

- Look along each jamb, then across it and down from just inside the opening. Check the fingertips, palm and thumb against the metal and the forward net. A gap can be hidden from a single angle.
- Watch both boots at deck level during entry, steady lean and return. Check the sill and the back of the heel. Let the first jumper remain at the normal mark.
- Repeat without a pack, with a vanilla pack, then with a T-11 and a loaded front kitbag. Compare whether the rig obscures the first jumper or pushes a hand out of sight.
- Operate the lights, return inside and have the waiting jumper depart. On a second pass, leave directly from the lean. Record the view, role, door, kit and actual outcome. Treat the actor’s animation state as a timing reference only.

### Compare the whole step with the handoff

Hold the view, aircraft speed, wind, main and equipment constant. Leave from each door as an ordinary jumper. Repeat as a jumpmaster jumping voluntarily from the lean. For each pass, sample from the first committed movement until at least half a second after release.

| Interval | What to record |
| --- | --- |
| First movement | Both foot and toe heights above the nominal deck, plus a side view of the actual boots at the sill |
| Last supported draw | Exit animation phase, head height and body origin relative to the drawn aircraft |
| First two free draws | Camera changes along the aircraft and vertically, reported separately for each draw and the total |
| Passenger view | Largest change in the jumper’s drawn position, milliseconds since the owner separated and milliseconds since the passenger saw separation |
| Opening | Physical clearance, damage, command count and time, actual canopy class, occupant and equipment |

Record still images in a separate visual pass. Screenshot capture can change frame pacing. Selection points can be inside a boot or offset from its sole. Use the image to decide how contact looks. Keep the earlier movement tables as historical comparisons.

#### Scripted first-person checks with the revised exit

An AI pilot flew at about 290 km/h in still air. One local graphical client wore a vanilla parachute. Each value is the camera change from the last attached frame through the second free frame in the aircraft’s drawn coordinate system. The last column measures the opening command from confirmed separation.

| Departure | Forward | Vertical | Opening |
| --- | ---: | ---: | ---: |
| Ordinary, port | +0.8 cm | −5.8 cm | 2.402 s |
| Ordinary, starboard | +3.5 cm | −10.8 cm | 2.404 s |
| From lean, port | +0.7 cm | −4.1 cm | 2.402 s |
| From lean, starboard | +3.0 cm | −12.1 cm | 2.404 s |

All four flights reached the end of the step and entered one steerable canopy each. The three simulated clearance checks per frame recorded no hits in 864 tests. A foot reference reached 3.4 cm below nominal floor level at the start of a step. Toe references remained above it. These runs leave a larger height change on the right. Verify the boots from the side and repeat with a remote pilot, a separate observer and a human player before drawing conclusions about how the transition feels.

### Check automatic departure inputs

In a disposable exercise, keep the ordinary hooked jumper waiting at an open door with a clear exit and a valid main. Supply the older numeric last argument through a scripted movement call. Check that movement still works without an expression error or automatic request from that call. Check the blocked Boolean separately. Then return to ordinary inputs. In deliberate mode, hold the key from red through green, release it and press again. A simultaneous manual request must produce only one committed exit and one eligible opening.

### Inspect the yellow line

1. With a vanilla main, stand under a cable, hook on and let the line settle. Look at the snap, the fold and the pack from behind and from the aisle. Repeat with the T-11 and a chest-mounted bag when available.
2. On one observer, change **Webbing detail** through Low, Standard and High while the jumper stays hooked. Look for a missing section, an extra strap or a pinch at the fold. Confirm the other observer's setting and the jumper's reach stay unchanged.
3. Walk about two metres, reverse, stop and wait. The snap should trail briefly along the wire. Check that the last section follows the moving pack and that the whole line settles without continuous flutter. Repeat on the opposite side and during a jumpmaster turn.
4. Unhook, hook again and make an eligible exit. Watch the line disappear at commitment. Verify the main visually and record the actual canopy after departure. Repeat on another client and check that changing the local detail did not affect the order of release.

For camera comparisons, keep the pack, aircraft, speed, view and door consistent. Measure vertical movement separately from forward movement. A native third-person camera can rise as the view changes from cargo to freefall. Check the passenger's view for a later position correction independently of the jumper's camera.

### Returning to a seat under contention

**Use a disposable test mission. Keep airborne reseating out of ordinary flights.**

1. Start with a dedicated server and two clients. Give the returning jumper seat 39. Keep a seated observer in another place and record their index. Stand, walk back beside 39 unhooked and request a return.
2. Record the request ticket, cargo index, vehicle parent, attachment and health at both ends. Compare an unobstructed handback with a scripted rival taking 39 just before and just after dispatch. Test with an empty row and with all earlier places occupied. Keep any mission-owned locks intact.
3. Log each native GetInMan and GetOutMan event. A transient entry in 41 or any other wrong seat fails even if the script later restores standing. Record the first draw after refusal. Verify that the rival and the observer keep their places.
4. In a controlled server test, reverse the order of the completion message and the native parent change. Neither message alone should grant control. A stale ticket, an unrelated seat or a missing confirmation must never complete the return. Check death or incapacitation during the wait.
5. Repeat with a disconnection during the reservation. Wait for the server to see the departure and remove the support and outstanding reservation before reconnecting. Verify a fresh ticket when the replacement boards and stands. Keep engine signature verification enabled.

A hidden native passenger may report a model position at the aircraft origin on another machine. Keep that coordinate separate from visible motion. Confirm the appearance from a fixed independent view.

### Separate a refusal from a completed transfer

Use an isolated test flight. Take the reserved seat on the returning passenger’s machine just before the final vacancy check. Repeat on the aircraft authority and again at the original support’s native release. For the first case verify the jumper remains in the support throughout, with no support exit event and no temporary link. Follow both actors on a separate graphical client. Record the first frame after cancellation and the largest camera and body steps over the following 650 ms.

Check a subsequent return to a different, vacant seat independently. A single wrong native index, a lost occupant or an unsupported interval needs investigation even if the final place is correct. Preserve other passengers, locks, equipment and health. A test with no observer in the mission cannot establish a visual result.

### Check the displayed result

Start with the HUD visible. Finish a personal check and a same-side jumpmaster check. Look for the correct name, main and line in a short report below the centre of the view. Trigger an unrelated mission hint. The report should remain readable without blocking controls. Replace the main with another of the same class. The old report should clear. Check again and leave the equipment alone. Expect the report to disappear after roughly four seconds.

Repeat with an empty slot, an ordinary kitbag, a valid main, a door changing state, a new inspection and a closed map after an interruption. Confirm the text fits your interface size and the display stays clear during the actual jump.

### Challenge the last seat check

In an isolated exercise, try three different moments for a competing entry. Use the server's initial confirmation, the actual support GetOut event, then the first server tick after it has sent a positive post-release receipt. Verify the original passenger's seat history on the server and both graphical clients. A refusal should restore standing so the player can request another available position. Keep the aircraft, pilot and observer aboard. Repeat after an ownership change.

The GetOut case and a later request both returned to standing in scripted tests. A separate observer was present for the GetOut test only. Both paths still need visual checks. On the returning client one camera sample moved more than seven metres in aircraft coordinates during the handoff. Measure the entire transfer alongside the final seat, the other passenger's location and the first rendered draw after cancellation. Keep the warning in effect.

### Withdraw a passenger channel during a flight

Run each supported voice provider separately. Enable the experimental passenger option. Use two graphical clients on one aircraft and a separate group on a second aircraft. Confirm normal passenger speech and a deliberate disconnect before standing. Stand and hook on with two available ACRE2 networks. Have the mission make one original station limited. Check both clients lose only that network. Lift the limit while still standing and verify the lost permission stays withdrawn. In TFAR disconnect the native passenger slot during the same exercise and check for a stale channel on either client.

Switch the setting off, leave the passenger standing and switch it on again. Expect no revived temporary link. Confirm native seat use after landing. Check both directions of speech, a deliberate opt-out, direct speech, ordinary radios and isolation between aircraft with consenting participants. Lists of connected players alone cannot prove audibility.

### Temporary cabin notices

Keep the aircraft on the ground. Start an equipment check, then try to set green as an ordinary passenger. Check that the equipment report, the reason for refusal and an unrelated mission hint can coexist. Try the same command again at once. Expect a single notice. With no main equipped, try to hook on, then equip a valid main. The superseded message should clear. Test the generic reason, local feedback off, map, menu and normal expiry.

On two clients, offer help to a nearby jumper with a red light. Check both ends on decline, main replacement, successful hookup and release. Both notices should clear when the offer ends. Then take opposite stations. Report ready, withdraw and relinquish. Check that each side sees the other line’s change and that no light or release vote changes. Switch feedback off and back on during this exercise and check for a stale notice. Inspect at more than one interface size.

### Check first-person scale at speed

Start in cargo at a steady heading without zoom input. Compare the size of a known feature at the same distance before and after Stand. Walk down the aisle, hook on, take a station, open the door and step down from the role. Switch to third person if available and return to first person. Check that a manual zoom in and out still works. Repeat through acceleration, deceleration and a temporary fall in frame rate.

For a reproducible measurement, compare the screen distance between two points in camera space, one metre above and one metre below the centre ray at five metres. Use `worldToScreen positionCameraToWorld [0,1,5]` and its negative-Y counterpart in a draw handler. Use the native seat on the same display as the reference. The standing view should stay within 0.002 screen units at rest and at speed. Keep a separate record for view switches, seat visibility, separation, clearance and damage. A correct field of view does not establish that another passenger is visible.

### Watch the other jumpmaster acknowledge readiness

Take both stations in a stationary aircraft. Use two graphical players with gestures and readiness enabled. While facing the other jumpmaster, ask them to report ready. Check for one short nod on their character, no movement of their own first-person camera, and no change to lights or consent. Repeat on the other side.

Withdraw before the nod finishes. Repeat with **Stop** immediately after reporting ready. The explicit signal takes priority. Disable gestures and repeat the report. Restore gestures while the mark remains active and join with another client. Neither event should replay it. A new report after withdrawal should be visible again. Try these checks from a standing viewpoint because the native passenger view can still mask a standing person.

### Inspect a harness with another player

1. Enable **Cabin checks**. Put a vanilla main on a jumpmaster and a T-11 on a jumper. Stand near the same door. Hook the jumper on and leave the light red. Stand still with both hands clear of other gestures.
2. Use **Check my main and line** on each wheel. Look for one short left-hand pull at the shoulder on the wearer and on the other client. Verify the correct main and connection on each personal report. The view, weapon, station, light and line must stay steady.
3. Cancel a check before the report appears. Repeat after swapping the pack mid-check. The old check must give no result. Verify that a replacement pack needs a new hookup. Start another check and confirm normal operation.
4. Turn **Equipment movements** off on only one client. Repeat the checks. The reports must still work. Only the enabled client should see the motions. Turn it back on after the check and look for any replay.
5. Repeat with the chest bag loaded and from both sides. Watch the glove and elbow through the whole movement. Repeat while walking and while issuing a hand signal. The inspection must never force a stop, raise a stowed weapon or prevent an exit. A seated observer may encounter the separate native cargo visibility defect.

Cancel during the reach, while the hand is high and as it returns. Compare hand travel from the last draw before cancellation with an uninterrupted pull. On the other client, time the arrival of the withdrawal separately from the hand movement. Distinguish a delay in receiving the change from a replay or a jump to the hip. Keep the camera check clear of a subsequent overhead hook.

## Check the action wheel

Use a fresh settings profile with **Optional drills** off. Sit in rear cargo 41 and repeat in 42 with a supported main. Compare the visible wheel on the ground and again in flight.

| State | Expected addon actions in this exercise |
|---|---|
| Seated | Stand |
| Standing at the bench | Return to seat, Hook On |
| Hooked at the first mark, door closed | Unhook |
| Hooked master at closed frame | Relinquish station, Unhook |
| Same frame fully open | Relinquish station, Unhook, Jump, Lean outside |
| Braced master | Jump, Return inside |

These are addon entries for the stated positions. The aircraft has its own menu. Scroll to the matching **Open Left Jump Door** or **Open Right Jump Door** and operate it. Verify the opposite door stays closed. After returning inside, choose the matching close action and check the red lamp. Repeat with a second player closing the door during a lean. Never reseat in flight.

With only readiness enabled, check for **Report stick ready** and no inspection. Add checks and hand signals, choose the signal submenu, then disable those options. Check that the submenu disappears and that role and hook actions still work. Repeat on a joiner. The controlled animation tests do not establish that a human can select the aircraft's action in every view.

## Working length at the aft stop

On an isolated training flight set **Unstowed length (m)** to **1.05**, enable the line constraint and keep the lights red. Hook on before approaching the rear of the cabin. On each side, move aft and toward the centre until the snap stops and the strap reaches its limit. Push straight away from the end of the cable, then try moving across the pull. The first input should stop with idle feet. The second should let you follow the arc. Walk back under the cable and repeat with the normal 1.38 m setting.

For a repeatable scripted comparison, use aircraft coordinates in metres. The aft stop is at Y −2.68. Begin at X −0.204534 on port or +0.204534 on starboard, Y −3.23. Apply three 45 ms radial steps and then test a tangent step from the same initial point. Compare both the accepted server point and the displayed body.

| Check | Result in the development build |
|---|---|
| Radial push on each side | Less than 1 mm total drift, down from about 13 cm |
| Tangent at a requested 47.87 mm | 47.79 mm along the tangent |
| Sweep at minimum length | 1,584 headings and positions per side, no excess reach, step gain over 0.1% or repeat projection error over 0.1 mm |
| Dedicated geometry comparison | 22,752 short-line samples met the limits. 9,216 comparisons at ordinary lengths, with the limit disabled or with the hook off, agreed with the previous solver. |

The flights used scripted local players with a vanilla main on port and a T-11 on starboard. The geometry comparison ran separately on a dedicated server. A human crew should check movement with loaded chest packs on a banking aircraft.
