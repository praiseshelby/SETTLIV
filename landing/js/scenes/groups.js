import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 6: Groups — modular tiles join like interlocking bricks, diamond member glyphs, 8-square join code fills in
export function mount(el, { reduced = false } = {}) {
  const uid = `grp-${Math.random().toString(36).slice(2, 7)}`;
  const codeCells = Array.from({ length: 8 }, (_, i) =>
    `<rect class="${uid}-code" x="${132 + i * 38}" y="274" width="28" height="28" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />`
  ).join('');

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Modular group tiles interlocking with diamond members and 8-cell join code" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Left interlocking brick tile -->
      <g id="${uid}-left">
        <polygon points="88,88 268,88 268,144 288,144 288,188 268,188 268,236 88,236" fill="url(#${uid}-glass)" stroke="var(--emerald)" stroke-width="1.5" />
        <rect x="132" y="138" width="26" height="26" rx="2" transform="rotate(45 145 151)" fill="var(--emerald)" />
        <rect x="184" y="138" width="26" height="26" rx="2" transform="rotate(45 197 151)" fill="var(--white)" opacity="0.8" />
      </g>

      <!-- Right interlocking brick tile -->
      <g id="${uid}-right">
        <polygon points="274,88 456,88 472,104 472,236 274,236 274,192 294,192 294,140 274,140" fill="url(#${uid}-glass)" stroke="var(--coral)" stroke-width="1.5" />
        <rect x="348" y="138" width="26" height="26" rx="2" transform="rotate(45 361 151)" fill="var(--coral)" />
        <rect x="402" y="138" width="26" height="26" rx="2" transform="rotate(45 415 151)" fill="var(--white)" opacity="0.8" />
      </g>

      <!-- 8-square join code row -->
      <g id="${uid}-code-row">${codeCells}</g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const left = el.querySelector(`#${uid}-left`);
  const right = el.querySelector(`#${uid}-right`);
  const cells = el.querySelectorAll(`.${uid}-code`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.8 });
  tl.fromTo(left, { x: -26, opacity: 0.5 }, { x: 0, opacity: 1, duration: 0.9, ease: 'power3.out' })
    .fromTo(right, { x: 26, opacity: 0.5 }, { x: 0, opacity: 1, duration: 0.9, ease: 'power3.out' }, 0)
    .to(cells, { fill: 'var(--emerald)', stroke: 'var(--emerald)', stagger: 0.14, duration: 0.25 }, 0.8)
    .to({}, { duration: 2.0 })
    .to([left, right], { x: (i) => (i === 0 ? -18 : 18), opacity: 0.65, duration: 0.7, ease: 'power2.inOut' })
    .to(cells, { fill: `url(#${uid}-glass)`, stroke: `url(#${uid}-edge)`, stagger: 0.05, duration: 0.3 }, '-=0.4');

  return bindSceneTimeline(el, tl, reduced);
}
