# The Last Crossing documentation

| I want to… | Start here |
| --- | --- |
| Check panoramic alignment and blessing selection | [Display and progression fixes](display-alignment.md) |
| Launch a standalone, three-window, five-window or touch session | [Player and operator handbook](stone-pass-playbook.md) |
| Understand the map, characters, combat and camera changes | [Development reference](stone-pass-development.md) |
| Trace the calls into the SDK or upgrade it | [Consumer guide](sdk-consumer.md) |
| Inspect the split and reproduce the five-display test | [Split verification](split-verification.md) |
| Diagnose a failed run or change browser settings | [Verification runbook](stone-pass-verification.md) |
| Review earlier performance measurements | [Phase 3 results](phase-3-results.md) |
| Find asset sources, licenses and import instructions | [Asset ledger](phase-3-assets.md) |
| Review the Phase 3 feature set | [Implementation notes](phase-3.md) |
| Contribute or continue a handoff | [Contributor guide](../AGENTS.md) |

The authoritative implementation starts at [game.tscn](../godot/pass/game.tscn). Read [game.gd](../godot/pass/game.gd) alongside the [SDK API](https://github.com/SamatmaAB/Godot-integration-for-lg/blob/sdk-v1.0.0/docs/lg-framework.md) and [protocol](https://github.com/SamatmaAB/Godot-integration-for-lg/blob/sdk-v1.0.0/docs/lg-protocol.md). Earlier performance numbers describe the original combined checkout. The new repository contains the same campaign assets and a separate set of split checks.

## Previous five-display verification

From campaign revision 6b976a6, install SDK f05de017c92e7381840e4e41e7bcf7fe53e9ac7e and use the accompanying game changes. Rebuild the Web export and follow the [adjustable window steps](display-alignment.md#five-adjustable-windows-on-windows). No protocol migration is required.

The SDK lock, 24 campaign unit tests, engine suites, type checks and lint passed. A separate Chrome 159 hardware WebGL test on Intel Iris Xe used five display windows, a separate background master and the 85 ms buffer. With 384 × 955 content areas and 288 × 716 backing buffers, the five engine FPS readings during early movement were 28, 30, 30, 30 and 21. A second sample after warmup showed 30 on each display and 60 on the master. These are short samples. Initial rendering can still stutter. The earlier uncapped 384 × 1008 Balanced launch ranged from 17 to 42 FPS in an early movement sample. Different window geometry and cold starts limit the comparison.

The browser check moved the hero in both directions, simulated window blur and verified that the position stopped changing. The centre display reloaded into play with the master still running. A resize to 500 × 850 preserved the camera slice with side padding. The engine test checks an enemy leaving and re-entering a tile near its edge.

## Three-display keyboard update

The game builds on 62f5b72 and pins SDK 85fce0378825569d860ee23c127d8d0769a1b28d. The preceding pin was f05de017c92e7381840e4e41e7bcf7fe53e9ac7e. For an upgrade use the matching SDK checkout and run its sdk:install command on the game, then run sdk:check and rebuild the game Web export. This change adds the keyboard-panel action bridge. Keep the application scripts, Web loader and export together. The network schema and campaign state are unchanged.

See the [three-window operator guide](display-alignment.md#three-adjustable-windows-on-windows) and [keyboard test procedure](stone-pass-verification.md#three-window-keyboard-regression). In isolated Chrome 159 tests on Iris Xe, the side display rejoined the same combat block in 8.5 seconds in the first run and 5.0 seconds on the repeat run. After a centre reload, a click on Fury reached all displays and the run finished with 500 points. In short early-movement samples, the old 100% Balanced build delivered 18–23 updates per second and the 75% Balanced build with warmup delivered 53–55. The longest observed interval fell from 5622 ms to 27 ms in those samples. A later sample reached about 100 ms. Startup can take longer, and GPU cache, CPU load and resolution all affect these readings. Results vary across desktops.

The SDK passed 27 unit tests and its Orbit focus, pause, reload and resume run. The game passed 24 unit tests, projection and replication checks, the Godot campaign suite, the keyboard playthrough and the three-display controller suite. In the controller suite the additional controller and master brought the total to five browser windows. Dropping the controller paused play. Reconnecting a display, changing page visibility and reconnecting the master all recovered as expected. The display socket recovery poll took about 452 ms. A full page reload takes longer because WebAssembly and artwork must load. Both repositories passed type checks and lint. Audio playback, additional browsers and extended sessions remain manual checks.
