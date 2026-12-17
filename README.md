# FPS Movement

![FPS Movement](https://raw.githubusercontent.com/blazium-games/template_3d_fps_movement/master/docs/media/header.png)

![FPS Movement screenshot](https://raw.githubusercontent.com/blazium-games/template_3d_fps_movement/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_3d_fps_movement/blob/master/docs/media/preview.mp4)

First-person walk, mouse look, and jump inside a box arena. Shift sprints.

Follow-on scene: `scenes/ramp.tscn`.

## What you get

- A walled 20 by 20 arena with a first-person walker (`CharacterBody3D` with a camera at eye height) in `scenes/opener.tscn`, dressed with KayKit Prototype Bits: tiled floor, wall panels, pillars, crates, barrels, and a purple ramp up to a 2 m perch on the east side.
- Walk at 6 m/s, sprint at 9.6 m/s, leap, crouch, and mouse look with the pitch held between -80 and 80 degrees.
- A yellow strip along the north wall. Stand on it (z below -8), stay on the ground, and press the primary action to move on to `scenes/ramp.tscn`.
- The rejects: a crouch while airborne is ignored, and the ramp will not open while airborne. A leap only starts from the ground.
- Feel: head bob, footsteps, a wider field of view while sprinting, and a landing thump (sound, camera dip, small shake) after a fall. These live in `scripts/presenter.gd` and only touch the camera, never the rules.
- A HUD (`scripts/hud.gd`, m5x7 font): title card, speed line, a notice line for every rule and reject, a crosshair, and a "Paused / Esc to resume" veil. Rejects play a short error tone; the gate plays a confirm tone and fades out.
- `scenes/ramp.tscn` is a still, follow-on view with its own camera. It has no walker yet. That is the next thing to build.

## How to play

- Mouse: look around. The mouse is captured while playing and released while paused.
- WASD or the left stick: walk.
- Shift (keyboard only): sprint.
- Space or the south gamepad button: leap.
- F, left click, or the west gamepad button (the primary action): hold to crouch. On the yellow strip, press it while on the ground to go to the ramp.
- Escape or Start: pause and resume.

## Where to start editing

- `scripts/rules.gd`: speeds, leap push, the gaze range, and the crouch and ramp rejects. Autowork tests this file.
- `scripts/presenter.gd`: reads input, moves the walker, handles mouse look, head bob, sounds, and changes scene.
- `scripts/hud.gd`: the on-screen layer and notices.
- `scenes/opener.tscn`: the arena layout, the walker, the `Ramp` and `Perch`, and the `GateMark` strip.
- `scenes/ramp.tscn`: the follow-on scene.
- `tests/gdscript/test_loop.gd`: the rule tests.
- `tools/capture/capture.tscn`: a scripted demo that plays the loop and prints a `CHECK` line for each rule. It made the preview video. Run it with `blazium --path . res://tools/capture/capture.tscn`. Set `DEMO_NO_CAPTIONS=1` to hide captions and the HUD.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the left stick moves. Shift sprints. Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action: crouch, or go to the ramp from the yellow strip.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_fps_move, reset_fps_move, set_halt, exercise_fps_move`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). Docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, from the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` (the `@blazium-games/cli` package) is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## Credits

Models, sounds, and the font are CC0. See [assets/CREDITS.md](assets/CREDITS.md).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
