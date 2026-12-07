import { createSceneDefs, bindSceneTimeline } from './shared.js';

// Scene 1: Split — perforated bill slab with sheen fractures along light seams into 4 extruded shares & progress lanes
export function mount(el, { reduced = false } = {}) {
  const uid = `split-${Math.random().toString(36).slice(2, 7)}`;
  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" role="img" aria-label="Bill slab fracturing into equal, share, and exact lanes" style="pointer-events:none">
      ${createSceneDefs(uid)}
      <!-- Back depth plane + contact shadow -->
      <g data-plane="back">
        <rect x="68" y="346" width="424" height="14" fill="url(#${uid}-shadow)" />
        <polygon points="68,46 476,46 492,62 492,202 68,202" fill="url(#${uid}-depth)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
      </g>

      <!-- Mid layer: 4 extruded shares with perforated tear edge -->
      <g data-plane="mid" id="${uid}-slab">
        <g id="${uid}-s0">
          <polygon points="82,68 176,68 176,176 82,176" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
          <rect x="82" y="176" width="94" height="4" fill="var(--scene-emerald)" opacity="0.55" />
          <rect x="94" y="146" width="70" height="8" rx="1" fill="var(--scene-emerald)" />
        </g>
        <g id="${uid}-s1">
          <polygon points="180,68 274,68 274,176 180,176" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
          <rect x="180" y="176" width="94" height="4" fill="var(--scene-ink)" opacity="0.3" />
          <rect x="192" y="146" width="70" height="8" rx="1" fill="var(--scene-ink)" opacity="0.7" />
        </g>
        <g id="${uid}-s2">
          <polygon points="278,68 372,68 372,176 278,176" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
          <rect x="278" y="176" width="94" height="4" fill="var(--scene-coral)" opacity="0.55" />
          <rect x="290" y="146" width="70" height="8" rx="1" fill="var(--scene-coral)" />
        </g>
        <g id="${uid}-s3">
          <polygon points="376,68 462,68 478,84 478,176 376,176" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
          <rect x="376" y="176" width="102" height="4" fill="var(--scene-emerald)" opacity="0.55" />
          <rect x="388" y="146" width="76" height="8" rx="1" fill="var(--scene-emerald)" />
        </g>
      </g>

      <!-- Light seams & front progress lanes -->
      <g data-plane="front">
        <g id="${uid}-cuts" stroke="var(--scene-emerald)" stroke-width="1.5" stroke-dasharray="4 4" opacity="0">
          <line x1="178" y1="58" x2="178" y2="188" />
          <line x1="276" y1="58" x2="276" y2="188" />
          <line x1="374" y1="58" x2="374" y2="188" />
        </g>
        <rect x="82" y="214" width="396" height="24" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-l0" x="88" y="220" width="94" height="12" rx="1" fill="url(#${uid}-emerald)" opacity="0.35" />

        <rect x="82" y="248" width="396" height="24" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-l1" x="88" y="254" width="94" height="12" rx="1" fill="var(--scene-ink)" opacity="0.35" />

        <rect x="82" y="282" width="396" height="24" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-l2" x="88" y="288" width="94" height="12" rx="1" fill="url(#${uid}-coral)" opacity="0.35" />

        <rect x="82" y="316" width="396" height="24" rx="2" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
        <rect id="${uid}-l3" x="88" y="322" width="94" height="12" rx="1" fill="url(#${uid}-emerald)" opacity="0.35" />
      </g>
    </svg>
  `;

  const gsap = window.gsap;
  if (!gsap) return bindSceneTimeline(el, null, reduced);

  const cuts = el.querySelector(`#${uid}-cuts`);
  const segs = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-s${i}`));
  const lanes = [0, 1, 2, 3].map((i) => el.querySelector(`#${uid}-l${i}`));

  const tl = gsap.timeline({ repeat: -1, repeatDelay: 0.6 });
  tl.fromTo(cuts, { opacity: 0 }, { opacity: 0.95, duration: 0.45, ease: 'power2.out' })
    .to(segs[0], { x: -8, duration: 0.5, ease: 'back.out(1.2)' }, 0.3)
    .to(segs[1], { x: -3, duration: 0.5, ease: 'back.out(1.2)' }, 0.3)
    .to(segs[2], { x: 3, duration: 0.5, ease: 'back.out(1.2)' }, 0.3)
    .to(segs[3], { x: 8, duration: 0.5, ease: 'back.out(1.2)' }, 0.3)
    .to(lanes, { opacity: 0.95, scaleX: 1.3, transformOrigin: 'left center', stagger: 0.08, duration: 0.45 }, 0.7)
    // Morph to share split (2:1:1:2)
    .to(segs[0], { scaleX: 1.22, transformOrigin: 'left center', duration: 0.65, ease: 'power2.inOut' }, 1.8)
    .to(segs[1], { x: 14, scaleX: 0.76, transformOrigin: 'left center', duration: 0.65, ease: 'power2.inOut' }, 1.8)
    .to(segs[2], { x: -6, scaleX: 0.76, transformOrigin: 'left center', duration: 0.65, ease: 'power2.inOut' }, 1.8)
    .to(segs[3], { x: -8, scaleX: 1.22, transformOrigin: 'right center', duration: 0.65, ease: 'power2.inOut' }, 1.8)
    .to(lanes[0], { scaleX: 2.0, duration: 0.65 }, 1.8)
    .to(lanes[1], { scaleX: 0.9, duration: 0.65 }, 1.8)
    .to(lanes[2], { scaleX: 0.9, duration: 0.65 }, 1.8)
    .to(lanes[3], { scaleX: 2.0, duration: 0.65 }, 1.8)
    // Morph to exact split
    .to(segs[0], { scaleX: 0.88, duration: 0.65 }, 3.2)
    .to(segs[1], { x: -10, scaleX: 1.3, duration: 0.65 }, 3.2)
    .to(segs[2], { x: 14, scaleX: 1.08, duration: 0.65 }, 3.2)
    .to(segs[3], { x: 8, scaleX: 0.74, duration: 0.65 }, 3.2)
    .to(lanes[0], { scaleX: 1.1, duration: 0.65 }, 3.2)
    .to(lanes[1], { scaleX: 2.3, duration: 0.65 }, 3.2)
    .to(lanes[2], { scaleX: 1.6, duration: 0.65 }, 3.2)
    .to(lanes[3], { scaleX: 0.8, duration: 0.65 }, 3.2)
    // Settle back
    .to(segs, { x: 0, scaleX: 1, duration: 0.7, ease: 'power3.inOut' }, 4.9)
    .to(lanes, { scaleX: 1, opacity: 0.35, duration: 0.6 }, 4.9)
    .to(cuts, { opacity: 0, duration: 0.4 }, 5.0);

  return bindSceneTimeline(el, tl, reduced);
}
