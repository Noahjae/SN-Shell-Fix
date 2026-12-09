# SN Properties shell entrance recovery

## Why the old file spawned you in the air
The source configuration has 193 model entries. The first 16 have small local offsets. The other
177 have Z values from 24.27 up to 2692.63, which look like absolute test-world locations,
not offsets relative to the shell object. Changing or deleting Lua comments does not modify
the game coordinates.

**Do not install the full comment-cleaned reference file. It still contains bad numbers.**

## Immediate recovery
1. Back up your working `sn_properties/shared/shells.lua` and database.
2. If you have no existing properties dependent on the other 177 entries, use
   `shells_safe_16.lua` as a temporary shell config. Only the 16 legacy entries are enabled.
   Check these entrances in-game too; they were not physically verified here.
3. Make sure your K4MB1 shell model resources are started before `sn_properties`.
   The model must actually exist in the streamed resource to work.

## Measure and add the other 177 accurately
1. Unzip the `sn_shell_fix` folder into your server's `resources/` folder.
2. Add `ensure sn_shell_fix` to `server.cfg`. Include an ACE authorization:
   `add_ace group.admin shellfix.admin allow`
   or grant the ACE directly to your admin's license identifier.
3. Restart the server, connect as an authorized admin and go to a flat, open area.
4. Enter `/snpreview k4_house1_furn` (replace with any exact model name).
   A **local test shell** is spawned around 12 metres in front of you.
   The model must be streamed by a running pack.
5. Use txAdmin noclip to get inside. Stand where the entrance / exit point should be,
   and face the direction you want the player to face after entering.
6. Turn off noclip if possible and type `/sncapture`.
   This measures the position relative to the actual spawned model using
   `GetOffsetFromEntityGivenWorldCoords`, rather than guessing.
7. `/snendpreview` removes the preview. Repeat as needed.
8. The server automatically saves each measurement in:
   `resources/sn_shell_fix/captured_offsets.json`
   and generates `resources/sn_shell_fix/shells_ready.lua`.
9. After measuring the shells that you want to offer, copy the generated
   `shells_ready.lua` into the correct SN Properties shared shell config location,
   then restart `sn_properties`. Test shell entry and exit before making properties
   available to players.

Commands:
- `/snpreview <model>`: Preview streamed model, local to you only
- `/sncapture`: Measure the relative door offset from where you're standing
- `/sncapture <zAdjustment> <headingAdjustment>`: Optional corrections, e.g.
  `/sncapture -1 180`; start with no adjustments and test first
- `/snendpreview`: Delete temporary preview
- `/sncalstatus`: Counts all captured/ready/missing shell offsets

You can also `/sncapture` while standing inside an existing SN-spawned shell, as long as
there is no active preview and the shell entity is streamed nearby.

## Caveats
- The script cannot automatically infer the door from the shell model. A human must
  stand at the door and capture it at least once per distinct model.
- Preview props are spawned locally and may temporarily overlap world geometry; use an
  open area and noclip. They are deleted when you run `/snendpreview`.
- Capturing fixes the numerical local position, not missing model assets/collision.
- Relative heading conventions can vary with housing script versions; test the facing
  direction after capture and use the optional heading adjustment if needed.
- The generated config only includes legacy shell entries plus models you have measured.
  Existing properties relying on omitted models may need their old models restored
  after calibration. Do not deploy to a populated server without a test.
- Lua ignores all `--` comments. Comment removal alone never fixes teleport positions.

The extra resources in the zip do NOT modify `sn_properties` automatically.
