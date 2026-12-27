# How The Last Crossing uses the SDK

## Repository boundary

This is a self-contained game checkout. [sdk.lock.json](../sdk.lock.json) identifies SDK revision 85fce0378825569d860ee23c127d8d0769a1b28d and the hashes of 24 shared source files. The [display guide](display-alignment.md) explains the changes from the original split. The game boots [Stone Pass](../godot/pass/game.tscn) directly. Orbit and the older Node-led campaigns are not part of its export. The small crossing directory contains shared drawing helpers and the backdrop. The combat sound bank lives in game.gd.

| Responsibility | Files to inspect |
| --- | --- |
| Character stats, blocking and enemy decisions | [actor.gd](../godot/pass/actor.gd), [game.gd](../godot/pass/game.gd) |
| Local scene materials and animation | [knight.gd](../godot/pass/knight.gd), [fortress.gd](../godot/pass/art/fortress.gd) |
| Bindings and touch buttons | [application.js](../public/lg/application.js), [controller.html](../public/lg/controller.html), [keyboard.js](../public/lg/keyboard.js) |
| Networking and stable object identities | [LGManager](../godot/addons/liquid_galaxy/lg_manager.gd), [codec](../godot/addons/liquid_galaxy/replication.gd) |
| Input transport, delivery and recovery | [transport](../public/lg/transport.js), [relay](../server/lg/relay.js), [timeline](../public/common/snapshot-timeline.js) |
| Camera alignment | [projection](../godot/addons/liquid_galaxy/projection.gd), [projection tests](../godot/tests/test_projection.gd) |

## Follow one block

```mermaid
sequenceDiagram
  participant P as Focused display
  participant R as Node relay
  participant M as Godot master
  participant D as All displays
  P->>R: Shift held and block pressed
  R->>M: Validated input
  M->>M: Resolve facing, stamina and timing
  M->>R: State with pose and animation cursor
  R->>D: Distribute snapshot
  D->>D: Sample movement and set local pose
  P->>R: Reload and rejoin
  R->>P: Session and latest complete snapshot
```

1. The shell creates window.lg before the engine loads. The application adds LGManager to the tree, then reads the assigned role. It registers allowed scene IDs, a camera and visual factories. Replicas can construct the right knight from a type and ID without running AI or gameplay physics.
2. A focused keyboard panel maps Shift to block. The master reads input once per step. It decides whether the guard is a parry, a sustained block or a failed defense. Browser displays never choose damage.
3. The master publishes the resulting properties and transforms. The default manager sends every second physics tick. Health, stage and objective are state. An impact cue can be a short event. Time in simulation is seconds. Transport timestamps are milliseconds.
4. The display interpolates continuous values and uses the earlier sampled snapshot for discrete state. A local animation tree seeks to the supplied clip time. The first-person near plane changes through the manager so adjacent edges still match.
5. When a display reloads, its new local scene starts from a full snapshot and receives later updates. The master continues. A master restart creates a new session and does not load a saved campaign.

## Editing the game

For a new action change the Godot input map, application.js, matching controller button and keyboard guide together. Add its ID to heldActions only if it must remain active between presses. Test release on focus loss. For a new object register a factory on all roles and a unique live ID on the master. For a new permanent gate or mission change include its current value in every snapshot. Verify by reloading an outer display mid-action.

## Upgrade the SDK deliberately

1. Commit game changes on a working branch. Run npm run sdk:check. Keep changes to the shared files upstream. Never edit the hash list to conceal changes.
2. Clone the SDK next to this project and check out the reviewed release. From that SDK checkout run `npm run sdk:install -- ../the-last-crossing-lg`. The command reads committed Git files. It preflights conflicts and writes shared files only.
3. Return to this repository. Inspect git diff and the new revision. Compare project settings, package dependencies, browser controls and app-owned HTML with the release guide. These remain the game's responsibility.
4. Run [the verification commands](split-verification.md). Commit the changed source files and the lock in one change. Roll back by reverting that change and rebuilding the export. Start a fresh session so all windows use one version.

For the complete list of runtime paths and migration details see [the SDK distribution guide](https://github.com/SamatmaAB/Godot-integration-for-lg/blob/sdk-v1.0.0/docs/distribution.md).
