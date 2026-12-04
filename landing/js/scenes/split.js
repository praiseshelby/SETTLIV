import { bindSceneTimeline, createSceneDefs } from './shared.js';

// Scene 1: SPLIT (emerald field)
// Receipt drops in tilted -> 4 cut lines scan -> separates into 4 slices -> arcs to 4 faceless discs -> tick rings.
export function mount(el, { reduced = false } = {}) {
  const uid = 'sc-split';
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 560" role="img" aria-label="Receipt splitting into four equal shares">
      ${createSceneDefs(uid)}
      <g data-depth="1" opacity="0.22">
        <circle cx="280" cy="250" r="190" fill="none" stroke="var(--ink-900)" stroke-width="1" stroke-dasharray="4 8" />
      </g>

      <g data-depth="2" class="scene-tilt" transform="translate(280 210)">
        <g id="${uid}-receipt">
          <!-- 4 slices that separate horizontally -->
          <g id="${uid}-s0">
            <rect x="-124" y="-110" width="58" height="196" rx="12" fill="url(#${uid}-grad-card)" />
            <line x1="-116" y1="-109" x2="-74" y2="-109" stroke="var(--white)" stroke-opacity="0.45" stroke-width="1.5" />
            <rect x="-112" y="-76" width="34" height="8" rx="4" fill="var(--ink-900)" opacity="0.18" />
            <rect x="-112" y="-48" width="28" height="8" rx="4" fill="var(--ink-900)" opacity="0.14" />
            <rect x="-112" y="38" width="34" height="14" rx="4" fill="var(--emerald-deep)" opacity="0.85" />
          </g>
          <g id="${uid}-s1">
            <rect x="-60" y="-110" width="58" height="196" rx="12" fill="url(#${uid}-grad-card)" />
            <line x1="-52" y1="-109" x2="-10" y2="-109" stroke="var(--white)" stroke-opacity="0.45" stroke-width="1.5" />
            <rect x="-48" y="-76" width="34" height="8" rx="4" fill="var(--ink-900)" opacity="0.18" />
            <rect x="-48" y="-48" width="26" height="8" rx="4" fill="var(--ink-900)" opacity="0.14" />
            <rect x="-48" y="38" width="34" height="14" rx="4" fill="var(--emerald-deep)" opacity="0.85" />
          </g>
          <g id="${uid}-s2">
            <rect x="4" y="-110" width="58" height="196" rx="12" fill="url(#${uid}-grad-card)" />
            <line x1="12" y1="-109" x2="54" y2="-109" stroke="var(--white)" stroke-opacity="0.45" stroke-width="1.5" />
            <rect x="16" y="-76" width="34" height="8" rx="4" fill="var(--ink-900)" opacity="0.18" />
            <rect x="16" y="-48" width="30" height="8" rx="4" fill="var(--ink-900)" opacity="0.14" />
            <rect x="16" y="38" width="34" height="14" rx="4" fill="var(--emerald-deep)" opacity="0.85" />
          </g>
          <g id="${uid}-s3">
            <rect x="68" y="-110" width="58" height="196" rx="12" fill="url(#${uid}-grad-card)" />
            <line x1="76" y1="-109" x2="118" y2="-109" stroke="var(--white)" stroke-opacity="0.45" stroke-width="1.5" />
            <rect x="80" y="-76" width="34" height="8" rx="4" fill="var(--ink-900)" opacity="0.18" />
            <rect x="80" y="-48" width="24" height="8" rx="4" fill="var(--ink-900)" opacity="0.14" />
            <rect x="80" y="38" width="34" height="14" rx="4" fill="var(--emerald-deep)" opacity="0.85" />
          </g>
        </g>

        <!-- Vertical cut scan lines -->
        <g id="${uid}-cuts" stroke="var(--ink-900)" stroke-width="2" stroke-dasharray="6 6" opacity="0">
          <line x1="-63" y1="-124" x2="-63" y2="100" />
          <line x1="1" y1="-124" x2="1" y2="100" />
          <line x1="65" y1="-124" x2="65" y2="100" />
        </g>
      </g>

      <!-- 4 faceless avatar discs + tick rings -->
      <g data-depth="3" id="${uid}-discs">
        ${[130, 230, 330, 430]
          .map(
            (cx, i) => `
          <g transform="translate(${cx} 436)">
            <circle cx="0" cy="0" r="28" fill="url(#${uid}-grad-dark)" />
            <circle cx="0" cy="0" r="28" fill="none" stroke="var(--white)" stroke-opacity="0.35" stroke-width="1" />
            <circle id="${uid}-ring-${i}" cx="0" cy="0" r="36" fill="none" stroke="var(--ink-900)" stroke-width="2.5" opacity="0" />
          </g>
        `,
          )
          .join('')}
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.7 });

  const s = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-s${i}`));
  const cuts = el.querySelector(`#${uid}-cuts`);
  const rings = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-ring-${i}`));
  const receipt = el.querySelector(`#${uid}-receipt`);

  tl.fromTo(receipt, { y: -18 }, { y: 0, duration: 0.6, ease: 'power3.out' })
    .to(cuts, { opacity: 0.75, duration: 0.35, ease: 'power2.out' })
    .to(s[0], { x: -24, y: 6, duration: 0.55, ease: 'power3.out' }, 'split')
    .to(s[1], { x: -8, y: -4, duration: 0.55, ease: 'power3.out' }, 'split')
    .to(s[2], { x: 8, y: 4, duration: 0.55, ease: 'power3.out' }, 'split')
    .to(s[3], { x: 24, y: -6, duration: 0.55, ease: 'power3.out' }, 'split')
    .to(cuts, { opacity: 0, duration: 0.25 }, 'split+=0.2')
    .to(
      s,
      {
        y: 68,
        scale: 0.86,
        stagger: 0.08,
        duration: 0.65,
        ease: 'power3.inOut',
      },
      '+=0.2',
    )
    .to(
      rings,
      {
        opacity: 1,
        scale: 1.08,
        stagger: 0.08,
        duration: 0.45,
        ease: 'power3.out',
      },
      '-=0.25',
    )
    .to(receipt, { y: 4, duration: 1.1, ease: 'sine.inOut' });

  return bindSceneTimeline(el, tl, reduced);
}
