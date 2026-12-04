// Shared helpers for soft-3D vector illustration scenes (zero hexes, CSS tokens only)

export function createSceneDefs(uid) {
  return `
    <defs>
      <linearGradient id="${uid}-grad-card" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--white)" />
        <stop offset="100%" stop-color="var(--paper-2)" />
      </linearGradient>
      <linearGradient id="${uid}-grad-dark" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--ink-700)" />
        <stop offset="100%" stop-color="var(--ink-900)" />
      </linearGradient>
      <linearGradient id="${uid}-grad-emerald" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--emerald)" />
        <stop offset="100%" stop-color="var(--emerald-deep)" />
      </linearGradient>
      <linearGradient id="${uid}-grad-coral" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--coral)" />
        <stop offset="100%" stop-color="var(--coral)" stop-opacity="0.82" />
      </linearGradient>
      <linearGradient id="${uid}-grad-lime" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--lime)" />
        <stop offset="100%" stop-color="var(--emerald)" />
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
      destroy() { el.innerHTML = ''; },
    };
  }
  if (reduced) {
    tl.progress(1).pause();
  } else {
    tl.pause(0);
  }
  return {
    play() {
      if (!reduced) tl.play();
    },
    pause() {
      tl.pause();
    },
    reset() {
      tl.pause(reduced ? tl.duration() : 0);
    },
    destroy() {
      tl.kill();
      el.innerHTML = '';
    },
  };
}
