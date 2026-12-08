import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 4: Quick add — glowing input plate, blinking caret, typed skeleton bars, extruded module fields & light sweep
export function mount(el, { reduced = false } = {}) {
  const uid = `qa-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Plain sentence bar splitting into structured expense fields" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="76" y="338" width="408" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="76,56 468,56 484,72 484,148 76,148" fill="url(#${uid}-glass)" stroke="var(--scene-emerald)" stroke-width="1.5" />
      </g>

      <g data-plane="mid">
        <rect id="${uid}-t1" x="100" y="96" width="94" height="11" rx="1" fill="var(--scene-ink)" opacity="0.85" />
        <rect id="${uid}-t2" x="206" y="96" width="68" height="11" rx="1" fill="var(--scene-emerald)" />
        <rect id="${uid}-t3" x="286" y="96" width="116" height="11" rx="1" fill="var(--scene-muted)" />
        <rect id="${uid}-caret" x="410" y="90" width="3" height="23" fill="var(--scene-emerald)" />
      </g>

      <g data-plane="front" id="${uid}-out">
        <polygon points="76,178 468,178 484,194 484,334 76,334" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.75" />
        <rect x="76" y="334" width="408" height="4" fill="var(--scene-emerald)" opacity="0.65" />
        <rect x="100" y="204" width="114" height="34" rx="2" fill="url(#${uid}-emerald)" />
        <g transform="translate(236, 204)">
          <rect x="0" y="0" width="34" height="34" rx="2" fill="none" stroke="url(#${uid}-edge)" stroke-width="1.75" />
          <rect x="7" y="8" width="20" height="6" fill="var(--scene-ink)" />
          <rect x="7" y="18" width="13" height="6" fill="var(--scene-emerald)" />
        </g>
        <rect x="290" y="212" width="166" height="14" rx="2" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="100" y="258" width="356" height="14" rx="1" fill="var(--scene-ink)" opacity="0.28" />
        <rect x="100" y="258" width="176" height="14" rx="1" fill="var(--scene-emerald)" />
        <rect x="100" y="284" width="356" height="14" rx="1" fill="var(--scene-ink)" opacity="0.28" />
        <rect x="100" y="284" width="124" height="14" rx="1" fill="var(--scene-coral)" />
        <polygon id="${uid}-sweep" points="60,178 112,178 92,334 40,334" fill="url(#${uid}-sweep)" opacity="0" />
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
  tl.fromTo(tokens, { scaleX: 0.3, transformOrigin: 'left center', opacity: 0.45 }, { scaleX: 1, opacity: 0.95, stagger: 0.25, duration: 0.45 })
    .fromTo(caret, { x: -300 }, { x: 0, duration: 1.0, ease: 'steps(10)' }, 0)
    .to(caret, { opacity: 0, repeat: 3, yoyo: true, duration: 0.22 }, 1.0)
    .fromTo(out, { y: 10, opacity: 0.72 }, { y: 0, opacity: 1, duration: 0.65, ease: 'back.out(1.2)' }, 1.2)
    .fromTo(sweep, { x: 0, opacity: 0 }, { x: 390, opacity: 1, duration: 0.95, ease: 'power2.inOut' }, 1.9)
    .to(sweep, { opacity: 0, duration: 0.2 }, 2.75)
    .to({}, { duration: 2.0 })
    .to([out, ...tokens], { opacity: 0.72, duration: 0.5 });

  return bindSceneTimeline(el, tl, reduced);
}
