import { COPY, HERO_STAGE_SIDE, appLink } from './site-config.js';
import { createGovernor, getEffectiveReducedMotion } from './governor.js';
import { HERO_SCENE_ORDER, SCENES } from './scenes/index.js';
import { initSet3Sections } from './sections.js';

let homeInited = false;
let activeSceneIdx = 0;

export function initHome() {
  if (homeInited) return;
  homeInited = true;

  if (!window.gsap) {
    console.warn('[settliv] GSAP failed to load; rendering static fallback layout.');
  }

  const hero = document.getElementById('hero');
  if (hero && HERO_STAGE_SIDE === 'left') {
    hero.classList.add('is-stage-left');
  }

  let liteMode = false;
  const gov = createGovernor({
    getActiveSceneIndex: () => activeSceneIdx,
    onLite: () => {
      liteMode = true;
      const heroStageCol = document.getElementById('hero-stage-col');
      if (heroStageCol) heroStageCol.classList.add('is-paused');
    },
  });
  liteMode = gov.isLite;

  initHeroRoller(() => getEffectiveReducedMotion());
  initHeroEntrance(getEffectiveReducedMotion());
  initHeroStage({
    getIsLite: () => liteMode,
    getReduced: () => getEffectiveReducedMotion(),
  });

  renderTicker();
  renderHowItWorks(getEffectiveReducedMotion());
  renderFeatureSections({
    getIsLite: () => liteMode,
    getReduced: () => getEffectiveReducedMotion(),
  });
  initSet3Sections({
    getIsLite: () => liteMode,
    reduced: getEffectiveReducedMotion(),
  });
  initSettleDividers(getEffectiveReducedMotion());

  const refreshST = () => {
    if (window.ScrollTrigger) window.ScrollTrigger.refresh();
  };
  if (document.fonts && document.fonts.ready) {
    document.fonts.ready.then(refreshST);
  }
  window.addEventListener('load', refreshST, { once: true });

  let resizeTimer = 0;
  const onResize = () => {
    clearTimeout(resizeTimer);
    resizeTimer = window.setTimeout(refreshST, 180);
  };
  window.addEventListener('resize', onResize, { passive: true });

  window.addEventListener('pageshow', (e) => {
    if (e.persisted) refreshST();
  });

  window.addEventListener('pagehide', () => {
    window.removeEventListener('resize', onResize);
    clearTimeout(resizeTimer);
    if (window.ScrollTrigger) {
      window.ScrollTrigger.getAll().forEach((st) => st.kill());
    }
    homeInited = false;
  }, { once: true });
}

function initHeroRoller(getReduced) {
  const h1 = document.getElementById('hero-h1');
  const slot = document.getElementById('hero-slot');
  if (!h1 || !slot) return;

  const words = COPY.hero.rollerWords;
  slot.innerHTML = words
    .map((w, i) => `<span class="hero__slot-word accent-emerald${i === 0 ? ' is-active' : ''}">${w}</span>`)
    .join('');

  const spans = Array.from(slot.querySelectorAll('.hero__slot-word'));
  let idx = 0;

  const syncSlotWidth = () => {
    const active = spans[idx];
    if (active) {
      slot.style.width = `${Math.ceil(active.getBoundingClientRect().width)}px`;
    }
  };

  const fitHeadline = () => {
    h1.style.fontSize = '';
    const col = h1.parentElement;
    if (!col) return;
    const avail = col.clientWidth - 28;
    const cs = getComputedStyle(h1);
    let maxW = 0;
    for (const sp of spans) {
      maxW = Math.max(maxW, sp.getBoundingClientRect().width);
    }
    if (maxW > avail && avail > 180) {
      const basePx = parseFloat(cs.fontSize);
      const scaled = Math.floor(basePx * (avail / maxW) * 0.94);
      h1.style.fontSize = `${Math.max(36, scaled)}px`;
    }
    syncSlotWidth();
  };

  fitHeadline();
  if (document.fonts && document.fonts.ready) {
    document.fonts.ready.then(fitHeadline);
  }
  window.addEventListener('resize', fitHeadline, { passive: true });

  const timer = window.setInterval(() => {
    if (document.hidden) return;
    const prev = spans[idx];
    idx = (idx + 1) % spans.length;
    const next = spans[idx];
    const nextW = Math.ceil(next.getBoundingClientRect().width);
    const reduced = getReduced();

    if (window.gsap && !reduced) {
      window.gsap.to(slot, { width: nextW, duration: 0.4, ease: 'power3.out', overwrite: true });
      window.gsap.killTweensOf([prev, next]);
      prev.classList.remove('is-active');
      next.classList.add('is-active');
      window.gsap.fromTo(
        prev,
        { opacity: 1, y: 0, filter: 'blur(0px)' },
        { opacity: 0, y: -12, filter: 'blur(10px)', duration: 0.32, ease: 'power2.in', overwrite: true },
      );
      window.gsap.fromTo(
        next,
        { opacity: 0, y: 12, filter: 'blur(10px)' },
        { opacity: 1, y: 0, filter: 'blur(0px)', duration: 0.4, ease: 'power3.out', clearProps: 'filter', overwrite: true },
      );
      return;
    }

    slot.style.width = `${nextW}px`;
    prev.classList.remove('is-active', 'is-exit');
    next.classList.remove('is-exit');
    next.classList.add('is-active');
  }, 2800);

  window.addEventListener('pagehide', () => window.clearInterval(timer), { once: true });
}

function initHeroEntrance(reduced) {
  if (reduced || !window.gsap) return;
  const gsap = window.gsap;
  const h1 = document.getElementById('hero-h1');
  const stageCol = document.getElementById('hero-stage-col');
  const nav = document.getElementById('site-nav');

  if (nav) gsap.from(nav, { opacity: 0, duration: 0.35, ease: 'power2.out' });
  if (h1 && window.SplitText) {
    gsap.registerPlugin(window.SplitText);
    const lines = h1.querySelectorAll('.hero__line--split');
    const split = new window.SplitText(lines, { type: 'lines', mask: 'lines' });
    gsap.from(split.lines, { yPercent: 105, opacity: 0, duration: 0.45, stagger: 0.04, ease: 'power3.out' });
  }
  if (stageCol) {
    gsap.from(stageCol, { y: 18, scale: 0.98, opacity: 0, duration: 0.5, delay: 0.05, ease: 'power3.out' });
  }
}

function initHeroStage({ getIsLite, getReduced }) {
  const col = document.getElementById('hero-stage-col');
  const panel = document.getElementById('hero-stage');
  const art = document.getElementById('hero-stage-art');
  const titleEl = document.getElementById('hero-stage-title');
  const subEl = document.getElementById('hero-stage-sub');
  const tabsEl = document.getElementById('hero-tabs');
  if (!col || !panel || !art || !titleEl || !subEl || !tabsEl) return null;

  tabsEl.innerHTML = HERO_SCENE_ORDER.map(
    (key, i) => `
      <button type="button" class="hero-tab${i === 0 ? ' is-active' : ''}" data-scene="${key}" role="tab" aria-selected="${i === 0}">
        ${SCENES[key].tab}
        <span class="hero-tab__bar" aria-hidden="true"></span>
      </button>
    `,
  ).join('');

  const tabs = Array.from(tabsEl.querySelectorAll('.hero-tab'));
  let activeIdx = 0;
  let currentCtrl = null;
  let hovering = false;
  let idleUntil = 0;

  const mountKey = (key, wipe = true) => {
    const def = SCENES[key];
    if (!def) return;
    if (currentCtrl) currentCtrl.destroy();
    panel.dataset.bg = def.bgToken;
    titleEl.textContent = def.title;
    subEl.textContent = def.sub;
    const reduced = getReduced();
    if (wipe && window.gsap) {
      window.gsap.fromTo(
        art,
        { opacity: 0.2, x: reduced ? 0 : 18, filter: reduced ? 'none' : 'blur(6px)' },
        { opacity: 1, x: 0, filter: 'blur(0px)', duration: reduced ? 0.2 : 0.36, ease: 'power2.out', clearProps: 'filter', overwrite: true },
      );
    }
    currentCtrl = window.gsap ? def.mount(art, { reduced }) : null;
    if (currentCtrl && !reduced) currentCtrl.play();

    tabs.forEach((t, i) => {
      const active = t.dataset.scene === key;
      t.classList.toggle('is-active', active);
      t.setAttribute('aria-selected', String(active));
      if (active) {
        activeIdx = i;
        activeSceneIdx = i;
      }
    });
  };

  mountKey(HERO_SCENE_ORDER[0], false);

  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      idleUntil = Date.now() + 8000;
      mountKey(tab.dataset.scene, true);
    });
  });

  const pauseStage = () => {
    hovering = true;
    col.classList.add('is-paused');
  };
  const resumeStage = () => {
    hovering = false;
    col.classList.remove('is-paused');
  };
  col.addEventListener('mouseenter', pauseStage);
  col.addEventListener('mouseleave', resumeStage);
  col.addEventListener('focusin', pauseStage);
  col.addEventListener('focusout', resumeStage);

  const autoTimer = window.setInterval(() => {
    if (document.hidden || hovering || Date.now() < idleUntil) return;
    const next = (activeIdx + 1) % HERO_SCENE_ORDER.length;
    mountKey(HERO_SCENE_ORDER[next], true);
  }, 6000);
  window.addEventListener('pagehide', () => window.clearInterval(autoTimer), { once: true });

  const heroSec = document.getElementById('hero');
  if (heroSec) {
    const heroIo = new IntersectionObserver(
      (entries) => {
        const vis = entries[0]?.isIntersecting;
        if (!currentCtrl) return;
        if (vis && !getReduced()) currentCtrl.play();
        else currentCtrl.pause();
      },
      { threshold: 0.1 },
    );
    heroIo.observe(heroSec);
  }

  return {
    pauseAutoplay: () => col.classList.add('is-paused'),
  };
}

function renderTicker() {
  const host = document.getElementById('ticker');
  if (!host) return;
  const items = COPY.ticker.map((w) => `<span>${w}</span><span class="ticker__sep" aria-hidden="true">/</span>`).join('');
  host.innerHTML = `
    <div class="ticker__track">
      <div class="ticker__group">${items}</div>
      <div class="ticker__group" aria-hidden="true">${items}</div>
    </div>
  `;
}

function renderHowItWorks(reduced) {
  const host = document.getElementById('how');
  if (!host) return;

  host.innerHTML = `
    <div class="container">
      <div class="grid-12 how-split">
        <div class="how-split__intro">
          <p class="mono-label">${COPY.howItWorks.eyebrow}</p>
          <h2 class="section-title">${COPY.howItWorks.titlePrefix}<span class="accent-emerald">${COPY.howItWorks.titleAccent}</span></h2>
          <p class="prose">Every shared bill follows the same three-step path from receipt to settled balance.</p>
        </div>
        <div class="how__track how__track--vertical" id="how-track">
          <div class="how__vline" aria-hidden="true"></div>
          ${COPY.howItWorks.steps
            .map(
              (s) => `
            <article class="how-step">
              <span class="how-step__marker" aria-hidden="true"></span>
              <div class="how-step__body">
                <h3>${s.title}</h3>
                <p>${s.body}</p>
              </div>
            </article>
          `,
            )
            .join('')}
        </div>
      </div>
    </div>
  `;

  const track = host.querySelector('#how-track');
  if (reduced) {
    track.classList.add('is-drawn');
    return;
  }
  const io = new IntersectionObserver(
    (entries) => {
      if (entries[0]?.isIntersecting) {
        track.classList.add('is-drawn');
        io.disconnect();
      }
    },
    { threshold: 0.25 },
  );
  io.observe(track);
}

function renderFeatureSections({ getIsLite, getReduced }) {
  const container = document.getElementById('feature-sections');
  if (!container) return;

  container.innerHTML = COPY.features
    .map((f, idx) => {
      const divTheme = f.theme === 'paper' ? 'settle-divider--paper' : '';
      const toggleHtml = f.toggleScene
        ? `
          <div class="scene-toggle" role="tablist" aria-label="Switch scene preview">
            <button type="button" class="scene-toggle__btn is-active" data-target="${f.scene}">${f.toggleScene.labelA}</button>
            <button type="button" class="scene-toggle__btn" data-target="${f.toggleScene.id}">${f.toggleScene.labelB}</button>
          </div>
        `
        : '';

      return `
        <div class="settle-divider ledger-rule ${divTheme}" data-divider>
          <div class="container ledger-rule__inner">
            <span class="ledger-rule__left"></span>
            <span class="ledger-rule__step" aria-hidden="true"></span>
            <span class="ledger-rule__right"></span>
          </div>
        </div>
        <section id="${f.id}" class="section theme-${f.theme} feature ${f.side === 'left' ? 'feature--left' : ''}" data-feature-idx="${idx}">
          <div class="container">
            <div class="grid-12 feature__grid">
              <div class="feature__copy">
                <p class="mono-label">${f.eyebrow}</p>
                <h2 class="section-title">${f.titlePrefix}<span class="accent-emerald">${f.titleAccent}</span></h2>
                <p class="prose">${f.body}</p>
                ${toggleHtml}
                <ul class="spec-list">
                  ${f.specs.map((s) => `<li>${s}</li>`).join('')}
                </ul>
              </div>
              <div class="feature__stage-wrap">
                <div class="stage-panel" data-stage-panel>
                  <div class="stage-panel__edge" aria-hidden="true"></div>
                  <div class="stage-panel__art" data-stage-art></div>
                  <div class="stage-panel__caption">
                    <h3 class="stage-panel__title" data-stage-title></h3>
                    <p class="stage-panel__sub" data-stage-sub></p>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </section>
      `;
    })
    .join('');

  COPY.features.forEach((f, idx) => {
    const sec = container.querySelector(`[data-feature-idx="${idx}"]`);
    const panel = sec.querySelector('[data-stage-panel]');
    const art = sec.querySelector('[data-stage-art]');
    const titleEl = sec.querySelector('[data-stage-title]');
    const subEl = sec.querySelector('[data-stage-sub]');
    let activeKey = f.scene;
    let ctrl = null;
    const reduced = getReduced();

    const mountScene = (key) => {
      activeKey = key;
      const def = SCENES[key];
      if (!def) return;
      if (ctrl) {
        ctrl.destroy();
        ctrl = null;
      }
      panel.dataset.bg = def.bgToken;
      titleEl.textContent = def.title;
      subEl.textContent = def.sub;
      ctrl = window.gsap ? def.mount(art, { reduced: getReduced() }) : null;
    };

    const setMeta = (key) => {
      const def = SCENES[key];
      if (!def) return;
      activeKey = key;
      panel.dataset.bg = def.bgToken;
      titleEl.textContent = def.title;
      subEl.textContent = def.sub;
    };
    setMeta(f.scene);

    sec.querySelectorAll('.scene-toggle__btn').forEach((btn) => {
      btn.addEventListener('click', () => {
        sec.querySelectorAll('.scene-toggle__btn').forEach((b) => b.classList.remove('is-active'));
        btn.classList.add('is-active');
        mountScene(btn.dataset.target);
        if (!getReduced() && ctrl) ctrl.play();
      });
    });

    const io = new IntersectionObserver(
      (entries) => {
        const visible = entries[0]?.isIntersecting;
        if (visible) {
          if (!ctrl) mountScene(activeKey);
          if (!getReduced() && ctrl) ctrl.play();
        } else if (ctrl) {
          ctrl.destroy();
          ctrl = null;
        }
      },
      { threshold: 0.15 },
    );
    io.observe(sec);

    if (!reduced && window.gsap && window.ScrollTrigger) {
      window.gsap.registerPlugin(window.ScrollTrigger);
      window.gsap.fromTo(
        panel,
        { y: 12 },
        {
          y: -12,
          ease: 'none',
          scrollTrigger: { trigger: sec, start: 'top bottom', end: 'bottom top', scrub: 0.6 },
        },
      );
    }
  });
}

function initSettleDividers(reduced) {
  const dividers = document.querySelectorAll('[data-divider]');
  if (reduced) {
    dividers.forEach((d) => d.classList.add('is-merged'));
    return;
  }
  const io = new IntersectionObserver(
    (entries) => {
      entries.forEach((e) => {
        if (e.isIntersecting) {
          e.target.classList.add('is-merged');
          io.unobserve(e.target);
        }
      });
    },
    { threshold: 0.5 },
  );
  dividers.forEach((d) => io.observe(d));
}

function initClosingBand() {
  const host = document.getElementById('closing');
  if (!host) return;
  host.innerHTML = `
    <div class="container">
      <p class="mono-label">READY WHEN YOU ARE</p>
      <h2 class="section-title">Next trip, nobody has to keep <span class="accent-emerald">score.</span></h2>
      <div class="cta-row" style="margin-top: 24px;">
        <a href="${appLink('signup')}" class="btn btn-primary">${COPY.hero.ctaPrimary}</a>
        <a href="${appLink('explore')}" class="btn btn-ghost">${COPY.hero.ctaSecondary}</a>
      </div>
    </div>
  `;
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initHome);
} else {
  initHome();
}
