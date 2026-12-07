// Median-of-120-frames FPS Governor + ?perf=1 / ?debug=1 HUD
// Starts measuring 2s after window load; downgrades to LITE only once if median > 28ms.
// LITE only disables parallax, cursor spotlight, and marquee (never freezes scenes).

const MOTION_KEY = 'settliv_motion_pref';

export function getEffectiveReducedMotion() {
  const saved = (() => {
    try { return window.localStorage.getItem(MOTION_KEY); } catch (_) { return null; }
  })();
  if (saved === 'reduced') return true;
  if (saved === 'full') return false;
  return window.matchMedia('(prefers-reduced-motion: reduce)').matches;
}

export function setMotionPref(pref) {
  try { window.localStorage.setItem(MOTION_KEY, pref); } catch (_) {}
  const reduced = getEffectiveReducedMotion();
  document.documentElement.classList.toggle('is-reduced-motion', reduced);
  window.dispatchEvent(new CustomEvent('settliv:motionchange', { detail: { reduced } }));
  return reduced;
}

export function createGovernor({ onLite, getActiveSceneIndex } = {}) {
  const params = new URLSearchParams(window.location.search);
  const showPerf = params.get('perf') === '1';
  const showDebug = params.get('debug') === '1';
  const forceLite = params.get('lite') === '1';
  const lowCores = typeof navigator.hardwareConcurrency === 'number' && navigator.hardwareConcurrency > 0 && navigator.hardwareConcurrency <= 4;
  const lowMem = typeof navigator.deviceMemory === 'number' && navigator.deviceMemory > 0 && navigator.deviceMemory <= 4;
  const osReduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const reducedMotion = getEffectiveReducedMotion();

  document.documentElement.classList.toggle('is-reduced-motion', reducedMotion);

  let isLite = forceLite || lowCores || lowMem;
  let downgraded = isLite;
  document.documentElement.classList.toggle('is-lite', isLite);
  let samples = [];
  let lastNow = 0;
  let medianMs = 16.6;
  let rafId = 0;
  let errorCount = 0;

  if (showDebug) {
    window.addEventListener('error', () => { errorCount += 1; });
    window.addEventListener('unhandledrejection', () => { errorCount += 1; });
  }

  let hud = null;
  if (showPerf || showDebug) {
    hud = document.createElement('div');
    hud.className = 'perf-hud';
    hud.setAttribute('aria-live', 'off');
    document.body.appendChild(hud);
  }

  const updateHud = () => {
    if (!hud) return;
    const tier = isLite ? 'LITE' : 'FULL';
    const fps = (1000 / Math.max(1, medianMs)).toFixed(1);
    if (showDebug) {
      const gsapVer = window.gsap ? window.gsap.version : 'none';
      const stCount = window.ScrollTrigger ? window.ScrollTrigger.getAll().length : 0;
      const sceneIdx = typeof getActiveSceneIndex === 'function' ? getActiveSceneIndex() : '-';
      const buildMeta = document.querySelector('meta[name="build"]')?.content || 'dev';
      hud.textContent = [
        `BUILD: ${buildMeta}`,
        `GSAP: ${gsapVer} | ST: ${stCount}`,
        `MOTION: OS=${osReduced ? 'red' : 'full'} eff=${getEffectiveReducedMotion() ? 'red' : 'full'}`,
        `GOV: ${tier} | med=${medianMs.toFixed(1)}ms (${fps}fps)`,
        `SCENE: ${sceneIdx} | ERR: ${errorCount}`,
      ].join('\n');
    } else {
      hud.textContent = `MODE: ${tier} | ${fps} fps | ${medianMs.toFixed(1)} ms`;
    }
  };

  if (forceLite && typeof onLite === 'function') {
    queueMicrotask(() => onLite('forced-lite'));
  }

  const startMeasure = () => {
    let measureActive = !downgraded;
    const loop = (now) => {
      rafId = requestAnimationFrame(loop);
      if (document.hidden) {
        lastNow = 0;
        return;
      }
      if (lastNow === 0) {
        lastNow = now;
        return;
      }
      const dt = now - lastNow;
      lastNow = now;
      if (dt <= 0 || dt > 500) return;

      if (measureActive) {
        samples.push(dt);
        if (samples.length >= 120) {
          const sorted = [...samples].sort((a, b) => a - b);
          medianMs = sorted[Math.floor(sorted.length / 2)];
          samples = [];
          measureActive = false;
          if (!downgraded && medianMs > 28) {
            downgraded = true;
            isLite = true;
            document.documentElement.classList.add('is-lite');
            if (typeof onLite === 'function') onLite('median-slow');
          }
          updateHud();
        }
      } else if (showDebug || showPerf) {
        updateHud();
      }
    };
    rafId = requestAnimationFrame(loop);
    window.addEventListener('pagehide', () => cancelAnimationFrame(rafId), { once: true });
  };

  const scheduleAfterLoad = () => {
    setTimeout(() => {
      updateHud();
      startMeasure();
    }, 2000);
  };

  if (document.readyState === 'complete') {
    scheduleAfterLoad();
  } else {
    window.addEventListener('load', scheduleAfterLoad, { once: true });
  }

  return {
    get isLite() {
      return isLite;
    },
    get reducedMotion() {
      return getEffectiveReducedMotion();
    },
  };
}
