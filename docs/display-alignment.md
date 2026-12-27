# Panoramic alignment and the bridge choice

## Upgrade from the initial split

The game originally used SDK eb1f3bf. The current [runtime lock](../sdk.lock.json) pins 85fce0378825569d860ee23c127d8d0769a1b28d after the first alignment revision 5b58aa9. Run npm run sdk:check, then npm run build:godot before starting a fresh session. Use the same export and host for all panels. The installer now also supplies scripts/desktop-layout.mjs. No network schema or save conversion is required.

## Display behavior

The old keyboard launcher let each view infer a world width from its own browser size. A wide centre window and narrow outer window could both include the same torch. All five cameras now use one configured width, height and screen count. A window resize changes the fitted canvas. The projection keeps its horizontal edges fixed even when render resolution rounds to odd pixel counts. In first person both frustum size and offset still scale with the near plane.

Windows keyboard mode uses an isolated Chrome profile, reads the primary work area and gives each window an equal rectangle. The SDK helper measures the frame around the app content and clips the extra border. With 1920 × 1008 usable pixels, five views fit at 384 × 1008. Use Alt+F4 for individual windows, or append --windowed for standard frame controls. On other platforms use the framed layout. If Windows blocks the helper or placement is overridden, use the framed option and align the windows manually.

All displays draw the same menu and status gradients. Only the middle panel draws text, buttons, health, reticle and objectives. This prevents a dark rectangle ending at a join. The master continues to own input and the campaign.

## Three adjustable windows on Windows

Run `npm run launch:lg -- 3 --keyboard --windowed`. The launcher sets up three views in a private Chrome profile and a separate headless master. For a 1920 × 1008 work area, each visible frame gets 640 pixels across. The shared camera slice is 640 × 954 and the backing buffer is 480 × 716. The browser fills small differences in frame size, including the measured 636 × 975 content area. Large aspect changes preserve the slice and add padding.

Each display prepares selected materials behind an opaque loading card during the initial menu. The hidden master skips environment construction, visual crates and the sound bank. Physics and collisions stay active on the master. A display joining a live encounter skips the menu preparation. The local presentation delay defaults to 55 ms. Set LG_DELAY before launch to restore 85 ms if frames arrive late.

## Five adjustable windows on Windows

Run `npm run launch:lg -- 5 --keyboard --windowed` from the campaign root. Chrome uses one isolated profile for the five views and a separate headless profile for the master. The launcher measures visible frame bounds once, excluding invisible resize handles. Windows keeps the title bars and thin frame edges. You can drag, resize or maximize each window. Large aspect changes introduce padding so a resized view cannot duplicate its neighbour’s scene. Relaunch to restore the original arrangement.

On a 1920 × 1008 work area, each visible window gets 384 pixels across. The shared camera uses a 384 × 954 slice to allow for the title bar. Chrome can vary by a few pixels, so the page fills a near match. At 75% each backing buffer is 288 × 716. The desktop launcher selects Low for five or more views. G changes graphics and V changes resolution in the focused window. On a rig with five or more slices up to 512 pixels wide, Low caps each display at 30 FPS. Balanced and High remove that cap. These choices affect local presentation only.

Each display skips animation work for enemies outside its horizontal camera slice with extra room for weapons and warning rings. The absolute animation cursor keeps advancing in the snapshots. On re-entry the enemy seeks directly to the current pose. The HUD reuses its last drawing until visible data changes. The hidden master still owns movement and damage.

## Bridge progression

When the last guard is removed, stage 1 with an empty talent means a decision is pending. The authoritative simulation stops movement and freezes movable objects. Snapshots continue. The objective remains Choose a blessing through a display reload or pause and resume. All views dim together. The centre card shows Combat Paused and pulses on a separate HUD clock. Choose Fury with 1 or Grace with 2 on either keyboard number set. In keyboard mode the two rows are also clickable. An authenticated, focused display forwards the click through the keyboard seat. A spectator can read the choice and must use the controller. The card disappears after the master publishes the choice. The choice opens the collision gate and its visual counterpart. Shrine retries keep the selected talent. A full restart clears it.

![The centre display after reload, showing the Combat Paused card and both blessing buttons](blessing-rejoin.png)

## Regression checks

- The projection suite tests the camera rays for 390, 398, 450, 368 and 306 pixel buffers, including a shorter fourth view. Repeat for near distances 1 and 0.065.
- The five-window Chrome test checks a common projected landmark across unequal browser widths. It restores the requested size before the campaign test.
- Run the [campaign procedure](split-verification.md). The driver holds movement during the decision and checks that the player stays put before selecting Fury. The engine test also pauses, resumes and checks that Grace cannot overwrite an existing choice.
- For a manual check, stop at a torch touching a seam, switch views and resize one framed panel. A stationary object can span two displays but should not repeat. Bars, physical bezels and time skew between moving views are distinct from camera overlap.

## Verification on the updated build

The automated five-display test ran in Chrome 159 with hardware rendering. The test changed each browser viewport to a different size, checked the projected landmark across all four joins and restored the 270 × 480 backing buffers. It verified the choice while holding movement, rejoined a first-person block, switched all views back, reached victory with 500 renown and started a fresh campaign. The controller disconnect, display reconnect, suspension and new session checks passed.

One combat reload took 11.50 seconds. One reconnect poll took 172 milliseconds. In a short sample the fourth display reported 15 FPS while the other displays reported 31 to 36. A benchmark window was interrupted. The results describe functional behavior in one run with simulated disruption. Timing skew remains possible during motion.

The Windows helper calculated 384 × 1008 for a work area of 1920 × 1008. A separate check positioned and clipped five offscreen test windows at 384 × 620 without gaps. Final placement on a visible Chrome desktop was not exercised during this check.
