# Administration

Load the core and required providers in the same order on all peers. Use **Options → Addon Options → Static Line** for settings. Shared values affect the simulation. Configure them centrally and verify them after restart and JIP. Local preferences affect only that user's input or presentation. Start with the defaults for the first flight.

## Bindings

Under **Options → Controls → Configure Addons → Static Line**, check conflicts with your unit preset. Bindings are personal. They request the same actions that the server checks for the wheel.

| Action | CBA ID | Default | Behaviour |
|---|---|---|---|
| Lean / return | `SLPO_Lean` | Ctrl + Shift + ↑ | Toggle by default. With hold enabled release to return. |
| Red | `SLPO_Red` | Ctrl + Shift + ← | Stop according to coordination mode. |
| Green / consent | `SLPO_Green` | Ctrl + Shift + → | Signal or cast the assigned master's vote. |
| Jump | `SLPO_Jump` | Ctrl + Shift + ↓ | Initiate your own eligible exit. |

## Settings

| Setting | Options and default | Scope | Effect |
|---|---|---|---|
| Signals • Coordination (`SLPO_mode`) | Independent / Synchronized / Coordinated. Independent | Shared | Independent sides, either master controls both, or two fresh votes. Changing mode resets both to red. |
| Signals • Red on closure (`SLPO_closeRed`) | On | Shared | A newly closed door cancels green on that side. Linked policies reset both sides and consent. |
| Optional drills • Jumpmaster readiness (`SLPO_readiness`) | Off | Shared | Advisory stick status, separate from coordinated lamp consent. |
| Optional drills • Jumpmaster hand signals (`SLPO_gestures`) | Off | Shared | Enables seven voluntary hand signals and the nod others see when a stationary jumpmaster reports ready. Disabling gestures leaves stick readiness, lights and voice calls independent. |
| Optional drills • Optional safety assistant (`SLPO_safety`) | Off | Shared | One volunteer can check a line and offer to hook or unhook. Requires the other person to accept while close on red. |
| Optional drills • Cabin checks (`SLPO_checks`) | Off | Shared | Brief door and equipment checks. Readiness alone adds no inspection action. |
| Presentation • Equipment movements (`SLPO_kitMotion`) | On | Local | Show hookup and release reaches and the short shoulder pull during a stationary personal check. Leaves line validation, the inspection result and other players’ preferences unchanged. |
| Presentation • Equipment and deck volume (`SLPO_kitVolume`) | 0–1, 0.45 | Local | Control your own clip, release and footstep sounds. Zero silences this layer. |
| Presentation • Open-door airflow (`SLPO_wind`) | 0–1, 0.30 | Local | Increase wind near either open door in flight. Set to zero to turn this layer off. |
| Presentation • Explain blocked actions (`SLPO_context`) | On | Local | Give the reason for a blocked action. Off gives a short general message. Requires feedback. |
| Cabin • Carry passenger intercom (`SLPO_intercom`) | Off | Shared | Enabling takes effect on the next Stand. Switching off clears active temporary links on the next update. The voice provider still controls native seats. Test one compatible provider at a time. |
| Exit • Jump on green (`SLPO_autoJump`) | 0 deliberate, 1 immediate, 2 manual | Shared | Default 0. A jumper waiting at the mark makes a fresh step toward the door after green. Mode 1 accepts waiting jumpers. Jumpmasters always initiate their own exits. |
| Exit • Additional spacing (`SLPO_jumpInterval`) | 0–5 s, 0.35 | Shared | Additional time from confirmed ordinary separation until the same door can accept another ordinary request. Zero keeps physical clearance alone. |
| Signals • Strict red light (`SLPO_strict`) | Off | Shared | Block ordinary exits on red. Off gives procedural enforcement. Jumpmasters at their own exit are exempt. |
| Stations • Station reach (m) (`SLPO_controlRange`) | 0.45–1.50 m, 0.86 | Shared | Maximum horizontal distance to the assigned aft station for controls and lean. |
| Stations • Take station radius (m) (`SLPO_stationRange`) | 0.70 m | Shared | 0.30–0.76 m from the aft station, capped by station reach. Only available while standing. |
| Stations • Reseat distance (m) (`SLPO_seatRange`) | 0.75–2.25 m, 1.45 | Shared | Search radius for the closest vacant passenger place. |
| Stations • Hold to lean (`SLPO_hold`) | Off | Local | Release the lean key to come inside. Off selects toggle. The native Lean outside action always stays braced until Return inside or another valid transition. |
| Cabin • Walking speed (m/s) (`SLPO_pace`) | 0.55–1.85 m/s, 1.24 | Shared | Maximum deck-relative pace before weight adjustment. |
| Cabin • Limit travel after hookup (`SLPO_limit`) | On | Shared | Restrict movement to the connected cable side and available length. |
| Cabin • Unstowed length (m) (`SLPO_reach`) | 1.05–2.10 m, 1.38 | Shared | Effective pack-to-cable working span, including height. The rest remains stowed. At short settings the [aft travel check](Testing.md#working-length-at-the-aft-stop) can reach the line before the cabin boundary. |
| Cabin • Hook range (m) (`SLPO_hookRange`) | 0.86–1.45 m, 1.13 | Shared | Distance from upper pack to cable for Hook On, capped by working span. |
| Exit • Jump radius (m) (`SLPO_jumpRange`) | 0.31–0.92 m, 0.62 | Shared | Horizontal tolerance at the first position or the assigned aft station. |
| Exit • Opening delay (s) (`SLPO_delay`) | 0.40–6 s, 2.40 | Shared | Time from confirmed physical separation to the native open action. Captured at commitment. |
| Exit • Other native parachute classes (`SLPO_packs`) | Blank | Shared | Exact additional native main class names. The six verified JH mains work with this field empty. |
| Presentation • Lamp spill (`SLPO_light`) | 0–2, 0.65 | Local | Sets the spill around the lit lens. Zero leaves the signal visible. The server still controls each signal. |
| Presentation • Cabin detail range (m) (`SLPO_range`) | 25–200 m, 75 | Local | Build local props within this distance of the aircraft. |
| Presentation • Webbing detail (`SLPO_detail`) | Low 4 / Standard 5 / High 6, Standard | Local | Number of pieces in the local yellow strap. Each level has matching proportions. Changing this has no effect on walking reach or automatic release. |
| Presentation • Show feedback (`SLPO_feedback`) | On | Local | Show brief notices for explicit attempts, safety offers and changes to the other stick’s readiness. Off also clears active notices. Requested inspections use their own display. |
| Cabin • Walk in view direction (`SLPO_viewWalk`) | On | Local | Project movement onto the deck along your view. While free look is active the body axes control walking. Off uses body axes throughout. |
| Diagnostics • Log release times (`SLPO_debug`) | Off | Local | Record role-neutral transition and deployment timings in the local RPT. |

**Recommended introduction.** Keep Independent, procedural red, the default reach limits and 2.4 seconds. Brief both sides over voice. To rehearse coupled stops, try Synchronized. For a two-master check select Coordinated. Strict red enforces ordinary release eligibility, but cannot recall a committed jump or stop a master at their own exit. A mode change resets the signals. See the [light matrix](Jumpmaster.md).

**Example mission policy.** Set `cba_settings_hasSettingsFile = 1;` at the top level of your own mission's `description.ext`. Merge the following into its `cba_settings.sqf` for coordinated strict drills. Check server locks and repeat on a late client. Remove the overrides and restart to restore your normal policy.

```sqf
force SLPO_mode = 2;
force SLPO_strict = true;
force SLPO_delay = 2.4;
```

If using a restricted `CfgRemoteExec`, merge this entry into the existing `Functions` block. Retain your framework and mission entries.

```cpp
class SLPO_fnc_request { allowedTargets = 2; jip = 0; };
```

Apply your normal server signature and integrity policy. Verify the same signed build and providers on every peer. Keep diagnostic mode off unless collecting an isolated report. The mission's separate sampling parameter can generate substantial logs.

Sources in this checkout include [settings and key handlers](../source/addons/core/functions/fn_settings.sqf) and [eligibility rules](../source/addons/core/functions/fn_allowed.sqf).

## Choosing an exit policy

Use deliberate movement for unit training. A jumper arriving on green continues into the exit. A jumper already waiting needs a new step. Immediate mode starts a waiting jumper when the opening clears. Manual keeps the wheel and keybind as the only controls. The automatic trigger covers at most 0.38 m around the first mark. Red always blocks automatic requests. Choose strict red if you also need the server to reject ordinary manual requests on red.

```sqf
force SLPO_autoJump = 0;
force SLPO_jumpInterval = 0.35;
force SLPO_closeRed = true;
```

The spacing period begins when the previous ordinary jumper confirms separation. It adds to the exit animation. Zero removes only this extra wait. The master can still call red or leave manually once clear.


## Training evaluation

| CBA setting | Scope | Default | Effect |
|---|---|---|---|
| Training evaluation (`SLPO_evaluation`) | Shared, Diagnostics | Off | Permit explicitly enrolled exercise aircraft to keep a temporary exit register. |

For the [Altis drill](Missions.md#review-a-training-flight), enable the option on the server before the exercise. The pilot and two designated jumpmaster slots can request the review. Disabling it clears the sheet. Ordinary missions do not enroll aircraft automatically.

```sqf
force SLPO_evaluation = true;
```

### Exercise diagnostics

The Altis lobby parameter `SLT_Samples` defaults to 0. Set it to 1 for a planned diagnostic run. This can log input axes, viewing direction, position, HUD state, equipment and landing details to local RPTs. Inform participants first. Restore 0 at the next start. Instructor review uses its own temporary register and needs no detailed logs. Existing server presets that explicitly select 1 will still turn tracing on.

## Updating a unit's controls

On a fresh profile the ordinary menu has no drills. Existing explicit CBA, mission or server overrides still apply. To use the shorter menu on an existing server, open **Optional drills** and turn off **Cabin checks**, **Jumpmaster hand signals**, **Jumpmaster readiness** and **Optional safety assistant**. Keep light coordination, equipment validation and automatic jumping configured separately. Disabling drills changes none of these safety checks.
