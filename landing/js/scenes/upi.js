import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 3: UPI — payment slab docks into chamfered phone outline, decorative QR square grid assembles, tick settles, slab slides out
export function mount(el, { reduced = false } = {}) {
  const uid = `upi-${Math.random().toString(36).slice(2, 7)}`;
  const qrCells = [];
  for (let r = 0; r < 4; r++) {
    for (let c = 0; c < 4; c++) {
      if ((r + c) % 2 === 0 || (r === 1 && c === 2)) {
        qrCells.push(`<rect class="${uid}-qr" x="${248 + c * 16}" y="${122 + r * 16}" width="12" height="12" rx="1" fill="var(--white)" opacity="0" />`);
      }
    }
  }

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Payment slab docking into phone outline and settling" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Chamfered phone outline -->
      <polygon points="196,52 350,52 368,70 368,348 196,348" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      <line x1="252" y1="68" x2="312" y2="68" stroke="var(--white)" stroke-opacity="0.3" stroke-width="1.5" />

      <!-- Decorative QR square grid -->
      <g id="${uid}-qr-grid">${qrCells.join('')}</g>

      <!-- Stroke-drawn tick -->
      <path id="${uid}-tick" d="M254,244 L274,264 L314,224" fill="none" stroke="var(--emerald)" stroke-width="2.5" stroke-linecap="square" stroke-dasharray="100" stroke-dashoffset="100" />

      <!-- Sliding payment slab -->
      <g id="${uid}-slab">
        <polygon points="104,264 252,264 264,276 264,316 104,316" fill="url(#${uid}-glass)" stroke="var(--emerald)" stroke-width="1.5" />
        <rect x="120" y="280" width="64" height="8" rx="1" fill="var(--emerald)" />
        <rect x="120" y="294" width="96" height="6" rx="1" fill="var(--white)" opacity="0.45" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const slab = el.querySelector(`#${uid}-slab`);
  const qr = el.querySelectorAll(`.${uid}-qr`);
  const tick = el.querySelector(`#${uid}-tick`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(slab, { x: -40, opacity: 0.3 }, { x: 96, opacity: 1, duration: 1.0, ease: 'power3.out' })
    .to(qr, { opacity: 0.85, stagger: 0.04, duration: 0.4, ease: 'power2.out' }, 0.7)
    .to(tick, { strokeDashoffset: 0, duration: 0.7, ease: 'power3.out' }, 1.6)
    .to({}, { duration: 1.4 })
    .to(slab, { x: 240, opacity: 0, duration: 0.9, ease: 'power3.in' })
    .to([qr, tick], { opacity: 0.15, duration: 0.6 }, '-=0.5')
    .set(tick, { strokeDashoffset: 100, opacity: 1 })
    .set(qr, { opacity: 0 });

  return bindSceneTimeline(el, tl, reduced);
}
