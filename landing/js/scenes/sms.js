import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 5: Paste SMS — chamfered message plate, vertical scanning beam with trailing sheen, 3 segments spring-lift into ledger row
export function mount(el, { reduced = false } = {}) {
  const uid = `sms-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Bank SMS lines scanned and lifted into ledger columns" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="76" y="340" width="408" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="76,56 468,56 484,72 484,204 76,204" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="2" />
        <rect x="76" y="56" width="380" height="5" fill="var(--scene-emerald)" opacity="0.78" />
      </g>

      <g data-plane="mid">
        <rect x="102" y="84" width="174" height="11" rx="1" fill="var(--scene-muted)" opacity="0.72" />
        <rect id="${uid}-seg-amt" x="290" y="84" width="90" height="11" rx="1" fill="var(--scene-emerald)" opacity="0.78" />
        <rect x="102" y="110" width="100" height="11" rx="1" fill="var(--scene-muted)" opacity="0.72" />
        <rect id="${uid}-seg-mer" x="214" y="110" width="144" height="11" rx="1" fill="var(--scene-ink)" opacity="0.82" />
        <rect id="${uid}-seg-dat" x="102" y="136" width="116" height="11" rx="1" fill="var(--scene-coral)" opacity="0.78" />
        <rect x="230" y="136" width="160" height="11" rx="1" fill="var(--scene-muted)" opacity="0.65" />
        <rect x="102" y="162" width="220" height="11" rx="1" fill="var(--scene-ink)" opacity="0.75" />
        <rect x="334" y="162" width="96" height="11" rx="1" fill="var(--scene-emerald)" opacity="0.78" />
        <rect x="102" y="182" width="144" height="8" rx="1" fill="var(--scene-muted)" opacity="0.72" />
        <g id="${uid}-scanner" opacity="0">
          <rect x="70" y="62" width="24" height="136" fill="url(#${uid}-sweep)" />
          <rect x="92" y="62" width="3" height="136" fill="var(--scene-emerald)" />
        </g>
      </g>

      <g data-plane="front" id="${uid}-row">
        <polygon points="76,238 468,238 484,254 484,336 76,336" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="2" />
        <rect x="76" y="336" width="408" height="4" fill="var(--scene-emerald)" opacity="0.72" />
        <rect x="102" y="250" width="84" height="8" rx="1" fill="var(--scene-ink)" opacity="0.75" />
        <rect id="${uid}-c1" x="102" y="270" width="102" height="32" rx="2" fill="url(#${uid}-emerald)" opacity="0.88" />
        <rect id="${uid}-c2" x="220" y="270" width="142" height="32" rx="2" fill="var(--scene-ink)" opacity="0.88" />
        <rect id="${uid}-c3" x="378" y="270" width="82" height="32" rx="2" fill="url(#${uid}-coral)" opacity="0.88" />
        <rect x="114" y="282" width="60" height="8" rx="1" fill="#0C0E14" opacity="0.65" />
        <rect x="234" y="282" width="84" height="8" rx="1" fill="#0C0E14" opacity="0.65" />
        <rect x="390" y="282" width="46" height="8" rx="1" fill="#0C0E14" opacity="0.65" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const scanner = el.querySelector(`#${uid}-scanner`);
  const segs = [el.querySelector(`#${uid}-seg-amt`), el.querySelector(`#${uid}-seg-mer`), el.querySelector(`#${uid}-seg-dat`)];
  const cols = [el.querySelector(`#${uid}-c1`), el.querySelector(`#${uid}-c2`), el.querySelector(`#${uid}-c3`)];

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(scanner, { x: 0, opacity: 0 }, { x: 0, opacity: 1, duration: 0.2 })
    .to(scanner, { x: 376, duration: 1.4, ease: 'power1.inOut' })
    .to(segs, { opacity: 1, stagger: 0.25, duration: 0.35 }, 0.35)
    .to(scanner, { opacity: 0, duration: 0.25 }, 1.6)
    .fromTo(cols[0], { y: -14, opacity: 0.88 }, { y: 0, opacity: 1, duration: 0.6, ease: 'back.out(1.2)' }, 1.3)
    .fromTo(cols[1], { y: -14, opacity: 0.88 }, { y: 0, opacity: 0.96, duration: 0.6, ease: 'back.out(1.2)' }, 1.5)
    .fromTo(cols[2], { y: -14, opacity: 0.88 }, { y: 0, opacity: 1, duration: 0.6, ease: 'back.out(1.2)' }, 1.7)
    .to({}, { duration: 2.0 })
    .to([...cols, ...segs], { opacity: 0.88, duration: 0.5 });

  return bindSceneTimeline(el, tl, reduced);
}
