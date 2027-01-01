# Development roadmap

**Completed foundation** · v0.5.0 preserves the approved movement, roles, native controls, signals and equipment path. **Open** · multiplayer and human acceptance. [Current evidence](docs/Testing.md) · [History](CHANGELOG.md)

## Current work order

| Phase | Deliverables in order | What the crew should notice |
|---|---|---|
| 1. Simpler controls | 1. Shorter wheel · 2. One door control per operation · 3. Optional drill settings | Stand, hook and run a door without a list of training commands. |
| 2. Natural movement | 4. Continuous mouse turning · 5. Body-relative movement and free look · 6. Integrate roles, lines, exits and observer animation | Walk and look around as on patrol. Taking a station should leave the player in charge of facing the line. Compare the same player and kit on foot and in a banking aircraft. |
| 3. Seats and cameras | 7. Contested returns · 8. Seated visibility · 9. Apparent scale · 10. Third person · 11. Freefall continuity | Follow a jumper from a bench through exit. Check both seats and both viewpoints when another passenger claims the seat late. |
| 4. Multiplayer and voice | 12. Synchronization · 13. Footsteps · 14. Reconnect and interruption recovery · 15. ACRE2 · 16. TFAR | See the same motion on two screens. Rejoin without stale roles or timers. Hear both directions on the authorized aircraft channel. |
| 5. Operational polish | 17. Bracing · 18. Green sequencing · 19. Static-line presentation · 20. Crew flight and stable release | Check loaded kit, clearance and once-only deployment with human crews. Publish a tested revision with rollback instructions. |

[Compare ground and cabin movement](docs/Testing.md#compare-a-patrol-with-cabin-movement) before changing the controls. Record the current role turns as the reference and keep results from experimental movement builds separate.

Milestones can ship independently once qualified. The existing 25-item roadmap below records the earlier goals and their evidence. Current phase numbers in this table take precedence.

## Crew revision history

Earlier work began with seated visibility, visible steps, jumpmaster contact and optional ACRE2 and TFAR intercom. The walking update adjusts the cadence of eight native cycles and moves the jumpmaster’s boots inside the sill. Verify actual foot travel, grip, first-jumper clearance and seated visibility independently. The green-light beta adds server checks, spacing and red on closure. Scripted local clients have made separate green exits with mixed canopies. Verify same-door sequencing, red interruptions under latency and human input. Passenger intercom is in opt-in testing. Check speech, disconnects, channel restrictions and isolation before relying on it. Readiness, inspections, seven signals and consensual safety assistance are in development. Verify the cues from both lines, repeat with a late join and interrupt a check during an equipment change. A stationary personal inspection now includes a short harness pull. Check it against different vests and loaded chest bags from both sides. Instructor review, equipment motion, local sound controls, pack appearance and moving webbing are now in testing. Check pack fit, duplicate visuals, voice clarity and the two lamps in sun and darkness. Repeat with full sticks before relying on the measured local frame times.

The historical list below preserves the original milestones. The long-term control goal has changed. After the immediate repairs, compare ordinary patrol movement with full mouse turning and body-relative travel in a banking cabin. Native hold and toggle free look should preserve the direction of travel. Station assignments should keep the heading selected by the player. The standing positions and mirrored turns in the current build remain useful controls for that comparison.

## Historical phase One · reliability and multiplayer stability

These five issues retain their original evidence. [Measured results](docs/Testing.md#reliability-preview) include full-cabin recovery after a temporary shortage, timed conflicts and a failing last-moment seat claim. The observer still sees a delayed correction after separation. Headless delay, the vertical view change and forced reconnects remain open. Keep the warning against airborne reseating until the full matrix passes.

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 1 | Survive returning to cargo | Owner-local transfer and server seat reservation | Both sides, multiple seats and lives, loaded kits, negative and interrupted cases preserve health, gear and role with normal damage enabled. |
| 2 | See other people move and stop convincingly | Matched owner, server, graphical and headless traces | No sustained discrepancy over 25 cm, stop within 7.5 cm, no harmful snap, reversal or step replay. |
| 3 | Leave through the visible door without a forward jump | Separate simulation and draw transforms | Both views and doors plus an observer show continuous departure, physical clearance, correct speed and unchanged opening. |
| 4 | Reconnect into the current flight cleanly | Verified clients and current snapshots | Repeated clean joins, disconnects and forced replacements during activity without verification errors, stale state or duplicate props. |
| 5 | Recover from interrupted actions | Life, equipment and owner checks | Interrupt every stage. No stale authority, timer, support or restriction. Other participants continue. |

## Historical phase Two · cabin movement and camera

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 6 | Look up and down independently | Native passenger view and brace | Human checks show usable pitch standing, walking, hooking and leaning without body movement. |
| 7 | Stop a horizontal glance precisely | Stable role headings and free look | Slow scans and fast stops show no extra inertia, acceleration, recentering or body yaw. |
| 8 | Start and stop walking naturally | Verified input and stop telemetry | Smooth starts and stops at different loads and frame rates retain responsiveness and 7.5 cm precision. |
| 9 | Step sideways and diagonally cleanly | Travel vector and movement blending | Owner and observer see feet agree with the accepted path through reversals and stops. |
| 10 | Move past benches and kit without snagging | Surveyed cabin, role points, tether and occupied positions | Both aisles and door approaches pass loaded crossing tests without clipping, trapping or passing through another person. |

## Historical phase Three · jumpmaster presentation and immersion

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 11 | Brace with believable weight and extension | Original motion keys and stable pivot | Both sides show balanced posture, credible support and a controlled return. |
| 12 | Put both hands on the frame | Measured jambs and revised brace | Independent close views show contact throughout the hold without severe clipping. |
| 13 | See the approach and ground | Head limits, posture and frame geometry | A master identifies forward, rearward and downward landmarks at each door. |
| 14 | Keep the first jumper clear | Refined bounds, brace and real kit | Ten cycles per side preserve the ready point, sight, contact, signals and unobstructed return, then the same jumper exits successfully. |
| 15 | Plant feet during half-turns | Mirrored step and observer timing | One natural step per change, no sliding or replay, approximately 0.68 s in either direction. |

## Historical phase Four · static-line equipment and presentation

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 16 | Read the woven yellow strap in varied light | Texture, edges and roughness | Close, distant, day and night views show credible fibres and edges without glare or shimmer. |
| 17 | See believable slack and tension | Cable limits and frame budget | The line follows stops, turns and leaning with controlled curvature and secondary motion, without stretching through obstacles. |
| 18 | See the snap ride the cable | Hook geometry and actual wire position | Both sides show contact and correct orientation through travel and hookup. |
| 19 | Attach to the correct pack | Verified vanilla, T-11, T-10, MC6 and Intruder geometry | Every recognized variant keeps its attachment aligned through movement, lean and exit. |
| 20 | Reach up and hook on visibly | Hand targets, clip and interruption handling | Observers see reach, manipulation and return to ready. Cancellation leaves the correct connection state. |

## Historical phase Five · jumping and operational refinement

| # | Gameplay outcome | Depends on | Completion evidence |
|---|---|---|---|
| 21 | Step, turn and push into freefall | Clearance and camera continuity | Aft initiation, outward step, rotation and native fall blend at both doors with correct velocity. |
| 22 | Distinguish both door signals at a glance | Revised fixtures in development. Check loaded sight lines with people in both aisles. | Each line correctly reads opposing signals by day, night and with NVGs. |
| 23 | Clear the opening in unit kit | Pack offsets, brace and exit motion | Chest bags, weapons, helmets, reserves and varied mains clear both frames and remain accounted for after landing. |
| 24 | Keep a full aircraft responsive | Movement, animation, webbing and network profiles | Compare baseline and loaded frame-time distributions, bandwidth and handler counts on real clients. No accumulating cost or lost motion accuracy. |
| 25 | Complete a human multiplayer acceptance flight | All prior gates and realistic network conditions | Two human masters run repeated loaded passes with mixed mains, changing lights and successive exits. Record every participant's clearance, canopy, inventory, timing and recovery. |


### Instructor review in development

The Altis drill now includes an optional, temporary exit review. It shares results with selected mission slots, with no compulsory score. Verify instructor and ordinary participant views, interrupted exits, repeated operations and the effects of real network delay during a human flight.
