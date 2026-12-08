import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 3: UPI — phone bezel, magnetic docking slab with holographic sweep, diagonal wavefront QR squares, tick draw, receipt out
export function mount(el, { reduced = false } = {}) {
  const uid = `upi-${Math.random().toString(36).slice(2, 7)}`;
  const qrCells = [];
  for (let r = 0; r < 5; r++) {
    for (let c = 0; c < 5; c++) {
      if ((r + c) % 2 === 0 || (r === 1 && c === 2) || (r === 3 && c === 0)) {
        qrCells.push(`<rect class="${uid}-qr" data-diag="${r + c}" x="${236 + c * 17}" y="${96 + r * 17}" width="12" height="12" rx="1" fill="var(--scene-ink)" opacity="0.9" />`);
      }
    }
  }

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Payment slab docking into phone bezel and settling" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="76" y="348" width="408" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="84,56 462,56 476,70 476,342 84,342" fill="url(#${uid}-depth)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect x="104" y="84" width="60" height="8" rx="1" fill="var(--scene-muted)" opacity="0.85" />
        <rect x="104" y="102" width="44" height="8" rx="1" fill="var(--scene-emerald)" opacity="0.88" />
        <rect x="104" y="124" width="56" height="8" rx="1" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="104" y="144" width="38" height="8" rx="1" fill="var(--scene-coral)" opacity="0.82" />
        <rect x="104" y="164" width="58" height="8" rx="1" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="104" y="184" width="46" height="8" rx="1" fill="var(--scene-emerald)" opacity="0.78" />
        <rect x="104" y="204" width="54" height="8" rx="1" fill="var(--scene-muted)" opacity="0.72" />
        <rect x="104" y="224" width="48" height="8" rx="1" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="104" y="244" width="62" height="8" rx="1" fill="var(--scene-emerald)" opacity="0.75" />
        <rect x="396" y="84" width="58" height="8" rx="1" fill="var(--scene-muted)" opacity="0.85" />
        <rect x="396" y="102" width="42" height="8" rx="1" fill="var(--scene-ink)" opacity="0.75" />
        <rect x="396" y="124" width="52" height="8" rx="1" fill="var(--scene-emerald)" opacity="0.82" />
        <rect x="396" y="144" width="36" height="8" rx="1" fill="var(--scene-ink)" opacity="0.7" />
        <rect x="396" y="164" width="56" height="8" rx="1" fill="var(--scene-coral)" opacity="0.78" />
        <rect x="396" y="184" width="44" height="8" rx="1" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="396" y="204" width="52" height="8" rx="1" fill="var(--scene-muted)" opacity="0.72" />
        <rect x="396" y="224" width="46" height="8" rx="1" fill="var(--scene-ink)" opacity="0.72" />
        <rect x="396" y="244" width="58" height="8" rx="1" fill="var(--scene-coral)" opacity="0.75" />
        <polygon points="184,46 358,46 376,64 376,354 184,354" fill="url(#${uid}-depth)" stroke="url(#${uid}-edge)" stroke-width="1.75" />
        <polygon points="196,58 350,58 364,72 364,342 196,342" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.75" />
        <line x1="252" y1="74" x2="308" y2="74" stroke="var(--scene-ink)" stroke-width="2" opacity="0.75" />
        <rect x="216" y="182" width="128" height="8" rx="1" fill="var(--scene-ink)" opacity="0.55" />
        <rect x="232" y="256" width="96" height="8" rx="1" fill="var(--scene-muted)" opacity="0.65" />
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
  tl.fromTo(slab, { x: -20, opacity: 0.92 }, { x: 96, opacity: 1, duration: 0.9, ease: 'back.out(1.2)' })
    .to(qr, { opacity: 1, stagger: 0.04, duration: 0.35 }, 0.65)
    .to(tick, { strokeDashoffset: 0, duration: 0.65, ease: 'power3.out' }, 1.5)
    .to({}, { duration: 1.5 })
    .to(slab, { x: 140, opacity: 0.88, duration: 0.85, ease: 'power3.in' })
    .to([qr, tick], { opacity: 0.86, duration: 0.5 }, '-=0.45')
    .set(tick, { strokeDashoffset: 100, opacity: 1 })
    .set(qr, { opacity: 0.86 });

  return bindSceneTimeline(el, tl, reduced);
}
