import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Privacy scene: chamfered vault plates with rectangular lock bar and emerald boundary rule
export function mount(el, { reduced = false } = {}) {
  const uid = `prv-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Row-level security boundary and local demo vault" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <polygon points="116,74 426,74 444,92 444,326 116,326" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      <polygon id="${uid}-gate" points="168,126 376,126 392,142 392,274 168,274" fill="var(--surface-2)" stroke="var(--emerald)" stroke-width="1.5" />
      <rect x="256" y="168" width="48" height="40" rx="2" fill="none" stroke="var(--emerald)" stroke-width="1.5" />
      <rect x="266" y="148" width="28" height="20" rx="2" fill="none" stroke="var(--white)" stroke-opacity="0.7" stroke-width="1.5" />
      <rect id="${uid}-bar" x="276" y="182" width="8" height="14" rx="1" fill="var(--emerald)" />
    </svg>
  `;
  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);
  const bar = el.querySelector(`#${uid}-bar`);
  const tl = gsap.timeline({ repeat: -1, yoyo: true, repeatDelay: 0.7 });
  tl.fromTo(bar, { scaleY: 0.5, transformOrigin: 'center' }, { scaleY: 1.15, duration: 1.4, ease: 'power2.inOut' });
  return bindSceneTimeline(el, tl, reduced);
}
