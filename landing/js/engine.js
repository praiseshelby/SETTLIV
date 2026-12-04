import { COLORS } from './site-config.js';
import { createGovernor } from './governor.js';

const MAX_PARTICLES = 28000;
const targets = new Map();

export function registerTarget(name, fn) {
  targets.set(name, fn);
}

// Target 0: "cloud" — slowly rotating, noise-shaped spherical shell dense toward the right
registerTarget('cloud', (i, total, out) => {
  const u = ((i * 0.61803398875) % 1);
  const v = ((i * 0.38196601125 + (i % 97) / 97) % 1);
  const theta = u * Math.PI * 2;
  const phi = Math.acos(2 * v - 1);
  const r = 2.0 + Math.sin(theta * 3.0 + phi * 2.0) * 0.38 + ((i % 13) / 13 - 0.5) * 0.45;
  out.x = r * Math.sin(phi) * Math.cos(theta) + 1.35;
  out.y = r * Math.sin(phi) * Math.sin(theta) * 0.88;
  out.z = r * Math.cos(phi) * 0.85;
});

// Target 1: "rings" — three concentric tilted rings + small central cluster
registerTarget('rings', (i, total, out) => {
  if (i === 0) {
    out.set(-2.35, 0.0, 0.2);
    return;
  }
  if (i === 1) {
    out.set(2.35, 0.0, 0.2);
    return;
  }
  const clusterCutoff = Math.floor(total * 0.14);
  if (i < clusterCutoff) {
    const a = (i / clusterCutoff) * Math.PI * 2 * 7.0;
    const rad = Math.sqrt((i % 50) / 50) * 0.55;
    out.set(Math.cos(a) * rad + 0.9, Math.sin(a) * rad, ((i % 11) / 11 - 0.5) * 0.35);
    return;
  }
  const ringIdx = i % 3;
  const radii = [1.45, 2.05, 2.65];
  const tilts = [
    [0.52, 0.28],
    [-0.45, 0.58],
    [0.24, -0.52],
  ];
  const r = radii[ringIdx] + ((i % 7) - 3) * 0.018;
  const a = (i / total) * Math.PI * 2 * 19.0;
  const x0 = Math.cos(a) * r;
  const y0 = Math.sin(a) * r;
  const [tx, ty] = tilts[ringIdx];
  const y1 = y0 * Math.cos(tx);
  const z1 = y0 * Math.sin(tx);
  const x2 = x0 * Math.cos(ty) + z1 * Math.sin(ty);
  const z2 = -x0 * Math.sin(ty) + z1 * Math.cos(ty);
  out.set(x2 + 0.9, y1, z2);
});

const VERT = `
  attribute vec3 aTarget0;
  attribute vec3 aTarget1;
  attribute float aSeed;
  attribute float aRatio;
  attribute float aBaseSize;
  attribute float aLeader;

  uniform float uChapter;
  uniform float uTime;
  uniform float uChaos;
  uniform vec2 uPointer;
  uniform float uRepulseStrength;
  uniform float uDpr;
  uniform float uEntrance;
  uniform float uLeaderMix;

  varying float vRatio;
  varying float vScreenX;
  varying float vAlpha;
  varying float vLeader;

  void main() {
    float t = smoothstep(0.0, 1.0, clamp(uChapter, 0.0, 1.0));
    vec3 pos = mix(aTarget0, aTarget1, t);

    // Curl-like drift scaled by uChaos
    float phase = aSeed * 6.28318 + uTime * 0.45;
    vec3 curl = vec3(
      sin(phase + pos.y * 1.4),
      cos(phase * 1.13 + pos.x * 1.3),
      sin(phase * 0.77 + pos.z * 1.5)
    ) * (0.24 * uChaos);
    pos += curl;

    // Leader particles (0 = emerald, 1 = coral) glide to centre at ~80% Settle
    if (aLeader > 0.5) {
      vec3 centerTarget = vec3(0.9, 0.0, 0.35);
      pos = mix(pos, centerTarget, uLeaderMix);
    }

    // Pointer repulsion (radius ~0.9 world units)
    vec2 diff = pos.xy - uPointer;
    float dist = length(diff);
    if (dist < 0.9 && dist > 0.001 && uRepulseStrength > 0.001) {
      float push = (1.0 - smoothstep(0.0, 0.9, dist)) * 0.48 * uRepulseStrength;
      pos.xy += normalize(diff) * push;
    }

    // Entrance assemble from depth
    pos.z -= (1.0 - uEntrance) * 3.5;

    vec4 mvPos = modelViewMatrix * vec4(pos, 1.0);
    gl_Position = projectionMatrix * mvPos;

    float depthScale = clamp(7.2 / max(1.0, -mvPos.z), 0.5, 2.2);
    gl_PointSize = aBaseSize * uDpr * depthScale;

    vRatio = aRatio;
    vScreenX = gl_Position.x / max(0.001, gl_Position.w);
    vAlpha = (0.55 + 0.35 * fract(aSeed * 17.3)) * uEntrance;
    vLeader = aLeader;
  }
`;

const FRAG = `
  uniform vec3 uEmerald;
  uniform vec3 uCoral;
  uniform vec3 uWhite;
  uniform float uTextMask;

  varying float vRatio;
  varying float vScreenX;
  varying float vAlpha;
  varying float vLeader;

  void main() {
    vec2 c = gl_PointCoord - vec2(0.5);
    float d = length(c);
    if (d > 0.5) discard;

    float sprite = smoothstep(0.5, 0.06, d);
    vec3 col = mix(uEmerald, uCoral, clamp(vRatio, 0.0, 1.0));
    if (vRatio > 1.05) {
      col = uWhite;
    }

    // Fade particles over the left text column to ~35% so type stays readable
    float textFade = mix(1.0, 0.35, uTextMask * (1.0 - smoothstep(-0.35, 0.15, vScreenX)));
    float alpha = sprite * vAlpha * textFade;
    if (vLeader > 0.5) {
      alpha = sprite * 0.95;
    }

    gl_FragColor = vec4(col, alpha);
  }
`;

export async function initEngine() {
  const canvas = document.getElementById('poster-canvas');
  const fallbackDots = document.getElementById('poster-fallback-dots');
  if (!canvas) return null;

  let disposed = false;
  let rafId = 0;
  let renderer = null;
  let geo = null;
  let mat = null;
  let pulseGeo = null;
  let pulseMat = null;

  const activateFallback = () => {
    if (disposed) return;
    disposed = true;
    if (rafId) cancelAnimationFrame(rafId);
    canvas.remove();
    if (fallbackDots) fallbackDots.classList.add('is-active');
    if (renderer) renderer.dispose();
    if (geo) geo.dispose();
    if (mat) mat.dispose();
    if (pulseGeo) pulseGeo.dispose();
    if (pulseMat) pulseMat.dispose();
  };

  const governor = createGovernor({
    onTierChange: (newCount) => {
      if (geo) geo.setDrawRange(0, newCount);
    },
    onFallback: activateFallback,
  });

  if (governor.stopped) {
    return { setState: () => {}, triggerPulse: () => {}, dispose: () => {} };
  }

  try {
    const THREE = await import('three');
    if (disposed) return null;

    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    renderer = new THREE.WebGLRenderer({
      canvas,
      alpha: true,
      antialias: false,
      powerPreference: 'high-performance',
    });
    renderer.setPixelRatio(dpr);
    renderer.setSize(window.innerWidth, window.innerHeight, false);

    const scene = new THREE.Scene();
    const camera = new THREE.PerspectiveCamera(42, window.innerWidth / window.innerHeight, 0.1, 40);
    camera.position.set(0, 0, 7.2);

    const target0 = new Float32Array(MAX_PARTICLES * 3);
    const target1 = new Float32Array(MAX_PARTICLES * 3);
    const seeds = new Float32Array(MAX_PARTICLES);
    const ratios = new Float32Array(MAX_PARTICLES);
    const sizes = new Float32Array(MAX_PARTICLES);
    const leaders = new Float32Array(MAX_PARTICLES);

    const fn0 = targets.get('cloud');
    const fn1 = targets.get('rings');
    const tmp = new THREE.Vector3();

    for (let i = 0; i < MAX_PARTICLES; i++) {
      fn0(i, MAX_PARTICLES, tmp);
      target0[i * 3] = tmp.x;
      target0[i * 3 + 1] = tmp.y;
      target0[i * 3 + 2] = tmp.z;

      fn1(i, MAX_PARTICLES, tmp);
      target1[i * 3] = tmp.x;
      target1[i * 3 + 1] = tmp.y;
      target1[i * 3 + 2] = tmp.z;

      const s = ((i * 16807) % 2147483647) / 2147483647;
      seeds[i] = s;

      if (i === 0) {
        ratios[i] = 0.0;
        sizes[i] = 6.2;
        leaders[i] = 1.0;
      } else if (i === 1) {
        ratios[i] = 1.0;
        sizes[i] = 6.2;
        leaders[i] = 1.0;
      } else {
        ratios[i] = s > 0.95 ? 1.2 : (i % 2 === 0 ? s * 0.35 : 0.65 + s * 0.35);
        sizes[i] = 1.2 + s * 1.4;
        leaders[i] = 0.0;
      }
    }

    geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.BufferAttribute(target0, 3));
    geo.setAttribute('aTarget0', new THREE.BufferAttribute(target0, 3));
    geo.setAttribute('aTarget1', new THREE.BufferAttribute(target1, 3));
    geo.setAttribute('aSeed', new THREE.BufferAttribute(seeds, 1));
    geo.setAttribute('aRatio', new THREE.BufferAttribute(ratios, 1));
    geo.setAttribute('aBaseSize', new THREE.BufferAttribute(sizes, 1));
    geo.setAttribute('aLeader', new THREE.BufferAttribute(leaders, 1));
    geo.setDrawRange(0, governor.count);

    const uniforms = {
      uChapter: { value: 0.0 },
      uTime: { value: 0.0 },
      uChaos: { value: 1.0 },
      uPointer: { value: new THREE.Vector2(99, 99) },
      uRepulseStrength: { value: 1.0 },
      uDpr: { value: dpr },
      uEntrance: { value: governor.reducedMotion ? 1.0 : 0.0 },
      uLeaderMix: { value: 0.0 },
      uTextMask: { value: 1.0 },
      uEmerald: { value: new THREE.Color(COLORS.emerald) },
      uCoral: { value: new THREE.Color(COLORS.coral) },
      uWhite: { value: new THREE.Color(COLORS.white) },
    };

    mat = new THREE.ShaderMaterial({
      vertexShader: VERT,
      fragmentShader: FRAG,
      uniforms,
      transparent: true,
      depthWrite: false,
      blending: THREE.AdditiveBlending,
    });

    const points = new THREE.Points(geo, mat);
    scene.add(points);

    // Settle pulse ring
    pulseGeo = new THREE.RingGeometry(0.18, 0.22, 64);
    pulseMat = new THREE.MeshBasicMaterial({
      color: COLORS.emerald,
      transparent: true,
      opacity: 0,
      blending: THREE.AdditiveBlending,
      depthWrite: false,
      side: THREE.DoubleSide,
    });
    const pulseMesh = new THREE.Mesh(pulseGeo, pulseMat);
    pulseMesh.position.set(0.9, 0.0, 0.35);
    scene.add(pulseMesh);

    let pulseProgress = 1.0;
    const triggerPulse = () => {
      pulseProgress = 0.0;
    };

    const onResize = () => {
      if (!renderer) return;
      const nextDpr = Math.min(window.devicePixelRatio || 1, 2);
      renderer.setPixelRatio(nextDpr);
      uniforms.uDpr.value = nextDpr;
      renderer.setSize(window.innerWidth, window.innerHeight, false);
      camera.aspect = window.innerWidth / window.innerHeight;
      camera.updateProjectionMatrix();
    };
    window.addEventListener('resize', onResize, { passive: true });

    const onPointerMove = (e) => {
      const nx = (e.clientX / window.innerWidth) * 2 - 1;
      const ny = -(e.clientY / window.innerHeight) * 2 + 1;
      uniforms.uPointer.value.set(nx * 4.5, ny * 2.8);
    };
    window.addEventListener('pointermove', onPointerMove, { passive: true });

    canvas.classList.add('is-ready');

    if (governor.reducedMotion) {
      renderer.render(scene, camera);
      return { setState: () => {}, triggerPulse: () => {}, dispose: activateFallback };
    }

    const startTime = performance.now();
    const render = (now) => {
      if (disposed || !renderer) return;
      rafId = requestAnimationFrame(render);
      if (document.hidden) return;
      if (!governor.tick(now)) return;

      const elapsed = (now - startTime) * 0.001;
      uniforms.uTime.value = elapsed;
      uniforms.uEntrance.value = Math.min(1.0, elapsed / 1.6);

      // Slow cloud rotation in hero, calms when morphed to rings
      points.rotation.y = elapsed * 0.06 * (1.0 - uniforms.uChapter.value * 0.5);

      if (pulseProgress < 1.0) {
        pulseProgress = Math.min(1.0, pulseProgress + 0.022);
        const s = 1.0 + pulseProgress * 12.0;
        pulseMesh.scale.set(s, s, 1);
        pulseMat.opacity = (1.0 - pulseProgress) * 0.65;
      } else {
        pulseMat.opacity = 0;
      }

      renderer.render(scene, camera);
    };
    rafId = requestAnimationFrame(render);

    const cleanup = () => {
      window.removeEventListener('resize', onResize);
      window.removeEventListener('pointermove', onPointerMove);
      activateFallback();
    };
    window.addEventListener('pagehide', cleanup, { once: true });

    return {
      setState({ chapter, chaos, repulseStrength, leaderMix, textMask } = {}) {
        if (typeof chapter === 'number') uniforms.uChapter.value = chapter;
        if (typeof chaos === 'number') uniforms.uChaos.value = chaos;
        if (typeof repulseStrength === 'number') uniforms.uRepulseStrength.value = repulseStrength;
        if (typeof leaderMix === 'number') uniforms.uLeaderMix.value = leaderMix;
        if (typeof textMask === 'number') uniforms.uTextMask.value = textMask;
      },
      triggerPulse,
      dispose: cleanup,
    };
  } catch (err) {
    console.warn('[engine] WebGL unavailable, falling back to CSS:', err);
    activateFallback();
    return { setState: () => {}, triggerPulse: () => {}, dispose: () => {} };
  }
}
