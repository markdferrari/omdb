# Validation · 27 December 2026

Godot 4.7.2.stable.official.ed1daf0bf on Linux, Compatibility renderer, Mesa 25.2.8, Radeon 740M and Jolt at 60 Hz. Test progress and settings used temporary save roots.

## Gameplay

Run `python3 scripts/checks/run_checks.py --save-root "$(mktemp -d /tmp/omdb-check.XXXXXX)"` from the Godot project. Require clean import, a nonempty summary, no engine errors and zero failed assertions. The intended routes and body counts are in [room-solutions.md](room-solutions.md).

The first run found that the restart fixture still used the old saw position. It now stages the body on the authored saw. The extended route and dressed-scene checks also exceeded the previous three-minute watchdog. The test tree now has six minutes and the outer process seven. A later run passed its assertions but reported headless renderer errors while releasing the held visual. Sharing the uniform materials across the live and fallen poses keeps them valid through release.

The combined rerun was terminated before producing a summary. All three suites then completed individually with temporary save roots and fixed 60 Hz steps. The strict wrapper's validate_summary and diagnostic checks passed for every log. The [results](evidence/regression.log) total **15,465 passing assertions and zero failures** across state (2,869), physics (10,708) and recovery (1,888). Each chamber completed ten fresh walkthroughs and separate bypass attempts. The [walkthrough trace](evidence/walkthroughs.log) lists the body count, positions and elapsed physics ticks at each completion.

## Rendered checks

[Title screen](evidence/title.png) · [Foundry](evidence/foundry.png) · [Final chamber](evidence/cathedral.png) · [Final chamber with five staged bodies](evidence/cathedral-five.png)

Run `godot --resolution 1280x720 --script "$PWD/specs/003-dungeon-overhaul/evidence/camera-sweep.gd"` for the [camera sweep](evidence/camera-sweep.gd). It captured six rooms, four views, empty and five-body states at three window sizes. The project letterboxes 1024×768 and 1920×1200 to 1024×576 and 1920×1080. The third window was 1280×720. [Renderer samples](evidence/render-sweep.log) cover all 144 combinations. The largest observed counts were 375 draw calls and 71,784 primitives. These counts exclude the separate full-screen menus. The full queues in this visual check are staged independently of the gameplay walkthroughs.

Initial shots exposed a backdrop drawn over the game, unreadable trap captions, corpse alignment errors and a 528-call peak. The backdrop now sits behind the chamber, labels avoid the prisoner, the collapsed cow is centred on its support and the bodies use contact shadows. A separate live menu check found the HUD drawing above paused screens. The session UI now draws above the room HUD. The duplicate room notice was removed so it cannot replace a save warning.

## Desktop and timing

Both Windows Desktop and macOS resource packs were built with `godot --headless --export-pack` into temporary folders. The Linux engine loaded each pack from outside the project and ran scripts/checks/package_probe.gd. Both reported OMDB_PACKAGE_RESULT PASS, covering title, settings, progress, all six room activations, completion and replay.

Run the [benchmark](evidence/benchmark.gd) from the project with `godot --resolution 1920x1080 --disable-vsync --max-fps 120 --script "$PWD/specs/003-dungeon-overhaul/evidence/benchmark.gd"`. The scripted scene alternates effects and rotates through the four views every five seconds with five staged bodies and all hazards. Warm up for 30 seconds and sample for 120 seconds. Targets are 60 FPS, p95 frame ≤16.7 ms and p95 physics ≤4 ms. Physics uses Godot's TIME_PHYSICS_PROCESS monitor. The [concurrent run](evidence/concurrent.log) overlapped automated testing, yielding 120 FPS, 9.429 ms p95 frame and 7.019 ms p95 physics.

The [isolated repeat](evidence/isolated.log) started after the physics suite exited. At the 120 FPS cap, the game averaged 120 FPS with 9.465 ms p95 frame time, 380 peak draw calls and 65,980 peak primitives. The physics monitor still reported **6.658 ms p95**, above the 4 ms budget. The concurrent suite alone does not account for the overrun. Leave physics performance open for profiling on the target desktops. Neither the benchmark nor these tests establish human playability.

## Outstanding human checks

The six-room development version includes the artwork for review. Human recognition and atmosphere review, physical keyboard and gamepad trials, first-playthrough duration and native Windows/macOS acceptance remain unverified. Keep these release checks open. For each platform and input method record completion time, requests for help, misunderstood cues, landing and placement difficulties, and the visibility of the marked body and moving hazards with audio muted. Recheck repeated restart and resume, the two-way bridge route and the 20–30 minute target before publishing.
