# Pilots and mission makers

## Set up the aircraft

Use the **USAF Mod Utility passenger C-130J**, class `USAF_C130J`, supplied by patch `USAF_C130J_C`. The addon checks the exact class and provider. A similar name, subclass or cargo aircraft does not qualify. Leave the native passenger positions available. There is no module to synchronize. Give passengers their own back mains and load the [same provider stack](Compatibility.md) on all peers.

Use the standard pilot position. The pilot flies the aircraft and provides route and timing calls over voice. The jumpmasters manage the two paratroop doors. The ramp, emergency exits and light commands are separate. Avoid scripts that force cargo changes, replace mains, close these doors or override cabin poses during the run.

## Altis corridor

[Editable exercise](../missions/SLPO_Drill.Altis) · [installation](Build.md)

Host a private cooperative session. Leave the pilot empty for an AI flight north toward the airport. A joining pilot takes over. The pilot slot is separate from jump authority. First try one master and a jumper, then both lines and a human pilot.

| Lobby role | Slot | Cargo index |
|---|---|---|
| Left jumpmaster | SLT_0 | 41 |
| Pilot | SLT_1 | Driver |
| Left one, left two / observer | SLT_2, SLT_3 | 39, 37 |
| Right jumpmaster | SLT_4 | 42 |
| Right one, right two | SLT_5, SLT_6 | 40, 38 |
| Two headless slots | SLT_7, SLT_8 | No jumper assignment |

| Lobby parameter | Choices |
|---|---|
| Test time of day | 12 day (default), 21 night |
| Initial altitude ASL | 430, 650 (default), 950 metres |
| Write detailed movement, view and equipment data to RPT | Off by default. Turn on for an agreed diagnostic flight only. Keep each participant’s logs private. |
| Training parachute | Vanilla (default), T-11, mixed, T-10 Olive, T-10 Modern, MC6, Intruder, Intruder Blue AFF |

Mixed assigns T-11 to slots 0, 2 and 6 and vanilla to the other passengers. Check actual bags before standing. If a selected JH main is unavailable the exercise can issue vanilla. A normal mission does not inherit this equipment logic. A respawning participant attempts to rejoin their assigned position. A busy seat is a failed boarding check.

## Run a pass

- Agree on the landmark, direction, door order, stop word and light policy. Call approach and the release point by voice. The exercise heads toward the airport reference near map grid 145167. Use the first pass for timing.
- Hold a steady run while both masters take their stations. Have the first jumpers wait hooked at the forward frames. Masters should observe, signal and return without pushing the first pair aside.
- Alternate release and hold on independent lights, then use coordinated consent. Brief the green-light setting. Verify a deliberate step, an immediate waiting departure and a manual-only run. Check that neither master exits automatically. Compare calls with actual exits and canopy types.
- Restart for another pass. Avoid airborne reseating. Validate your own respawn system, medical mods, AI routes, JIP and server policies separately.

For a restricted remote execution policy use the [server entry](Administration.md). Preserve native flight controls and test a clean aircraft before introducing mission automation.

### Crew calls

Start with both lamps red. Ask one master to report ready and confirm both lamps remain red. Have the other inspect the door and read back both sides. Withdraw readiness and repeat with coordinated lights. If the safety role is enabled, try declining a hook offer before accepting a fresh one. The instructor should check the actual line and equipment before release.


## Review a training flight

1. Enable **Training evaluation** in the server’s Static Line options before the first pass. Leave detailed RPT logging off. The review works without it.
2. Join the pilot, left jumpmaster or right jumpmaster slot. These are mission slots. Taking over a vacant cabin station gives operational authority only.
3. After the jump, use **Review training exits** on the wheel. Read up to three entries, newest first. Select it again for earlier pages. After the oldest page, the next selection returns to the newest. A new result brings you back to the latest page.
4. Read the number for overall departure order, then the door, name, hook state and pack. **Gap** measures the time since the previous separation acknowledgement at that door. The first jumper on each side has no gap. Unnumbered entries include changed mains and interrupted exits.
5. **Canopy** gives the time from separation acknowledgement until the server saw a wing. **Wrong canopy** also shows the unexpected wing. Network and polling delays affect this time. A manual opening can match the expected canopy. **Canopy unconfirmed** means the observation ended without a visible canopy. Check the player’s account of the jump before drawing conclusions.

This exercise keeps up to 64 recent entries for that aircraft. It does not produce a score or write a permanent review. Turn off evaluation to clear the sheet. Changes to the lobby’s separate diagnostic logging apply at the next mission start.

### Reading the timing fields

A left T-11 followed by a right vanilla jumper can show **First on side** for both. The next left jumper might show **Gap 4.21 s** and **Canopy 2.42 s**. The first number is the interval between the two left exits. The second is the server’s observation of this jumper’s canopy. Interrupted attempts have no invented exit time. Use the visual result and the jumper’s account to investigate a missing or unexpected wing.

## Briefing a door team

The drill uses the same USAF jump-door actions as a mission without the exercise. Choose the correct side by aircraft left or right. Brief the signal mode and the policy for jumping on green. The standard setup relies on voice. Enable individual options under **Optional drills** only when the exercise needs them.
