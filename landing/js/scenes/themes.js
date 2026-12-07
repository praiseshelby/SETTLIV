import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Themes scene: split light/dark chamfered plates sliding across a Ledger Step seam
export function mount(el, { reduced = false } = {}) {
  const uid = `thm-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Light and dark theme plates" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <polygon id="${uid}-dark" points="86,88 274,88 274,308 86,308" fill="var(--surface-1)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      <rect x="114" y="128" width="110" height="12" rx="1" fill="var(--white)" opacity="0.7" />
      <rect x="114" y="156" width="84" height="10" rx="1" fill="var(--emerald)" />

      <polygon id="${uid}-light" points="286,88 456,88 474,106 474,308 286,308" fill="var(--paper)" stroke="var(--hairline-paper)" stroke-width="1.5" />
      <rect x="314" y="128" width="110" height="12" rx="1" fill="var(--ink-paper)" opacity="0.8" />
      <rect x="314" y="156" width="84" height="10" rx="1" fill="var(--coral)" />

      <polygon id="${uid}-seam" points="278,72 282,72 282,324 278,324" fill="var(--emerald)" />
    </svg>
  `;
  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);
  const dark = el.querySelector(`#${uid}-dark`);
  const light = el.querySelector(`#${uid}-light`);
  const tl = gsap.timeline({ repeat: -1, yoyo: true, repeatDelay: 0.6 });
  tl.to(dark, { x: -10, duration: 1.6, ease: 'power2.inOut' })
    .to(light, { x: 10, duration: 1.6, ease: 'power2.inOut' }, 0);
  return bindSceneTimeline(el, tl, reduced);
}
