import { APP_URL, COPY, appLink } from './site-config.js';
import { ledgerStepSvg, wordmarkHtml } from './brand.js';

export function initNav() {
  const navHost = document.getElementById('site-nav');
  if (!navHost || navHost.dataset.init === '1') return;
  navHost.dataset.init = '1';

  const hasSession = document.documentElement.classList.contains('has-session');
  const path = window.location.pathname;
  const isHome = path === '/' || path.endsWith('/index.html');
  const isFeatures = path.endsWith('/features') || path.endsWith('/features.html');
  const isAbout = path.endsWith('/about') || path.endsWith('/about.html');
  const tryHref = appLink('explore');

  const rightHtml = hasSession
    ? `<a href="${APP_URL}" class="btn btn-primary site-nav__cta">Open Settliv</a>`
    : `
      <a href="${appLink('signin')}" class="site-nav__link">${COPY.nav.signIn}</a>
      <a href="${appLink('signup')}" class="btn btn-primary site-nav__cta">${COPY.nav.createAccount}</a>
    `;

  navHost.className = 'site-nav';
  navHost.innerHTML = `
    <div class="container site-nav__inner">
      <a href="/" class="lockup" aria-label="Settliv home">
        ${ledgerStepSvg({ size: 26, animated: true })}
        ${wordmarkHtml()}
      </a>

      <nav class="site-nav__center" aria-label="Primary">
        <a href="/features" class="site-nav__link"${isFeatures ? ' aria-current="page"' : ''}>${COPY.nav.features}</a>
        <a href="/about" class="site-nav__link"${isAbout ? ' aria-current="page"' : ''}>${COPY.nav.about}</a>
        <a href="${tryHref}" class="site-nav__link site-nav__link--try">${COPY.nav.tryIt} <span class="nav-tag">NO SIGNUP</span></a>
      </nav>

      <div class="site-nav__right">${rightHtml}</div>

      <button type="button" class="site-nav__burger" aria-expanded="false" aria-controls="nav-sheet" aria-label="Open menu">
        <span class="burger-lines" aria-hidden="true"><span></span><span></span></span>
      </button>
    </div>
  `;

  if (hasSession) {
    document.querySelectorAll('a[href^="/app/?go=signup"], a[href^="/app/?go=signin"]').forEach((a) => {
      a.href = APP_URL;
      if (a.classList.contains('btn-primary')) {
        a.textContent = 'Open Settliv';
      }
    });
  }

  let sheet = document.getElementById('nav-sheet');
  if (!sheet) {
    sheet = document.createElement('div');
    sheet.id = 'nav-sheet';
    sheet.className = 'nav-sheet';
    sheet.setAttribute('role', 'dialog');
    sheet.setAttribute('aria-modal', 'true');
    sheet.setAttribute('aria-label', 'Navigation menu');
    document.body.appendChild(sheet);
  }
  sheet.innerHTML = `
    <button type="button" class="nav-sheet__close" aria-label="Close menu">Close</button>
    <a href="${tryHref}" class="nav-sheet__try">${COPY.nav.tryIt} <span class="nav-tag">NO SIGNUP</span></a>
    <a href="/features">${COPY.nav.features}</a>
    <a href="/about">${COPY.nav.about}</a>
    ${
      hasSession
        ? `<a href="${APP_URL}" class="nav-sheet__cta">Open Settliv</a>`
        : `<a href="${appLink('signin')}">${COPY.nav.signIn}</a><a href="${appLink('signup')}" class="nav-sheet__cta">${COPY.nav.createAccount}</a>`
    }
  `;

  const burger = navHost.querySelector('.site-nav__burger');
  const closeBtn = sheet.querySelector('.nav-sheet__close');
  let prevOverflow = '';

  const toggleSheet = (open) => {
    sheet.classList.toggle('is-open', open);
    burger.setAttribute('aria-expanded', String(open));
    if (open) {
      prevOverflow = document.body.style.overflow;
      document.body.style.overflow = 'hidden';
      closeBtn.focus({ preventScroll: true });
    } else {
      document.body.style.overflow = prevOverflow;
      burger.focus({ preventScroll: true });
    }
  };

  burger.addEventListener('click', () => toggleSheet(true));
  closeBtn.addEventListener('click', () => toggleSheet(false));
  sheet.querySelectorAll('a').forEach((a) => a.addEventListener('click', () => toggleSheet(false)));

  const onKeyDown = (e) => {
    if (!sheet.classList.contains('is-open')) return;
    if (e.key === 'Escape') {
      e.preventDefault();
      toggleSheet(false);
      return;
    }
    if (e.key === 'Tab') {
      const focusables = Array.from(sheet.querySelectorAll('button, a'));
      if (!focusables.length) return;
      const first = focusables[0];
      const last = focusables[focusables.length - 1];
      if (e.shiftKey && document.activeElement === first) {
        e.preventDefault();
        last.focus({ preventScroll: true });
      } else if (!e.shiftKey && document.activeElement === last) {
        e.preventDefault();
        first.focus({ preventScroll: true });
      }
    }
  };
  document.addEventListener('keydown', onKeyDown);

  const updateScroll = () => {
    navHost.classList.toggle('is-scrolled', window.scrollY >= 24);
  };
  updateScroll();
  window.addEventListener('scroll', updateScroll, { passive: true });

  initLedgerStepLockup(navHost.querySelector('.ledger-step'));
  initDebugTools();

  window.addEventListener('pagehide', () => {
    document.removeEventListener('keydown', onKeyDown);
    document.removeEventListener('scroll', updateScroll);
  }, { once: true });
}

function initLedgerStepLockup(svg) {
  if (!svg) return;
  if (document.documentElement.classList.contains('is-reduced-motion')) {
    svg.classList.add('is-settled');
    return;
  }
  requestAnimationFrame(() => {
    requestAnimationFrame(() => {
      svg.classList.add('is-settled');
    });
  });
}

function initDebugTools() {
  const params = new URLSearchParams(window.location.search);

  if (params.get('grid') === '1' && !document.querySelector('.grid-overlay')) {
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

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initNav);
} else {
  initNav();
}
