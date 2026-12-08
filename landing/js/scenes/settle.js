import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 2: Settle — 5 diamond nodes, opposing flows cancel with rectangular flash, direct ribbons settle, tick bars drop
export function mount(el, { reduced = false } = {}) {
  const uid = `settle-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Opposing debts cancelling into direct transfers" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="68" y="346" width="424" height="14" fill="url(#${uid}-shadow)" />
        <polygon points="68,46 476,46 492,62 492,346 68,346" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="2" />
        <rect x="68" y="46" width="380" height="6" fill="var(--scene-emerald)" opacity="0.82" />
        <rect x="88" y="64" width="110" height="10" rx="1" fill="var(--scene-ink)" opacity="0.82" />
        <rect x="88" y="80" width="76" height="8" rx="1" fill="var(--scene-muted)" opacity="0.72" />
      </g>

      <g data-plane="mid">
        <!-- Opposing tangled flows (cancelled) -->
        <g id="${uid}-tangle" fill="none" stroke-width="2" stroke-dasharray="280" stroke-dashoffset="0">
          <path d="M132,124 L428,248" stroke="var(--scene-coral)" opacity="0.85" />
          <path d="M428,124 L132,248" stroke="var(--scene-emerald)" opacity="0.85" />
          <path d="M132,124 L280,276" stroke="var(--scene-coral)" opacity="0.75" />
          <path d="M280,82 L428,248" stroke="var(--scene-ink)" opacity="0.65" />
          <path d="M132,248 L280,82" stroke="var(--scene-coral)" opacity="0.75" />
          <path d="M280,276 L428,124" stroke="var(--scene-emerald)" opacity="0.75" />
        </g>

        <!-- Direct netted flows -->
        <g id="${uid}-net" fill="none" stroke-width="2.5" stroke-dasharray="260" stroke-dashoffset="260">
          <path d="M132,124 L280,82" stroke="var(--scene-emerald)" />
          <path d="M280,276 L428,248" stroke="var(--scene-coral)" />
        </g>

        <!-- Rectangular cancel flash -->
        <rect id="${uid}-flash" x="262" y="168" width="36" height="36" rx="2" fill="var(--scene-emerald)" opacity="0" />
      </g>

      <!-- 5 square diamond nodes + tick bars -->
      <g data-plane="front">
        <rect x="262" y="64" width="36" height="36" rx="2" transform="rotate(45 280 82)" fill="url(#${uid}-glass)" stroke="var(--scene-emerald)" stroke-width="2" />
        <rect x="114" y="106" width="36" height="36" rx="2" transform="rotate(45 132 124)" fill="url(#${uid}-glass)" stroke="var(--scene-ink)" stroke-width="2" />
        <rect x="410" y="106" width="36" height="36" rx="2" transform="rotate(45 428 124)" fill="url(#${uid}-glass)" stroke="var(--scene-ink)" stroke-width="2" />
        <rect x="114" y="230" width="36" height="36" rx="2" transform="rotate(45 132 248)" fill="url(#${uid}-glass)" stroke="var(--scene-coral)" stroke-width="2" />
        <rect x="410" y="230" width="36" height="36" rx="2" transform="rotate(45 428 248)" fill="url(#${uid}-glass)" stroke="var(--scene-emerald)" stroke-width="2" />
        <rect x="271" y="73" width="18" height="18" transform="rotate(45 280 82)" fill="var(--scene-emerald)" />
        <rect x="123" y="115" width="18" height="18" transform="rotate(45 132 124)" fill="var(--scene-ink)" />
        <rect x="419" y="115" width="18" height="18" transform="rotate(45 428 124)" fill="var(--scene-ink)" />
        <rect x="123" y="239" width="18" height="18" transform="rotate(45 132 248)" fill="var(--scene-coral)" />
        <rect x="419" y="239" width="18" height="18" transform="rotate(45 428 248)" fill="var(--scene-emerald)" />

        <g transform="translate(212, 314)">
          <rect class="${uid}-tk" x="0" y="0" width="14" height="16" rx="1" fill="var(--scene-coral)" />
          <rect class="${uid}-tk" x="24" y="0" width="14" height="16" rx="1" fill="var(--scene-coral)" />
          <rect class="${uid}-tk" x="48" y="0" width="14" height="16" rx="1" fill="var(--scene-ink)" opacity="0.6" />
          <rect class="${uid}-tk" x="72" y="0" width="14" height="16" rx="1" fill="var(--scene-coral)" />
          <rect x="96" y="0" width="14" height="16" rx="1" fill="var(--scene-emerald)" />
          <rect x="120" y="0" width="14" height="16" rx="1" fill="var(--scene-emerald)" />
        </g>
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const tangle = el.querySelectorAll(`#${uid}-tangle path`);
  const net = el.querySelectorAll(`#${uid}-net path`);
  const flash = el.querySelector(`#${uid}-flash`);
  const ticks = el.querySelectorAll(`.${uid}-tk`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.to(tangle, { strokeDashoffset: 280, opacity: 0.28, stagger: 0.1, duration: 1.3, ease: 'power2.inOut' }, 0.7)
    .fromTo(flash, { opacity: 0, scale: 0.6, transformOrigin: 'center' }, { opacity: 0.45, scale: 1.15, duration: 0.35, yoyo: true, repeat: 1 }, 1.2)
    .to(net, { strokeDashoffset: 0, duration: 0.9, stagger: 0.2, ease: 'power3.out' }, 1.6)
    .to(ticks, { scaleY: 0.18, opacity: 0.2, transformOrigin: 'bottom center', stagger: 0.08, duration: 0.45 }, 2.0)
    .to({}, { duration: 2.0 })
    .to(net, { strokeDashoffset: 260, duration: 0.55 })
    .to(ticks, { scaleY: 1, opacity: 1, duration: 0.45 }, '-=0.35')
    .to(tangle, { strokeDashoffset: 0, opacity: 0.75, duration: 0.7 }, '-=0.25');

  return bindSceneTimeline(el, tl, reduced);
}
