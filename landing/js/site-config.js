// Settliv — Site Config & Verified Copy (SITE SPEC v2)
const isLocal = typeof window !== 'undefined' &&
  (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1');
export const APP_URL = isLocal ? 'http://localhost:8081' : 'https://settliv.vercel.app';
export const HERO_STAGE_SIDE = 'right'; // 'right' or 'left'

export function appLink(go) {
  return `${APP_URL}?go=${encodeURIComponent(go)}`;
}

export const COPY = {
  nav: {
    features: 'Features',
    about: 'About',
    tryIt: 'Try it',
    signIn: 'Sign in',
    createAccount: 'Create account',
  },
  hero: {
    lineA: 'We do the',
    rollerWords: ['splitting', 'settling', 'nudging', 'tracking', 'budgeting'],
    lineCPrefix: 'You do the',
    lineCAccent: 'living.',
    sub: 'The free expense splitter for flatmates, trips and teams. Add a bill and Settliv works out who owes whom.',
    ctaPrimary: 'Create free account',
    ctaSecondary: 'Try it without signing up',
    micro: 'FREE CORE \u00B7 NO ADS',
  },
  ticker: ['SPLIT', 'SETTLE', 'NUDGE', 'TRACK', 'BUDGET', 'INSIGHTS', 'GROUPS', 'UPI'],
  howItWorks: {
    eyebrow: 'HOW IT WORKS',
    titlePrefix: 'Three steps. No ',
    titleAccent: 'spreadsheets.',
    steps: [
      {
        title: 'Add the bill',
        body: 'Type a plain sentence, paste a bank SMS, or enter exact figures.',
      },
      {
        title: 'Split it fairly',
        body: 'Divide equally, by exact rupees, by percentage, or by shares.',
      },
      {
        title: 'Settle up',
        body: 'Net group balances into direct transfers and pay over UPI or cash.',
      },
    ],
  },
  features: [
    {
      id: 'split',
      theme: 'ink-900',
      side: 'right',
      eyebrow: 'SPLITS',
      titlePrefix: 'Split any ',
      titleAccent: 'bill.',
      body: 'Not every expense is an even four-way split. Pick the rule that matches the receipt, down to exact integer paise.',
      specs: [
        'MODES: Equal, exact, percentage, or shares',
        'PRECISION: Integer paise with deterministic remainder',
        'CURRENCY: Rupees with Indian lakh/crore grouping',
      ],
      scene: 'split',
    },
    {
      id: 'capture',
      theme: 'paper',
      side: 'left',
      eyebrow: 'CAPTURE',
      titlePrefix: 'Type it. Or ',
      titleAccent: 'paste.',
      body: 'Log an expense with a plain sentence in Quick add, or paste a bank SMS to fill amount, merchant and date automatically.',
      specs: [
        'QUICK ADD: Reads amounts, people, and category on-device',
        'PASTE SMS: Extracts amount, merchant, and date (review before saving)',
        'ANDROID ONLY: Optional opt-in SMS suggestions',
      ],
      scene: 'quickadd',
      toggleScene: { id: 'sms', labelA: 'Quick add', labelB: 'Paste SMS' },
    },
    {
      id: 'groups',
      theme: 'ink-800',
      side: 'right',
      eyebrow: 'GROUPS',
      titlePrefix: 'Invite your ',
      titleAccent: 'people.',
      body: 'Keep flatmates, weekend trips and office lunches in separate ledgers. New members join with a link, code or username.',
      specs: [
        'INVITES: Username, 8-character join code, or share link',
        'CONTROL: Accept or decline invites before joining',
        'DEMO: Guest mode stays on your device; groups need an account',
      ],
      scene: 'groups',
    },
    {
      id: 'settle',
      theme: 'paper',
      side: 'left',
      eyebrow: 'SETTLE & UPI',
      titlePrefix: 'Fewer ',
      titleAccent: 'payments.',
      body: 'Instead of everyone paying everyone back, Settliv nets group balances into direct transfers. Pay via UPI or mark cash settled.',
      specs: [
        'NETTING: Simplifies group debts into direct transfers',
        'UPI FLOW: Opens your UPI app with amount prefilled (copies UPI ID on desktop)',
        'REMINDERS: Copy a nudge message for pending balances',
      ],
      scene: 'settle',
      toggleScene: { id: 'upi', labelA: 'Debt netting', labelB: 'Pay by UPI' },
    },
    {
      id: 'insights',
      theme: 'ink-900',
      side: 'right',
      eyebrow: 'INSIGHTS',
      titlePrefix: 'See where it ',
      titleAccent: 'went.',
      body: 'Review monthly spending across categories, spot your busiest days, and set budgets without exporting a single CSV.',
      specs: [
        'OVERVIEW: Category breakdown and Month in review',
        'BUDGETS: Track monthly limits against actual spend',
        'THEMES: Light and dark modes across phone and web',
      ],
      scene: 'insights',
    },
  ],
  footer: {
    copyright: '\u00A9 2026 Settliv',
  },
};
