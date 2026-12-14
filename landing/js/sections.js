import { APP_URL, COPY, appLink } from './site-config.js';
import { computeGroupEqualBalances, formatINR } from './balance-engine.js';
import { ledgerStepSvg } from './brand.js';
import { createSceneManager } from './scene-lifecycle.js';
import { mountDoorwayScene } from './scenes/doorway.js';

export function initSet3Sections({ getIsLite, reduced } = {}) {
  renderHighlights({ getIsLite, reduced });
  renderExplore({ getIsLite, reduced });
  renderSimulator();
  renderDevices({ getIsLite, reduced });
  renderFaq();
  renderFinalCtaAndWordmark({ reduced });
}

function renderHighlights({ reduced }) {
  const host = document.getElementById('highlights');
  if (!host) return;

  const cells = [
    {
      span: 5,
      title: 'Shared groups',
      body: 'Separate ledgers for flatmates, trips and office lunches with 8-character join codes.',
      svg: `
        <svg class="bento-svg" viewBox="0 0 180 96" aria-hidden="true">
          <polygon class="bento-brick-l" points="28,26 84,26 84,42 94,42 94,56 84,56 84,70 28,70" fill="none" stroke="var(--emerald)" stroke-width="1.5"/>
          <polygon class="bento-brick-r" points="90,26 146,26 152,32 152,70 90,70 90,56 100,56 100,42 90,42" fill="none" stroke="var(--coral)" stroke-width="1.5"/>
          <rect x="48" y="41" width="14" height="14" transform="rotate(45 55 48)" fill="var(--emerald)"/>
          <rect x="116" y="41" width="14" height="14" transform="rotate(45 123 48)" fill="var(--coral)"/>
        </svg>
      `,
    },
    {
      span: 7,
      title: 'On-device capture',
      body: 'Rule-based Quick add and Paste SMS parsing run on-device to prefill amount, merchant and date.',
      svg: `
        <svg class="bento-svg" viewBox="0 0 240 96" aria-hidden="true">
          <rect x="20" y="20" width="200" height="10" rx="2" fill="var(--hairline-dark)"/>
          <rect x="20" y="42" width="150" height="10" rx="2" fill="var(--hairline-dark)"/>
          <rect x="20" y="64" width="175" height="10" rx="2" fill="var(--hairline-dark)"/>
          <rect class="bento-scan" x="18" y="14" width="4" height="68" rx="1" fill="var(--emerald)"/>
        </svg>
      `,
    },
    {
      span: 4,
      title: 'Settle over UPI',
      body: 'Opens your UPI app with the recipient and amount prefilled, then records the settlement.',
      svg: `
        <svg class="bento-svg" viewBox="0 0 160 96" aria-hidden="true">
          <polygon points="48,16 106,16 114,24 114,80 48,80" fill="none" stroke="var(--hairline-dark)" stroke-width="1.5"/>
          <rect class="bento-upi-slab" x="58" y="28" width="44" height="16" rx="2" fill="var(--emerald)"/>
          <path class="bento-upi-tick" d="M68,60 L77,68 L94,52" fill="none" stroke="var(--emerald)" stroke-width="2"/>
        </svg>
      `,
    },
    {
      span: 8,
      title: 'Insights and budgets',
      body: 'Monthly category breakdowns, Month in review and budget tracking in one place.',
      svg: `
        <svg class="bento-svg" viewBox="0 0 240 96" aria-hidden="true">
          <rect class="bento-bar" x="24" y="44" width="24" height="36" rx="2" fill="var(--emerald)"/>
          <rect class="bento-bar" x="62" y="28" width="24" height="52" rx="2" fill="var(--white)" opacity="0.8"/>
          <rect class="bento-bar" x="100" y="52" width="24" height="28" rx="2" fill="var(--coral)"/>
          <rect class="bento-bar" x="138" y="22" width="24" height="58" rx="2" fill="var(--emerald)"/>
          <path class="bento-line" d="M36 40 L74 24 L112 46 L150 18 L206 30" fill="none" stroke="var(--coral)" stroke-width="2" stroke-linecap="square"/>
        </svg>
      `,
    },
    {
      span: 7,
      title: 'Nudges',
      body: 'Copy a clean payment reminder with the exact rupee balance when someone forgets.',
      svg: `
        <svg class="bento-svg" viewBox="0 0 200 96" aria-hidden="true">
          <polygon points="56,24 138,24 146,32 146,72 56,72" fill="none" stroke="var(--coral)" stroke-width="1.5"/>
          <rect x="70" y="40" width="44" height="6" rx="1" fill="var(--coral)"/>
          <rect class="bento-nudge-bar" x="70" y="54" width="60" height="6" rx="1" fill="var(--white)" opacity="0.5"/>
        </svg>
      `,
    },
    {
      span: 5,
      title: 'Free core, no ads, no upsells',
      body: 'No banners, no promoted loans, no clutter.',
      svg: `
        <div class="bento-ticks">
          <div class="bento-tick-row"><span>FREE CORE</span><span class="bento-tick-pulse">&#10003;</span></div>
          <div class="bento-tick-row"><span>NO ADS</span><span class="bento-tick-pulse">&#10003;</span></div>
          <div class="bento-tick-row"><span>NO UPSELLS</span><span class="bento-tick-pulse">&#10003;</span></div>
        </div>
      `,
    },
  ];

  host.innerHTML = `
    <div class="container">
      <p class="mono-label">HIGHLIGHTS</p>
      <h2 class="section-title">What you <span class="accent-emerald">get.</span></h2>
      <div class="grid-12 bento-grid">
        ${cells
          .map(
            (c) => `
          <article class="bento-cell bento-cell--span${c.span}" data-spotlight>
            <div class="bento-cell__media">${c.svg}</div>
            <div>
              <h3 class="bento-cell__title">${c.title}</h3>
              <p class="bento-cell__body">${c.body}</p>
            </div>
          </article>
        `,
          )
          .join('')}
      </div>
    </div>
  `;

  if (!reduced && navigator.maxTouchPoints === 0) {
    host.querySelectorAll('[data-spotlight]').forEach((card) => {
      card.addEventListener('pointermove', (e) => {
        const r = card.getBoundingClientRect();
        card.style.setProperty('--mx', `${e.clientX - r.left}px`);
        card.style.setProperty('--my', `${e.clientY - r.top}px`);
      }, { passive: true });
    });
  }
}

function renderExplore({ getIsLite, reduced } = {}) {
  const host = document.getElementById('explore');
  if (!host) return;

  host.innerHTML = `
    <div class="container">
      <div class="grid-12 explore__grid">
        <div class="explore__copy">
          <p class="mono-label explore__eyebrow">NO ACCOUNT NEEDED</p>
          <h2 class="section-title">Look around <span class="accent-emerald">first.</span></h2>
          <p class="prose explore__body">Open Settliv with sample data that stays on your device. Groups and invites need an account.</p>
          <div class="cta-row" style="margin-top: 28px;">
            <a href="${appLink('explore')}" class="btn btn-primary">Open the demo</a>
            <a href="${appLink('signup')}" class="btn btn-ghost">Create account</a>
          </div>
          <p class="mono-label" style="margin-top: 14px;">DEMO DATA STAYS ON YOUR DEVICE</p>
        </div>
        <div class="explore__art">
          <div class="doorway-stage" id="explore-doorway" aria-hidden="true"></div>
        </div>
      </div>
    </div>
  `;

  const doorwayEl = host.querySelector('#explore-doorway');
  if (doorwayEl) {
    const manager = createSceneManager({
      getReduced: () => Boolean(reduced) || window.matchMedia('(prefers-reduced-motion: reduce)').matches,
      getIsLite: () => (typeof getIsLite === 'function' ? getIsLite() : false),
    });
    const doorwayDef = {
      mount: (el, opts) => mountDoorwayScene(el, opts),
    };
    const io = new IntersectionObserver(
      (entries) => {
        if (entries[0]?.isIntersecting) {
          manager.mount(doorwayEl, doorwayDef);
          manager.activate();
        } else {
          manager.pause();
        }
      },
      { threshold: 0.15 },
    );
    io.observe(doorwayEl);
    window.addEventListener('pagehide', () => {
      io.disconnect();
      manager.destroy();
    }, { once: true });
    window.__doorwayManager = manager;
  }

  initDockedExplore();
}

function initDockedExplore() {
  const key = 'settliv_explore_dismissed';
  try {
    if (window.sessionStorage.getItem(key) === '1') return;
  } catch (_) {}
  if (document.getElementById('docked-explore')) return;

  const dock = document.createElement('div');
  dock.id = 'docked-explore';
  dock.className = 'docked-explore';
  dock.innerHTML = `
    <a href="${appLink('explore')}" class="docked-explore__link">Look around first <span aria-hidden="true">&rarr;</span></a>
    <button type="button" class="docked-explore__close" aria-label="Dismiss demo link">&times;</button>
  `;
  document.body.appendChild(dock);

  const onScroll = () => {
    const max = document.documentElement.scrollHeight - window.innerHeight;
    const pct = max > 0 ? window.scrollY / max : 0;
    dock.classList.toggle('is-visible', pct >= 0.4);
  };
  window.addEventListener('scroll', onScroll, { passive: true });
  onScroll();

  dock.querySelector('.docked-explore__close').addEventListener('click', () => {
    try { window.sessionStorage.setItem(key, '1'); } catch (_) {}
    window.removeEventListener('scroll', onScroll);
    dock.remove();
  });
}

function renderSimulator() {
  const host = document.getElementById('simulator');
  if (!host) return;

  let rows = [
    { id: 'p1', name: '', paid: '' },
    { id: 'p2', name: '', paid: '' },
  ];
  let nextId = 3;

  host.innerHTML = `
    <div class="container">
      <div class="grid-12 sim__grid">
        <div class="sim__intro">
          <p class="mono-label">THE MATHS</p>
          <h2 class="section-title">Try the <span class="accent-emerald">maths.</span></h2>
          <p class="prose">Add who paid what. See who owes whom.</p>
        </div>

        <div class="sim__panel">
          <div id="sim-rows" class="sim__rows" role="group" aria-label="People and amounts paid"></div>
          <div class="sim__actions">
            <button type="button" id="sim-add" class="btn btn-sim-add">Add person</button>
            <button type="button" id="sim-reset" class="sim__text-btn">Reset</button>
            <button type="button" id="sim-sample" class="sim__text-btn sim__text-btn--quiet">Fill with sample data</button>
          </div>
          <div id="sim-output" class="sim__output" aria-live="polite"></div>
        </div>
      </div>
    </div>
  `;

  const rowsEl = host.querySelector('#sim-rows');
  const outEl = host.querySelector('#sim-output');
  const addBtn = host.querySelector('#sim-add');
  const resetBtn = host.querySelector('#sim-reset');
  const sampleBtn = host.querySelector('#sim-sample');

  const parsePaise = (val) => {
    const cleaned = String(val || '').replace(/[^0-9.]/g, '');
    const num = parseFloat(cleaned);
    if (!Number.isFinite(num) || num <= 0) return 0;
    return Math.min(10000000000, Math.round(num * 100));
  };

  const renderOutput = () => {
    const labels = ['A', 'B', 'C', 'D', 'E', 'F'];
    const engineRows = rows.map((r, i) => ({
      id: r.id,
      displayName: r.name.trim() || labels[i] || `P${i + 1}`,
      paidPaise: parsePaise(r.paid),
    }));
    const res = computeGroupEqualBalances(engineRows);
    const nameMap = Object.fromEntries(engineRows.map((r) => [r.id, r.displayName]));

    const netHtml = engineRows
      .map((r) => {
        const bal = res.netBalances[r.id] || 0;
        const cls = bal > 0 ? 'is-owed' : bal < 0 ? 'is-owes' : '';
        const text = bal > 0 ? `+${formatINR(bal)}` : bal < 0 ? `-${formatINR(-bal)}` : formatINR(0);
        return `<div class="sim__net ${cls}"><span>${esc(r.displayName)}</span><span class="tabular-nums">${text}</span></div>`;
      })
      .join('');

    const debtsHtml = res.debts.length === 0
      ? `<p class="sim__empty">${res.totalPaise === 0 ? 'Enter amounts above to calculate.' : 'Everyone is settled.'}</p>`
      : res.debts
          .map(
            (d) => `
          <div class="sim__transfer">
            <span>${esc(nameMap[d.fromPersonId])}</span>
            <span class="sim__arrow" aria-hidden="true">&#8594;</span>
            <span>${esc(nameMap[d.toPersonId])}</span>
            <strong class="tabular-nums">${formatINR(d.amount)}</strong>
          </div>
        `,
          )
          .join('');

    outEl.innerHTML = `
      <div class="sim__subhead">Net balance</div>
      <div class="sim__nets">${netHtml}</div>
      <div class="sim__subhead" style="margin-top: 16px;">Who pays whom</div>
      <div class="sim__transfers">${debtsHtml}</div>
    `;
  };

  const renderRows = () => {
    rowsEl.innerHTML = rows
      .map(
        (r, i) => `
      <div class="sim__row">
        <label class="sr-only" for="sim-name-${r.id}">Person ${i + 1} name</label>
        <input id="sim-name-${r.id}" type="text" class="sim__input" placeholder="Name" maxlength="24" value="${esc(r.name)}" data-field="name" data-idx="${i}">
        <label class="sr-only" for="sim-paid-${r.id}">Person ${i + 1} paid amount</label>
        <input id="sim-paid-${r.id}" type="number" min="0" step="1" class="sim__input sim__input--num tabular-nums" placeholder="Paid" value="${esc(r.paid)}" data-field="paid" data-idx="${i}">
        ${rows.length > 2 ? `<button type="button" class="sim__del" data-del="${i}" aria-label="Remove person ${i + 1}">&times;</button>` : `<button type="button" class="sim__del" disabled aria-label="Minimum 2 people">&times;</button>`}
      </div>
    `,
      )
      .join('');
    addBtn.disabled = rows.length >= 6;
    renderOutput();
  };

  rowsEl.addEventListener('input', (e) => {
    const t = e.target;
    if (!(t instanceof HTMLInputElement)) return;
    const idx = Number(t.dataset.idx);
    if (!Number.isInteger(idx) || !rows[idx]) return;
    rows[idx][t.dataset.field] = t.value;
    renderOutput();
  });

  rowsEl.addEventListener('click', (e) => {
    const btn = e.target.closest('[data-del]');
    if (!btn || rows.length <= 2) return;
    rows.splice(Number(btn.dataset.del), 1);
    renderRows();
  });

  addBtn.addEventListener('click', () => {
    if (rows.length >= 6) return;
    rows.push({ id: `p${nextId++}`, name: '', paid: '' });
    renderRows();
  });

  resetBtn.addEventListener('click', () => {
    rows = [
      { id: 'p1', name: '', paid: '' },
      { id: 'p2', name: '', paid: '' },
    ];
    renderRows();
  });

  sampleBtn.addEventListener('click', () => {
    rows = [
      { id: 'p1', name: 'A', paid: '1200' },
      { id: 'p2', name: 'B', paid: '450' },
      { id: 'p3', name: 'C', paid: '0' },
    ];
    renderRows();
  });

  renderRows();
}

function renderDevices({ reduced }) {
  const host = document.getElementById('devices');
  if (!host) return;

  const layouts = [
    {
      label: 'APP LAYOUT',
      svg: `
        <svg class="devices-svg" viewBox="0 0 360 280" role="img" aria-label="Phone app layout outline">
          <polygon points="122,20 226,20 238,32 238,244 122,244" fill="none" stroke="var(--emerald)" stroke-width="1.5" class="device-stroke"/>
          <rect x="138" y="48" width="84" height="32" rx="3" fill="var(--hairline-dark)"/>
          <rect x="138" y="92" width="84" height="16" rx="2" fill="var(--hairline-dark)"/>
          <rect x="138" y="118" width="60" height="16" rx="2" fill="var(--hairline-dark)"/>
        </svg>
      `,
    },
    {
      label: 'WEB COMPACT',
      svg: `
        <svg class="devices-svg" viewBox="0 0 360 280" role="img" aria-label="Tablet compact web layout outline">
          <polygon points="70,28 276,28 290,42 290,236 70,236" fill="none" stroke="var(--coral)" stroke-width="1.5" class="device-stroke"/>
          <rect x="92" y="54" width="176" height="36" rx="3" fill="var(--hairline-dark)"/>
          <rect x="92" y="106" width="80" height="84" rx="3" fill="var(--hairline-dark)"/>
          <rect x="188" y="106" width="80" height="84" rx="3" fill="var(--hairline-dark)"/>
        </svg>
      `,
    },
    {
      label: 'WEB EXPANDED',
      svg: `
        <svg class="devices-svg" viewBox="0 0 360 280" role="img" aria-label="Desktop web expanded layout outline">
          <polygon points="34,34 312,34 326,48 326,218 34,218" fill="none" stroke="var(--white)" stroke-width="1.5" class="device-stroke"/>
          <line x1="20" y1="232" x2="340" y2="232" stroke="var(--hairline-dark)" stroke-width="2" stroke-linecap="square"/>
          <rect x="52" y="54" width="52" height="144" rx="3" fill="var(--hairline-dark)"/>
          <rect x="118" y="54" width="190" height="58" rx="3" fill="var(--hairline-dark)"/>
          <rect x="118" y="126" width="90" height="72" rx="3" fill="var(--hairline-dark)"/>
          <rect x="218" y="126" width="90" height="72" rx="3" fill="var(--hairline-dark)"/>
        </svg>
      `,
    },
  ];

  let idx = 0;
  host.innerHTML = `
    <div class="container">
      <div class="grid-12 devices__grid">
        <div class="devices__copy">
          <p class="mono-label">EVERY SCREEN</p>
          <h2 class="section-title">One account. Every <span class="accent-emerald">layout.</span></h2>
          <p class="prose">Switch between the app layout and the web layouts after you sign in.</p>
          <div class="devices__pills" role="tablist" aria-label="Layout modes">
            ${layouts.map((l, i) => `<button type="button" class="devices__pill${i === 0 ? ' is-active' : ''}" data-lidx="${i}" role="tab" aria-selected="${i === 0}">${l.label}</button>`).join('')}
          </div>
        </div>
        <div class="devices__stage">
          <div id="devices-art"></div>
          <p id="devices-caption" class="mono-label" style="margin-top: 12px;"></p>
        </div>
      </div>
    </div>
  `;

  const artEl = host.querySelector('#devices-art');
  const capEl = host.querySelector('#devices-caption');
  const pills = Array.from(host.querySelectorAll('.devices__pill'));

  const show = (nextIdx) => {
    idx = nextIdx;
    artEl.innerHTML = layouts[idx].svg;
    capEl.textContent = layouts[idx].label;
    pills.forEach((p, i) => {
      p.classList.toggle('is-active', i === idx);
      p.setAttribute('aria-selected', String(i === idx));
    });
  };

  pills.forEach((p) => p.addEventListener('click', () => show(Number(p.dataset.lidx))));
  show(0);

  if (!reduced) {
    const timer = window.setInterval(() => {
      if (document.hidden) return;
      show((idx + 1) % layouts.length);
    }, 3200);
    window.addEventListener('pagehide', () => window.clearInterval(timer), { once: true });
  }
}

function renderFaq() {
  const host = document.getElementById('faq');
  if (!host) return;

  const items = [
    {
      q: 'Is Settliv free?',
      a: 'Yes. Core splitting, groups, balances and insights are free with no ads or upsells.',
    },
    {
      q: 'Does it work offline?',
      a: 'Demo mode and local data stay on your device; cloud groups and syncing require a network connection.',
    },
    {
      q: 'Can I use it without an account?',
      a: 'Yes. Choose Explore without an account to try Settliv with local sample data. Creating or joining shared groups requires an account.',
    },
    {
      q: 'Where is my data kept?',
      a: 'Signed-in accounts store data in Supabase with row-level security; guest demo data stays on your device.',
    },
    {
      q: 'How does UPI settling work?',
      a: 'Settliv opens your UPI app with the recipient and amount prefilled (or copies the UPI ID on desktop), then records the settlement once you confirm.',
    },
  ];

  host.innerHTML = `
    <div class="container">
      <div class="grid-12">
        <div class="faq__intro">
          <p class="mono-label">QUESTIONS</p>
          <h2 class="section-title">Quick <span class="accent-emerald">answers.</span></h2>
        </div>
        <div class="faq__list">
          ${items
            .map(
              (item, i) => `
            <div class="faq__item">
              <button type="button" class="faq__q" aria-expanded="${i === 0}" aria-controls="faq-a-${i}">
                <span>${item.q}</span>
                <span class="faq__icon" aria-hidden="true">+</span>
              </button>
              <div id="faq-a-${i}" class="faq__a${i === 0 ? ' is-open' : ''}">
                <div class="faq__a-inner"><p>${item.a}</p></div>
              </div>
            </div>
          `,
            )
            .join('')}
        </div>
      </div>
    </div>
  `;

  const faqBtns = Array.from(host.querySelectorAll('.faq__q'));
  faqBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      const wasOpen = btn.getAttribute('aria-expanded') === 'true';
      faqBtns.forEach((other) => {
        other.setAttribute('aria-expanded', 'false');
        const p = document.getElementById(other.getAttribute('aria-controls'));
        if (p) p.classList.remove('is-open');
      });
      if (!wasOpen) {
        btn.setAttribute('aria-expanded', 'true');
        const panel = document.getElementById(btn.getAttribute('aria-controls'));
        if (panel) panel.classList.add('is-open');
      }
    });
  });
}

function renderFinalCtaAndWordmark({ reduced }) {
  const ctaHost = document.getElementById('final-cta');
  if (ctaHost) {
    ctaHost.innerHTML = `
      <div class="container">
        <div class="final-cta__eyebrow">
          ${ledgerStepSvg({ size: 20, animated: false })}
          <span class="mono-label">SETTLIV</span>
        </div>
        <h2 class="section-title final-cta__title">Settle up. Then <span class="accent-coral">live.</span></h2>
        <div class="cta-row" style="margin-top: 24px;">
          <a href="${appLink('signup')}" class="btn btn-primary">${COPY.hero.ctaPrimary}</a>
        </div>
      </div>
    `;
  }

  const wmHost = document.getElementById('big-wordmark');
  if (wmHost) {
    const hasSession = document.documentElement.classList.contains('has-session');
    const letters = 'SETTLIV'.split('');
    wmHost.innerHTML = `
      <div class="container">
        <div class="big-wm__grid">
          <div class="big-wm__col">
            <span class="sr-only">Settliv</span>
            <div class="big-wm__wrap" aria-hidden="true">
              <div class="big-wm__glow big-wm__glow--e"></div>
              <div class="big-wm__glow big-wm__glow--c"></div>
              <div class="big-wm__letters" id="big-wm-letters">
                <div class="big-wm__shadow" aria-hidden="true">${letters.map((ch) => `<span>${ch}</span>`).join('')}</div>
                ${letters
                  .map((ch, i) => {
                    const cls = i === 2 ? ' big-wm__char--t1' : (i === 3 ? ' big-wm__char--t2' : '');
                    return `<span class="big-wm__char${cls}" data-idx="${i}">${ch}</span>`;
                  })
                  .join('')}
              </div>
              <div class="big-wm__baseline ledger-rule__inner">
                ${letters.map((_, i) => `<span class="big-wm__tick" data-tick="${i}" style="--tick-delay: ${i * 55}ms"></span>`).join('')}
                <span class="ledger-rule__left"></span>
                <span class="ledger-rule__step" aria-hidden="true"></span>
                <span class="ledger-rule__right"></span>
              </div>
            </div>
          </div>
          <div class="big-wm__links mono-label">
            <div class="site-footer__group">
              <span class="site-footer__glabel">Product</span>
              <a href="/features">${COPY.nav.features}</a>
              <a href="/about">${COPY.nav.about}</a>
              <a href="${appLink('explore')}">Explore without an account</a>
            </div>
            <div class="site-footer__group">
              <span class="site-footer__glabel">Account</span>
              ${
                hasSession
                  ? `<a href="${APP_URL}">Open Settliv</a>`
                  : `<a href="${appLink('signin')}">${COPY.nav.signIn}</a><a href="${appLink('signup')}">${COPY.nav.createAccount}</a>`
              }
            </div>
            <div class="site-footer__group">
              <span class="site-footer__glabel">Legal</span>
              <a href="${APP_URL}#/privacy">Privacy policy</a>
            </div>
          </div>
        </div>
      </div>
    `;

    const chars = Array.from(wmHost.querySelectorAll('.big-wm__char'));
    const ticks = Array.from(wmHost.querySelectorAll('.big-wm__tick'));
    const wrap = wmHost.querySelector('.big-wm__wrap');
    const linksCol = wmHost.querySelector('.big-wm__links');

    const measureCapRatio = () => {
      try {
        const c = document.createElement('canvas');
        const ctx = c.getContext('2d');
        if (!ctx) return 0.72;
        ctx.font = '800 100px "Bricolage Grotesque", sans-serif';
        const m = ctx.measureText('SETTLIV');
        const asc = m.actualBoundingBoxAscent;
        if (asc > 50 && asc < 95) return asc / 100;
      } catch (_) {}
      return 0.72;
    };

    const fitWordmark = () => {
      const container = wmHost.querySelector('.container');
      const lettersEl = wmHost.querySelector('#big-wm-letters');
      if (!container || !lettersEl || !wrap) return;
      const cs = getComputedStyle(container);
      const padH = parseFloat(cs.paddingLeft || '0') + parseFloat(cs.paddingRight || '0');
      const innerW = Math.max(240, container.clientWidth - padH);
      const isDesktop = window.innerWidth >= 1024;
      const colW = isDesktop ? Math.floor(innerW * 0.62) : innerW;

      wrap.style.setProperty('--wm-size', '100px');
      const naturalW = lettersEl.getBoundingClientRect().width;
      const capRatio = measureCapRatio();
      const maxFontByWidth = naturalW > 0 ? 100 * (colW / naturalW) : colW / 4.5;
      const maxCapByBand = isDesktop
        ? Math.max(44, Math.floor(window.innerHeight * 0.26) - 134)
        : 150;
      const maxCap = Math.min(150, maxCapByBand, Math.floor(maxFontByWidth * capRatio));
      const targetCap = Math.max(44, maxCap);
      const targetSize = Math.floor(targetCap / capRatio);

      wrap.style.setProperty('--wm-size', `${targetSize}px`);
      wrap.style.setProperty('--wm-cap', `${targetCap}px`);

      const firstChar = chars[0];
      const charH = firstChar ? firstChar.offsetHeight : targetCap;
      const capTopOffset = firstChar ? Math.max(0, Math.round((charH - targetCap) / 2)) : 0;
      wrap.style.setProperty('--wm-cap-top', `${capTopOffset}px`);
      if (linksCol) {
        linksCol.style.paddingTop = isDesktop ? `${capTopOffset}px` : '0px';
      }

      // Measure T's exact crossbar thickness on canvas + layout offsets (unaffected by GSAP transform)
      const t1 = chars[2];
      const t2 = chars[3];
      if (t1 && t2) {
        const t1W = t1.offsetWidth;
        const t1H = t1.offsetHeight;
        const gapPx = t2.offsetLeft - (t1.offsetLeft + t1W);
        let ttTop = Math.max(0, Math.round((t1H - targetCap) / 2));
        let ttH = Math.round(targetSize * 0.145);
        let inkLeft = 0;
        let inkRight = t1W;
        try {
          const c = document.createElement('canvas');
          const cw = Math.ceil(t1W) + 8;
          const ch = Math.ceil(t1H) + 8;
          c.width = cw;
          c.height = ch;
          const ctx = c.getContext('2d');
          if (ctx) {
            ctx.font = `800 ${targetSize}px "Bricolage Grotesque", sans-serif`;
            ctx.textBaseline = 'alphabetic';
            ctx.fillStyle = '#fff';
            const m = ctx.measureText('T');
            const asc = m.actualBoundingBoxAscent || targetCap;
            const baselineY = Math.round(asc + 4);
            ctx.fillText('T', 4, baselineY);
            const colX = Math.round(4 + (m.width || cw * 0.5) * 0.22);
            const imgData = ctx.getImageData(colX, 0, 1, ch).data;
            let barTop = -1;
            let barBot = -1;
            for (let y = 0; y < ch; y++) {
              if (imgData[y * 4 + 3] > 210) {
                if (barTop < 0) barTop = y;
                barBot = y;
              } else if (barTop >= 0) {
                break;
              }
            }
            if (barTop >= 0 && barBot > barTop) {
              ttTop = Math.max(0, Math.round((t1H - asc) / 2) + (barTop - 4));
              ttH = Math.max(4, barBot - barTop + 1);
              const midRowY = Math.round((barTop + barBot) / 2);
              const rowData = ctx.getImageData(0, midRowY, cw, 1).data;
              let firstX = -1;
              let lastX = -1;
              for (let x = 0; x < cw; x++) {
                if (rowData[x * 4 + 3] > 200) {
                  if (firstX < 0) firstX = x;
                  lastX = x;
                }
              }
              if (firstX >= 0 && lastX > firstX) {
                inkLeft = Math.max(0, firstX - 4);
                inkRight = Math.min(t1W, lastX - 4 + 1);
              }
            }
          }
        } catch (_) {}

        const ttLeft = Math.floor(inkRight) - 4;
        const ttWidth = Math.ceil((t1W - inkRight) + gapPx + inkLeft) + 8;
        wrap.style.setProperty('--tt-left', `${ttLeft}px`);
        wrap.style.setProperty('--tt-width', `${ttWidth}px`);
        wrap.style.setProperty('--tt-top', `${ttTop}px`);
        wrap.style.setProperty('--tt-h', `${ttH}px`);
        wrap.style.setProperty('--tt-char-h', `${charH}px`);
        wrap.style.setProperty('--tt-bg-y', `${-ttTop}px`);
      }

      chars.forEach((ch, idx) => {
        if (ticks[idx]) {
          ticks[idx].style.left = `${Math.round(ch.offsetLeft)}px`;
        }
      });
    };

    fitWordmark();
    if (document.fonts && document.fonts.ready) {
      document.fonts.ready.then(() => {
        fitWordmark();
        if (window.ScrollTrigger) window.ScrollTrigger.refresh();
      });
    }
    if (typeof ResizeObserver !== 'undefined') {
      const ro = new ResizeObserver(() => {
        fitWordmark();
        if (window.ScrollTrigger) window.ScrollTrigger.refresh();
      });
      const container = wmHost.querySelector('.container');
      if (container) ro.observe(container);
    } else {
      window.addEventListener('resize', fitWordmark, { passive: true });
    }

    if (reduced || !window.gsap || !window.ScrollTrigger) {
      wrap.classList.add('is-aligned');
    } else {
      const gsap = window.gsap;
      gsap.registerPlugin(window.ScrollTrigger);
      const offsets = [
        [-42, -24, -14],
        [18, 28, 9],
        [-22, -32, 12],
        [26, 20, -10],
        [-18, 34, 15],
        [30, -22, -8],
        [44, 18, 11],
      ];

      const tl = gsap.timeline({
        scrollTrigger: {
          trigger: wmHost,
          start: 'top 98%',
          end: 'top 80%',
          scrub: 0.35,
          invalidateOnRefresh: true,
          onLeave: () => wrap.classList.add('is-aligned'),
          onEnterBack: () => wrap.classList.remove('is-aligned'),
        },
      });

      chars.forEach((ch, i) => {
        const [ox, oy, rot] = offsets[i];
        tl.fromTo(
          ch,
          { x: ox, y: oy, rotation: rot, opacity: 0.45 },
          { x: 0, y: 0, rotation: 0, opacity: 1, ease: 'none' },
          0,
        );
      });
    }
  }
}

function esc(s) {
  return String(s || '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}
