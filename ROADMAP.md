# Development roadmap

**Completed foundation** · v0.5.0 preserves the approved movement, roles, native controls, signals and equipment path. **Open** · multiplayer and human acceptance. [Current evidence](docs/Testing.md) · [History](CHANGELOG.md)

## Phase One · reliability and multiplayer stability

All five items are active. [Preview measurements](docs/Testing.md#reliability-preview) track the improvements and remaining failures. The current seat trial survived a contested return. Earlier flights passed the rendered walking comparison but still showed headless lag, a vertical camera step and a second-jumper correction. Forced replacement remains timing-sensitive. Human multiplayer acceptance remains open. The warning against airborne reseating remains in force.

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 1 | Survive returning to cargo | Owner-local transfer and server seat reservation | Both sides, multiple seats and lives, loaded kits, negative and interrupted cases preserve health, gear and role with normal damage enabled. |
| 2 | See other people move and stop convincingly | Matched owner, server, graphical and headless traces | No sustained discrepancy over 25 cm, stop within 7.5 cm, no harmful snap, reversal or step replay. |
| 3 | Leave through the visible door without a forward jump | Separate simulation and draw transforms | Both views and doors plus an observer show continuous departure, physical clearance, correct speed and unchanged opening. |
| 4 | Reconnect into the current flight cleanly | Verified clients and current snapshots | Repeated clean joins, disconnects and forced replacements during activity without verification errors, stale state or duplicate props. |
| 5 | Recover from interrupted actions | Life, equipment and owner checks | Interrupt every stage. No stale authority, timer, support or restriction. Other participants continue. |

## Phase Two · cabin movement and camera

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 6 | Look up and down independently | Native passenger view and brace | Human checks show usable pitch standing, walking, hooking and leaning without body movement. |
| 7 | Stop a horizontal glance precisely | Stable role headings and free look | Slow scans and fast stops show no extra inertia, acceleration, recentering or body yaw. |
| 8 | Start and stop walking naturally | Verified input and stop telemetry | Smooth starts and stops at different loads and frame rates retain responsiveness and 7.5 cm precision. |
| 9 | Step sideways and diagonally cleanly | Travel vector and movement blending | Owner and observer see feet agree with the accepted path through reversals and stops. |
| 10 | Move past benches and kit without snagging | Surveyed cabin, role points, tether and occupied positions | Both aisles and door approaches pass loaded crossing tests without clipping, trapping or passing through another person. |

## Phase Three · jumpmaster presentation and immersion

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 11 | Brace with believable weight and extension | Original motion keys and stable pivot | Both sides show balanced posture, credible support and a controlled return. |
| 12 | Put both hands on the frame | Measured jambs and revised brace | Independent close views show contact throughout the hold without severe clipping. |
| 13 | See the approach and ground | Head limits, posture and frame geometry | A master identifies forward, rearward and downward landmarks at each door. |
| 14 | Keep the first jumper clear | Refined bounds, brace and real kit | Ten cycles per side preserve the ready point, sight, contact, signals and unobstructed return, then the same jumper exits successfully. |
| 15 | Plant feet during half-turns | Mirrored step and observer timing | One natural step per change, no sliding or replay, approximately 0.68 s in either direction. |

## Phase Four · static-line equipment and presentation

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 16 | Read the woven yellow strap in varied light | Texture, edges and roughness | Close, distant, day and night views show credible fibres and edges without glare or shimmer. |
| 17 | See believable slack and tension | Cable limits and frame budget | The line follows stops, turns and leaning with controlled curvature and secondary motion, without stretching through obstacles. |
| 18 | See the snap ride the cable | Hook geometry and actual wire position | Both sides show contact and correct orientation through travel and hookup. |
| 19 | Attach to the correct pack | Verified vanilla, T-11, T-10, MC6 and Intruder geometry | Every recognized variant keeps its attachment aligned through movement, lean and exit. |
| 20 | Reach up and hook on visibly | Hand targets, clip and interruption handling | Observers see reach, manipulation and return to ready. Cancellation leaves the correct connection state. |

## Phase Five · jumping and operational refinement

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 21 | Step, turn and push into freefall | Clearance and camera continuity | Aft initiation, outward step, rotation and native fall blend at both doors with correct velocity. |
| 22 | Distinguish both door signals at a glance | Housing, material and light placement | Each line correctly reads opposing signals by day, night and with NVGs. |
| 23 | Clear the opening in unit kit | Pack offsets, brace and exit motion | Chest bags, weapons, helmets, reserves and varied mains clear both frames and remain accounted for after landing. |
| 24 | Keep a full aircraft responsive | Movement, animation, webbing and network profiles | Compare baseline and loaded frame-time distributions, bandwidth and handler counts on real clients. No accumulating cost or lost motion accuracy. |
| 25 | Complete a human multiplayer acceptance flight | All prior gates and realistic network conditions | Two human masters run repeated loaded passes with mixed mains, changing lights and successive exits. Record every participant's clearance, canopy, inventory, timing and recovery. |
