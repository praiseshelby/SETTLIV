import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 4: Quick add — skeleton text bars type with caret, split into amount block, rect category glyph, and split tracks with light sweep
export function mount(el, { reduced = false } = {}) {
  const uid = `qa-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Plain sentence bar splitting into structured expense fields" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Composer glass plate -->
      <polygon points="88,76 456,76 472,92 472,150 88,150" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      <rect id="${uid}-t1" x="112" y="106" width="90" height="10" rx="1" fill="var(--white)" opacity="0.85" />
      <rect id="${uid}-t2" x="212" y="106" width="64" height="10" rx="1" fill="var(--emerald)" />
      <rect id="${uid}-t3" x="286" y="106" width="110" height="10" rx="1" fill="var(--white)" opacity="0.55" />
      <rect id="${uid}-caret" x="404" y="100" width="3" height="22" fill="var(--emerald)" />

      <!-- Structured output plate -->
      <g id="${uid}-out">
        <polygon points="88,184 456,184 472,200 472,318 88,318" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <!-- Amount block -->
        <rect x="112" y="208" width="108" height="32" rx="2" fill="url(#${uid}-emerald)" />
        <!-- Category glyph (built from rectangles) -->
        <g transform="translate(244, 208)">
          <rect x="0" y="0" width="32" height="32" rx="2" fill="none" stroke="var(--white)" stroke-opacity="0.4" stroke-width="1.5" />
          <rect x="6" y="8" width="20" height="5" fill="var(--white)" opacity="0.85" />
          <rect x="6" y="17" width="12" height="5" fill="var(--emerald)" />
        </g>
        <!-- Split tracks -->
        <rect x="112" y="258" width="336" height="12" rx="1" fill="var(--white)" opacity="0.16" />
        <rect id="${uid}-tr1" x="112" y="258" width="160" height="12" rx="1" fill="var(--emerald)" />
        <rect x="112" y="280" width="336" height="12" rx="1" fill="var(--white)" opacity="0.16" />
        <rect id="${uid}-tr2" x="112" y="280" width="112" height="12" rx="1" fill="var(--coral)" />
        <!-- Light sweep -->
        <polygon id="${uid}-sweep" points="60,184 110,184 90,318 40,318" fill="url(#${uid}-sweep)" opacity="0" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const tokens = [el.querySelector(`#${uid}-t1`), el.querySelector(`#${uid}-t2`), el.querySelector(`#${uid}-t3`)];
  const caret = el.querySelector(`#${uid}-caret`);
  const out = el.querySelector(`#${uid}-out`);
  const sweep = el.querySelector(`#${uid}-sweep`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(tokens, { scaleX: 0, transformOrigin: 'left center', opacity: 0 }, { scaleX: 1, opacity: 0.85, stagger: 0.25, duration: 0.45, ease: 'power2.out' })
    .fromTo(caret, { x: -290 }, { x: 0, duration: 1.0, ease: 'steps(10)' }, 0)
    .to(caret, { opacity: 0, repeat: 3, yoyo: true, duration: 0.22 }, 1.0)
    .fromTo(out, { y: 14, opacity: 0.15 }, { y: 0, opacity: 1, duration: 0.65, ease: 'power3.out' }, 1.2)
    .fromTo(sweep, { x: 0, opacity: 0 }, { x: 380, opacity: 1, duration: 1.0, ease: 'power2.inOut' }, 1.9)
    .to(sweep, { opacity: 0, duration: 0.2 }, 2.8)
    .to({}, { duration: 2.0 })
    .to([out, ...tokens], { opacity: 0.15, duration: 0.5 });

  return bindSceneTimeline(el, tl, reduced);
}
