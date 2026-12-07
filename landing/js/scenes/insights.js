import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 7: Insights — layered glass strata bars, trend line, peak bar with blurred rect halo (no circle), budget line tracking across
export function mount(el, { reduced = false } = {}) {
  const uid = `ins-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Layered spending bars with trend line and budget rule" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <defs>
        <filter id="${uid}-blur" x="-40%" y="-40%" width="180%" height="180%">
          <feGaussianBlur stdDeviation="10" />
        </filter>
      </defs>

      <!-- Glass strata backing -->
      <polygon points="78,56 468,56 484,72 484,332 78,332" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />

      <!-- Horizontal grid rules -->
      <line x1="104" y1="120" x2="458" y2="120" stroke="var(--white)" stroke-opacity="0.08" stroke-width="1.5" />
      <line x1="104" y1="190" x2="458" y2="190" stroke="var(--white)" stroke-opacity="0.08" stroke-width="1.5" />
      <line x1="104" y1="260" x2="458" y2="260" stroke="var(--white)" stroke-opacity="0.08" stroke-width="1.5" />

      <!-- Blurred rect light halo behind peak bar (NO circle) -->
      <rect id="${uid}-halo" x="314" y="88" width="52" height="190" rx="2" fill="var(--coral)" opacity="0" filter="url(#${uid}-blur)" />

      <!-- 5 Strata Bars -->
      <g id="${uid}-bars">
        <rect class="${uid}-bar" x="120" y="200" width="40" height="104" rx="2" fill="url(#${uid}-emerald)" />
        <rect class="${uid}-bar" x="186" y="168" width="40" height="136" rx="2" fill="var(--white)" opacity="0.65" />
        <rect class="${uid}-bar" x="252" y="214" width="40" height="90" rx="2" fill="url(#${uid}-emerald)" />
        <rect id="${uid}-peak" class="${uid}-bar" x="318" y="96" width="40" height="208" rx="2" fill="url(#${uid}-coral)" />
        <rect class="${uid}-bar" x="384" y="182" width="40" height="122" rx="2" fill="var(--white)" opacity="0.65" />
      </g>

      <!-- Budget line -->
      <line id="${uid}-budget" x1="104" y1="154" x2="458" y2="154" stroke="var(--emerald)" stroke-width="1.5" stroke-dasharray="6 4" opacity="0" />

      <!-- Trend line -->
      <path id="${uid}-trend" d="M140,192 L206,160 L272,206 L338,90 L404,174" fill="none" stroke="var(--white)" stroke-width="1.5" stroke-dasharray="420" stroke-dashoffset="420" />
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const bars = el.querySelectorAll(`.${uid}-bar`);
  const trend = el.querySelector(`#${uid}-trend`);
  const halo = el.querySelector(`#${uid}-halo`);
  const budget = el.querySelector(`#${uid}-budget`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(bars, { scaleY: 0.1, transformOrigin: 'bottom center', opacity: 0.2 }, { scaleY: 1, opacity: 1, stagger: 0.1, duration: 0.7, ease: 'power3.out' })
    .to(trend, { strokeDashoffset: 0, duration: 1.1, ease: 'power2.out' }, 0.5)
    .fromTo(budget, { scaleX: 0, transformOrigin: 'left center', opacity: 0 }, { scaleX: 1, opacity: 0.9, duration: 0.7, ease: 'power2.out' }, 1.1)
    .to(halo, { opacity: 0.42, duration: 0.6, ease: 'power2.out' }, 1.5)
    .to({}, { duration: 2.2 })
    .to([halo, budget], { opacity: 0, duration: 0.5 })
    .to(trend, { strokeDashoffset: 420, duration: 0.5 }, '-=0.4');

  return bindSceneTimeline(el, tl, reduced);
}
