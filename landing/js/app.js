import { COPY, HERO_STAGE_SIDE, appLink } from './site-config.js';
import { createGovernor, getEffectiveReducedMotion } from './governor.js';
import { HERO_SCENE_ORDER, SCENES } from './scenes/index.js';
import { createSceneManager } from './scene-lifecycle.js';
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

  initTicker({ getIsLite: () => liteMode });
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
  initScrollPolish({ getIsLite: () => liteMode, getReduced: () => getEffectiveReducedMotion() });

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
  const manager = createSceneManager({ getReduced, getIsLite });
  let activeIdx = 0;
  let hovering = false;
  let idleUntil = 0;
  let stageToken = 0;
  let userInteracting = false;
  let userInteractTimer = 0;
  const markUserInteracting = (ms) => {
    userInteracting = true;
    clearTimeout(userInteractTimer);
    userInteractTimer = setTimeout(() => { userInteracting = false; }, ms);
  };
  window.addEventListener('touchstart', () => markUserInteracting(700), { passive: true });
  window.addEventListener('touchmove', () => markUserInteracting(700), { passive: true });
  window.addEventListener('scroll', () => markUserInteracting(250), { passive: true });

  const scrollTabHorizontally = (container, el, isReduced, force = false) => {
    if (!container || !el || (!force && userInteracting)) return;
    if (!container.classList.contains('is-scroll')) return;
    const rect = container.getBoundingClientRect();
    if (rect.width <= 0 || rect.bottom <= 0 || rect.top >= window.innerHeight) return;
    const maxLeft = Math.max(0, container.scrollWidth - container.clientWidth);
    if (maxLeft <= 0) return;
    const targetLeft = Math.max(0, Math.min(maxLeft, el.offsetLeft - (container.clientWidth - el.offsetWidth) / 2));
    try {
      container.scrollTo({ left: targetLeft, behavior: isReduced ? 'auto' : 'smooth' });
    } catch (_) {
      container.scrollLeft = targetLeft;
    }
  };

  const mountKey = (key, wipe = true, fromUser = false) => {
    const def = SCENES[key];
    if (!def) return;
    const token = ++stageToken;
    panel.dataset.bg = def.bgToken;
    titleEl.textContent = def.title;
    subEl.textContent = def.sub;
    const reduced = getReduced();
    if (token !== stageToken) return;
    manager.mount(art, def);
    manager.activate();
    if (wipe && window.gsap && !reduced) {
      window.gsap.fromTo(
        art,
        { opacity: 0.25, x: 18, filter: 'blur(6px)' },
        {
          opacity: 1,
          x: 0,
          filter: 'blur(0px)',
          duration: 0.34,
          ease: 'power2.out',
          clearProps: 'filter,transform,opacity',
          overwrite: 'auto',
        },
      );
    } else {
      if (window.gsap) window.gsap.killTweensOf(art);
      art.style.filter = '';
      art.style.opacity = '1';
      art.style.transform = '';
    }

    tabs.forEach((t, i) => {
      const active = t.dataset.scene === key;
      t.classList.toggle('is-active', active);
      t.setAttribute('aria-selected', String(active));
      if (active) {
        activeIdx = i;
        activeSceneIdx = i;
        scrollTabHorizontally(tabsEl, t, reduced, fromUser);
      }
    });
  };

  const syncTabsLayout = () => {
    tabsEl.classList.toggle('is-scroll', tabsEl.clientWidth < 7 * 96);
  };
  syncTabsLayout();
  const tabsRo = new ResizeObserver(syncTabsLayout);
  tabsRo.observe(tabsEl);

  mountKey(HERO_SCENE_ORDER[0], false);

  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      idleUntil = Date.now() + 8000;
      mountKey(tab.dataset.scene, true, true);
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
  window.addEventListener('pagehide', () => {
    window.clearInterval(autoTimer);
    tabsRo.disconnect();
    manager.destroy();
  }, { once: true });

  const heroSec = document.getElementById('hero');
  if (heroSec) {
    const heroIo = new IntersectionObserver(
      (entries) => {
        if (entries[0]?.isIntersecting) manager.activate();
        else manager.pause();
      },
      { threshold: 0.1 },
    );
    heroIo.observe(heroSec);
  }

  return {
    pauseAutoplay: () => col.classList.add('is-paused'),
  };
}

function initTicker({ getIsLite }) {
  const host = document.getElementById('ticker');
  const track = document.getElementById('ticker-track');
  const groupA = document.getElementById('ticker-group-a');
  const groupB = document.getElementById('ticker-group-b');
  if (!host || !track || !groupA || !groupB) return;

  const baseItems = COPY.ticker.map((w) => `<span>${w}</span><span class="ticker__sep" aria-hidden="true">/</span>`).join('');

  const measureAndBuild = () => {
    groupA.innerHTML = baseItems;
    const vw = window.innerWidth || 1440;
    const unitW = Math.max(200, groupA.getBoundingClientRect().width);
    const repeats = Math.max(2, Math.ceil((vw + unitW) / unitW) + 1);
    const html = baseItems.repeat(repeats);
    groupA.innerHTML = html;
    groupB.innerHTML = html;
    const groupW = groupA.getBoundingClientRect().width;
    track.style.setProperty('--ticker-w', `-${groupW}px`);
    track.style.setProperty('--ticker-dur', `${(groupW / 72).toFixed(2)}s`);
  };

  measureAndBuild();
  if (document.fonts && document.fonts.ready) {
    document.fonts.ready.then(measureAndBuild);
  }

  let resizeTimer = 0;
  const ro = new ResizeObserver(() => {
    clearTimeout(resizeTimer);
    resizeTimer = window.setTimeout(measureAndBuild, 150);
  });
  ro.observe(document.documentElement);

  // Velocity-based blur (<= 3px, once per rAF, off in lite tier)
  let lastY = window.scrollY;
  let blurVal = 0;
  let rafPending = false;
  const decay = () => {
    rafPending = false;
    if (getIsLite() || blurVal < 0.08) {
      blurVal = 0;
      track.style.setProperty('--ticker-blur', '0px');
      return;
    }
    blurVal *= 0.82;
    track.style.setProperty('--ticker-blur', `${blurVal.toFixed(2)}px`);
    rafPending = true;
    requestAnimationFrame(decay);
  };
  const onScroll = () => {
    if (getIsLite()) return;
    const dy = Math.abs(window.scrollY - lastY);
    lastY = window.scrollY;
    blurVal = Math.min(3, Math.max(blurVal, dy * 0.04));
    if (!rafPending) {
      rafPending = true;
      requestAnimationFrame(decay);
    }
  };
  window.addEventListener('scroll', onScroll, { passive: true });

  const ensureRunning = () => {
    if (document.hidden) return;
    track.style.animationPlayState = 'running';
  };
  document.addEventListener('visibilitychange', ensureRunning);
  window.addEventListener('pageshow', ensureRunning);
  window.addEventListener('pagehide', () => {
    ro.disconnect();
    window.removeEventListener('scroll', onScroll);
    document.removeEventListener('visibilitychange', ensureRunning);
    window.removeEventListener('pageshow', ensureRunning);
  }, { once: true });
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
    const mgr = createSceneManager({ getReduced, getIsLite });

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
        setMeta(btn.dataset.target);
        mgr.mount(art, SCENES[activeKey]);
        mgr.activate();
      });
    });

    const io = new IntersectionObserver(
      (entries) => {
        if (entries[0]?.isIntersecting) {
          if (mgr.getState() === 'idle') mgr.mount(art, SCENES[activeKey]);
          mgr.activate();
        } else {
          mgr.unmount();
        }
      },
      { threshold: 0.12 },
    );
    io.observe(sec);

    if (!getReduced() && window.gsap && window.ScrollTrigger) {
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

function initScrollPolish({ getIsLite, getReduced }) {
  const revealTargets = document.querySelectorAll('.section-title, .stage-panel, .bento-cell');
  const rio = new IntersectionObserver(
    (entries) => {
      entries.forEach((e) => {
        if (e.isIntersecting) {
          e.target.classList.add('is-revealed');
          rio.unobserve(e.target);
        }
      });
    },
    { threshold: 0.2 },
  );
  revealTargets.forEach((t) => rio.observe(t));

  // B10: Scroll-linked 8-12px depth shift between back and front planes (off in lite/reduced)
  let rafId = 0;
  const updateDepth = () => {
    rafId = 0;
    if (getIsLite() || getReduced()) return;
    const vh = window.innerHeight || 900;
    const backs = document.querySelectorAll('[data-plane="back"]');
    const fronts = document.querySelectorAll('[data-plane="front"]');
    const writes = [];
    backs.forEach((el) => {
      const r = el.getBoundingClientRect();
      if (r.bottom < 0 || r.top > vh) return;
      const p = ((r.top + r.height * 0.5) / vh - 0.5) * -8;
      writes.push([el, p.toFixed(1)]);
    });
    fronts.forEach((el) => {
      const r = el.getBoundingClientRect();
      if (r.bottom < 0 || r.top > vh) return;
      const p = ((r.top + r.height * 0.5) / vh - 0.5) * 10;
      writes.push([el, p.toFixed(1)]);
    });
    for (const [el, dy] of writes) {
      el.style.transform = `translate3d(0, ${dy}px, 0)`;
    }
  };
  const onScroll = () => {
    if (!rafId) rafId = requestAnimationFrame(updateDepth);
  };
  window.addEventListener('scroll', onScroll, { passive: true });
  window.addEventListener('pagehide', () => {
    rio.disconnect();
    window.removeEventListener('scroll', onScroll);
    if (rafId) cancelAnimationFrame(rafId);
  }, { once: true });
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
