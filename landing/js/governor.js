// 90-frame FPS Governor & ?perf=1 HUD
// Tiers: 28000 -> 14000 -> 6000 -> CSS fallback (two radial lights + fine dot grid)

export function createGovernor({ onTierChange, onFallback } = {}) {
  const params = new URLSearchParams(window.location.search);
  const showPerf = params.get('perf') === '1';
  const forceFallback = params.get('fallback') === '1';
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  const TIERS = [28000, 14000, 6000];
  let tierIdx = 0;
  let frameTimes = [];
  let lastNow = 0;
  let emaFps = 60;
  let emaMs = 16.6;
  let stopped = forceFallback;

  let hud = null;
  if (showPerf) {
    hud = document.createElement('div');
    hud.className = 'perf-hud';
    hud.setAttribute('aria-live', 'off');
    hud.textContent = 'PERF: booting...';
    document.body.appendChild(hud);
  }

  if (forceFallback && typeof onFallback === 'function') {
    queueMicrotask(() => onFallback('forced-fallback'));
  }

  return {
    get count() {
      return TIERS[tierIdx];
    },
    get reducedMotion() {
      return reducedMotion;
    },
    get stopped() {
      return stopped;
    },
    tick(now) {
      if (stopped) return false;
      if (lastNow === 0) {
        lastNow = now;
        return true;
      }
      const dt = now - lastNow;
      lastNow = now;
      if (dt <= 0 || dt > 500) return true;

      emaMs = emaMs * 0.9 + dt * 0.1;
      emaFps = 1000 / Math.max(1, emaMs);

      if (hud && frameTimes.length % 6 === 0) {
        hud.textContent = `N=${TIERS[tierIdx]} | ${emaFps.toFixed(1)} fps | ${emaMs.toFixed(1)} ms`;
      }

      if (reducedMotion) return true;

      frameTimes.push(dt);
      if (frameTimes.length >= 90) {
        const avgMs = frameTimes.reduce((a, b) => a + b, 0) / frameTimes.length;
        frameTimes = [];
        if (avgMs > 22) {
          if (tierIdx < TIERS.length - 1) {
            tierIdx += 1;
            if (typeof onTierChange === 'function') onTierChange(TIERS[tierIdx]);
          } else if (1000 / avgMs < 40) {
            stopped = true;
            if (hud) hud.textContent = `CSS FALLBACK (${(1000 / avgMs).toFixed(1)} fps)`;
            if (typeof onFallback === 'function') onFallback('low-fps');
            return false;
          }
        }
      }
      return true;
    },
  };
}
