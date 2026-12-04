import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 7: INSIGHTS (ink-900 field with emerald)
// Donut draws segment by segment + rising category bars + sweeping trend line (no numbers).
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-insights';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Monthly spending donut, category bars, and trend line">
      ${createSceneDefs(uid)}
      <g data-depth="2" class="scene-tilt" transform="translate(280 205)">
        <circle cx="0" cy="0" r="98" fill="none" stroke="var(--ink-700)" stroke-width="26" />
        <circle id="${uid}-seg1" cx="0" cy="0" r="98" fill="none" stroke="var(--emerald)" stroke-width="26" stroke-dasharray="280 620" stroke-dashoffset="0" transform="rotate(-90)" />
        <circle id="${uid}-seg2" cx="0" cy="0" r="98" fill="none" stroke="var(--coral)" stroke-width="26" stroke-dasharray="180 620" stroke-dashoffset="-295" transform="rotate(-90)" />
        <circle id="${uid}-seg3" cx="0" cy="0" r="98" fill="none" stroke="var(--white)" stroke-opacity="0.7" stroke-width="26" stroke-dasharray="110 620" stroke-dashoffset="-490" transform="rotate(-90)" />
      </g>

      <g data-depth="3" transform="translate(120 420)">
        ${[0, 1, 2, 3, 4]
          .map(
            (i) => `
          <rect id="${uid}-b${i}" x="${i * 68}" y="-64" width="40" height="${48 + ((i * 19) % 44)}" rx="10" fill="url(#${uid}-grad-${i % 2 === 0 ? 'emerald' : 'card'})" />
        `,
          )
          .join('')}
        <path id="${uid}-line" d="M20 -40 L88 -74 L156 -52 L224 -88 L292 -66" fill="none" stroke="var(--coral)" stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const segs = [1, 2, 3].map((i) => el.querySelector(`#${uid}-seg${i}`));
  const bars = [0, 1, 2, 3, 4].map((i) => el.querySelector(`#${uid}-b${i}`));
  const line = el.querySelector(`#${uid}-line`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(segs, { opacity: 0.3, scale: 0.94, transformOrigin: '0 0' }, { opacity: 1, scale: 1, stagger: 0.15, duration: 0.6, ease: 'power3.out' })
    .from(
      bars,
      { scaleY: 0, transformOrigin: 'bottom center', stagger: 0.08, duration: 0.55, ease: 'power3.out' },
      '-=0.25',
    )
    .fromTo(
      line,
      { strokeDasharray: '400', strokeDashoffset: 400 },
      { strokeDashoffset: 0, duration: 0.85, ease: 'power3.out' },
      '-=0.2',
    )
    .to({}, { duration: 1.3 });

  return bindSceneTimeline(el, tl, reduced);
}
