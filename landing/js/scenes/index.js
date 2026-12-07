import { mount as mountSplit } from './split.js';
import { mount as mountSettle } from './settle.js';
import { mount as mountUpi } from './upi.js';
import { mount as mountQuickAdd } from './quickadd.js';
import { mount as mountSms } from './sms.js';
import { mount as mountGroups } from './groups.js';
import { mount as mountInsights } from './insights.js';
import { mount as mountThemes } from './themes.js';
import { mount as mountPrivacy } from './privacy.js';

export const SCENES = {
  split: {
    tab: 'SPLIT',
    bgToken: 'emerald',
    title: 'Split any bill.',
    sub: 'Equal, exact, percentage or shares.',
    mount: mountSplit,
  },
  settle: {
    tab: 'SETTLE',
    bgToken: 'ink-800',
    title: 'Debts are netted.',
    sub: 'Debts are netted before anyone pays.',
    mount: mountSettle,
  },
  upi: {
    tab: 'UPI',
    bgToken: 'emerald',
    title: 'Settle over UPI.',
    sub: 'Opens your UPI app with the amount prefilled.',
    mount: mountUpi,
  },
  quickadd: {
    tab: 'QUICK ADD',
    bgToken: 'paper',
    title: 'Type it. It\u2019s logged.',
    sub: 'Quick add reads plain sentences.',
    mount: mountQuickAdd,
  },
  sms: {
    tab: 'SMS',
    bgToken: 'coral',
    title: 'Paste the SMS.',
    sub: 'Amount, merchant and date, filled in.',
    mount: mountSms,
  },
  groups: {
    tab: 'GROUPS',
    bgToken: 'ink-700',
    title: 'Invite your people.',
    sub: 'By username, join code or link.',
    mount: mountGroups,
  },
  insights: {
    tab: 'INSIGHTS',
    bgToken: 'ink-900',
    title: 'See where it went.',
    sub: 'Monthly overview, categories and budgets.',
    mount: mountInsights,
  },
  themes: {
    tab: 'THEMES',
    bgToken: 'paper',
    title: 'Light or dark.',
    sub: 'Switch themes anytime in Settings.',
    mount: mountThemes,
  },
  privacy: {
    tab: 'PRIVACY',
    bgToken: 'ink-900',
    title: 'Private by default.',
    sub: 'Row-level security on cloud sync; demo stays on-device.',
    mount: mountPrivacy,
  },
};

export const HERO_SCENE_ORDER = ['split', 'settle', 'upi', 'quickadd', 'sms', 'groups', 'insights'];
