// B8: Single Scene Lifecycle Manager with explicit state machine & transition tokens

export function createSceneManager({ getReduced, getIsLite } = {}) {
  let state = 'idle'; // 'idle' | 'mounted' | 'active' | 'paused' | 'destroyed'
  let currentCtrl = null;
  let currentEl = null;
  let currentDef = null;
  let opToken = 0;
  let wantActive = false;
  let watchdogId = 0;
  let lastProgress = null;
  let rebuiltForStall = false;

  // Reduced motion and LITE tier slow animations down (0.45x) and NEVER freeze in-viewport scenes.
  const isReducedOnly = () => Boolean(getReduced?.());
  const isSlowMode = () => isReducedOnly() || Boolean(getIsLite?.());

  function stopWatchdog() {
    if (watchdogId) {
      window.clearInterval(watchdogId);
      watchdogId = 0;
    }
    lastProgress = null;
  }

  function startWatchdog() {
    stopWatchdog();
    if (!currentCtrl || typeof currentCtrl.getProgress !== 'function') return;
    lastProgress = currentCtrl.getProgress();
    watchdogId = window.setInterval(() => {
      if (state !== 'active' || document.hidden || !currentCtrl || !currentEl || !currentDef) {
        return;
      }
      const p = currentCtrl.getProgress?.();
      if (typeof p === 'number' && lastProgress !== null && Math.abs(p - lastProgress) < 1e-4) {
        if (!rebuiltForStall) {
          rebuiltForStall = true;
          console.warn('[settliv:scene] active scene stalled for 2s; rebuilding once');
          const el = currentEl;
          const def = currentDef;
          mount(el, def);
          activate();
        }
      } else {
        lastProgress = p;
      }
    }, 2000);
  }

  function unmount() {
    opToken += 1;
    stopWatchdog();
    if (currentCtrl) {
      try {
        currentCtrl.destroy();
      } catch (_) {}
      currentCtrl = null;
    }
    if (currentEl) {
      if (window.gsap) {
        try {
          window.gsap.killTweensOf(currentEl);
          window.gsap.killTweensOf(currentEl.querySelectorAll('*'));
        } catch (_) {}
      }
      currentEl.style.filter = '';
      currentEl.style.opacity = '1';
      currentEl.style.transform = '';
      currentEl.innerHTML = '';
    }
    state = 'idle';
  }

  function mount(el, def) {
    if (state === 'destroyed' || !el || !def) return;
    const token = ++opToken;
    if (currentEl !== el || currentDef !== def) {
      rebuiltForStall = false;
    }
    unmount();
    // Restore token after unmount incremented it
    opToken = token;
    currentEl = el;
    currentDef = def;
    const slow = isSlowMode();
    try {
      currentCtrl = def.mount(el, { reduced: false });
      currentCtrl?.setTimeScale?.(slow ? 0.45 : 1);
    } catch (err) {
      console.error('[settliv:scene] mount failed; falling back to poster frame', err);
      try {
        currentCtrl = def.mount(el, { reduced: true });
      } catch (_) {
        currentCtrl = null;
      }
    }
    state = 'mounted';
    if (wantActive && !document.hidden && currentCtrl) {
      currentCtrl.play();
      state = 'active';
      startWatchdog();
    }
  }

  function activate() {
    if (state === 'destroyed') return;
    wantActive = true;
    if (!currentCtrl && currentEl && currentDef) {
      mount(currentEl, currentDef);
      return;
    }
    if (!currentCtrl || state === 'active') return;
    if (document.hidden) {
      currentCtrl.pause();
      state = 'paused';
      stopWatchdog();
      return;
    }
    currentCtrl.setTimeScale?.(isSlowMode() ? 0.45 : 1);
    currentCtrl.play();
    state = 'active';
    startWatchdog();
  }

  function pause() {
    if (state === 'destroyed') return;
    wantActive = false;
    stopWatchdog();
    if (!currentCtrl || state === 'paused') return;
    currentCtrl.pause();
    state = 'paused';
  }

  function onVisibilityOrPage() {
    if (state === 'destroyed') return;
    if (document.hidden) {
      stopWatchdog();
      if (currentCtrl && state === 'active') {
        currentCtrl.pause();
        state = 'paused';
      }
    } else if (wantActive && currentCtrl) {
      currentCtrl.setTimeScale?.(isSlowMode() ? 0.45 : 1);
      currentCtrl.play();
      state = 'active';
      startWatchdog();
    }
  }

  function onReducedChange() {
    if (state === 'destroyed' || !currentCtrl) return;
    currentCtrl.setTimeScale?.(isSlowMode() ? 0.45 : 1);
    if (wantActive && !document.hidden) {
      currentCtrl.play();
      state = 'active';
      startWatchdog();
    }
  }

  const mql = window.matchMedia('(prefers-reduced-motion: reduce)');
  document.addEventListener('visibilitychange', onVisibilityOrPage);
  window.addEventListener('pageshow', onVisibilityOrPage);
  window.addEventListener('settliv:motionchange', onReducedChange);
  mql.addEventListener('change', onReducedChange);

  function destroy() {
    if (state === 'destroyed') return;
    unmount();
    state = 'destroyed';
    currentEl = null;
    currentDef = null;
    document.removeEventListener('visibilitychange', onVisibilityOrPage);
    window.removeEventListener('pageshow', onVisibilityOrPage);
    window.removeEventListener('settliv:motionchange', onReducedChange);
    mql.removeEventListener('change', onReducedChange);
  }

  window.addEventListener('pagehide', destroy, { once: true });

  return {
    mount,
    unmount,
    activate,
    pause,
    destroy,
    getState: () => state,
  };
}
