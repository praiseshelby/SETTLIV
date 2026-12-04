import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 3: UPI (lime field, ink objects)
// Procedural QR-style matrix tile + scan beam + arc transfer + check stamp.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-upi';
  const cells = [];
  for (let r = 0; r < 7; r++) {
    for (let c = 0; c < 7; c++) {
      const corner = (r < 2 && c < 2) || (r < 2 && c > 4) || (r > 4 && c < 2);
      if (corner || (r * 5 + c * 3) % 4 < 2) {
        cells.push(`<rect x="${-64 + c * 19}" y="${-64 + r * 19}" width="14" height="14" rx="3" fill="var(--ink-900)" />`);
      }
    }
  }

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="UPI transfer with scan beam and confirmation check">
      ${createSceneDefs(uid)}
      <g data-depth="2" class="scene-tilt" transform="translate(280 232)">
        <rect x="-96" y="-96" width="192" height="192" rx="20" fill="url(#${uid}-grad-card)" />
        <line x1="-80" y1="-95" x2="80" y2="-95" stroke="var(--white)" stroke-opacity="0.45" stroke-width="1.5" />
        ${cells.join('')}
        <rect id="${uid}-beam" x="-84" y="-76" width="168" height="4" rx="2" fill="var(--emerald-deep)" opacity="0.85" />
      </g>

      <!-- Arc path between two faceless discs -->
      <g data-depth="3">
        <path d="M132 418 Q280 340 428 418" fill="none" stroke="var(--ink-900)" stroke-width="2" stroke-dasharray="6 8" opacity="0.45" />
        <circle cx="132" cy="418" r="28" fill="url(#${uid}-grad-dark)" />
        <circle cx="428" cy="418" r="28" fill="url(#${uid}-grad-dark)" />
        <circle id="${uid}-token" cx="132" cy="418" r="14" fill="var(--emerald)" stroke="var(--ink-900)" stroke-width="2.5" />
        <circle id="${uid}-done" cx="428" cy="418" r="38" fill="none" stroke="var(--ink-900)" stroke-width="2.5" opacity="0" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const beam = el.querySelector(`#${uid}-beam`);
  const token = el.querySelector(`#${uid}-token`);
  const done = el.querySelector(`#${uid}-done`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(beam, { y: 0 }, { y: 148, duration: 1.2, ease: 'power2.inOut' })
    .fromTo(
      token,
      { attr: { cx: 132, cy: 418 }, opacity: 1 },
      { attr: { cx: 428, cy: 418 }, duration: 1.0, ease: 'power3.inOut' },
      '-=0.3',
    )
    .fromTo(
      done,
      { scale: 0.85, opacity: 0.9, transformOrigin: '428px 418px' },
      { scale: 1.35, opacity: 0, duration: 0.85, ease: 'power3.out' },
    )
    .to({}, { duration: 1.0 });

  return bindSceneTimeline(el, tl, reduced);
}
