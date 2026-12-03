// FPS Governor & ?perf=1 HUD
// Measures FPS for the first 2 seconds of the 3D scene.
// If average FPS < 40 (or ?fallback=1), triggers DOM/CSS fallback and stops WebGL.

export function createGovernor({ onFallback } = {}) {
  const params = new URLSearchParams(window.location.search);
  const showPerf = params.get('perf') === '1';
  const forceFallback = params.get('fallback') === '1';
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  let hud = null;
  if (showPerf) {
    hud = document.createElement('div');
    hud.className = 'perf-hud';
    hud.setAttribute('aria-live', 'off');
    hud.textContent = 'PERF: initializing...';
    document.body.appendChild(hud);
  }

  let mode = reducedMotion ? 'reduced-motion' : (forceFallback ? 'dom-fallback (forced)' : 'webgl');
  let startTime = 0;
  let lastTime = 0;
  let frameCount = 0;
  let evaluated = false;
  let fallbackTriggered = forceFallback || reducedMotion;
  let emaFps = 60;

  if (fallbackTriggered && typeof onFallback === 'function') {
    queueMicrotask(() => onFallback(mode));
  }

  return {
    get isLite() {
      return fallbackTriggered;
    },
    get mode() {
      return mode;
    },
    setMode(nextMode) {
      mode = nextMode;
      if (hud) {
        hud.textContent = `MODE: ${mode} | FPS: ${emaFps.toFixed(1)}`;
      }
    },
    tick(now) {
      if (fallbackTriggered) return false;
      if (startTime === 0) {
        startTime = now;
        lastTime = now;
        return true;
      }

      const dt = now - lastTime;
      lastTime = now;
      frameCount += 1;

      if (dt > 0) {
        const instFps = 1000 / dt;
        emaFps = emaFps * 0.88 + instFps * 0.12;
      }

      const elapsed = now - startTime;
      if (hud && frameCount % 6 === 0) {
        hud.textContent = `MODE: ${mode}\nFPS: ${emaFps.toFixed(1)} (${dt.toFixed(1)}ms)`;
      }

      if (!evaluated && elapsed >= 2000) {
        evaluated = true;
        const avgFps = (frameCount * 1000) / elapsed;
        if (avgFps < 40) {
          fallbackTriggered = true;
          mode = `dom-fallback (${avgFps.toFixed(1)}fps)`;
          if (hud) {
            hud.textContent = `MODE: ${mode}`;
          }
          if (typeof onFallback === 'function') {
            onFallback(mode);
          }
          return false;
        }
      }
      return true;
    },
  };
}
