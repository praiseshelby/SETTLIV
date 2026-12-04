// 90-frame FPS Governor & ?perf=1 HUD
// If average frame time > 22ms over 90 frames (or ?lite=1), switches to LITE mode.

export function createGovernor({ onLite } = {}) {
  const params = new URLSearchParams(window.location.search);
  const showPerf = params.get('perf') === '1';
  const forceLite = params.get('lite') === '1';
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  let isLite = forceLite || reducedMotion;
  let frameTimes = [];
  let lastNow = 0;
  let emaFps = 60;
  let emaMs = 16.6;
  let rafId = 0;

  let hud = null;
  if (showPerf) {
    hud = document.createElement('div');
    hud.className = 'perf-hud';
    hud.setAttribute('aria-live', 'off');
    hud.textContent = reducedMotion
      ? 'MODE: REDUCED'
      : forceLite
        ? 'MODE: LITE (forced)'
        : 'MODE: FULL | measuring...';
    document.body.appendChild(hud);
  }

  if (isLite && typeof onLite === 'function') {
    queueMicrotask(() => onLite(reducedMotion ? 'reduced' : 'forced-lite'));
  }

  const loop = (now) => {
    rafId = requestAnimationFrame(loop);
    if (document.hidden) {
      lastNow = now;
      return;
    }
    if (lastNow === 0) {
      lastNow = now;
      return;
    }
    const dt = now - lastNow;
    lastNow = now;
    if (dt <= 0 || dt > 500) return;

    emaMs = emaMs * 0.9 + dt * 0.1;
    emaFps = 1000 / Math.max(1, emaMs);

    if (hud && frameTimes.length % 10 === 0) {
      const label = isLite ? 'LITE' : 'FULL';
      hud.textContent = `MODE: ${label} | ${emaFps.toFixed(1)} fps | ${emaMs.toFixed(1)} ms`;
    }

    if (!isLite) {
      frameTimes.push(dt);
      if (frameTimes.length >= 90) {
        const avgMs = frameTimes.reduce((a, b) => a + b, 0) / frameTimes.length;
        frameTimes = [];
        if (avgMs > 22) {
          isLite = true;
          if (hud) hud.textContent = `MODE: LITE (${avgMs.toFixed(1)} ms avg)`;
          if (typeof onLite === 'function') onLite('slow-frames');
        }
      }
    }
  };

  if (!reducedMotion) {
    rafId = requestAnimationFrame(loop);
    window.addEventListener('pagehide', () => cancelAnimationFrame(rafId), { once: true });
  }

  return {
    get isLite() {
      return isLite;
    },
    get reducedMotion() {
      return reducedMotion;
    },
  };
}
