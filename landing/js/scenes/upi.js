import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 3: UPI — phone bezel, magnetic docking slab with holographic sweep, diagonal wavefront QR squares, tick draw, receipt out
export function mount(el, { reduced = false } = {}) {
  const uid = `upi-${Math.random().toString(36).slice(2, 7)}`;
  const qrCells = [];
  for (let r = 0; r < 4; r++) {
    for (let c = 0; c < 4; c++) {
      if ((r + c) % 2 === 0 || (r === 1 && c === 2)) {
        qrCells.push(`<rect class="${uid}-qr" data-diag="${r + c}" x="${246 + c * 18}" y="${102 + r * 18}" width="13" height="13" rx="1" fill="var(--scene-ink)" opacity="0" />`);
      }
    }
  }

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Payment slab docking into phone bezel and settling" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="172" y="348" width="216" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="184,46 358,46 376,64 376,354 184,354" fill="url(#${uid}-depth)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <polygon points="196,58 350,58 364,72 364,342 196,342" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <line x1="252" y1="74" x2="308" y2="74" stroke="var(--scene-muted)" stroke-width="1.5" />
      </g>

      <g data-plane="mid">
        <g id="${uid}-qr-grid">${qrCells.join('')}</g>
        <path id="${uid}-tick" d="M252,226 L274,248 L314,206" fill="none" stroke="var(--scene-emerald)" stroke-width="2.5" stroke-linecap="square" stroke-dasharray="100" stroke-dashoffset="100" />
      </g>

      <g data-plane="front">
        <g id="${uid}-slab">
          <polygon points="104,264 252,264 264,276 264,320 104,320" fill="url(#${uid}-glass)" stroke="var(--scene-emerald)" stroke-width="1.5" />
          <rect x="104" y="320" width="160" height="4" fill="var(--scene-emerald)" opacity="0.65" />
          <rect x="120" y="280" width="68" height="8" rx="1" fill="var(--scene-emerald)" />
          <rect x="120" y="296" width="98" height="6" rx="1" fill="var(--scene-muted)" />
        </g>
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const slab = el.querySelector(`#${uid}-slab`);
  const qr = el.querySelectorAll(`.${uid}-qr`);
  const tick = el.querySelector(`#${uid}-tick`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(slab, { x: -30, opacity: 0.3 }, { x: 96, opacity: 1, duration: 0.9, ease: 'back.out(1.2)' })
    .to(qr, { opacity: 0.85, stagger: 0.04, duration: 0.35 }, 0.65)
    .to(tick, { strokeDashoffset: 0, duration: 0.65, ease: 'power3.out' }, 1.5)
    .to({}, { duration: 1.5 })
    .to(slab, { x: 240, opacity: 0, duration: 0.85, ease: 'power3.in' })
    .to([qr, tick], { opacity: 0.15, duration: 0.5 }, '-=0.45')
    .set(tick, { strokeDashoffset: 100, opacity: 1 })
    .set(qr, { opacity: 0 });

  return bindSceneTimeline(el, tl, reduced);
}
