// Shared helpers for Prompt 33 SVG + GSAP scenes (strict geometric primitives, 1.5px strokes, semantic emerald/coral/pearl)

export function createSceneDefs(uid) {
  return `
    <defs>
      <linearGradient id="${uid}-glass" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--white)" stop-opacity="0.14" />
        <stop offset="100%" stop-color="var(--white)" stop-opacity="0.03" />
      </linearGradient>
      <linearGradient id="${uid}-edge" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--white)" stop-opacity="0.42" />
        <stop offset="60%" stop-color="var(--white)" stop-opacity="0.10" />
        <stop offset="100%" stop-color="var(--white)" stop-opacity="0.04" />
      </linearGradient>
      <linearGradient id="${uid}-emerald" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--emerald)" stop-opacity="0.92" />
        <stop offset="100%" stop-color="var(--emerald-deep)" stop-opacity="0.78" />
      </linearGradient>
      <linearGradient id="${uid}-coral" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="var(--coral)" stop-opacity="0.92" />
        <stop offset="100%" stop-color="var(--coral)" stop-opacity="0.65" />
      </linearGradient>
      <linearGradient id="${uid}-sweep" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0%" stop-color="var(--white)" stop-opacity="0" />
        <stop offset="50%" stop-color="var(--white)" stop-opacity="0.28" />
        <stop offset="100%" stop-color="var(--white)" stop-opacity="0" />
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
    tl.progress(0.85).pause();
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
      tl.pause(reduced ? tl.duration() * 0.85 : 0);
    },
    destroy() {
      tl.kill();
      el.innerHTML = '';
    },
  };
}
