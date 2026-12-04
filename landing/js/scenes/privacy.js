import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 9: PRIVACY (ink-900 field)
// Concentric rings with an emerald dot inside the inner ring while outside coral dots bounce off.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-privacy';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Protected inner ledger ring deflecting outside probes">
      ${createSceneDefs(uid)}
      <g data-depth="1">
        <circle cx="280" cy="270" r="168" fill="none" stroke="var(--white)" stroke-opacity="0.16" stroke-width="1.5" stroke-dasharray="6 8" />
        <circle cx="280" cy="270" r="112" fill="none" stroke="var(--emerald)" stroke-opacity="0.45" stroke-width="2" />
      </g>
      <g data-depth="2" class="scene-tilt" transform="translate(280 270)">
        <circle cx="0" cy="0" r="64" fill="url(#${uid}-grad-dark)" stroke="var(--emerald)" stroke-width="2" />
        <circle id="${uid}-core" cx="0" cy="0" r="14" fill="var(--emerald)" />
      </g>
      <g data-depth="3">
        <circle id="${uid}-o0" cx="110" cy="170" r="10" fill="url(#${uid}-grad-coral)" />
        <circle id="${uid}-o1" cx="450" cy="360" r="10" fill="url(#${uid}-grad-coral)" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const core = el.querySelector(`#${uid}-core`);
  const o0 = el.querySelector(`#${uid}-o0`);
  const o1 = el.querySelector(`#${uid}-o1`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.4 });
  tl.to(core, { scale: 1.18, transformOrigin: '0 0', duration: 0.9, yoyo: true, repeat: 1, ease: 'sine.inOut' })
    .fromTo(o0, { x: 0, y: 0 }, { x: 46, y: 26, duration: 0.7, yoyo: true, repeat: 1, ease: 'power2.inOut' }, 0)
    .fromTo(o1, { x: 0, y: 0 }, { x: -46, y: -26, duration: 0.7, yoyo: true, repeat: 1, ease: 'power2.inOut' }, 0.3);

  return bindSceneTimeline(el, tl, reduced);
}
