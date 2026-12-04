import { APP_URL, COPY, appLink } from './site-config.js';

export function redirectMobileIfNeeded() {
  const ua = navigator.userAgent || '';
  const isMobileUa = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(ua);
  const hasTouch = navigator.maxTouchPoints > 0 || 'ontouchstart' in window;
  const isNarrow = window.innerWidth < 900;
  const params = new URLSearchParams(window.location.search);
  if (params.get('stay') === '1') return false;
  if (isMobileUa && hasTouch && isNarrow) {
    window.location.replace(APP_URL);
    return true;
  }
  return false;
}

export function initNav() {
  const navHost = document.getElementById('site-nav');
  if (!navHost) return;

  const path = window.location.pathname;
  const isHome = path === '/' || path.endsWith('/index.html');
  const isFeatures = path.endsWith('/features') || path.endsWith('/features.html');
  const isAbout = path.endsWith('/about') || path.endsWith('/about.html');
  const tryHref = isHome ? '#explore' : '/#explore';

  navHost.className = 'site-nav';
  navHost.innerHTML = `
    <div class="container site-nav__inner">
      <a href="/" class="lockup" aria-label="Settliv home">
        <svg class="lockup__svg" viewBox="0 0 28 28" aria-hidden="true">
          <circle class="lockup__ring" cx="14" cy="14" r="11" />
          <circle class="lockup__pulse" cx="14" cy="14" r="11" />
          <circle class="lockup__dot lockup__dot--e" cx="25" cy="14" r="3" />
          <circle class="lockup__dot lockup__dot--c" cx="3" cy="14" r="3" />
        </svg>
        <span class="lockup__wordmark">SETTLIV</span>
      </a>

      <nav class="site-nav__center" aria-label="Primary">
        <a href="/features" class="site-nav__link"${isFeatures ? ' aria-current="page"' : ''}>${COPY.nav.features}</a>
        <a href="/about" class="site-nav__link"${isAbout ? ' aria-current="page"' : ''}>${COPY.nav.about}</a>
        <a href="${tryHref}" class="site-nav__link">${COPY.nav.tryIt}</a>
      </nav>

      <div class="site-nav__right">
        <a href="${appLink('signin')}" class="site-nav__link">${COPY.nav.signIn}</a>
        <a href="${appLink('signup')}" class="btn btn-primary site-nav__cta">${COPY.nav.createAccount}</a>
      </div>

      <button type="button" class="site-nav__burger" aria-expanded="false" aria-controls="nav-sheet">Menu</button>
    </div>
  `;

  const sheet = document.createElement('div');
  sheet.id = 'nav-sheet';
  sheet.className = 'nav-sheet';
  sheet.innerHTML = `
    <button type="button" class="nav-sheet__close" aria-label="Close menu">Close</button>
    <a href="/features">${COPY.nav.features}</a>
    <a href="/about">${COPY.nav.about}</a>
    <a href="${tryHref}">${COPY.nav.tryIt}</a>
    <a href="${appLink('signin')}">${COPY.nav.signIn}</a>
    <a href="${appLink('signup')}" class="nav-sheet__cta">${COPY.nav.createAccount}</a>
  `;
  document.body.appendChild(sheet);

  const burger = navHost.querySelector('.site-nav__burger');
  const closeBtn = sheet.querySelector('.nav-sheet__close');
  const toggleSheet = (open) => {
    sheet.classList.toggle('is-open', open);
    burger.setAttribute('aria-expanded', String(open));
  };
  burger.addEventListener('click', () => toggleSheet(true));
  closeBtn.addEventListener('click', () => toggleSheet(false));
  sheet.querySelectorAll('a').forEach((a) => a.addEventListener('click', () => toggleSheet(false)));

  const updateScroll = () => {
    navHost.classList.toggle('is-scrolled', window.scrollY >= 24);
  };
  updateScroll();
  window.addEventListener('scroll', updateScroll, { passive: true });

  initLockupOrbit(navHost.querySelector('.lockup'));
  initDebugTools();

  if (APP_URL !== 'https://settliv.vercel.app') {
    document.querySelectorAll('a[href^="https://settliv.vercel.app"]').forEach((a) => {
      a.href = a.href.replace('https://settliv.vercel.app', APP_URL);
    });
  }
}

function initLockupOrbit(lockup) {
  if (!lockup) return;
  const dotE = lockup.querySelector('.lockup__dot--e');
  const dotC = lockup.querySelector('.lockup__dot--c');
  const pulse = lockup.querySelector('.lockup__pulse');
  if (!dotE || !dotC || !pulse) return;
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

  let angleE = 0;
  let angleC = Math.PI;
  let hovering = false;
  let lastTime = performance.now();
  let lastPulse = lastTime;

  lockup.addEventListener('mouseenter', () => { hovering = true; });
  lockup.addEventListener('mouseleave', () => { hovering = false; });

  const tick = (now) => {
    requestAnimationFrame(tick);
    if (document.hidden) {
      lastTime = now;
      return;
    }
    const dt = Math.min(0.05, (now - lastTime) / 1000);
    lastTime = now;

    if (hovering) {
      const target = -Math.PI / 2;
      angleE += (target - angleE) * 0.14;
      angleC += (target - angleC) * 0.14;
    } else {
      angleE += dt * 0.72;
      angleC += dt * 1.15;
    }

    dotE.setAttribute('cx', (14 + Math.cos(angleE) * 11).toFixed(2));
    dotE.setAttribute('cy', (14 + Math.sin(angleE) * 11).toFixed(2));
    dotC.setAttribute('cx', (14 + Math.cos(angleC) * 11).toFixed(2));
    dotC.setAttribute('cy', (14 + Math.sin(angleC) * 11).toFixed(2));

    if (now - lastPulse >= 8000) {
      lastPulse = now;
      pulse.classList.remove('is-pulsing');
      void pulse.getBoundingClientRect();
      pulse.classList.add('is-pulsing');
    }
  };

  requestAnimationFrame(tick);
}

function initDebugTools() {
  const params = new URLSearchParams(window.location.search);

  if (params.get('grid') === '1') {
    const overlay = document.createElement('div');
    overlay.className = 'grid-overlay';
    overlay.setAttribute('aria-hidden', 'true');
    const cols = Array.from({ length: 12 }, () => '<div class="grid-overlay__col"></div>').join('');
    overlay.innerHTML = `<div class="container"><div class="grid-12">${cols}</div></div>`;
    document.body.appendChild(overlay);
  }

  if (params.get('check') === '1') {
    window.addEventListener('load', () => {
      const vw = document.documentElement.clientWidth;
      const docOverflow = document.documentElement.scrollWidth > vw;
      const navInner = document.querySelector('.site-nav__inner');
      const navRect = navInner ? navInner.getBoundingClientRect() : null;
      const issues = [];

      if (docOverflow) {
        issues.push(`Document overflow: scrollWidth=${document.documentElement.scrollWidth} > vw=${vw}`);
      }

      document.querySelectorAll('.container').forEach((el, idx) => {
        const r = el.getBoundingClientRect();
        if (r.right > vw + 1 || r.left < -1) {
          issues.push(`Container #${idx} overflows viewport: left=${r.left.toFixed(1)}, right=${r.right.toFixed(1)}, vw=${vw}`);
        }
        if (navRect && el !== navInner && Math.abs(r.left - navRect.left) > 2) {
          issues.push(`Container #${idx} left edge mismatch: ${r.left.toFixed(1)} vs nav ${navRect.left.toFixed(1)}`);
        }
      });

      if (issues.length === 0) {
        console.info('[?check=1] PASS: 0 overflows, all container edges align.');
      } else {
        console.warn('[?check=1] ISSUES:', issues);
      }
    });
  }
}

redirectMobileIfNeeded();
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initNav);
} else {
  initNav();
}
