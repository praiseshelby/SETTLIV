import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 8: THEMES (paper field)
// Circle wiping between light (paper) and dark (ink-900) with a rotating highlight.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-themes';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Light and dark theme disc rotating cleanly">
      ${createSceneDefs(uid)}
      <g data-depth="1" opacity="0.22">
        <circle cx="280" cy="270" r="176" fill="none" stroke="var(--ink-900)" stroke-width="1.5" stroke-dasharray="5 8" />
      </g>
      <g data-depth="2" class="scene-tilt" transform="translate(280 270)">
        <circle cx="0" cy="0" r="126" fill="url(#${uid}-grad-card)" stroke="var(--ink-900)" stroke-opacity="0.16" stroke-width="1.5" />
        <path id="${uid}-half" d="M 0 -126 A 126 126 0 0 1 0 126 Z" fill="url(#${uid}-grad-dark)" />
        <circle cx="0" cy="0" r="126" fill="none" stroke="var(--white)" stroke-opacity="0.4" stroke-width="1.5" />
      </g>
      <g data-depth="3" id="${uid}-ring" transform="translate(280 270)">
        <circle cx="0" cy="-126" r="10" fill="var(--emerald)" stroke="var(--ink-900)" stroke-width="2" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const half = el.querySelector(`#${uid}-half`);
  const ring = el.querySelector(`#${uid}-ring`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.6 });
  tl.to(half, { rotation: 180, transformOrigin: '0 0', duration: 1.6, ease: 'power3.inOut' })
    .to(ring, { rotation: 180, transformOrigin: '0 0', duration: 1.6, ease: 'power3.inOut' }, '<')
    .to(half, { rotation: 360, transformOrigin: '0 0', duration: 1.6, ease: 'power3.inOut' }, '+=0.6')
    .to(ring, { rotation: 360, transformOrigin: '0 0', duration: 1.6, ease: 'power3.inOut' }, '<');

  return bindSceneTimeline(el, tl, reduced);
}
