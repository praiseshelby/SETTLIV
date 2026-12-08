import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 7: Insights — layered glass strata, trend line with rectangular glow head, budget band sweep, peak bar highlight
export function mount(el, { reduced = false } = {}) {
  const uid = `ins-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Layered spending strata with trend line and budget band" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <g data-plane="back">
        <rect x="76" y="340" width="408" height="12" fill="url(#${uid}-shadow)" />
        <polygon points="76,56 468,56 484,72 484,336 76,336" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="2" />
        <rect x="104" y="76" width="112" height="10" rx="1" fill="var(--scene-ink)" opacity="0.82" />
        <line x1="104" y1="124" x2="456" y2="124" stroke="var(--scene-edge)" stroke-width="1.5" />
        <line x1="104" y1="196" x2="456" y2="196" stroke="var(--scene-edge)" stroke-width="1.5" />
        <line x1="104" y1="268" x2="456" y2="268" stroke="var(--scene-edge)" stroke-width="1.5" />
        <line x1="104" y1="312" x2="456" y2="312" stroke="var(--scene-edge)" stroke-width="1.5" />
        <rect id="${uid}-halo" x="314" y="84" width="52" height="228" rx="2" fill="var(--scene-coral)" opacity="0" />
      </g>

      <g data-plane="mid">
        <rect class="${uid}-bar" x="118" y="204" width="44" height="106" rx="2" fill="url(#${uid}-emerald)" />
        <rect class="${uid}-bar" x="184" y="170" width="44" height="140" rx="2" fill="var(--scene-ink)" opacity="0.65" />
        <rect class="${uid}-bar" x="250" y="218" width="44" height="92" rx="2" fill="url(#${uid}-emerald)" />
        <rect class="${uid}-bar" x="318" y="92" width="44" height="218" rx="2" fill="url(#${uid}-coral)" />
        <rect class="${uid}-bar" x="386" y="186" width="44" height="124" rx="2" fill="var(--scene-ink)" opacity="0.65" />
      </g>

      <g data-plane="front">
        <rect id="${uid}-budget" x="104" y="152" width="352" height="4" fill="var(--scene-emerald)" opacity="0" />
        <path id="${uid}-trend" d="M140,196 L206,162 L272,210 L340,86 L408,178" fill="none" stroke="var(--scene-ink)" stroke-width="2.5" stroke-dasharray="440" stroke-dashoffset="440" />
        <rect id="${uid}-head" x="398" y="168" width="12" height="12" rx="1" fill="var(--scene-emerald)" opacity="0" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const bars = el.querySelectorAll(`.${uid}-bar`);
  const trend = el.querySelector(`#${uid}-trend`);
  const halo = el.querySelector(`#${uid}-halo`);
  const budget = el.querySelector(`#${uid}-budget`);
  const head = el.querySelector(`#${uid}-head`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(bars, { scaleY: 0.65, transformOrigin: 'bottom center', opacity: 0.9 }, { scaleY: 1, opacity: 1, stagger: 0.1, duration: 0.7, ease: 'back.out(1.2)' })
    .to(trend, { strokeDashoffset: 0, duration: 1.0, ease: 'power2.out' }, 0.5)
    .to(head, { opacity: 1, duration: 0.25 }, 1.3)
    .fromTo(budget, { scaleX: 0.25, transformOrigin: 'left center', opacity: 0.35 }, { scaleX: 1, opacity: 0.95, duration: 0.65, ease: 'power2.out' }, 1.1)
    .to(halo, { opacity: 0.24, duration: 0.5 }, 1.5)
    .to({}, { duration: 2.1 })
    .to([halo, budget, head], { opacity: 0.35, duration: 0.45 })
    .to(trend, { strokeDashoffset: 220, duration: 0.45 }, '-=0.35');

  return bindSceneTimeline(el, tl, reduced);
}
