import assert from 'node:assert/strict';

// Drive the browser controller or a focused display through its keyboard listeners.
// Observe the same frames an ordinary spectator receives, without editing state.
export async function campaign({
  pad,
  center,
  displays,
  master,
  send,
  tap,
  metrics,
  capture,
  delay,
  until
}) {
  let down = [];
  async function drive(...next) {
    for (const k of down) if (!next.includes(k)) await send(pad, k, false);
    for (const k of next) if (!down.includes(k)) await send(pad, k, true);
    down = next;
  }
  const frame = () => center.eval('window.testFrame');
  const seen = new Set();
  let reloaded = false,
    recoveryMs,
    phaseTwo = false,
    lastPhase = -1;
  const deadline = performance.now() + 180000;
  while (performance.now() < deadline) {
    const f = await frame();
    const { stage, phase, hp, flasks, talent, rage } = f.props;
    if (phase === 'paused') {
      await drive();
      if ((await metrics(master)).phase === 'paused') await tap('Enter');
      await delay(400);
      continue;
    }
    if (phase === 'victory') {
      await drive();
      await until(async () => (await metrics(center)).phase === 'victory', 'victory on display');
      await capture(center, 'victory');
      assert.equal(f.props.score, 500);
      assert(reloaded && phaseTwo && talent === 'fury');
      await tap('KeyR');
      await until(async () => (await metrics(center)).phase === 'play', 'new campaign');
      return { score: f.props.score, recoveryMs, phaseTwo, talent, stages: [...seen] };
    }
    assert.equal(phase, 'play', 'survive the pass');
    const hero = f.entities.find((e) => e.id === 'player');
    const [x, , z] = hero.pose;
    const distance = (e) => Math.hypot(e.pose[0] - x, e.pose[2] - z);
    const target = f.entities
      .filter((e) => e.props.health > 0 && e.id !== 'player')
      .sort((a, b) => distance(a) - distance(b))[0];
    const d = target ? distance(target) : Infinity;
    if (lastPhase !== stage) {
      console.log('Pass stage', stage, 'HP', hp, 'x', x);
      seen.add(stage);
      lastPhase = stage;
    }
    if (!reloaded && target && d < 2.4) {
      await drive('ShiftLeft');
      await tap('KeyF');
      await until(
        async () => (await Promise.all(displays.map(metrics))).every((m) => m.pov),
        'all first-person cameras',
        10000
      );
      const panel = displays.at(-1);
      assert(panel !== center, 'reload test requires multiple displays');
      await until(
        async () => {
          if ((await metrics(master)).phase === 'paused') await tap('Enter');
          return (await frame()).entities.some((e) => ['sweep', 'lunge'].includes(e.clip));
        },
        'combat windup',
        16000
      );
      const old = await metrics(panel);
      const stamp = await panel.eval('performance.timeOrigin');
      const start = performance.now();
      await panel.send('Page.reload');
      await until(
        async () => {
          try {
            if ((await metrics(master)).phase === 'paused') {
              console.log('Watchdog pause during reload');
              await tap('Enter');
            }
            const m = await metrics(panel);
            return (
              (await panel.eval('performance.timeOrigin')) !== stamp &&
              m.session === old.session &&
              m.epoch === old.epoch &&
              m.tick > old.tick &&
              m.pov &&
              m.clip === 'block' &&
              m.phase === 'play'
            );
          } catch {
            return false;
          }
        },
        'cold display reload during combat',
        45000
      );
      recoveryMs = performance.now() - start;
      reloaded = true;
      console.log('Display rejoined combat in', recoveryMs, 'ms');
      await Promise.all(displays.map((p, i) => capture(p, 'pov-' + (i + 1))));
      if ((await metrics(master)).phase === 'paused') await tap('Enter');
      await tap('KeyF');
      await until(
        async () => (await Promise.all(displays.map(metrics))).every((m) => m.pov === false),
        'all follow cameras',
        10000
      );
      await capture(center, 'combat');
      await drive();
      continue;
    }
    if (stage === 1 && !talent) {
      await drive('KeyD');
      await delay(500);
      const waiting = await frame();
      assert.equal(waiting.props.stage, 1);
      assert.equal(waiting.props.goal, 'Choose a blessing');
      assert.equal(waiting.entities.find((e) => e.id === 'player').pose[0], x);
      await capture(center, 'blessing');
      if (pad === center) {
        await drive();
        await capture(displays[0], 'blessing-side');
        const stamp = await center.eval('performance.timeOrigin');
        await center.send('Page.reload');
        await until(
          async () => {
            const ready = await center
              .eval('[performance.timeOrigin,window.lg?.metrics?.stage,window.lg?.metrics?.talent]')
              .catch(() => null);
            return ready && ready[0] !== stamp && ready[1] === 1 && ready[2] === '';
          },
          'restored blessing prompt',
          90000
        );
        await center.send('Page.bringToFront');
        await delay(350);
        await capture(center, 'blessing-rejoin');
        // The centre of the first choice is at the centre of the fitted canvas.
        const [x, y] = await center.eval(
          "(()=>{const r=document.querySelector('canvas').getBoundingClientRect();return [r.x+r.width/2,r.y+r.height/2]})()"
        );
        for (const type of ['mouseMoved', 'mousePressed', 'mouseReleased']) {
          await center.send('Input.dispatchMouseEvent', {
            type,
            x,
            y,
            button: 'left',
            clickCount: 1
          });
          await delay(90);
        }
        await until(
          async () => (await frame()).props.talent === 'fury',
          'master accepted click',
          6000
        );
        await until(
          async () => (await Promise.all(displays.map(metrics))).every((m) => m.talent === 'fury'),
          'Fury on every panel',
          6000
        );
        await capture(center, 'blessing-accepted');
      } else await tap('Digit1');
      await delay(300);
      continue;
    }
    if (hp <= 60 && flasks) await tap('KeyE');
    if (rage && !phaseTwo) {
      phaseTwo = true;
      await capture(center, 'captain');
    }
    if (d < 2.5) await drive('KeyK');
    else if (x > -21.7 && x < -15.4 && z > -1.65) await drive('KeyW');
    else if (x > -15 && z < -0.85 && d > 3) await drive('KeyD', 'KeyS');
    else if (x > -15 && z > 0.85 && d > 3) await drive('KeyD', 'KeyW');
    else await drive('KeyD');
    await delay(85);
  }
  throw Error('Campaign timed out');
}
