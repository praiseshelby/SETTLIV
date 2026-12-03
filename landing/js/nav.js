import { APP_URL, COPY, appLink } from './site-config.js';

// Mobile redirect: phones/tablets go straight to the app.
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
  const isFeatures = path.endsWith('/features') || path.endsWith('/features.html');
  const isAbout = path.endsWith('/about') || path.endsWith('/about.html');

  navHost.className = 'site-nav';
  navHost.innerHTML = `
    <div class="container site-nav__inner">
      <a href="/" class="wordmark" aria-label="Settliv home">
        SE<span class="wordmark__tt">TT<span class="wordmark__settle-line" aria-hidden="true"></span><span class="wordmark__dot wordmark__dot--mint" aria-hidden="true"></span><span class="wordmark__dot wordmark__dot--coral" aria-hidden="true"></span></span>LIV
      </a>
      <nav class="site-nav__links" aria-label="Primary">
        <a href="/features" class="site-nav__link"${isFeatures ? ' aria-current="page"' : ''}>${COPY.nav.features}</a>
        <a href="/about" class="site-nav__link"${isAbout ? ' aria-current="page"' : ''}>${COPY.nav.about}</a>
      </nav>
      <div class="site-nav__actions">
        <a href="${appLink('signin')}" class="site-nav__link">${COPY.nav.signIn}</a>
        <a href="${appLink('signup')}" class="btn btn-primary-azure site-nav__cta">${COPY.nav.createAccount}</a>
      </div>
    </div>
  `;

  const wm = navHost.querySelector('.wordmark');
  if (wm && !window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
    if (window.gsap) {
      window.gsap.fromTo(
        wm,
        { fontVariationSettings: '"wght" 800, "wdth" 75' },
        {
          fontVariationSettings: '"wght" 800, "wdth" 100',
          duration: 0.75,
          ease: 'power3.out',
          onComplete: () => wm.classList.add('is-settled'),
        },
      );
    } else {
      requestAnimationFrame(() => wm.classList.add('is-settled'));
    }
  } else if (wm) {
    wm.classList.add('is-settled');
  }

  initDebugTools();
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
        issues.push(`Document horizontal overflow: scrollWidth=${document.documentElement.scrollWidth} > clientWidth=${vw}`);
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
        console.info('[?check=1] PASS: 0 viewport overflows and all container edges align.');
      } else {
        console.warn('[?check=1] ISSUES FOUND:', issues);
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
