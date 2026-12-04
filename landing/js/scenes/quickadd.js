import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 4: QUICK ADD (paper field, ink + emerald)
// Input bar with typing caret -> scan beam -> AMOUNT / CATEGORY / PEOPLE cards pop & fill.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-quick';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Quick add parsing a sentence into amount, category, and people">
      ${createSceneDefs(uid)}
      <g data-depth="2" class="scene-tilt" transform="translate(280 184)">
        <rect x="-196" y="-42" width="392" height="84" rx="20" fill="url(#${uid}-grad-dark)" />
        <line x1="-180" y1="-41" x2="180" y2="-41" stroke="var(--white)" stroke-opacity="0.35" stroke-width="1.5" />
        <rect id="${uid}-bar" x="-166" y="-8" width="240" height="16" rx="8" fill="var(--emerald)" opacity="0.9" />
        <rect id="${uid}-caret" x="82" y="-16" width="3" height="32" rx="1.5" fill="var(--white)" />
      </g>

      <g data-depth="3" transform="translate(280 356)">
        <g id="${uid}-c0" transform="translate(-134 0)">
          <rect x="-56" y="-44" width="112" height="88" rx="12" fill="url(#${uid}-grad-emerald)" />
          <text x="0" y="-12" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">AMOUNT</text>
          <rect x="-34" y="6" width="68" height="14" rx="7" fill="var(--ink-900)" opacity="0.28" />
        </g>
        <g id="${uid}-c1" transform="translate(0 0)">
          <rect x="-56" y="-44" width="112" height="88" rx="12" fill="url(#${uid}-grad-card)" stroke="var(--ink-900)" stroke-opacity="0.12" />
          <text x="0" y="-12" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">CATEGORY</text>
          <rect x="-34" y="6" width="68" height="14" rx="7" fill="var(--emerald-deep)" opacity="0.55" />
        </g>
        <g id="${uid}-c2" transform="translate(134 0)">
          <rect x="-56" y="-44" width="112" height="88" rx="12" fill="url(#${uid}-grad-card)" stroke="var(--ink-900)" stroke-opacity="0.12" />
          <text x="0" y="-12" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">PEOPLE</text>
          <circle cx="-14" cy="14" r="9" fill="var(--ink-900)" opacity="0.7" />
          <circle cx="10" cy="14" r="9" fill="var(--coral)" />
        </g>
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const bar = el.querySelector(`#${uid}-bar`);
  const caret = el.querySelector(`#${uid}-caret`);
  const cards = [0, 1, 2].map((i) => el.querySelector(`#${uid}-c${i}`));

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(bar, { scaleX: 0.15, transformOrigin: 'left center' }, { scaleX: 1, duration: 0.9, ease: 'power3.out' })
    .to(caret, { opacity: 0.2, repeat: 3, yoyo: true, duration: 0.25 }, '<')
    .fromTo(cards, { y: 18, opacity: 0.25 }, { y: 0, opacity: 1, stagger: 0.1, duration: 0.55, ease: 'power3.out' }, '-=0.2')
    .to({}, { duration: 1.4 });

  return bindSceneTimeline(el, tl, reduced);
}
