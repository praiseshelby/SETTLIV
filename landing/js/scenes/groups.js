import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 6: Groups — notched interlocking bricks click-settle, diamond member glyphs, 8-cell join code fills in sequence
export function mount(el, { reduced = false } = {}) {
  const uid = `grp-${Math.random().toString(36).slice(2, 7)}`;
  const codeCells = Array.from({ length: 8 }, (_, i) =>
    `<g><rect class="${uid}-code" x="${122 + i * 40}" y="274" width="30" height="30" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.75" /><rect x="${131 + i * 40}" y="283" width="12" height="12" rx="1" fill="var(--scene-ink)" opacity="0.65" /></g>`
  ).join('');

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Interlocking group bricks with diamond members and 8-cell join code" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="76" y="330" width="408" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="76,56 468,56 484,72 484,328 76,328" fill="url(#${uid}-depth)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      </g>

      <g data-plane="mid">
        <g id="${uid}-left">
          <polygon points="94,82 268,82 268,136 288,136 288,184 268,184 268,236 94,236" fill="url(#${uid}-glass)" stroke="var(--scene-emerald)" stroke-width="2" />
          <rect x="94" y="236" width="174" height="5" fill="var(--scene-emerald)" opacity="0.72" />
          <rect x="116" y="102" width="96" height="8" rx="1" fill="var(--scene-ink)" opacity="0.78" />
          <rect x="134" y="136" width="28" height="28" rx="2" transform="rotate(45 148 150)" fill="var(--scene-emerald)" />
          <rect x="188" y="136" width="28" height="28" rx="2" transform="rotate(45 202 150)" fill="var(--scene-ink)" opacity="0.92" />
          <rect x="116" y="196" width="120" height="8" rx="1" fill="var(--scene-ink)" opacity="0.45" />
        </g>

        <g id="${uid}-right">
          <polygon points="274,82 452,82 468,98 468,236 274,236 274,188 294,188 294,132 274,132" fill="url(#${uid}-glass)" stroke="var(--scene-coral)" stroke-width="2" />
          <rect x="274" y="236" width="194" height="5" fill="var(--scene-coral)" opacity="0.72" />
          <rect x="316" y="102" width="96" height="8" rx="1" fill="var(--scene-ink)" opacity="0.78" />
          <rect x="346" y="136" width="28" height="28" rx="2" transform="rotate(45 360 150)" fill="var(--scene-coral)" />
          <rect x="402" y="136" width="28" height="28" rx="2" transform="rotate(45 416 150)" fill="var(--scene-ink)" opacity="0.92" />
          <rect x="316" y="196" width="120" height="8" rx="1" fill="var(--scene-ink)" opacity="0.45" />
        </g>
      </g>

      <g data-plane="front" id="${uid}-code-row">${codeCells}</g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const left = el.querySelector(`#${uid}-left`);
  const right = el.querySelector(`#${uid}-right`);
  const cells = el.querySelectorAll(`.${uid}-code`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.8 });
  tl.fromTo(left, { x: -24, opacity: 0.78 }, { x: 0, opacity: 1, duration: 0.8, ease: 'back.out(1.2)' })
    .fromTo(right, { x: 24, opacity: 0.78 }, { x: 0, opacity: 1, duration: 0.8, ease: 'back.out(1.2)' }, 0)
    .to(cells, { fill: 'var(--scene-emerald)', stroke: 'var(--scene-emerald)', stagger: 0.13, duration: 0.25 }, 0.75)
    .to({}, { duration: 2.0 })
    .to([left, right], { x: (i) => (i === 0 ? -16 : 16), opacity: 0.8, duration: 0.65, ease: 'power2.inOut' })
    .to(cells, { fill: `url(#${uid}-glass)`, stroke: `url(#${uid}-edge)`, stagger: 0.05, duration: 0.25 }, '-=0.35');

  return bindSceneTimeline(el, tl, reduced);
}
