# Campaign contributor handoff

Start with [the map](docs/README.md), check git status, branch and log, then run npm run sdk:check. This is The Last Crossing. The [SDK](https://github.com/SamatmaAB/Godot-integration-for-lg) has its own repository. Read [the upgrade guide](docs/sdk-consumer.md) before editing shared code. The active route is /lg/. Older simulations remain in the combined repository's pre-sdk-split tag.

1. Preserve the master as the sole game authority. Restore current stage, camera mode, actors, HP, animation time, objectives and boss phase from full state. Use sequenced events only for short effects.
2. Keep the near-plane correction in both camera modes. Verify focus changes, releases, spectator behavior and controller loss after input changes. Application actions live in public/lg/application.js and godot/pass/game.gd.
3. Keep UIDs, import settings, source assets and licenses. Rebuild the floor bake after layout changes. Exclude exports, caches, user profiles and secrets.
4. Check ports and active player sessions before changing a host or export. Use an isolated checkout for automated browser tests. Run game tests after every SDK update. Record the exact revisions, setup, test results, remaining risks and migration steps in [the map](docs/README.md).
