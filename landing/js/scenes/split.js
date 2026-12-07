import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 1: Split — glass bill slab fractures along vertical cuts, morphs widths (equal -> share -> exact), slides into lanes
export function mount(el, { reduced = false } = {}) {
  const uid = `split-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Bill slab splitting into equal, share, and exact lanes" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Back depth plane -->
      <polygon points="78,72 470,72 486,88 486,210 78,210" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" opacity="0.45" />

      <!-- Fracturing bill slab (4 segments) -->
      <g id="${uid}-slab">
        <polygon id="${uid}-s0" points="92,90 184,90 184,186 92,186" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-s0b" x="104" y="158" width="68" height="8" rx="1" fill="var(--emerald)" />

        <polygon id="${uid}-s1" points="186,90 278,90 278,186 186,186" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-s1b" x="198" y="158" width="68" height="8" rx="1" fill="var(--white)" opacity="0.55" />

        <polygon id="${uid}-s2" points="280,90 372,90 372,186 280,186" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-s2b" x="292" y="158" width="68" height="8" rx="1" fill="var(--coral)" />

        <polygon id="${uid}-s3" points="374,90 456,90 468,102 468,186 374,186" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-s3b" x="386" y="158" width="68" height="8" rx="1" fill="var(--emerald)" />
      </g>

      <!-- Vertical cut hairlines -->
      <g id="${uid}-cuts" stroke="var(--emerald)" stroke-width="1.5" stroke-dasharray="4 4" opacity="0">
        <line x1="185" y1="82" x2="185" y2="196" />
        <line x1="279" y1="82" x2="279" y2="196" />
        <line x1="373" y1="82" x2="373" y2="196" />
      </g>

      <!-- 4 target lanes below -->
      <g id="${uid}-lanes">
        <rect x="92" y="232" width="376" height="22" rx="2" fill="url(#${uid}-glass)" stroke="var(--hairline-dark)" stroke-width="1.5" />
        <rect id="${uid}-l0" x="96" y="237" width="90" height="12" rx="1" fill="url(#${uid}-emerald)" opacity="0.25" />

        <rect x="92" y="262" width="376" height="22" rx="2" fill="url(#${uid}-glass)" stroke="var(--hairline-dark)" stroke-width="1.5" />
        <rect id="${uid}-l1" x="96" y="267" width="90" height="12" rx="1" fill="var(--white)" opacity="0.22" />

        <rect x="92" y="292" width="376" height="22" rx="2" fill="url(#${uid}-glass)" stroke="var(--hairline-dark)" stroke-width="1.5" />
        <rect id="${uid}-l2" x="96" y="297" width="90" height="12" rx="1" fill="url(#${uid}-coral)" opacity="0.25" />

        <rect x="92" y="322" width="376" height="22" rx="2" fill="url(#${uid}-glass)" stroke="var(--hairline-dark)" stroke-width="1.5" />
        <rect id="${uid}-l3" x="96" y="327" width="90" height="12" rx="1" fill="url(#${uid}-emerald)" opacity="0.25" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.6 });
  const cuts = el.querySelector(`#${uid}-cuts`);
  const segs = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-s${i}`));
  const lanes = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-l${i}`));

  // Equal split fracture
  tl.fromTo(cuts, { opacity: 0 }, { opacity: 0.9, duration: 0.5, ease: 'power2.out' })
    .to(segs[0], { x: -10, duration: 0.5, ease: 'power3.out' }, 0.3)
    .to(segs[1], { x: -3, duration: 0.5, ease: 'power3.out' }, 0.3)
    .to(segs[2], { x: 4, duration: 0.5, ease: 'power3.out' }, 0.3)
    .to(segs[3], { x: 11, duration: 0.5, ease: 'power3.out' }, 0.3)
    .to(lanes, { opacity: 0.9, scaleX: 1, transformOrigin: 'left center', stagger: 0.08, duration: 0.45 }, 0.7)
    // Morph to share split (2:1:1:2)
    .to(segs[0], { scaleX: 1.24, transformOrigin: 'left center', duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(segs[1], { x: 14, scaleX: 0.74, transformOrigin: 'left center', duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(segs[2], { x: -6, scaleX: 0.74, transformOrigin: 'left center', duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(segs[3], { x: -12, scaleX: 1.24, transformOrigin: 'right center', duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(lanes[0], { scaleX: 1.65, duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(lanes[1], { scaleX: 0.72, duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(lanes[2], { scaleX: 0.72, duration: 0.7, ease: 'power2.inOut' }, 1.9)
    .to(lanes[3], { scaleX: 1.65, duration: 0.7, ease: 'power2.inOut' }, 1.9)
    // Morph to exact split
    .to(segs[0], { scaleX: 0.85, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(segs[1], { x: -12, scaleX: 1.35, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(segs[2], { x: 16, scaleX: 1.1, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(segs[3], { x: 14, scaleX: 0.7, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(lanes[0], { scaleX: 0.9, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(lanes[1], { scaleX: 1.9, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(lanes[2], { scaleX: 1.35, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    .to(lanes[3], { scaleX: 0.65, duration: 0.7, ease: 'power2.inOut' }, 3.4)
    // Settle back
    .to(segs, { x: 0, scaleX: 1, duration: 0.7, ease: 'power3.inOut' }, 5.2)
    .to(lanes, { scaleX: 1, opacity: 0.25, duration: 0.6, ease: 'power2.inOut' }, 5.2)
    .to(cuts, { opacity: 0, duration: 0.4 }, 5.3);

  return bindSceneTimeline(el, tl, reduced);
}
