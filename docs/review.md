# Review: FPS Movement (phase 2, art and polish)

## What was missing or weak

- Art: the arena was five flat-coloured boxes (grey-green floor, tan walls) on a flat blue background. Nothing gave a sense of scale or speed, and there was nothing to jump on.
- Feel: the camera was locked to the body. No head bob, no footsteps, no change when sprinting, and a leap landed silently. Sprint at 9.6 m/s felt the same as walking.
- Feedback: every reject was silent. An airborne crouch, an airborne click on the gate, and a leap pressed in the air did nothing visible. The yellow strip had no label, so a new player had to read the README to learn it is the exit.
- HUD: none. No title, no controls hint, no pause screen (Esc froze the game with no sign it was paused).
- Audio: none.
- Lighting: a flat background colour, no shadows, no fog.
- The ramp scene kept the mouse captured even though nothing there reads the mouse.
- The ramp scene's crate floated above the tilted deck.

## What changed

- Art (KayKit Prototype Bits, CC0): tiled prototype floor, wall panels on all four walls (one target panel on the west wall), corner pillars, a crate pile, a low pallet to hop on, barrels, a crate, a target stand, and a purple ramp on the east side up to a 2 m perch made of prototype cubes. All props have collision. Walls are now 4 m tall (collision raised to match). The original collision nodes (`Deck`, `WallNorth`...) and `Walker`, `GazePivot`, `GazeEye`, `GateMark` keep their names and paths.
- The ramp is purple on purpose so it never reads as the yellow gate strip.
- Gate readability: the strip glows and pulses, rising sparks float over it, and a "RAMP GATE" sign sits on the north wall above it. Stepping onto it shows a notice.
- Feel (camera only, rules untouched): head bob scaled by speed, alternating footsteps, FOV 75 to 84 while sprinting, landing dip and a short shake scaled by fall speed, landing thump sound.
- Feedback: notices and an error tone for an airborne crouch, an airborne gate click, and a leap pressed in the air; a confirm tone and a short fade when the gate opens.
- HUD (`scripts/hud.gd`, m5x7 font, Hub colours #231C37 / #AD41DE): title card with controls, speed line with a SPRINT tag, notice line, crosshair dot, "Paused / Esc to resume" veil with a tone, "Made with Blazium".
- Environment: procedural sky, filmic tonemap, SSAO, light glow, thin fog, sun shadows. Same in the ramp scene.
- Ramp scene: prototype floor on the deck, crates sit on the deck, a sign says what to build next, the camera looks down at it, and the mouse is released on arrival.
- Demo driver: the sprint leg now runs up the ramp, across the perch, and drops onto the strip (steered with mouse motion, the same input a player sends). New checks: "ramp climbs to the 2 m perch" and "drop from the perch lands with a thump". `DEMO_NO_CAPTIONS=1` hides captions and the HUD. 15 checks, all ok.
- README: header, screenshot and video as absolute URLs, feature list updated, "Publish on Blazium Games" and "Credits" sections. `docs/engineer.md` lists the new files. `docs/.gdignore` keeps the engine out of docs/media.

## Still left

- `scenes/ramp.tscn` still has no walker. That is the documented next step.
- Footstep sounds come from a 2D pixel pack (grass rustle); a real footstep set on hard floors would fit better.
- First headless import of the KayKit .gltf files prints `ERROR: Parameter "t" is null.` once per model (engine importer bug). A second import is clean and the models render.
- The movie capture warps the OS cursor when the window captures the mouse, so a run can start with an extra yaw offset (seen once in the caption-free run). Checks are relative, so they still pass.
- Crouch still scales the whole body to 0.6 (camera included). A proper crouch would shrink the capsule and lower the eye.
