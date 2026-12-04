import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 5: PASTE SMS (coral field, ink objects)
// SMS bubble of skeleton lines -> 3 highlight sweeps (AMOUNT, MERCHANT, DATE) -> slide into 3 slots.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-sms';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Bank SMS highlights sliding into amount, merchant, and date slots">
      ${createSceneDefs(uid)}
      <g data-depth="2" class="scene-tilt" transform="translate(280 180)">
        <rect x="-188" y="-82" width="376" height="164" rx="20" fill="url(#${uid}-grad-dark)" />
        <line x1="-172" y1="-81" x2="172" y2="-81" stroke="var(--white)" stroke-opacity="0.35" stroke-width="1.5" />
        <rect x="-152" y="-44" width="110" height="14" rx="7" fill="var(--emerald)" id="${uid}-h0" />
        <rect x="-28" y="-44" width="160" height="14" rx="7" fill="var(--white)" opacity="0.22" />
        <rect x="-152" y="-8" width="180" height="14" rx="7" fill="var(--lime)" id="${uid}-h1" />
        <rect x="42" y="-8" width="90" height="14" rx="7" fill="var(--white)" opacity="0.22" />
        <rect x="-152" y="28" width="136" height="14" rx="7" fill="var(--paper)" id="${uid}-h2" />
      </g>

      <g data-depth="3" transform="translate(280 374)">
        <g id="${uid}-s0" transform="translate(-134 0)">
          <rect x="-56" y="-42" width="112" height="84" rx="12" fill="url(#${uid}-grad-card)" />
          <text x="0" y="-10" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">AMOUNT</text>
          <rect x="-34" y="8" width="68" height="12" rx="6" fill="var(--emerald-deep)" />
        </g>
        <g id="${uid}-s1" transform="translate(0 0)">
          <rect x="-56" y="-42" width="112" height="84" rx="12" fill="url(#${uid}-grad-card)" />
          <text x="0" y="-10" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">MERCHANT</text>
          <rect x="-34" y="8" width="68" height="12" rx="6" fill="var(--ink-900)" opacity="0.7" />
        </g>
        <g id="${uid}-s2" transform="translate(134 0)">
          <rect x="-56" y="-42" width="112" height="84" rx="12" fill="url(#${uid}-grad-card)" />
          <text x="0" y="-10" text-anchor="middle" fill="var(--ink-900)" font-family="JetBrains Mono, monospace" font-size="11" font-weight="600">DATE</text>
          <rect x="-34" y="8" width="68" height="12" rx="6" fill="var(--ink-900)" opacity="0.45" />
        </g>
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const hs = [0, 1, 2].map((i) => el.querySelector(`#${uid}-h${i}`));
  const slots = [0, 1, 2].map((i) => el.querySelector(`#${uid}-s${i}`));

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.from(hs, { scaleX: 0.2, transformOrigin: 'left center', stagger: 0.14, duration: 0.55, ease: 'power3.out' })
    .fromTo(slots, { y: -16, opacity: 0.25 }, { y: 0, opacity: 1, stagger: 0.1, duration: 0.55, ease: 'power3.out' }, '+=0.2')
    .to({}, { duration: 1.4 });

  return bindSceneTimeline(el, tl, reduced);
}
