# Testing and troubleshooting

Use a disposable test mission, clean profiles, matching providers and a separate server. Log the Git revision, hashes of both PBOs, difficulty, FPS, network conditions, roles and provider versions. Keep original logs and recordings private. Report a brief, redacted reproduction.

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

Use voice, send individual jump requests and compare a T-11 and a vanilla main in the same flight. Verify one command at the configured delay within 0.15 seconds plus one frame, actual matching wing entry, control and dry landing. Compare weapons, chest contents, attachments and reserve. Manual opening must pre-empt the timer. Unhooked exits must receive no addon opening. Repeat with every listed main, then reload without JH. Verify the aircraft remains operational.

Interrupt stand, walk, hook, claim, turn, lean, door travel, seat transfer, committed exit and deployment separately. Follow both the old and new body. Check the camera, controls, gear, local straps, supports, locks, votes, handler counts and unaffected passengers. Repeat under realistic load, latency and loss. Human mouse travel, comfort, real voice and Internet testing remain separate acceptance work.

## Diagnose a failure

Start with the earliest new RPT error on each machine. Compare a provider-only run before attributing model warnings. For a missing class inspect load order. For a failed action compare the [crew checks](Player.md), assigned side, physical position, ticket and server authorization. For a wrong canopy compare the [actual class pair](Compatibility.md) and physical bag at hookup and separation. Report pass, fail, blocked, untested or an explained inapplicable case per observation. Preserve adverse runs.
