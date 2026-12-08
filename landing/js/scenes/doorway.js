import { createSceneDefs, bindSceneTimeline } from './shared.js';

let uidSeq = 0;

/**
 * Doorway ("Look around first") scene:
 * 4-layer chamfered slab with back ruled wall, lit 6-row ledger with
 * emerald/coral extruded modules, linear-gradient trapezoid floor spill,
 * and twin chamfered sliding door panels. 8s loop.
 */
export function mountDoorwayScene(el, { reduced = false } = {}) {
  const uid = `dw-${++uidSeq}`;
  const rows = [
    { y: 120, w: 124, accent: 'emerald', aw: 46 },
    { y: 148, w: 102, accent: 'coral', aw: 38 },
    { y: 176, w: 136, accent: 'emerald', aw: 52 },
    { y: 204, w: 92, accent: 'coral', aw: 34 },
    { y: 232, w: 118, accent: 'emerald', aw: 44 },
    { y: 260, w: 84, accent: 'muted', aw: 30 },
  ];

  el.innerHTML = `
    <svg class="scene-svg" viewBox="0 0 560 400" aria-hidden="true">
      ${createSceneDefs(uid)}
      <defs>
        <clipPath id="${uid}-frame-clip">
          <polygon points="48,28 494,28 512,46 512,372 48,372" />
        </clipPath>
        <linearGradient id="${uid}-spill" x1="0.5" y1="0" x2="0.5" y2="1">
          <stop offset="0%" stop-color="var(--scene-emerald)" stop-opacity="0.30" />
          <stop offset="55%" stop-color="var(--scene-emerald)" stop-opacity="0.10" />
          <stop offset="100%" stop-color="var(--scene-emerald)" stop-opacity="0" />
        </linearGradient>
        <linearGradient id="${uid}-shaft" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="var(--scene-ink)" stop-opacity="0.16" />
          <stop offset="100%" stop-color="var(--scene-emerald)" stop-opacity="0.06" />
        </linearGradient>
        <linearGradient id="${uid}-door-l" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stop-color="#2A3144" />
          <stop offset="100%" stop-color="#191E2B" />
        </linearGradient>
        <linearGradient id="${uid}-door-r" x1="1" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="#2A3144" />
          <stop offset="100%" stop-color="#191E2B" />
        </linearGradient>
      </defs>

      <!-- Contact shadow -->
      <polygon points="62,376 504,376 496,388 54,388" fill="url(#${uid}-shadow)" />

      <!-- Outer chamfered slab -->
      <polygon points="48,28 494,28 512,46 512,372 48,372" fill="#0E1119" stroke="url(#${uid}-edge)" stroke-width="1.5" />

      <g clip-path="url(#${uid}-frame-clip)">
        <!-- Layer 1: Back wall plane with faint perforated ruled lines -->
        <g data-plane="back">
          <rect x="48" y="28" width="464" height="278" fill="#121622" />
          <line x1="68" y1="76" x2="492" y2="76" stroke="var(--scene-edge)" stroke-width="1" stroke-dasharray="4 6" opacity="0.45" />
          <line x1="68" y1="128" x2="492" y2="128" stroke="var(--scene-edge)" stroke-width="1" stroke-dasharray="4 6" opacity="0.38" />
          <line x1="68" y1="180" x2="492" y2="180" stroke="var(--scene-edge)" stroke-width="1" stroke-dasharray="4 6" opacity="0.38" />
          <line x1="68" y1="232" x2="492" y2="232" stroke="var(--scene-edge)" stroke-width="1" stroke-dasharray="4 6" opacity="0.38" />
          <line x1="68" y1="284" x2="492" y2="284" stroke="var(--scene-edge)" stroke-width="1" stroke-dasharray="4 6" opacity="0.38" />
        </g>

        <!-- Layer 3: Floor plane with perspective trapezoid light spill (linear only) -->
        <g data-plane="floor">
          <polygon points="48,306 512,306 512,372 48,372" fill="#0B0D14" />
          <line x1="48" y1="306" x2="512" y2="306" stroke="var(--scene-edge)" stroke-width="1.5" opacity="0.65" />
          <polygon class="dw-spill" points="210,306 350,306 436,372 124,372" fill="url(#${uid}-spill)" style="transform-box:fill-box;transform-origin:center top;" />
        </g>

        <!-- Layer 2: Lit ledger in the room (6 skeleton rows + extruded 3px modules + tick) -->
        <g data-plane="mid">
          <rect class="dw-shaft" x="150" y="54" width="260" height="252" fill="url(#${uid}-shaft)" style="transform-box:fill-box;transform-origin:center;" />
          <polygon points="154,68 394,68 406,80 406,294 154,294" fill="url(#${uid}-glass)" stroke="url(#${uid}-edge)" stroke-width="1.5" />
          <rect x="172" y="84" width="96" height="8" rx="1" fill="var(--scene-ink)" opacity="0.88" />
          <rect x="330" y="84" width="54" height="8" rx="1" fill="url(#${uid}-emerald)" />
          <line x1="172" y1="104" x2="384" y2="104" stroke="var(--scene-edge)" stroke-width="1" opacity="0.6" />

          ${rows.map((r, idx) => {
            const fill = r.accent === 'emerald'
              ? `url(#${uid}-emerald)`
              : r.accent === 'coral'
                ? `url(#${uid}-coral)`
                : 'var(--scene-muted)';
            const edgeFill = r.accent === 'emerald'
              ? '#096A4C'
              : r.accent === 'coral'
                ? '#8E2517'
                : '#2C3242';
            return `
              <g class="dw-row" data-idx="${idx}" style="transform-box:fill-box;transform-origin:center;">
                <rect x="172" y="${r.y}" width="${r.w}" height="12" rx="2" fill="var(--scene-ink)" opacity="0.28" />
                <polygon points="${384 - r.aw},${r.y} 384,${r.y} 387,${r.y + 3} 387,${r.y + 15} 384,${r.y + 12} ${384 - r.aw + 3},${r.y + 15}" fill="${edgeFill}" />
                <rect x="${384 - r.aw}" y="${r.y}" width="${r.aw}" height="12" rx="2" fill="${fill}" />
              </g>
            `;
          }).join('')}

          <!-- Stroke-drawn tick mark settling on ledger -->
          <rect x="358" y="256" width="26" height="20" rx="2" fill="#0E1119" stroke="var(--scene-emerald)" stroke-width="1.5" />
          <polyline class="dw-tick" points="364,266 369,271 378,261" fill="none" stroke="var(--scene-emerald)" stroke-width="2" stroke-linecap="square" stroke-linejoin="miter" stroke-dasharray="28" stroke-dashoffset="28" />
        </g>

        <!-- Layer 4: Two chamfered door panels with extruded edges & specular line -->
        <g data-plane="front">
          <g class="dw-door-l" style="transform-box:fill-box;transform-origin:left center;">
            <polygon points="48,28 280,28 280,372 48,372" fill="url(#${uid}-door-l)" stroke="url(#${uid}-edge)" stroke-width="1.75" />
            <polygon points="276,28 280,28 280,372 276,372" fill="var(--scene-ink)" opacity="0.45" />
            <rect x="68" y="64" width="180" height="270" fill="none" stroke="var(--scene-edge)" stroke-width="1.2" opacity="0.48" />
            <line x1="262" y1="54" x2="262" y2="346" stroke="var(--scene-emerald)" stroke-width="2" opacity="0.82" />
            <line x1="68" y1="36" x2="256" y2="36" stroke="var(--scene-ink)" stroke-width="1.2" opacity="0.45" />
          </g>
          <g class="dw-door-r" style="transform-box:fill-box;transform-origin:right center;">
            <polygon points="280,28 494,28 512,46 512,372 280,372" fill="url(#${uid}-door-r)" stroke="url(#${uid}-edge)" stroke-width="1.75" />
            <polygon points="280,28 284,28 284,372 280,372" fill="var(--scene-ink)" opacity="0.45" />
            <rect x="312" y="64" width="180" height="270" fill="none" stroke="var(--scene-edge)" stroke-width="1.2" opacity="0.48" />
            <line x1="298" y1="54" x2="298" y2="346" stroke="var(--scene-coral)" stroke-width="2" opacity="0.82" />
          </g>
        </g>
      </g>
    </svg>
  `;

  if (!window.gsap) {
    return { play() {}, pause() {}, reset() {}, destroy() { el.innerHTML = ''; } };
  }

  const gsap = window.gsap;
  const doorL = el.querySelector('.dw-door-l');
  const doorR = el.querySelector('.dw-door-r');
  const shaft = el.querySelector('.dw-shaft');
  const spill = el.querySelector('.dw-spill');
  const rowEls = el.querySelectorAll('.dw-row');
  const tick = el.querySelector('.dw-tick');

  const tl = gsap.timeline({ repeat: -1, paused: true });
  tl.set(doorL, { xPercent: 0 })
    .set(doorR, { xPercent: 0 })
    .set(shaft, { scaleX: 0.08, opacity: 0 })
    .set(spill, { scaleX: 0.12, opacity: 0.1 })
    .set(rowEls, { y: 16, opacity: 0 })
    .set(tick, { strokeDashoffset: 28 })
    // 0.6s closed hold -> 0.9s slide apart 38% each
    .to(doorL, { xPercent: -38, duration: 0.9, ease: 'power2.out' }, 0.6)
    .to(doorR, { xPercent: 38, duration: 0.9, ease: 'power2.out' }, 0.6)
    .to(shaft, { scaleX: 1, opacity: 1, duration: 0.9, ease: 'power2.out' }, 0.6)
    .to(spill, { scaleX: 1, opacity: 1, duration: 0.9, ease: 'power2.out' }, 0.6)
    // Rows rise in sequence at 90ms stagger with 2% overshoot
    .to(rowEls, {
      y: 0,
      opacity: 1,
      duration: 0.45,
      stagger: 0.09,
      ease: 'back.out(1.4)',
    }, 1.35)
    // Hold open 1.6s, then stroke-drawn tick settles
    .to(tick, { strokeDashoffset: 0, duration: 0.55, ease: 'power2.out' }, 3.1)
    // Hold until 6.6s, then doors close to 8.0s
    .to([doorL, doorR], { xPercent: 0, duration: 0.95, ease: 'power2.inOut' }, 6.4)
    .to([shaft, spill], { scaleX: 0.1, opacity: 0, duration: 0.8, ease: 'power2.in' }, 6.5)
    .to({}, { duration: 0.5 });

  if (reduced) {
    tl.progress(0.58).pause();
  }

  return bindSceneTimeline(el, tl, reduced);
}
