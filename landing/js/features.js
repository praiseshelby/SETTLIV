import { COPY, appLink } from './site-config.js';
import { createGovernor, getEffectiveReducedMotion } from './governor.js';
import { SCENES } from './scenes/index.js';
import { createSceneManager } from './scene-lifecycle.js';

const MATRIX_ROWS = [
  ['Shared groups & invites', 'Yes', 'Yes', '8-char code, link or username'],
  ['Equal, exact, %, shares splits', 'Yes', 'Yes', 'Integer paise precision'],
  ['Quick add & Paste bank SMS', 'Yes', 'Yes', 'SMS suggestions: Android-only opt-in'],
  ['Debt netting & UPI settlement', 'Yes', 'Yes', 'Opens UPI app (copies ID on desktop)'],
  ['Insights, Month in review & budgets', 'Yes', 'Yes', 'Overview and Budgets tabs'],
  ['App / Web layout switcher', 'Yes', 'Yes', 'Switchable in Settings after sign-in'],
  ['Light & dark themes', 'Yes', 'Yes', 'Follows saved preference'],
  ['Guest demo mode', 'Yes', 'Yes', 'Stays on device; no account required'],
];

const FEATURE_CAPABILITIES = [
  {
    id: 'groups',
    nav: 'Groups',
    theme: 'ink-900',
    side: 'right',
    eyebrow: 'SHARED GROUPS',
    titlePrefix: 'Every group in its own ',
    titleAccent: 'ledger.',
    body: 'Keep flatmates, trips and office lunches separate. Invite people by username, an 8-character join code, or a shareable link—and let them accept or decline before joining.',
    rows: [
      ['Create & manage groups', 'App & Web', 'Trip, home, or other'],
      ['Join by code or link', 'App & Web', '8-character invite code'],
      ['Guest sharing gate', 'App & Web', 'Account required to share'],
    ],
    scene: 'groups',
    next: { id: 'splitting', label: 'Splitting' },
  },
  {
    id: 'splitting',
    nav: 'Splitting',
    theme: 'paper',
    side: 'left',
    eyebrow: 'SPLITTING',
    titlePrefix: 'Four split ',
    titleAccent: 'modes.',
    body: 'Split a bill equally, by exact rupee amounts, by percentage, or by shares. Remainder paise are distributed deterministically so totals always match to the paisa.',
    rows: [
      ['Equal split', 'App & Web', 'Deterministic remainder'],
      ['Exact & Percent', 'App & Web', 'Basis-point validation'],
      ['Shares split', 'App & Web', 'Weighted ratios'],
    ],
    scene: 'split',
    next: { id: 'quick-add', label: 'Quick add' },
  },
  {
    id: 'quick-add',
    nav: 'Quick add',
    theme: 'ink-800',
    side: 'right',
    eyebrow: 'QUICK ADD',
    titlePrefix: 'Type it like you ',
    titleAccent: 'say it.',
    body: 'Rule-based on-device parsing reads plain sentences with amounts, Indian suffixes like k or lakh, and participant names—then lets you confirm or edit before saving.',
    rows: [
      ['Natural-language input', 'App & Web', 'Rule-based, on-device'],
      ['Amount suffixes', 'App & Web', 'k, lakh, crore & commas'],
      ['Duplicate guard', 'App & Web', 'Warns within 2 minutes'],
    ],
    scene: 'quickadd',
    next: { id: 'paste-sms', label: 'Paste SMS' },
  },
  {
    id: 'paste-sms',
    nav: 'Paste SMS',
    theme: 'paper',
    side: 'left',
    eyebrow: 'PASTE BANK SMS',
    titlePrefix: 'Skip the manual ',
    titleAccent: 'typing.',
    body: 'Paste a bank transaction SMS and Settliv extracts what it can read—amount, merchant and date—while ignoring account balances, phone numbers and OTPs. Review before saving.',
    rows: [
      ['Clipboard SMS parser', 'App & Web', 'Rule-based, on-device'],
      ['Merchant & date fill', 'App & Web', 'Review before saving'],
      ['SMS suggestions', 'Android only', 'Optional opt-in'],
    ],
    scene: 'sms',
    next: { id: 'settle-upi', label: 'Settling & UPI' },
  },
  {
    id: 'settle-upi',
    nav: 'Settle & UPI',
    theme: 'ink-900',
    side: 'right',
    eyebrow: 'SETTLING UP & UPI',
    titlePrefix: 'Netted before you ',
    titleAccent: 'pay.',
    body: 'Group balances are netted into direct transfers before anyone pays. Tap Settle up to open your UPI app with the amount prefilled, or mark cash settled.',
    rows: [
      ['Debt netting', 'App & Web', 'BalanceEngine simplification'],
      ['UPI settlement', 'App & Web', 'Deep-link on phone; copies ID on desktop'],
      ['Payment nudges', 'App & Web', 'Copies reminder message'],
    ],
    scene: 'upi',
    next: { id: 'insights', label: 'Insights' },
  },
  {
    id: 'insights',
    nav: 'Insights',
    theme: 'paper',
    side: 'left',
    eyebrow: 'INSIGHTS & BUDGETS',
    titlePrefix: 'See where the month ',
    titleAccent: 'went.',
    body: 'Switch between Overview and Budgets to inspect monthly spending by category, read Month in review, and check category limits.',
    rows: [
      ['Category breakdown', 'App & Web', 'Food, Rent, Travel, Stay & more'],
      ['Month in review', 'App & Web', 'Peak spend & top category'],
      ['Budgets tab', 'App & Web', 'Track limits against spend'],
    ],
    scene: 'insights',
    next: { id: 'layouts', label: 'Layouts' },
  },
  {
    id: 'layouts',
    nav: 'Layouts',
    theme: 'ink-800',
    side: 'right',
    eyebrow: 'PHONE & DESKTOP',
    titlePrefix: 'One account. Every ',
    titleAccent: 'layout.',
    body: 'Use the mobile-first App layout on phones or switch between App, Web compact and Web expanded layouts after signing in.',
    rows: [
      ['App layout', 'Phone & Web', 'Floating pill bar'],
      ['Web compact & expanded', 'Desktop Web', 'Adaptive navigation rail'],
      ['Experience switcher', 'Settings', 'Switch anytime'],
    ],
    customSvg: `
      <svg class="devices-svg" viewBox="0 0 360 280" role="img" aria-label="Phone and desktop web layout outlines" style="pointer-events:none">
        <polygon points="34,34 228,34 244,50 244,202 34,202" fill="none" stroke="var(--white)" stroke-width="1.5"/>
        <polygon points="210,64 308,64 322,78 322,240 210,240" fill="var(--surface-1)" stroke="var(--emerald)" stroke-width="1.5"/>
        <rect class="bento-upi-slab" x="226" y="88" width="80" height="28" rx="3" fill="var(--hairline-dark)"/>
        <rect class="bento-nudge-bar" x="226" y="128" width="80" height="16" rx="2" fill="var(--emerald)" opacity="0.7"/>
      </svg>
    `,
    next: { id: 'themes', label: 'Themes' },
  },
  {
    id: 'themes',
    nav: 'Themes',
    theme: 'paper',
    side: 'left',
    eyebrow: 'LIGHT & DARK',
    titlePrefix: 'Light or ',
    titleAccent: 'dark.',
    body: 'Switch between the cool light palette and neutral dark mode in Settings. Your theme preference is saved across sessions.',
    rows: [
      ['Light theme', 'App & Web', 'High-contrast paper surfaces'],
      ['Dark theme', 'App & Web', 'Neutral graphite surfaces'],
      ['System / manual toggle', 'Settings', 'Saved locally'],
    ],
    scene: 'themes',
    next: { id: 'privacy', label: 'Privacy' },
  },
  {
    id: 'privacy',
    nav: 'Privacy',
    theme: 'ink-900',
    side: 'right',
    eyebrow: 'PRIVACY & DATA',
    titlePrefix: 'Protected by ',
    titleAccent: 'design.',
    body: 'Signed-in accounts use Supabase with row-level security policies across all ledger tables. Guest demo data stays on your device.',
    rows: [
      ['Row-level security', 'Cloud Sync', 'Supabase RLS policies'],
      ['Guest mode', 'On-device', 'Local storage only'],
      ['No ads or tracking', 'App & Web', 'No promoted offers'],
    ],
    scene: 'privacy',
    next: null,
  },
];

export function initFeaturesPage() {
  const gov = createGovernor({});
  renderMatrix();
  renderCapabilities(gov.reducedMotion, gov.isLite);
  renderSubnav();
  renderClosing();
  initDividers(gov.reducedMotion);
}

function renderMatrix() {
  const host = document.getElementById('features-matrix');
  if (!host) return;
  host.innerHTML = `
    <div class="matrix-wrap">
      <table class="spec-table">
        <thead>
          <tr>
            <th>At a glance</th>
            <th>App layout</th>
            <th>Web layouts</th>
            <th>Platform notes</th>
          </tr>
        </thead>
        <tbody>
          ${MATRIX_ROWS.map(
            (r) => `<tr><td>${r[0]}</td><td>${r[1]}</td><td>${r[2]}</td><td>${r[3]}</td></tr>`,
          ).join('')}
        </tbody>
      </table>
    </div>
  `;
}

function renderSubnav() {
  const host = document.getElementById('features-subnav');
  if (!host) return;
  host.innerHTML = `
    <div class="container subnav__inner">
      ${FEATURE_CAPABILITIES.map(
        (c, i) => `<a href="#${c.id}" class="subnav__link${i === 0 ? ' is-active' : ''}" data-sub="${c.id}"${i === 0 ? ' aria-current="true"' : ''}>${c.nav}</a>`,
      ).join('')}
    </div>
  `;

  const scroller = host.querySelector('.subnav__inner');
  const links = Array.from(host.querySelectorAll('.subnav__link'));
  const sections = FEATURE_CAPABILITIES.map((c) => document.getElementById(c.id)).filter(Boolean);
  let activeId = sections[0]?.id || '';
  let userTouching = false;
  let touchTimer = 0;
  window.addEventListener('touchstart', () => {
    userTouching = true;
    clearTimeout(touchTimer);
    touchTimer = setTimeout(() => { userTouching = false; }, 700);
  }, { passive: true });
  window.addEventListener('touchmove', () => {
    userTouching = true;
    clearTimeout(touchTimer);
    touchTimer = setTimeout(() => { userTouching = false; }, 700);
  }, { passive: true });

  const scrollLinkHorizontally = (el) => {
    if (!scroller || !el || userTouching) return;
    const rect = scroller.getBoundingClientRect();
    if (rect.width <= 0 || rect.bottom <= 0 || rect.top >= window.innerHeight) return;
    const maxLeft = Math.max(0, scroller.scrollWidth - scroller.clientWidth);
    if (maxLeft <= 0) return;
    const targetLeft = Math.max(0, Math.min(maxLeft, el.offsetLeft - (scroller.clientWidth - el.offsetWidth) / 2));
    try {
      scroller.scrollTo({ left: targetLeft, behavior: 'smooth' });
    } catch (_) {
      scroller.scrollLeft = targetLeft;
    }
  };

  const setActive = (id) => {
    if (!id || id === activeId) return;
    activeId = id;
    links.forEach((l) => {
      const match = l.dataset.sub === id;
      l.classList.toggle('is-active', match);
      if (match) {
        l.setAttribute('aria-current', 'true');
        scrollLinkHorizontally(l);
      } else {
        l.removeAttribute('aria-current');
      }
    });
  };

  let rafId = 0;
  const updateSpy = () => {
    rafId = 0;
    const navH = document.getElementById('site-nav')?.getBoundingClientRect().height || 76;
    const subRect = host.getBoundingClientRect();
    host.classList.toggle('is-stuck', subRect.top <= navH + 1);
    const stickyBottom = navH + subRect.height;

    const atBottom = window.innerHeight + window.scrollY >= document.documentElement.scrollHeight - 12;
    if (atBottom && sections.length) {
      setActive(sections[sections.length - 1].id);
      return;
    }

    let current = sections[0]?.id || '';
    for (const sec of sections) {
      if (sec.getBoundingClientRect().top <= stickyBottom + 24) {
        current = sec.id;
      }
    }
    setActive(current);
  };

  const onScroll = () => {
    if (!rafId) rafId = requestAnimationFrame(updateSpy);
  };
  window.addEventListener('scroll', onScroll, { passive: true });
  updateSpy();

  links.forEach((link) => {
    link.addEventListener('click', (e) => {
      const id = link.dataset.sub;
      const target = document.getElementById(id);
      if (!target) return;
      e.preventDefault();
      target.scrollIntoView({ behavior: 'smooth', block: 'start' });
      window.history.replaceState(null, '', `#${id}`);
      setActive(id);
    });
  });

  if (window.location.hash) {
    const hashId = window.location.hash.slice(1);
    const target = document.getElementById(hashId);
    if (target) {
      requestAnimationFrame(() => {
        target.scrollIntoView({ behavior: 'auto', block: 'start' });
        setActive(hashId);
      });
    }
  }
}

function renderCapabilities(reduced, isLite = false) {
  const host = document.getElementById('features-list');
  if (!host) return;

  host.innerHTML = FEATURE_CAPABILITIES.map((c) => {
    const divCls = c.theme === 'paper' ? 'settle-divider--paper' : '';
    const nextHtml = c.next
      ? `<a href="#${c.next.id}" class="feature-next mono-label">Next: ${c.next.label} &rarr;</a>`
      : '';
    return `
      <div class="settle-divider ledger-rule ${divCls}" data-divider><div class="container ledger-rule__inner"><span class="ledger-rule__left"></span><span class="ledger-rule__step" aria-hidden="true"></span><span class="ledger-rule__right"></span></div></div>
      <section id="${c.id}" class="section theme-${c.theme} feature ${c.side === 'left' ? 'feature--left' : ''}">
        <div class="container">
          <div class="grid-12 feature__grid">
            <div class="feature__copy">
              <p class="mono-label">${c.eyebrow}</p>
              <h2 class="section-title">${c.titlePrefix}<span class="accent-emerald">${c.titleAccent}</span></h2>
              <p class="prose">${c.body}</p>
              <table class="spec-table spec-table--compact">
                <thead><tr><th>What it does</th><th>Where</th><th>Notes</th></tr></thead>
                <tbody>
                  ${c.rows.map((r) => `<tr><td>${r[0]}</td><td>${r[1]}</td><td>${r[2]}</td></tr>`).join('')}
                </tbody>
              </table>
              ${nextHtml}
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
  }).join('');

  FEATURE_CAPABILITIES.forEach((c) => {
    const sec = document.getElementById(c.id);
    const panel = sec.querySelector('[data-stage-panel]');
    const art = sec.querySelector('[data-stage-art]');
    const titleEl = sec.querySelector('[data-stage-title]');
    const subEl = sec.querySelector('[data-stage-sub]');

    if (c.customSvg) {
      panel.dataset.bg = 'ink-900';
      art.innerHTML = c.customSvg;
      titleEl.textContent = 'Phone & Desktop';
      subEl.textContent = 'Switch layouts in Settings.';
      return;
    }

    const def = SCENES[c.scene];
    if (!def) return;
    panel.dataset.bg = def.bgToken;
    titleEl.textContent = def.title;
    subEl.textContent = def.sub;
    const mgr = createSceneManager({
      getReduced: () => getEffectiveReducedMotion(),
      getIsLite: () => isLite,
    });

    if (typeof IntersectionObserver !== 'undefined') {
      const io = new IntersectionObserver(
        (entries) => {
          if (entries[0]?.isIntersecting) {
            if (mgr.getState() === 'idle') mgr.mount(art, def);
            mgr.activate();
          } else {
            mgr.unmount();
          }
        },
        { threshold: 0.05 },
      );
      io.observe(sec);
      const rect = sec.getBoundingClientRect();
      if (rect.top < window.innerHeight && rect.bottom > 0) {
        mgr.mount(art, def);
        mgr.activate();
      }
    } else {
      mgr.mount(art, def);
      mgr.activate();
    }
  });
}

function renderClosing() {
  const host = document.getElementById('features-closing');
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
    window.__settlivReady = true;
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
  window.__settlivReady = true;
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initFeaturesPage);
} else {
  initFeaturesPage();
}
