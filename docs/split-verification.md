# Verification of the independent campaign

The split starts from [the combined revision](https://github.com/SamatmaAB/Godot-integration-for-lg/tree/6a2acf819e865afbf313402001ad954f211a4f8f). The game includes the SDK revision in [the lock](../sdk.lock.json). The first split release uses Godot 4.7.2 stable and the single-threaded Web export. The older [Phase 3 results](phase-3-results.md) remain historical measurements.

## Reproduce the checks

In a fresh checkout with GODOT_BIN and CHROME_BIN configured, use PowerShell. On macOS or Linux set equivalent environment variables and use npm.

~~~powershell
npm.cmd ci
npm.cmd run sdk:check
npm.cmd run build:godot
npm.cmd test
npm.cmd run check-types
npm.cmd run lint
npm.cmd run test:engine
$env:GODOT_TEST_GPU = 'hardware'
$env:GODOT_TEST_PORT = '44519'
$env:GODOT_TEST_SCALE = '0.25'
$env:GODOT_CAMPAIGN = '1'
npm.cmd run test:browser -- 5
~~~

The browser test starts its own host. Choose an unused port. Keep the game and SDK browser suites separate in time. Unset GODOT_CAMPAIGN to run the shorter smoke test. Captures, measurements and the temporary profile are under .local-godot/browser by default. Keep raw profiles and session credentials private.

## Observed in the split checkout

- The engine verified 16 camera tiles across 1, 3, 5 and 7 displays. The game replication test checked imported animation, repeatable seeking, trail visibility, transforms and lifecycle. The campaign integration suite passed.
- 24 JavaScript tests passed. Type checking and lint passed. The lock tracks 23 SDK source files.
- Chrome 159 on one Windows laptop reported Intel Iris Xe hardware rendering. The game ran in seven distinct browser windows including the master and controller. The five display canvases were 270 × 480 each. The test exercised a heavy attack, both camera modes, an outer display reload during a first-person block, campaign victory, restart, controller loss, visibility suspension and a new master session.
- One full combat reload took **8.96 s**. A separate socket reconnect on a loaded page took **203 ms** to the polling condition. These are different operations. The harness intentionally adds jitter and drops selected updates. The checks measure a single run, including polling and machine load.
- One benchmark window was interrupted. In a 4.92 s sample the display FPS counters ended at 36, 38, 41, 4 and 38. The fourth panel lagged. This test establishes functional recovery, not a frame-rate guarantee.
- Concurrent software-rendered browser runs stalled and were stopped. The successful runs used hardware acceleration and ran separately. Audio alignment, extended play and sustained high-resolution performance were not evaluated in this split check.

## Manual acceptance

Launch three or five keyboard panels, click one and start the campaign. Hold movement, switch focus, release the key and confirm movement stops. Toggle the camera from another window. Reload an outer window during a held guard and check that the current stage, pose and view return. Check that only the centre panel owns the HUD. End the launcher with Ctrl+C. See [the detailed troubleshooting guide](stone-pass-verification.md) for diagnostics.
