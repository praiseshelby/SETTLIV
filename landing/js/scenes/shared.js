// B9: Shared SVG Material Library (band-scoped tokens, 3 depth layers, extruded edges, gradients over filters)

export function createSceneDefs(uid) {
  return `
    <defs>
      <!-- Glass slab & extruded edge gradients (read band-scoped CSS tokens) -->
      <linearGradient id="${uid}-glass" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--scene-plane)" stop-opacity="0.95" />
        <stop offset="100%" stop-color="var(--scene-plane)" stop-opacity="0.72" />
      </linearGradient>
      <linearGradient id="${uid}-depth" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--scene-ink)" stop-opacity="0.16" />
        <stop offset="100%" stop-color="var(--scene-ink)" stop-opacity="0.06" />
      </linearGradient>
      <linearGradient id="${uid}-edge" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--scene-edge)" stop-opacity="0.96" />
        <stop offset="65%" stop-color="var(--scene-edge)" stop-opacity="0.62" />
        <stop offset="100%" stop-color="var(--scene-edge)" stop-opacity="0.34" />
      </linearGradient>
      <linearGradient id="${uid}-emerald" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--scene-emerald)" stop-opacity="0.96" />
        <stop offset="100%" stop-color="var(--emerald-deep)" stop-opacity="0.82" />
      </linearGradient>
      <linearGradient id="${uid}-coral" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--scene-coral)" stop-opacity="0.96" />
        <stop offset="100%" stop-color="var(--scene-coral)" stop-opacity="0.74" />
      </linearGradient>
      <linearGradient id="${uid}-sweep" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0%" stop-color="var(--scene-ink)" stop-opacity="0" />
        <stop offset="50%" stop-color="var(--scene-ink)" stop-opacity="0.22" />
        <stop offset="100%" stop-color="var(--scene-ink)" stop-opacity="0" />
      </linearGradient>
      <linearGradient id="${uid}-shadow" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="#000" stop-opacity="0.22" />
        <stop offset="100%" stop-color="#000" stop-opacity="0" />
      </linearGradient>
    </defs>
  `;
}

export function bindSceneTimeline(el, tl, reduced) {
  if (!tl) {
    return {
      play() {},
      pause() {},
      reset() {},
      setTimeScale() {},
      getProgress() { return 0; },
      destroy() { el.innerHTML = ''; },
    };
  }
  tl.timeScale(reduced ? 0.45 : 1);
  tl.pause(0);
  return {
    play() {
      tl.play();
    },
    pause() {
      tl.pause();
    },
    setTimeScale(s) {
      tl.timeScale(s);
    },
    reset() {
      tl.pause(0);
    },
    getProgress() {
      return tl.totalTime();
    },
    destroy() {
      const targets = el.querySelectorAll('*');
      tl.kill();
      if (window.gsap && targets.length) {
        window.gsap.killTweensOf(targets);
      }
      el.innerHTML = '';
    },
  };
}
