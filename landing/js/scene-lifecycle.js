// B8: Single Scene Lifecycle Manager with explicit state machine & transition tokens

export function createSceneManager({ getReduced, getIsLite } = {}) {
  let state = 'idle'; // 'idle' | 'mounted' | 'active' | 'paused' | 'destroyed'
  let currentCtrl = null;
  let currentEl = null;
  let currentDef = null;
  let opToken = 0;
  let wantActive = false;

  const isReducedOrLite = () => Boolean(getReduced?.() || getIsLite?.());

  function unmount() {
    opToken += 1;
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
    unmount();
    // Restore token after unmount incremented it
    opToken = token;
    currentEl = el;
    currentDef = def;
    const reduced = isReducedOrLite();
    currentCtrl = def.mount(el, { reduced });
    state = 'mounted';
    if (wantActive && !document.hidden && !reduced && currentCtrl) {
      currentCtrl.play();
      state = 'active';
    } else if (reduced && currentCtrl) {
      currentCtrl.pause();
      state = 'paused';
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
    if (document.hidden || isReducedOrLite()) {
      currentCtrl.pause();
      state = 'paused';
      return;
    }
    currentCtrl.play();
    state = 'active';
  }

  function pause() {
    if (state === 'destroyed') return;
    wantActive = false;
    if (!currentCtrl || state === 'paused') return;
    currentCtrl.pause();
    state = 'paused';
  }

  function onVisibilityOrPage() {
    if (state === 'destroyed') return;
    if (document.hidden) {
      if (currentCtrl && state === 'active') {
        currentCtrl.pause();
        state = 'paused';
      }
    } else if (wantActive && currentCtrl && !isReducedOrLite()) {
      currentCtrl.play();
      state = 'active';
    }
  }

  function onReducedChange() {
    if (state === 'destroyed' || !currentEl || !currentDef) return;
    mount(currentEl, currentDef);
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
