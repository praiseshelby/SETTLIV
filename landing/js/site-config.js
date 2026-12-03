// Settliv Static Landing — Single Source of Truth for Config, Tokens & Copy
export const APP_URL = 'https://settliv.vercel.app';

export function appLink(go) {
  return `${APP_URL}?go=${encodeURIComponent(go)}`;
}

export const COLORS = {
  ink: '#0A1033',
  ink2: '#3A4369',
  ink3: '#646E94',
  azure: '#1F5BFF',
  deepAzure: '#1237C9',
  cyan: '#12D6F5',
  lime: '#D4FF3A',
  mint: '#19D3A2',
  coral: '#FF5C47',
  cloud: '#F2F6FF',
  white: '#FFFFFF',
};

export const COPY = {
  nav: {
    features: 'Features',
    about: 'About',
    signIn: 'Sign in',
    createAccount: 'Create account',
  },
  hero: {
    h1Prefix: 'Who paid for the',
    h1Words: ['biryani', 'cab', 'chai', 'tickets', 'groceries', 'hotel', 'rent', 'movie night'],
    h1Alt: 'Your group chat is not a ledger.',
    sub: 'Settliv keeps the tab for every trip, flat and dinner, splits it fairly and settles via UPI. Free, in rupees, no ads.',
    ctaPrimary: 'Create free account',
    ctaSecondary: 'Try it without signing up',
    microcopy: 'Free core. No ads.',
  },
  story: {
    beats: [
      'The trip ends. The tab doesn\u2019t.',
      'Put it all in one place.',
      'Add it the way you say it.',
      'Settliv works out who owes whom.',
      'Pay by UPI. Done.',
      'All settled.',
    ],
    chatBubbles: [
      'who paid for the cab?',
      'i\u2019ll send it later',
      'wait, what was the total?',
      'did anyone pay the hotel?',
      'ok so everyone owes everyone',
    ],
    categories: ['Food', 'Rent', 'Travel', 'Stay', 'Groceries', 'Bills', 'Fun', 'Other'],
  },
  bento: {
    quickAdd: 'Type it like you\u2019d say it.',
    pasteSms: 'Paste the bank SMS. Skip the typing.',
    groups: 'Flatmates, trips, office lunches.',
    groupsSub: 'Invite by username, a join code or a link.',
    netting: 'Fewer payments, not more maths.',
    insights: 'See where the month went.',
    themes: 'Light or dark. Your call.',
  },
  simulator: {
    title: 'Don\u2019t trust us. Try the maths.',
    sub: 'Add who paid what. See who owes whom.',
    sampleHint: 'Sample amounts, edit anything',
    reset: 'Reset',
  },
  indiaFirst: {
    title: 'Built for how India pays.',
    sub: 'Rupees. Lakhs and crores. UPI.',
  },
  devices: {
    title: 'One account. Phone app and desktop web.',
    sub: 'Switch layouts after you sign in.',
  },
  free: {
    title: 'Free core. No ads. No upsells.',
  },
  finalCta: {
    title: 'Next trip, nobody has to keep score. Settliv does.',
  },
  about: {
    manifesto: 'Money between friends should be the easy part.',
    principles: [
      { title: 'Free core', body: 'Core splitting, groups and balances stay free.' },
      { title: 'No ads or upsells', body: 'No banners, no promoted loans, no clutter.' },
      { title: 'Private by default', body: 'Row-level security on cloud sync; demo mode stays on your device.' },
      { title: 'Made for India', body: 'Integer paise, Indian lakh/crore grouping and UPI settlement.' },
    ],
    builtWith: 'Built with Flutter and Supabase.',
  },
  footer: {
    copyright: '\u00A9 2026 Settliv',
  },
};
