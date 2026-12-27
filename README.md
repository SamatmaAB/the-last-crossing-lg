# The Last Crossing

A playable 3D action RPG for Liquid Galaxy, built with the [Godot Web SDK](https://github.com/SamatmaAB/Godot-integration-for-lg). Fight through Stone Pass, break the guards' line, choose a blessing and confront the captain. Switch between the follow camera and first person while one master runs the encounter across the displays.

![Stone Pass courtyard](docs/phase-3/hd-courtyard.png)

**[Play and control the game](docs/stone-pass-playbook.md)** · [Game development](docs/stone-pass-development.md) · [SDK integration](docs/sdk-consumer.md) · [All documentation](docs/README.md)

## Start here

Install Node 22.15+ or 24, the Godot 4.7.2 stable editor with matching Web export templates and Chrome or Chromium with WebGL 2. Set GODOT_BIN and CHROME_BIN to the actual files on your computer. The [operator handbook](docs/stone-pass-playbook.md#starting-from-a-fresh-checkout) includes PowerShell examples.

~~~sh
git clone https://github.com/SamatmaAB/the-last-crossing-lg.git
cd the-last-crossing-lg
npm ci
npm run sdk:check
npm run build:godot
npm run launch:lg -- 3 --keyboard --windowed
~~~

This opens three independently adjustable Chrome windows on Windows with a headless master. Wait for the centre menu while the game prepares graphics. Omit --windowed to hide the title bars. Click any game window and press **Enter**. Move with WASD. Press J or K to attack, hold Shift to guard, press Space to dodge and F to change view. In first person use Z and X to turn. Press M on one window for audio. Esc pauses the campaign. After clearing the guards, combat pauses. Click a blessing on the centre panel or press 1 for Fury or 2 for Grace. Both the number row and the numpad work.

Stop the launcher with Ctrl+C before starting another session. For five adjustable windows on Windows run `npm run launch:lg -- 5 --keyboard --windowed`. Omit --windowed for a borderless row. The master runs separately in the background. Omit --keyboard for a separate controller and visible master. For just one standalone view, run `npm start -- 3100` and visit [the game](http://localhost:3100/lg/).

## What this game demonstrates

- One Godot master decides movement, stamina, enemy attacks, parries, rewards and victory.
- Replicas reconstruct poses from state snapshots. Every display renders a different portion of one camera view.
- A reloaded display receives the active scene, camera mode and animation time. It can join a block already in progress.
- The game pins SDK commit 85fce03 in [sdk.lock.json](sdk.lock.json). A normal clone includes all 24 runtime files. You do not need a second clone to play.

See [the split verification](docs/split-verification.md) for the five-display check and its limits. The [asset credits](docs/phase-3-assets.md) list third-party content and licenses. The application originated in the [combined project](https://github.com/SamatmaAB/Godot-integration-for-lg/tree/pre-sdk-split), built on the Liquid Galaxy Web Starter Kit by Victor Sanchez Belmar and contributors. This repository contains the Godot-led campaign only.

Building your own game? Start with [the SDK generator](https://github.com/SamatmaAB/Godot-integration-for-lg/blob/main/docs/distribution.md). It creates an independent Orbit starter without the campaign assets.
