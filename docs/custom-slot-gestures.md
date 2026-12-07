# Experimental custom slot gestures (v2.1.1)

This opt-in mode preserves the original UEVR build, rendering settings, wand trail, voice casting and left-palm Protego. Enable **Custom Slot Gestures (Right Trigger + L, Flick Basic Cast)** in the Hogwarts Legacy Config panel. Enable the existing **Enable Flick Casting** setting for downward wrist flicks. Disable the custom mode to return to upstream glyphs and repeat-last-spell flicks.

## Controls

Hold the right trigger, draw a two-stroke L through the imaginary face-button diamond, release to cast the equipped spell at the endpoint:

| Path | Motion | PlayStation / XInput |
|---|---|---|
| Triangle → centre → Circle | down, right | Circle / B |
| Circle → centre → Triangle | left, up | Triangle / Y |
| Triangle → centre → Square | down, left | Square / X |
| Circle → centre → Cross | left, down | Cross / A |

Downward wrist flick without the trigger casts Basic Cast using the existing raw flick detector and moving-cast helper. A stationary right-trigger tap shorter than 200 ms also casts Basic Cast; unrecognized long drawings do nothing. For Revelio (no slot required), hold the right trigger, draw a circle at or above head height, and release. Either direction and horizontal or vertical circles are supported. The native glyph plugin is stopped while custom mode is enabled; voice casting remains available. The old right-trigger face-button/stick casting is replaced on foot in custom mode. Ancient Magic and Protego use existing controls; upward flick still cancels continuous spells when eligible.

## Design and limitations

A pure Lua classifier samples the existing wand muzzle socket in a head-relative horizontal/vertical plane. It fits two segments with at least 5 Unreal units per stroke, +/-30 degree cardinal direction tolerance, 60–120 degree corner, and 78% minimum path efficiency. It rejects ambiguous paths and gestures longer than 1.5 s. Revelio additionally checks a mostly closed circular path in the horizontal or vertical plane, near/above head height, within 2.5 seconds. Its minimum projected diameter is about 12 Unreal units. Short-tap detection now includes depth motion. Parameters are initial experimental values, not calibrated against real headset recordings. Translation, head turning, tracking loss and low sampling rates may affect recognition. A recognized slot is sent via the existing vanilla trigger + face-button input convention after remapping; the pulse holds the trigger for 500 ms to avoid an extra Basic Cast. One additional pending cast is allowed. This may limit maximum combo cadence. Menus/cutscenes/mounts/holstering gate the custom path. No new runtime dependency or DLL change. CI tests the classifier and Lua syntax only, not actual UEVR input or spell casting.

## Install the experiment (Windows PowerShell)

Close the game and injector. From the fork checkout on the feature branch:

```powershell
git switch feat/basic-cast-flick
git pull --ff-only
$profile = "$env:APPDATA\UnrealVRMod\HogwartsLegacy"
$backup = Join-Path $env:APPDATA ("HL_UEVR-scripts-backup-" + (Get-Date -Format 'yyyyMMdd-HHmmss'))
Copy-Item "$profile\scripts" $backup -Recurse
Copy-Item .\scripts\main.lua "$profile\scripts\main.lua" -Force
Copy-Item .\scripts\helpers\spells.lua "$profile\scripts\helpers\spells.lua" -Force
Copy-Item .\scripts\helpers\slot_gestures.lua "$profile\scripts\helpers\slot_gestures.lua" -Force
Write-Host "Backup: $backup"
```

Restart the same working UEVR injector and game; enable the custom checkbox. Test near a safe target: four loaded slots, no extra Basic Cast after each L, tap and downward flick, fast alternating spells, invalid draws, opening menus mid-draw, holstering, cutscenes and broom flight. Verify that voice casting, Protego and original wand trail still work.

To rollback, close the game and injector, restore the backed-up scripts directory (remove the experimental directory before copying the backup), or toggle the custom checkbox off to restore upstream controls. Preserve the existing config, data, and DLLs. No other machine needs changes.

For developers: run `lua5.4 tests/slot_gestures_test.lua` and `luac5.4 -p` on each edited runtime file. CI is defined in .github/workflows/lua-gestures.yml. In-headset behavior must be verified manually before considering the feature ready.
