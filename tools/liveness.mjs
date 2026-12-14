import { chromium } from './e2e/node_modules/playwright/index.mjs';

const BASE_URL = (process.argv[2] || process.env.BASE_URL || 'http://127.0.0.1:5173').replace(/\/$/, '');

async function launchBrowser() {
  for (const opts of [
    { headless: false, channel: 'msedge' },
    { headless: false, channel: 'chrome' },
    { headless: false },
  ]) {
    try {
      return await chromium.launch(opts);
    } catch (_) {}
  }
  console.warn('WARNING: Could not launch headed browser; falling back to headless Chromium.');
  return chromium.launch({ headless: true });
}

async function sampleDiffRatio(locator, samples = 16, intervalMs = 500) {
  await locator.scrollIntoViewIfNeeded();
  await locator.page().waitForTimeout(150);
  let prev = await locator.screenshot();
  let changed = 0;
  for (let i = 0; i < samples; i++) {
    await locator.page().waitForTimeout(intervalMs);
    const next = await locator.screenshot();
    if (!prev.equals(next)) changed++;
    prev = next;
  }
  return changed / samples;
}

const PROFILES = [
  { name: 'default', reduced: false, init: null, motionToggle: null },
  { name: 'os-reduced', reduced: true, init: null, motionToggle: null },
  { name: 'cores-2', reduced: false, init: () => Object.defineProperty(navigator, 'hardwareConcurrency', { get: () => 2 }), motionToggle: null },
  { name: 'mem-2', reduced: false, init: () => Object.defineProperty(navigator, 'deviceMemory', { get: () => 2 }), motionToggle: null },
  { name: 'motion-toggle', reduced: true, init: null, motionToggle: 'full' },
];

const browser = await launchBrowser();
const summary = [];
const allErrors = [];
let totalStuck = 0;

for (const prof of PROFILES) {
  const context = await browser.newContext({
    viewport: { width: 1440, height: 900 },
    reducedMotion: prof.reduced ? 'reduce' : 'no-preference',
  });
  if (prof.init) await context.addInitScript(prof.init);
  const page = await context.newPage();
  page.on('console', (m) => { if (m.type() === 'error') allErrors.push(`${prof.name}: ${m.text()}`); });
  page.on('pageerror', (e) => allErrors.push(`${prof.name}: ${e.message}`));

  // HOME (/)
  await page.goto(`${BASE_URL}/`, { waitUntil: 'networkidle' });
  if (prof.motionToggle === 'full') {
    await page.locator('#motion-toggle').scrollIntoViewIfNeeded();
    await page.locator('#motion-toggle').click();
    await page.waitForTimeout(200);
    await page.evaluate(() => window.scrollTo(0, 0));
    await page.waitForTimeout(200);
  }

  let homeStuck = 0;
  const check = (area, ratio, min = 0.8) => {
    if (ratio < min) {
      homeStuck++;
      console.error(`STUCK [${prof.name}] ${area}: ${Math.round(ratio * 100)}% < ${Math.round(min * 100)}%`);
    }
  };
  if (prof.name === 'default') {
    const tabs = await page.locator('.hero-tab').all();
    for (const tab of tabs) {
      const label = (await tab.textContent()).trim();
      await tab.click();
      await page.waitForTimeout(200);
      const r = await sampleDiffRatio(page.locator('#hero-stage-art'), 16, 500);
      check(`hero:${label}`, r, 0.5);
    }
  } else {
    const r = await sampleDiffRatio(page.locator('#hero-stage-art'), 16, 500);
    check('hero:active', r, 0.5);
  }

  check('ticker', await sampleDiffRatio(page.locator('#ticker'), 16, 500), 0.8);

  const bentoCells = await page.locator('#highlights .bento-cell').all();
  for (let i = 0; i < bentoCells.length; i++) {
    check(`bento-${i + 1}`, await sampleDiffRatio(bentoCells[i], 16, 500), 0.8);
  }

  check('doorway', await sampleDiffRatio(page.locator('#explore-doorway'), 16, 500), 0.5);

  // Scroll through whole page + footer settle + tab switch check
  await page.locator('#big-wordmark').scrollIntoViewIfNeeded();
  await page.waitForTimeout(350);
  const wmAligned = await page.locator('#big-wordmark .big-wm__wrap').evaluate((el) => {
    const chars = Array.from(el.querySelectorAll('.big-wm__char'));
    return chars.length === 7 && chars.every((c) => Math.abs(new DOMMatrixReadOnly(getComputedStyle(c).transform).m41) < 8);
  });
  if (!wmAligned) homeStuck++;

  await page.evaluate(() => {
    window.scrollTo(0, 0);
    Object.defineProperty(document, 'hidden', { configurable: true, get: () => true });
    document.dispatchEvent(new Event('visibilitychange'));
    Object.defineProperty(document, 'hidden', { configurable: true, get: () => false });
    document.dispatchEvent(new Event('visibilitychange'));
  });
  await page.waitForTimeout(250);
  if ((await sampleDiffRatio(page.locator('#hero-stage-art'), 16, 500)) < 0.5) homeStuck++;

  summary.push({ page: '/', profile: prof.name, stuck: homeStuck });
  totalStuck += homeStuck;

  // FEATURES (/features) - EVERY scene
  await page.goto(`${BASE_URL}/features`, { waitUntil: 'networkidle' });
  let featStuck = 0;
  const featArts = await page.locator('#features-list .stage-panel__art').all();
  if (featArts.length === 0) featStuck++;
  for (let i = 0; i < featArts.length; i++) {
    const r = await sampleDiffRatio(featArts[i], 16, 500);
    if (r < 0.5) {
      featStuck++;
      console.error(`STUCK [${prof.name}] /features scene-${i + 1}: ${Math.round(r * 100)}%`);
    }
  }
  summary.push({ page: '/features', profile: prof.name, stuck: featStuck });
  totalStuck += featStuck;

  // ABOUT (/about)
  await page.goto(`${BASE_URL}/about`, { waitUntil: 'networkidle' });
  await page.locator('#maker-name').scrollIntoViewIfNeeded();
  await page.waitForTimeout(400);
  const makerDrawn = await page.locator('#maker-name').evaluate((el) => el.classList.contains('is-drawn'));
  const aboutStuck = makerDrawn ? 0 : 1;
  summary.push({ page: '/about', profile: prof.name, stuck: aboutStuck });
  totalStuck += aboutStuck;

  await context.close();
}

await browser.close();

console.log('page\tprofile\tstuck');
for (const r of summary) {
  console.log(`${r.page}\t${r.profile}\t${r.stuck}`);
}
if (allErrors.length) {
  console.error('Console/Page errors:', allErrors);
  process.exit(1);
}
if (totalStuck > 0) {
  console.error(`FAILED: ${totalStuck} stuck scene(s) detected.`);
  process.exit(1);
}
console.log(`ALL LIVENESS CHECKS PASSED (${summary.length} page x profile entries, 0 stuck).`);
