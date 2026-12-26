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

## Adjustable desktop verification

From campaign revision 6b976a6, install SDK f05de017c92e7381840e4e41e7bcf7fe53e9ac7e and use the accompanying game changes. Rebuild the Web export and follow the [adjustable window steps](display-alignment.md#five-adjustable-windows-on-windows). No protocol migration is required.

The SDK lock, 24 campaign unit tests, engine suites, type checks and lint passed. A separate Chrome 159 hardware WebGL test on Intel Iris Xe used five display windows, a separate background master and the 85 ms buffer. With 384 × 955 content areas and 288 × 716 backing buffers, the five engine FPS readings during early movement were 28, 30, 30, 30 and 21. A second sample after warmup showed 30 on each display and 60 on the master. These are short samples. Initial rendering can still stutter. The earlier uncapped 384 × 1008 Balanced launch ranged from 17 to 42 FPS in an early movement sample. Different window geometry and cold starts limit the comparison.

The browser check moved the hero in both directions, simulated window blur and verified that the position stopped changing. The centre display reloaded into play with the master still running. A resize to 500 × 850 preserved the camera slice with side padding. The engine test checks an enemy leaving and re-entering a tile near its edge.
