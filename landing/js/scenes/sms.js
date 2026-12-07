import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 5: Paste SMS — message plate with skeleton lines, scanning light bar sweeps and lifts 3 segments into ledger row
export function mount(el, { reduced = false } = {}) {
  const uid = `sms-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Bank SMS lines scanned and lifted into ledger columns" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Message plate -->
      <polygon points="88,68 456,68 472,84 472,204 88,204" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      <rect x="112" y="94" width="168" height="10" rx="1" fill="var(--white)" opacity="0.28" />
      <rect id="${uid}-seg-amt" x="292" y="94" width="84" height="10" rx="1" fill="var(--emerald)" opacity="0.35" />
      <rect x="112" y="118" width="96" height="10" rx="1" fill="var(--white)" opacity="0.28" />
      <rect id="${uid}-seg-mer" x="220" y="118" width="136" height="10" rx="1" fill="var(--white)" opacity="0.35" />
      <rect id="${uid}-seg-dat" x="112" y="142" width="110" height="10" rx="1" fill="var(--coral)" opacity="0.35" />
      <rect x="234" y="142" width="150" height="10" rx="1" fill="var(--white)" opacity="0.22" />
      <rect x="112" y="166" width="210" height="10" rx="1" fill="var(--white)" opacity="0.18" />

      <!-- Scanning light bar -->
      <rect id="${uid}-scanner" x="96" y="72" width="4" height="128" fill="var(--emerald)" opacity="0" />

      <!-- Lifted 3 columns into ledger row below -->
      <g id="${uid}-row">
        <polygon points="88,242 456,242 472,258 472,324 88,324" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-c1" x="112" y="268" width="92" height="28" rx="2" fill="url(#${uid}-emerald)" opacity="0" />
        <rect id="${uid}-c2" x="220" y="268" width="132" height="28" rx="2" fill="var(--white)" opacity="0" />
        <rect id="${uid}-c3" x="368" y="268" width="80" height="28" rx="2" fill="url(#${uid}-coral)" opacity="0" />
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
    .to(scanner, { x: 364, duration: 1.5, ease: 'power1.inOut' })
    .to(segs, { opacity: 1, stagger: 0.25, duration: 0.35 }, 0.35)
    .to(scanner, { opacity: 0, duration: 0.25 }, 1.65)
    .fromTo(cols[0], { y: -44, opacity: 0 }, { y: 0, opacity: 0.95, duration: 0.6, ease: 'power3.out' }, 1.3)
    .fromTo(cols[1], { y: -44, opacity: 0 }, { y: 0, opacity: 0.8, duration: 0.6, ease: 'power3.out' }, 1.5)
    .fromTo(cols[2], { y: -44, opacity: 0 }, { y: 0, opacity: 0.9, duration: 0.6, ease: 'power3.out' }, 1.7)
    .to({}, { duration: 2.2 })
    .to([...cols, ...segs], { opacity: 0.25, duration: 0.6 });

  return bindSceneTimeline(el, tl, reduced);
}
