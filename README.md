# Static-Line Parajumping Overhaul

**Arma 3 · 0.6.0-work · development snapshot**

The [permanent MVP](https://github.com/connordwalsh/arma3-parajump-overhaul/tree/v0.5.0) preserves the approved handling model. This branch tests eight-direction walking on remote clients, transfer safety, synchronization, freefall and interrupted actions. Read the [measured results](docs/Testing.md#reliability-preview) before planning a crew flight.

Run a two-door jump from a moving USAF C-130J. Walk the aisle, clip onto the overhead cable and wait for the crew's call. Each jumpmaster can check the ground from their own door. Read the [light at your door](docs/Testing.md#check-both-jump-lights). Red is above green, so the position is useful under night vision. On green, an ordinary hooked jumper can walk directly into the exit. If you were waiting, take a fresh step toward the opening. Jumpmasters use Jump themselves.

> **Avoid Return to seat in flight.** The MVP can kill a player during the transfer. The development branch protects another jumper’s reserved seat during recovery. Two earlier timed conflicts were rejected before native entry. A late external seat change can still put the returning person in the wrong seat briefly, even if a later correction succeeds. Stay standing and restart the exercise for another pass. Other players may see a delayed jump in position at freefall. Scripted AI landings also remain under investigation. Multiplayer acceptance is open.

The first-person view now keeps the same default scale through Stand, walking and hooking on at speed. This corrects the apparent zoom change.

**Seated visibility is limited.** A native seated passenger can lose sight of a standing jumper in first person. The passenger may appear only through an opening. Keep commands on voice and confirm readiness with the people in each line. [Reproduce the issue](docs/Testing.md#cabin-visibility-and-stride).

**Running a stick?** Use the [jumpmaster checks and signals](docs/Jumpmaster.md#checks-and-hand-signals) and the [optional safety assistant](docs/Player.md#assistance-on-red). Readiness is advisory. Each jumper keeps control over changes to their own hook.

**Checking your rig?** The development branch shows the worn main on the standing support. Look for your harness and yellow webbing. Stop and choose **Check my main and line** to check the worn pack and line. Others can see your character reach for the shoulder strap. [Personal options](docs/Administration.md#settings) control the reaching motion, gear sounds and wind. These effects carry no release authority.

**Running a training flight?** Enable [instructor review](docs/Missions.md#review-a-training-flight) to check order, door intervals and actual canopy observations in the Altis drill. It starts off.

**Testing voice mods?** [Passenger intercom](docs/Compatibility.md#passenger-intercom) is an opt-in experiment. Use a separate flight for each provider. The versioned stable source remains [v0.5.0](https://github.com/connordwalsh/arma3-parajump-overhaul/tree/v0.5.0).

## Using an existing mission

The addon starts through CBA. The included Altis drill is optional. Place a USAF Utility passenger `USAF_C130J` with an AI or human pilot in your mission. Give each jumper a supported main and a cargo seat. No module or mission initialization script is required. The pilot route, training parameters and automatic practice loadouts belong to the drill. See [mission setup](docs/Missions.md) for multiplayer and loadout checks.

## Start a flight

1. Install [CBA_A3](https://steamcommunity.com/sharedfiles/filedetails/?id=450814997), [USAF Main](https://steamcommunity.com/sharedfiles/filedetails/?id=2397360831) and [USAF Utility](https://steamcommunity.com/sharedfiles/filedetails/?id=2397376046) separately. Use the **passenger** `USAF_C130J`. The freighter and other aircraft are outside this profile.
2. Follow the [Windows build and installation guide](docs/Build.md). This repository contains editable source. Load the resulting `@staticline` after the required mods on the server, players and headless clients.
3. Host a private Altis session with `SLPO_Drill.Altis.pbo`. Choose **Left jumpmaster**. Leave the pilot slot empty for the AI. Use daylight, 650 m and vanilla for a first pass.
4. Look toward the ramp, select **Stand** in Arma's action menu and move with WASD. The slot places you near the door. Walk past the opening and take the station to receive authority. See the [crew guides](#crew-guides) before jumping.

## What the MVP preserves

- Continuous movement in aircraft coordinates. Jumpers face aft, masters turn toward the line in a mirrored 0.68-second step. Arma handles head movement and free look.
- Two jumpmaster stations, voluntary leaning, separate paratroop doors and three ways to coordinate the lights. Red is procedural by default. Commands travel over voice.
- Native scroll actions and four configurable CBA shortcuts. Choose deliberate, immediate or manual departures. The server checks each door separately.
- Yellow webbing, limited travel while hooked, an outward turn on departure and a native opening request after 2.4 seconds by default.
- Vanilla mains and six optional JH mains, including the T-11. ACE and either supported chest system are optional. No aircraft, canopy or provider files are bundled.

## Crew guides

| If you are… | Start here |
|---|---|
| Jumping | [Equipment, movement, hook, exit and landing](docs/Player.md) |
| Running a door | [Stations, lights, observation and handover](docs/Jumpmaster.md) |
| Flying or making a scenario | [Aircraft, seats, drill parameters and coordination](docs/Missions.md) |
| Running a server | [All settings, bindings and network policy](docs/Administration.md) · [Compatibility](docs/Compatibility.md) |
| Building or changing the addon | [Build, install and recovery](docs/Build.md) · [Architecture](docs/Development.md) · [Contributing](CONTRIBUTING.md) |
| Evaluating a change | [Tests, limitations and troubleshooting](docs/Testing.md) · [Changelog](CHANGELOG.md) · [Roadmap](ROADMAP.md) |

Remote players can lag. The freefall camera still changes height. Forced reconnects can log verification errors, and interrupted actions need wider coverage. Use isolated flights until the [acceptance checks](docs/Testing.md) are complete.

See [credits and rights](RIGHTS.md). No public software or asset license has been selected.
