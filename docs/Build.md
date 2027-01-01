# Build, install and recover

## Build the exact source revision

Use Windows, Git, Python 3.11 or newer, [HEMTT 1.24.0](https://github.com/BrettMayson/HEMTT/releases/tag/v1.24.0) for Windows x64, Arma 3 and [Arma 3 Tools](https://store.steampowered.com/app/233800/Arma_3_Tools/). Install the [game dependencies](Compatibility.md) separately. Start from a clean working directory. Give HEMTT a working game and Binarize installation. Allow the staging links it requires.

In PowerShell, enter the two full installation paths at the prompts. Omit surrounding quotes. The example builds this development branch. To reproduce the permanent baseline instead, use a new checkout and substitute `git switch --detach v0.5.0` in the third line.

```powershell
git clone https://github.com/connordwalsh/arma3-parajump-overhaul.git
Set-Location arma3-parajump-overhaul
git switch development
git rev-parse HEAD
$env:HEMTT = Read-Host 'Full path to hemtt.exe'
$env:ARMA3_TOOLS = Read-Host 'Arma 3 Tools installation directory'
python tools/check.py
python tools/build.py --name preview
Get-FileHash -Algorithm SHA256 -LiteralPath 'dist/preview/@staticline/addons/slpo_core.pbo'
```

[The builder](../tools/build.py) stages the addon outside the checkout's Git metadata, runs HEMTT check and build, packs a three-file mission with BI FileBank and inspects both PBOs. Find source, tool and output SHA-256 digests in `dist/preview/manifest.json`. For another run use a new name. Compare manifests and inspect unexpected changes. The exercise uses fixed timestamps. BI model binarization can vary between runs. Compare the members individually when the core hashes differ. The approved local baseline used pinned original compiled models. The public build starts with editable MLODs and carries no private build cache.

### Source preview and the packaged beta

The source build uses the editable models and an unbranded mod descriptor. It omits the separate Launcher artwork and signing keys. A fresh build produced different binary data for the two lamp models and the snap hook. Their editable inputs matched. The other PBO members and training mission matched the signed preview byte for byte. Compare the editable inputs, individual PBO members and mission hash before drawing conclusions from a different archive digest. A server must use the signature matching its exact PBO.

## Install and verify

1. Close Arma. Preserve the existing mod folder, matching scenario and applicable server keys together in a separate dated location. Record their hashes. Rehearse the copy and restore in a spare directory first.
2. Copy `dist/preview/@staticline` to a local mod directory and add the folder in Launcher. The folder contains `mod.cpp` and `addons/slpo_core.pbo`. Do not load a second copy. Add the required mods before it and save a separate test preset.
3. Copy `dist/preview/MPMissions/SLPO_Drill.Altis.pbo` into the host's `MPMissions` directory. Avoid an unpacked copy with the same name. Compare the installed hashes with the manifest.
4. The build is unsigned. For a signature-checked server use an authorized signing identity, sign the exact tested addon PBO with BI tools, verify it and install the matching public key under server `Keys`. Keep private keys outside this tree. Maintain normal signature verification. Server and players must load matching versions.
5. Start a private Altis flight. Check the expansion name, left slot, assigned seat and main. Inspect the RPT for missing patches, models, functions or script errors. A trusted local diagnostic can read `getText (configFile >> "CfgPatches" >> "SLPO_Core" >> "slpoBuild")`. This branch reports `SLPO-0.6.0-work`. Several iterations can share that label. Record `git rev-parse HEAD` and compare the manifest and file hashes before every test. The MVP reports `SLPO-MVP-0.5.0`.

## Upgrade and rollback

Stage the whole new pair first. Test both PBOs on a separate preset. With the game closed, replace the mod as a unit and update the mission at the same time. Never merge old and new addons or signatures. After a failed copy, keep it isolated and restore both saved originals. Recheck their hashes, load order and first boarding before resuming. Remove only obsolete keys exclusively used by the retired build. To uninstall, unload the mod and remove its dedicated folder and exercise after preserving any edits. Leave profiles, saves and other mods untouched.

## Optional art work

No generator is needed for a normal build. In a disposable branch, run `python authoring/hardware.py` with HEMTT set as above, then `python authoring/place.py` to regenerate original models and materials. The hardware generator pins the reference HEMTT binary. For the light fixtures alone, run `python authoring/hardware.py --lamps-only` in a disposable checkout. This writes the two editable lamp models and their two materials. It leaves the supports, hook, wire and webbing intact. To regenerate only the yellow webbing, run `python authoring/hardware.py --web-only`. The three editable models share the existing woven texture. Review all three together when changing the number of links, seam overlap or material dimensions.

For new motion keys, use Blender 5.3.1 with the local BI bind pose and ARMA3_TOOLS set. From the repository root run the following in a fresh process.

```powershell
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python authoring/motion.py
```

The motion script writes five original clips for the rise, brace, hook, harness check and exit. The interrupted check plays the returning part of the same harness clip. If you change its timing or wrist position, recheck the return phases in [fn_gesture.sqf](../source/addons/core/functions/fn_gesture.sqf) against rendered hand movement.

The generators overwrite corresponding editable assets. Review every diff, rebuild from source and check the passenger proxy, all motions, view limits, lights and webbing in the game. Never add a BI reference file to the repository.

## Recreating the four equipment effects

The checked-in Ogg Vorbis clips are build inputs. You can build without installing any audio tools. To study or change the original sound design, use Python 3.12 or newer and your own FFmpeg with libvorbis. In a clean checkout use a destination that does not exist.

```powershell
$encoder = Read-Host 'Full path to ffmpeg.exe'
python -B authoring/foley.py $encoder .build/foley
Get-ChildItem .build/foley/*.ogg | Get-FileHash
```

The script writes four mono clips at 44.1 kHz and reports the uncompressed sample hashes. Encoders can produce different file bytes. Compare with `source/addons/core/art`, audition each clip and keep unrelated media outside the addon. Check opening, removal, reset, quiet settings and speech clarity in game before changing the default levels.
