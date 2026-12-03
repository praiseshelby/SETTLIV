import { COLORS, COPY } from './site-config.js';
import { createGovernor } from './governor.js';

// Optional .glb overrides (listed here if placed in /assets/3d/ to avoid 404 console spam)
const GLB_OVERRIDES = {};

function makeCanvasTexture(width, height, drawFn) {
  const c = document.createElement('canvas');
  c.width = width;
  c.height = height;
  const ctx = c.getContext('2d');
  drawFn(ctx, width, height);
  return c;
}

function drawCoinCanvas() {
  return makeCanvasTexture(256, 256, (ctx, w, h) => {
    ctx.fillStyle = COLORS.lime;
    ctx.fillRect(0, 0, w, h);
    ctx.strokeStyle = COLORS.ink;
    ctx.lineWidth = 10;
    ctx.beginPath();
    ctx.arc(w / 2, h / 2, 102, 0, Math.PI * 2);
    ctx.stroke();
    ctx.fillStyle = COLORS.ink;
    ctx.font = '800 116px "Bricolage Grotesque", sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText('\u20B9', w / 2, h / 2 + 6);
  });
}

function drawReceiptCanvas() {
  return makeCanvasTexture(256, 360, (ctx, w, h) => {
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, w, h);
    ctx.fillStyle = COLORS.ink;
    ctx.font = '800 22px "Plus Jakarta Sans", sans-serif';
    ctx.fillText('TAB #42', 24, 42);
    ctx.fillStyle = 'rgba(10,16,51,0.16)';
    for (let i = 0; i < 6; i++) {
      ctx.fillRect(24, 78 + i * 32, i % 2 === 0 ? 180 : 130, 10);
    }
    ctx.fillStyle = COLORS.azure;
    ctx.fillRect(24, 286, w - 48, 3);
    ctx.fillStyle = COLORS.ink;
    ctx.font = '800 28px "Bricolage Grotesque", sans-serif';
    ctx.fillText('\u20B92,480', 24, 330);
  });
}

function drawBubbleCanvas(text, bgColor, fgColor) {
  return makeCanvasTexture(320, 128, (ctx, w, h) => {
    ctx.fillStyle = bgColor;
    ctx.fillRect(0, 0, w, h);
    ctx.fillStyle = fgColor;
    ctx.font = '700 26px "Plus Jakarta Sans", sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(text, w / 2, h / 2);
  });
}

function drawUpiTileCanvas() {
  return makeCanvasTexture(256, 256, (ctx, w, h) => {
    ctx.fillStyle = '#FFFFFF';
    ctx.fillRect(0, 0, w, h);
    ctx.fillStyle = COLORS.ink;
    // Procedural QR-like matrix (not a real scannable QR)
    const cells = 9;
    const pad = 28;
    const size = (w - pad * 2) / cells;
    for (let r = 0; r < cells; r++) {
      for (let c = 0; c < cells; c++) {
        const corner =
          (r < 3 && c < 3) ||
          (r < 3 && c >= cells - 3) ||
          (r >= cells - 3 && c < 3);
        const hash = ((r * 7 + c * 13) % 5) < 3;
        if (corner || hash) {
          ctx.fillRect(pad + c * size + 1, pad + r * size + 1, size - 2, size - 2);
        }
      }
    }
    ctx.fillStyle = COLORS.mint;
    ctx.fillRect(w / 2 - 34, h / 2 - 18, 68, 36);
    ctx.fillStyle = COLORS.ink;
    ctx.font = '800 20px "Bricolage Grotesque", sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText('UPI', w / 2, h / 2 + 1);
  });
}

export function initRollingHeroWord() {
  const words = COPY.hero.h1Words;
  const roller = document.getElementById('hero-roller');
  if (!roller || words.length === 0) return;

  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  roller.innerHTML = words
    .map((w, i) => `<span class="hero__roller-word${i === 0 ? ' is-active' : ''}">${w}</span>`)
    .join('');

  if (reduced) return;

  const spans = Array.from(roller.querySelectorAll('.hero__roller-word'));
  let idx = 0;
  let timer = null;

  const step = () => {
    if (document.hidden) return;
    const prev = spans[idx];
    idx = (idx + 1) % spans.length;
    const next = spans[idx];
    prev.classList.remove('is-active');
    prev.classList.add('is-exit');
    next.classList.remove('is-exit');
    next.classList.add('is-active');
    setTimeout(() => prev.classList.remove('is-exit'), 500);
  };

  timer = window.setInterval(step, 2200);
  window.addEventListener('pagehide', () => window.clearInterval(timer), { once: true });
}

export function initHeroTypography() {
  if (!window.gsap || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  const h1 = document.querySelector('.hero__h1');
  if (!h1) return;
  window.gsap.fromTo(
    h1,
    { opacity: 0, y: 24, fontVariationSettings: '"wght" 800, "wdth" 75' },
    {
      opacity: 1,
      y: 0,
      fontVariationSettings: '"wght" 800, "wdth" 100',
      duration: 0.72,
      ease: 'power3.out',
    },
  );
}

export async function initHero3D() {
  const stage = document.getElementById('hero-stage');
  const canvas = document.getElementById('hero-canvas');
  const fallbackEl = document.getElementById('hero-dom-fallback');
  if (!stage || !canvas || !fallbackEl) return null;

  let disposed = false;
  let rafId = 0;
  let renderer = null;
  let pmrem = null;
  let settleTarget = 0;
  let settleValue = 0;
  const disposables = [];

  const showDomFallback = (reason) => {
    if (disposed) return;
    disposed = true;
    if (rafId) cancelAnimationFrame(rafId);
    canvas.classList.remove('is-ready');
    fallbackEl.classList.remove('is-hidden');
    if (renderer) {
      renderer.dispose();
      renderer = null;
    }
    if (pmrem) {
      pmrem.dispose();
      pmrem = null;
    }
    disposables.forEach((d) => d && typeof d.dispose === 'function' && d.dispose());
    disposables.length = 0;
    if (reason && window.location.search.includes('perf=1')) {
      console.info('[hero3d] Switched to DOM fallback:', reason);
    }
  };

  const governor = createGovernor({ onFallback: showDomFallback });
  if (governor.isLite) {
    fallbackEl.classList.remove('is-hidden');
    return { setSettle: () => {}, dispose: () => {} };
  }

  try {
    const [THREE, { RoundedBoxGeometry }, { RoomEnvironment }, { GLTFLoader }] =
      await Promise.all([
        import('three'),
        import('three/addons/geometries/RoundedBoxGeometry.js'),
        import('three/addons/environments/RoomEnvironment.js'),
        import('three/addons/loaders/GLTFLoader.js'),
      ]);

    if (disposed) return null;

    renderer = new THREE.WebGLRenderer({
      canvas,
      alpha: true,
      antialias: true,
      powerPreference: 'high-performance',
    });
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.05;

    const scene = new THREE.Scene();
    pmrem = new THREE.PMREMGenerator(renderer);
    const envTex = pmrem.fromScene(new RoomEnvironment(), 0.04).texture;
    scene.environment = envTex;
    disposables.push(envTex);

    const camera = new THREE.PerspectiveCamera(36, 1, 0.1, 40);
    camera.position.set(0, 0.2, 8.8);

    const keyLight = new THREE.DirectionalLight(0xffffff, 1.35);
    keyLight.position.set(4, 6, 5);
    scene.add(keyLight);

    const root = new THREE.Group();
    scene.add(root);

    const makeTex = (c) => {
      const t = new THREE.CanvasTexture(c);
      t.colorSpace = THREE.SRGBColorSpace;
      disposables.push(t);
      return t;
    };

    const makePhysMat = (opts) => {
      const m = new THREE.MeshPhysicalMaterial({
        clearcoat: 0.9,
        clearcoatRoughness: 0.14,
        roughness: 0.24,
        metalness: 0.05,
        ...opts,
      });
      disposables.push(m);
      return m;
    };

    // Tilted hero phone with real 2x Groups screenshot
    const phoneGroup = new THREE.Group();
    const phoneBodyGeo = new RoundedBoxGeometry(2.15, 4.45, 0.22, 4, 0.18);
    disposables.push(phoneBodyGeo);
    const phoneBodyMat = makePhysMat({ color: COLORS.ink, roughness: 0.2, metalness: 0.25 });
    const phoneBody = new THREE.Mesh(phoneBodyGeo, phoneBodyMat);
    phoneGroup.add(phoneBody);

    const texLoader = new THREE.TextureLoader();
    const screenTex = texLoader.load('/assets/screens/groups_app.png');
    screenTex.colorSpace = THREE.SRGBColorSpace;
    screenTex.anisotropy = 4;
    disposables.push(screenTex);
    const screenGeo = new THREE.PlaneGeometry(1.94, 4.2);
    disposables.push(screenGeo);
    const screenMat = new THREE.MeshBasicMaterial({ map: screenTex });
    disposables.push(screenMat);
    const screenMesh = new THREE.Mesh(screenGeo, screenMat);
    screenMesh.position.z = 0.115;
    phoneGroup.add(screenMesh);

    // Optional GLB override hook
    if (GLB_OVERRIDES.phone) {
      const gltfLoader = new GLTFLoader();
      gltfLoader.load(
        `/assets/3d/${GLB_OVERRIDES.phone}`,
        (gltf) => {
          phoneGroup.clear();
          phoneGroup.add(gltf.scene);
        },
        undefined,
        () => {},
      );
    }

    root.add(phoneGroup);

    // 15 drifting objects (chaos -> settled targets)
    const items = [];
    const registerItem = (mesh, chaosPos, settledPos, chaosRot, settledRot, phase) => {
      mesh.position.copy(chaosPos);
      mesh.rotation.set(chaosRot.x, chaosRot.y, chaosRot.z);
      root.add(mesh);
      items.push({ mesh, chaosPos, settledPos, chaosRot, settledRot, phase });
    };

    const coinGeo = new THREE.CylinderGeometry(0.46, 0.46, 0.1, 32);
    disposables.push(coinGeo);
    const coinTex = makeTex(drawCoinCanvas());
    const coinFaceMat = makePhysMat({ map: coinTex, color: 0xffffff });
    const coinEdgeMat = makePhysMat({ color: COLORS.lime });

    const coinSpots = [
      [new THREE.Vector3(-2.5, 1.85, 0.9), new THREE.Vector3(-1.75, 1.35, 0.35), 0.2],
      [new THREE.Vector3(2.4, -1.75, 1.1), new THREE.Vector3(1.75, -1.25, 0.4), 1.4],
      [new THREE.Vector3(-2.1, -1.9, 0.4), new THREE.Vector3(-1.7, -1.25, 0.3), 2.7],
    ];
    coinSpots.forEach(([cp, sp, ph]) => {
      const coin = new THREE.Mesh(coinGeo, [coinEdgeMat, coinFaceMat, coinFaceMat]);
      registerItem(
        coin,
        cp,
        sp,
        new THREE.Vector3(Math.PI / 2.2, 0.3, -0.4),
        new THREE.Vector3(Math.PI / 2, 0, 0),
        ph,
      );
    });

    const receiptGeo = new RoundedBoxGeometry(1.15, 1.55, 0.08, 3, 0.04);
    disposables.push(receiptGeo);
    const receiptMat = makePhysMat({ map: makeTex(drawReceiptCanvas()), color: 0xffffff });
    const receiptSpots = [
      [new THREE.Vector3(2.25, 1.65, 0.7), new THREE.Vector3(1.85, 1.15, 0.2), 0.7],
      [new THREE.Vector3(-2.75, 0.1, -0.4), new THREE.Vector3(-1.95, 0.1, -0.2), 2.1],
      [new THREE.Vector3(2.65, -0.1, -0.5), new THREE.Vector3(1.95, -0.1, -0.2), 3.3],
    ];
    receiptSpots.forEach(([cp, sp, ph]) => {
      const r = new THREE.Mesh(receiptGeo, receiptMat);
      registerItem(
        r,
        cp,
        sp,
        new THREE.Vector3(0.25, -0.4, 0.28),
        new THREE.Vector3(0.05, -0.18, 0.04),
        ph,
      );
    });

    const bubbleGeo = new RoundedBoxGeometry(1.5, 0.6, 0.14, 3, 0.12);
    disposables.push(bubbleGeo);
    const bubbleSpecs = [
      ['who paid?', COLORS.coral, COLORS.ink, new THREE.Vector3(-2.2, 0.9, 1.3), new THREE.Vector3(-1.8, 0.75, 0.55), 0.9],
      ['split 4', COLORS.white, COLORS.ink, new THREE.Vector3(1.9, 0.75, 1.4), new THREE.Vector3(1.8, 0.55, 0.55), 1.9],
      ['\u20B9640', COLORS.mint, COLORS.ink, new THREE.Vector3(-1.9, -0.95, 1.2), new THREE.Vector3(-1.75, -0.6, 0.55), 2.9],
      ['upi?', COLORS.lime, COLORS.ink, new THREE.Vector3(2.05, -0.95, 0.9), new THREE.Vector3(1.75, -0.65, 0.5), 3.8],
    ];
    bubbleSpecs.forEach(([txt, bg, fg, cp, sp, ph]) => {
      const mat = makePhysMat({ map: makeTex(drawBubbleCanvas(txt, bg, fg)), color: 0xffffff });
      const m = new THREE.Mesh(bubbleGeo, mat);
      registerItem(
        m,
        cp,
        sp,
        new THREE.Vector3(-0.2, 0.35, -0.15),
        new THREE.Vector3(0, 0.12, 0),
        ph,
      );
    });

    // UPI tile
    const upiGeo = new RoundedBoxGeometry(1.1, 1.1, 0.14, 3, 0.12);
    disposables.push(upiGeo);
    const upiMat = makePhysMat({ map: makeTex(drawUpiTileCanvas()), color: 0xffffff });
    const upiMesh = new THREE.Mesh(upiGeo, upiMat);
    registerItem(
      upiMesh,
      new THREE.Vector3(1.45, -2.05, 1.25),
      new THREE.Vector3(1.55, -1.75, 0.65),
      new THREE.Vector3(-0.25, -0.35, 0.15),
      new THREE.Vector3(0, -0.15, 0),
      1.1,
    );

    // 4 colored cards
    const cardGeo = new RoundedBoxGeometry(1.3, 0.82, 0.08, 3, 0.08);
    disposables.push(cardGeo);
    const cardColors = [
      [COLORS.mint, new THREE.Vector3(-2.6, -1.1, -0.6), new THREE.Vector3(-1.9, -1.75, -0.1), 0.4],
      [COLORS.coral, new THREE.Vector3(2.55, 1.1, -0.7), new THREE.Vector3(1.9, 1.75, -0.1), 1.6],
      [COLORS.cyan, new THREE.Vector3(-1.3, 2.2, -0.4), new THREE.Vector3(-1.45, 1.85, -0.1), 2.5],
      [COLORS.lime, new THREE.Vector3(1.2, 2.25, -0.3), new THREE.Vector3(1.45, 1.85, -0.1), 3.4],
    ];
    cardColors.forEach(([col, cp, sp, ph]) => {
      const m = new THREE.Mesh(cardGeo, makePhysMat({ color: col }));
      registerItem(
        m,
        cp,
        sp,
        new THREE.Vector3(0.3, 0.5, -0.25),
        new THREE.Vector3(0.05, 0.1, 0),
        ph,
      );
    });

    const resize = () => {
      if (!renderer) return;
      const w = stage.clientWidth || 600;
      const h = stage.clientHeight || 520;
      renderer.setSize(w, h, false);
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
    };
    resize();

    const ro = new ResizeObserver(resize);
    ro.observe(stage);

    // Desktop-only subtle pointer parallax (max 12px equivalent)
    let pointerX = 0;
    let pointerY = 0;
    const isTouch = navigator.maxTouchPoints > 0;
    const onPointerMove = (e) => {
      if (isTouch) return;
      const rect = stage.getBoundingClientRect();
      pointerX = (((e.clientX - rect.left) / rect.width) * 2 - 1) * 0.22;
      pointerY = (((e.clientY - rect.top) / rect.height) * 2 - 1) * 0.16;
    };
    window.addEventListener('pointermove', onPointerMove, { passive: true });

    let isVisible = true;
    const io = new IntersectionObserver(
      (entries) => {
        isVisible = entries[0]?.isIntersecting ?? true;
      },
      { threshold: 0.05 },
    );
    io.observe(stage);

    canvas.classList.add('is-ready');
    fallbackEl.classList.add('is-hidden');

    const render = (now) => {
      if (disposed || !renderer) return;
      rafId = requestAnimationFrame(render);
      if (!isVisible || document.hidden) return;
      if (!governor.tick(now)) return;

      const t = now * 0.001;
      settleValue += (settleTarget - settleValue) * 0.08;

      phoneGroup.position.y = Math.sin(t * 1.1) * 0.08;
      phoneGroup.rotation.y = THREE.MathUtils.lerp(-0.26, 0, settleValue) + pointerX * 0.35;
      phoneGroup.rotation.x = THREE.MathUtils.lerp(0.08, 0, settleValue) - pointerY * 0.25;

      items.forEach((it) => {
        const driftX = Math.sin(t * 0.9 + it.phase) * 0.12 * (1 - settleValue * 0.7);
        const driftY = Math.cos(t * 1.1 + it.phase * 1.3) * 0.14 * (1 - settleValue * 0.7);
        it.mesh.position.lerpVectors(it.chaosPos, it.settledPos, settleValue);
        it.mesh.position.x += driftX + pointerX * 0.25;
        it.mesh.position.y += driftY - pointerY * 0.2;
        it.mesh.rotation.x = THREE.MathUtils.lerp(it.chaosRot.x, it.settledRot.x, settleValue) + Math.sin(t * 0.6 + it.phase) * 0.05;
        it.mesh.rotation.y = THREE.MathUtils.lerp(it.chaosRot.y, it.settledRot.y, settleValue) + Math.cos(t * 0.5 + it.phase) * 0.05;
      });

      renderer.render(scene, camera);
    };

    rafId = requestAnimationFrame(render);

    const cleanup = () => {
      ro.disconnect();
      io.disconnect();
      window.removeEventListener('pointermove', onPointerMove);
      showDomFallback('pagehide');
    };
    window.addEventListener('pagehide', cleanup, { once: true });

    return {
      setSettle(val) {
        settleTarget = Math.max(0, Math.min(1, val));
      },
      dispose: cleanup,
    };
  } catch (err) {
    console.warn('[hero3d] WebGL unavailable, using DOM fallback:', err);
    showDomFallback('webgl-error');
    return { setSettle: () => {}, dispose: () => {} };
  }
}
