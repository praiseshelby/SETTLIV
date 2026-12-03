import { COLORS, COPY } from './site-config.js';

const BEAT_DESCRIPTIONS = [
  'Five chats, three currencies in your head, and nobody remembers who paid the driver.',
  'Open a group once. Every bill, split and note lives in one shared ledger.',
  'Type "dinner 800 split 4" or paste a bank SMS. Rule-based parsing fills the fields.',
  'Group debts are netted into direct transfers so there are fewer payments to make.',
  'Open your UPI app with the amount prefilled, or mark cash settled in one tap.',
  'Every rupee accounted for. Zero awkward follow-ups.',
];

export function initStory({ heroApi } = {}) {
  const section = document.getElementById('story');
  const marquee = document.getElementById('marquee');

  if (marquee) {
    renderMarquee(marquee);
  }
  if (!section) return;

  renderStoryMarkup(section);

  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduced || !window.gsap || !window.ScrollTrigger) {
    section.style.backgroundColor = COLORS.mint;
    section.classList.add('is-ink');
    return;
  }

  const gsap = window.gsap;
  const ScrollTrigger = window.ScrollTrigger;
  gsap.registerPlugin(ScrollTrigger);

  const beats = Array.from(section.querySelectorAll('.story__beat'));
  const panels = Array.from(section.querySelectorAll('.story-panel'));
  const pips = Array.from(section.querySelectorAll('.story__pip'));
  const bgInterp = gsap.utils.interpolate([COLORS.azure, COLORS.cyan, COLORS.mint]);

  let currentIdx = 0;
  const setBeat = (idx) => {
    if (idx === currentIdx) return;
    currentIdx = idx;
    beats.forEach((b, i) => b.classList.toggle('is-active', i === idx));
    panels.forEach((p, i) => p.classList.toggle('is-active', i === idx));
    pips.forEach((pip, i) => pip.classList.toggle('is-active', i === idx));
  };

  ScrollTrigger.create({
    trigger: section,
    start: 'top top',
    end: 'bottom bottom',
    pin: '.story__pin',
    scrub: 0.6,
    onUpdate: (self) => {
      const p = self.progress;
      section.style.backgroundColor = bgInterp(p);
      section.classList.toggle('is-ink', p >= 0.3);
      if (heroApi && typeof heroApi.setSettle === 'function') {
        heroApi.setSettle(p);
      }
      const idx = Math.min(5, Math.floor(p * 6));
      setBeat(idx);
    },
  });
}

function renderStoryMarkup(section) {
  const beatsHtml = COPY.story.beats
    .map(
      (title, i) => `
        <article class="story__beat${i === 0 ? ' is-active' : ''}">
          <h2 class="story__title">${title}</h2>
          <p class="story__desc">${BEAT_DESCRIPTIONS[i]}</p>
        </article>
      `,
    )
    .join('');

  const pipsHtml = COPY.story.beats
    .map((_, i) => `<span class="story__pip${i === 0 ? ' is-active' : ''}"></span>`)
    .join('');

  const bubblesHtml = COPY.story.chatBubbles
    .map((line) => `<div class="story-bubble">${line}</div>`)
    .join('');

  section.innerHTML = `
    <div class="story__pin">
      <div class="container">
        <div class="grid-12 story__grid">
          <div class="story__copy">
            <p class="eyebrow">From chaos to settled</p>
            <div class="story__progress" aria-hidden="true">${pipsHtml}</div>
            <div class="story__beats">${beatsHtml}</div>
          </div>

          <div class="story__stage">
            <div class="story-panel is-active">
              <div class="story-bubbles">${bubblesHtml}</div>
            </div>

            <div class="story-panel">
              <div class="story-phone">
                <img src="/assets/screens/groups_app.png" alt="Settliv Groups screen" width="585" height="1266" loading="lazy" decoding="async">
              </div>
            </div>

            <div class="story-panel">
              <div class="story-phone">
                <img src="/assets/screens/quick_add_app.png" alt="Settliv Quick add screen" width="585" height="1266" loading="lazy" decoding="async">
              </div>
              <div class="story-callout">dinner 800 split 4 &rarr; &#8377;200 each</div>
            </div>

            <div class="story-panel">
              <div class="story-netting">
                <svg viewBox="0 0 420 210" width="100%" height="auto" role="img" aria-label="Group balances netted into fewer direct payments">
                  <rect x="16" y="26" width="140" height="24" rx="8" fill="#19D3A2"/>
                  <rect x="16" y="70" width="96" height="24" rx="8" fill="#FF5C47"/>
                  <rect x="16" y="114" width="118" height="24" rx="8" fill="#FF5C47"/>
                  <rect x="16" y="158" width="76" height="24" rx="8" fill="#19D3A2"/>
                  <path d="M180 82 C230 82, 230 52, 280 52" stroke="#0A1033" stroke-width="3" fill="none" stroke-linecap="round"/>
                  <path d="M180 126 C230 126, 230 156, 280 156" stroke="#0A1033" stroke-width="3" fill="none" stroke-linecap="round"/>
                  <rect x="288" y="34" width="116" height="36" rx="10" fill="#1F5BFF"/>
                  <text x="346" y="57" text-anchor="middle" fill="#FFFFFF" font-family="Plus Jakarta Sans, sans-serif" font-size="13" font-weight="700">Direct pay 1</text>
                  <rect x="288" y="138" width="116" height="36" rx="10" fill="#1F5BFF"/>
                  <text x="346" y="161" text-anchor="middle" fill="#FFFFFF" font-family="Plus Jakarta Sans, sans-serif" font-size="13" font-weight="700">Direct pay 2</text>
                </svg>
              </div>
            </div>

            <div class="story-panel">
              <div class="story-upi-card">
                <div class="story-upi-ripple" aria-hidden="true"></div>
                <p class="eyebrow" style="color: var(--azure); margin-bottom: 8px;">UPI SETTLEMENT</p>
                <p style="font-family: var(--font-display); font-size: 38px; font-weight: 800; margin: 0 0 8px;">&#8377;640</p>
                <p style="margin: 0; font-size: 14px; color: var(--ink-2); font-weight: 600;">Prefilled in your UPI app</p>
              </div>
            </div>

            <div class="story-panel">
              <div class="story-settled-badge">
                <p class="story-settled-badge__amount">&#8377;0</p>
                <p style="margin: 0; font-weight: 700; color: var(--ink-2);">All settled</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  `;
}

function renderMarquee(marquee) {
  const items = COPY.story.categories
    .map((cat) => `<span class="marquee__item">${cat}</span><span class="marquee__dot" aria-hidden="true"></span>`)
    .join('');

  marquee.innerHTML = `
    <div class="marquee__track">
      <div class="marquee__group">${items}</div>
      <div class="marquee__group" aria-hidden="true">${items}</div>
    </div>
  `;

  const io = new IntersectionObserver(
    (entries) => {
      marquee.classList.toggle('is-paused', !entries[0]?.isIntersecting);
    },
    { threshold: 0.01 },
  );
  io.observe(marquee);
}
