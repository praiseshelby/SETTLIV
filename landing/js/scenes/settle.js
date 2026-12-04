import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 2: SETTLE (ink-800 field)
// 5 faceless avatar discs in pentagon + 7 criss-crossing arrows -> net down to 2 clean arrows + tick ring.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-settle';
  const nodes = [
    [280, 120],
    [426, 224],
    [372, 396],
    [188, 396],
    [134, 224],
  ];

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Five group balances netting into two direct transfers">
      ${createSceneDefs(uid)}
      <g data-depth="1" opacity="0.22">
        <circle cx="280" cy="272" r="158" fill="none" stroke="var(--white)" stroke-width="1" stroke-dasharray="4 8" />
      </g>

      <!-- Tangled arrows (fade out during net) -->
      <g data-depth="2" id="${uid}-tangle" fill="none" stroke-linecap="round">
        <path d="M280 120 L372 396" stroke="var(--coral)" stroke-width="2.5" opacity="0.7" />
        <path d="M426 224 L188 396" stroke="var(--coral)" stroke-width="2" opacity="0.65" />
        <path d="M134 224 L426 224" stroke="var(--emerald)" stroke-width="2.5" opacity="0.7" />
        <path d="M188 396 L280 120" stroke="var(--coral)" stroke-width="2" opacity="0.6" />
        <path d="M372 396 L134 224" stroke="var(--emerald)" stroke-width="2" opacity="0.6" />
      </g>

      <!-- Netted direct arrows (remain crisp) -->
      <g data-depth="2" id="${uid}-net" fill="none" stroke-linecap="round">
        <path id="${uid}-a1" d="M188 396 Q230 245 280 120" stroke="var(--emerald)" stroke-width="4.5" />
        <path id="${uid}-a2" d="M426 224 Q355 155 280 120" stroke="var(--emerald)" stroke-width="4.5" />
      </g>

      <!-- 5 faceless discs -->
      <g data-depth="3">
        ${nodes
          .map(
            ([cx, cy], i) => `
          <g transform="translate(${cx} ${cy})">
            <circle cx="0" cy="0" r="${i === 0 ? 32 : 26}" fill="url(#${uid}-grad-${i === 0 ? 'emerald' : 'card'})" />
            <circle cx="0" cy="0" r="${i === 0 ? 32 : 26}" fill="none" stroke="var(--white)" stroke-opacity="0.4" stroke-width="1.2" />
          </g>
        `,
          )
          .join('')}
      </g>

      <circle id="${uid}-pulse" cx="280" cy="120" r="42" fill="none" stroke="var(--emerald)" stroke-width="2.5" opacity="0" />
    </svg>
  `;

  const gsap = window.gsap;
  const tangle = el.querySelectorAll(`#${uid}-tangle path`);
  const net = el.querySelectorAll(`#${uid}-net path`);
  const pulse = el.querySelector(`#${uid}-pulse`);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.8 });
  tl.fromTo(tangle, { opacity: 0.2 }, { opacity: 0.75, duration: 0.5, stagger: 0.06, ease: 'power2.out' })
    .to(tangle, { opacity: 0.12, duration: 0.8, stagger: 0.05, ease: 'power3.inOut' }, '+=0.5')
    .fromTo(
      net,
      { opacity: 0.25, strokeDasharray: '260', strokeDashoffset: 260 },
      { opacity: 1, strokeDashoffset: 0, duration: 0.9, stagger: 0.14, ease: 'power3.out' },
      '-=0.4',
    )
    .fromTo(
      pulse,
      { scale: 0.85, opacity: 0.9, transformOrigin: '280px 120px' },
      { scale: 1.35, opacity: 0, duration: 0.9, ease: 'power3.out' },
    )
    .to({}, { duration: 1.1 });

  return bindSceneTimeline(el, tl, reduced);
}
