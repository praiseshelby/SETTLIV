import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 2: Settle — tangled crossing flows between 5 square diamond nodes untangle, opposing flows cancel, tick bars drop
export function mount(el, { reduced = false } = {}) {
  const uid = `settle-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Tangled debts between nodes cancelling into direct transfers" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Glass ledger backing plate -->
      <polygon points="72,48 474,48 488,62 488,336 72,336" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" opacity="0.4" />

      <!-- Opposing tangled lines (cancelled) -->
      <g id="${uid}-tangle" fill="none" stroke-width="1.5" stroke-dasharray="280" stroke-dashoffset="0">
        <path d="M140,120 L410,240" stroke="var(--coral)" opacity="0.7" />
        <path d="M410,120 L140,240" stroke="var(--emerald)" opacity="0.7" />
        <path d="M140,120 L275,270" stroke="var(--coral)" opacity="0.65" />
        <path d="M275,92 L410,240" stroke="var(--white)" opacity="0.45" />
        <path d="M140,240 L275,92" stroke="var(--coral)" opacity="0.65" />
        <path d="M275,270 L410,120" stroke="var(--emerald)" opacity="0.65" />
      </g>

      <!-- Direct netted lines -->
      <g id="${uid}-net" fill="none" stroke-width="1.5" stroke-dasharray="260" stroke-dashoffset="260">
        <path d="M140,120 L275,92" stroke="var(--emerald)" />
        <path d="M275,270 L410,240" stroke="var(--coral)" />
      </g>

      <!-- 5 diamond (rotated square) nodes, NO circles -->
      <g id="${uid}-nodes">
        <rect x="261" y="78" width="28" height="28" rx="2" transform="rotate(45 275 92)" fill="var(--surface-2)" stroke="var(--emerald)" stroke-width="1.5" />
        <rect x="126" y="106" width="28" height="28" rx="2" transform="rotate(45 140 120)" fill="var(--surface-2)" stroke="var(--white)" stroke-width="1.5" />
        <rect x="396" y="106" width="28" height="28" rx="2" transform="rotate(45 410 120)" fill="var(--surface-2)" stroke="var(--white)" stroke-width="1.5" />
        <rect x="126" y="226" width="28" height="28" rx="2" transform="rotate(45 140 240)" fill="var(--surface-2)" stroke="var(--coral)" stroke-width="1.5" />
        <rect x="396" y="226" width="28" height="28" rx="2" transform="rotate(45 410 240)" fill="var(--surface-2)" stroke="var(--emerald)" stroke-width="1.5" />
      </g>

      <!-- Tick bar counter (6 ticks -> 2 ticks, never numerals) -->
      <g id="${uid}-ticks" transform="translate(216, 304)">
        <rect class="${uid}-tk-drop" x="0" y="0" width="12" height="14" rx="1" fill="var(--coral)" />
        <rect class="${uid}-tk-drop" x="22" y="0" width="12" height="14" rx="1" fill="var(--coral)" />
        <rect class="${uid}-tk-drop" x="44" y="0" width="12" height="14" rx="1" fill="var(--white)" opacity="0.55" />
        <rect class="${uid}-tk-drop" x="66" y="0" width="12" height="14" rx="1" fill="var(--coral)" />
        <rect x="88" y="0" width="12" height="14" rx="1" fill="var(--emerald)" />
        <rect x="110" y="0" width="12" height="14" rx="1" fill="var(--emerald)" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const tanglePaths = el.querySelectorAll(`#${uid}-tangle path`);
  const netPaths = el.querySelectorAll(`#${uid}-net path`);
  const dropTicks = el.querySelectorAll(`.${uid}-tk-drop`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.8 });
  tl.to(tanglePaths, { strokeDashoffset: 280, opacity: 0.08, stagger: 0.1, duration: 1.4, ease: 'power2.inOut' }, 0.8)
    .to(netPaths, { strokeDashoffset: 0, duration: 1.0, stagger: 0.2, ease: 'power3.out' }, 1.6)
    .to(dropTicks, { scaleY: 0.15, opacity: 0.18, transformOrigin: 'bottom center', stagger: 0.08, duration: 0.5, ease: 'power2.out' }, 2.0)
    .to({}, { duration: 2.2 })
    .to(netPaths, { strokeDashoffset: 260, duration: 0.6, ease: 'power2.in' })
    .to(dropTicks, { scaleY: 1, opacity: 1, duration: 0.5, ease: 'power2.out' }, '-=0.4')
    .to(tanglePaths, { strokeDashoffset: 0, opacity: 0.7, duration: 0.8, ease: 'power2.out' }, '-=0.3');

  return bindSceneTimeline(el, tl, reduced);
}
