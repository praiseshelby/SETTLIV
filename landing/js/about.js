import { COPY, appLink } from './site-config.js';
import { createGovernor } from './governor.js';

const PRINCIPLES = [
  {
    title: 'Free core',
    body: 'Core expense splitting, groups, balances, and monthly insights are free.',
    svg: `<svg class="principle-svg" viewBox="0 0 64 64" aria-hidden="true"><rect x="14" y="14" width="36" height="36" rx="4" fill="none" stroke="var(--emerald)" stroke-width="2"/><polygon points="24,22 31,22 29,42 22,42" fill="var(--emerald)"/><polygon points="35,22 42,22 44,42 37,42" fill="var(--coral)"/></svg>`,
  },
  {
    title: 'No ads or upsells',
    body: 'No ad banners, no promoted credit offers, and no paywalled basic splits.',
    svg: `<svg class="principle-svg" viewBox="0 0 64 64" aria-hidden="true"><rect x="14" y="14" width="36" height="36" rx="4" fill="none" stroke="var(--white)" stroke-width="2"/><line x1="20" y1="44" x2="44" y2="20" stroke="var(--coral)" stroke-width="2.5"/></svg>`,
  },
  {
    title: 'Private by default',
    body: 'Cloud accounts use Supabase row-level security; guest demo data stays on your device.',
    svg: `<svg class="principle-svg" viewBox="0 0 64 64" aria-hidden="true"><polygon points="32,12 52,22 52,40 32,52 12,40 12,22" fill="none" stroke="var(--emerald)" stroke-width="2"/><rect x="25" y="25" width="14" height="14" rx="2" fill="var(--emerald)"/></svg>`,
  },
  {
    title: 'Built for people who split things',
    body: 'Rupees, integer paise, lakh/crore grouping, and UPI settlement built in from day one.',
    svg: `<svg class="principle-svg" viewBox="0 0 64 64" aria-hidden="true"><polygon points="14,18 28,18 24,46 10,46" fill="none" stroke="var(--emerald)" stroke-width="2"/><polygon points="36,18 50,18 54,46 40,46" fill="none" stroke="var(--coral)" stroke-width="2"/></svg>`,
  },
];

export function initAboutPage() {
  const gov = createGovernor({});
  initHeroReveal(gov.reducedMotion);
  renderPrinciples();
  renderClosing();
  initDividers(gov.reducedMotion);
  initMakerUnderline(gov.reducedMotion);
  window.__settlivReady = true;
}

function initMakerUnderline(reduced) {
  const el = document.getElementById('maker-name');
  if (!el) return;
  if (reduced || typeof IntersectionObserver === 'undefined') {
    el.classList.add('is-drawn');
    return;
  }
  const io = new IntersectionObserver(
    (entries) => {
      if (entries[0]?.isIntersecting) {
        el.classList.add('is-drawn');
        io.disconnect();
      }
    },
    { threshold: 0.4 },
  );
  io.observe(el);
}

function initHeroReveal(reduced) {
  if (reduced || !window.gsap || !window.SplitText) return;
  const h1 = document.getElementById('about-h1');
  if (!h1) return;
  window.gsap.registerPlugin(window.SplitText);
  const split = new window.SplitText(h1, { type: 'words', mask: 'words' });
  window.gsap.from(split.words, {
    yPercent: 105,
    opacity: 0,
    duration: 0.6,
    stagger: 0.04,
    ease: 'power3.out',
  });
}

function renderPrinciples() {
  const host = document.getElementById('about-principles');
  if (!host) return;
  host.innerHTML = PRINCIPLES.map(
    (p) => `
    <div class="principle-row">
      <div class="principle-row__art">${p.svg}</div>
      <h3 class="principle-row__title">${p.title}</h3>
      <p class="principle-row__body">${p.body}</p>
    </div>
  `,
  ).join('');
}

function renderClosing() {
  const host = document.getElementById('about-closing');
  if (!host) return;
  host.innerHTML = `
    <div class="container">
      <p class="mono-label">READY WHEN YOU ARE</p>
      <h2 class="section-title">Settle up. Then <span class="accent-coral">live.</span></h2>
      <div class="cta-row" style="margin-top: 24px;">
        <a href="${appLink('signup')}" class="btn btn-primary">${COPY.hero.ctaPrimary}</a>
        <a href="${appLink('explore')}" class="btn btn-ghost">${COPY.hero.ctaSecondary}</a>
      </div>
    </div>
  `;
}

function initDividers(reduced) {
  const divs = document.querySelectorAll('[data-divider]');
  if (reduced || typeof IntersectionObserver === 'undefined') {
    divs.forEach((d) => d.classList.add('is-merged'));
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
    { threshold: 0.4 },
  );
  divs.forEach((d) => io.observe(d));
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initAboutPage);
} else {
  initAboutPage();
}
