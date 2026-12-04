// Settliv Living Poster — Site Config (Source of Truth for Sets 1-3)
export const APP_URL = 'https://settliv.vercel.app';

export function appLink(go) {
  return `${APP_URL}?go=${encodeURIComponent(go)}`;
}

export const COLORS = {
  ink950: '#04060D',
  ink900: '#070B16',
  ink800: '#0D1426',
  white: '#F7FAFF',
  text2: '#A7B1C6',
  emerald: '#19E3A1',
  coral: '#FF6A55',
  paper: '#EEF2F7',
  paperInk: '#0A1020',
};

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
    h1Alt: 'Settle up. Then live.',
    sub: 'The free expense splitter for flatmates, trips and teams. Add a bill and Settliv works out who owes whom.',
    ctaPrimary: 'Create free account',
    ctaSecondary: 'Try it without signing up',
    micro: 'FREE CORE \u00B7 NO ADS',
    scrollCue: 'SCROLL',
  },
  settle: {
    eyebrow: 'SETTLE UP',
    titleA: 'Fewer',
    titleAAccent: 'payments.',
    body: 'Settliv nets out who owes whom, so the whole group settles in direct transfers.',
    titleB: 'Then pay by',
    titleBAccent: 'UPI.',
  },
  footer: {
    copyright: '\u00A9 2026 Settliv',
  },
};
