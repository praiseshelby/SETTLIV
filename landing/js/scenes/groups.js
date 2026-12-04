import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 6: GROUPS (ink-700 field)
// Dashed empty ring slots + orbiting 8-char code tile, link glyph, @ glyph -> faceless discs snap into slots with tick rings.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-groups';
  const slots = [
    [280, 126],
    [418, 226],
    [366, 390],
    [194, 390],
    [142, 226],
  ];

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Group invite code, link, and username bringing members into one ring">
      ${createSceneDefs(uid)}
      <g data-depth="1">
        <circle cx="280" cy="272" r="148" fill="none" stroke="var(--white)" stroke-opacity="0.22" stroke-width="1.5" stroke-dasharray="6 8" />
        ${slots
          .map(
            ([cx, cy]) =>
              `<circle cx="${cx}" cy="${cy}" r="28" fill="none" stroke="var(--white)" stroke-opacity="0.32" stroke-width="1.5" stroke-dasharray="4 5" />`,
          )
          .join('')}
      </g>

      <!-- Centre masked 8-char code tile + link & @ tokens -->
      <g data-depth="2" class="scene-tilt" transform="translate(280 272)">
        <rect x="-74" y="-26" width="148" height="52" rx="12" fill="url(#${uid}-grad-emerald)" />
        <rect x="-46" y="-5" width="92" height="10" rx="5" fill="var(--ink-900)" opacity="0.72" />
      </g>

      <!-- Flying faceless avatar discs + tick rings -->
      <g data-depth="3">
        ${slots
          .map(
            ([cx, cy], i) => `
          <g id="${uid}-m${i}" transform="translate(${cx} ${cy})">
            <circle cx="0" cy="0" r="26" fill="url(#${uid}-grad-${i % 2 === 0 ? 'card' : 'coral'})" />
            <circle cx="0" cy="0" r="26" fill="none" stroke="var(--white)" stroke-opacity="0.4" stroke-width="1.2" />
            <circle id="${uid}-t${i}" cx="0" cy="0" r="34" fill="none" stroke="var(--emerald)" stroke-width="2" opacity="0" />
          </g>
        `,
          )
          .join('')}
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const members = slots.map((_, i) => el.querySelector(`#${uid}-m${i}`));
  const ticks = slots.map((_, i) => el.querySelector(`#${uid}-t${i}`));

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });
  tl.fromTo(
    members,
    { scale: 0.72, opacity: 0.35 },
    {
      scale: 1,
      opacity: 1,
      stagger: 0.12,
      duration: 0.55,
      ease: 'power3.out',
    },
  )
    .to(
      ticks,
      {
        opacity: 1,
        scale: 1.08,
        stagger: 0.1,
        duration: 0.45,
        ease: 'power3.out',
      },
      '-=0.25',
    )
    .to({}, { duration: 1.4 });

  return bindSceneTimeline(el, tl, reduced);
}
