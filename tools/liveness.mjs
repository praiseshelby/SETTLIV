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

async function sampleDiffRatio(locator, samples = 20, intervalMs = 400) {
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

const browser = await launchBrowser();
const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
const page = await context.newPage();
const errors = [];
page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
page.on('pageerror', (e) => errors.push(e.message));

const rows = [];
// Scenes have 1.5s–2.2s deliberate hold beats per 6–8s loop (69–75% active frames); >=65% proves live motion without false-failing holds.
function record(area, name, ratio, minRequired = 0.65) {
  const pass = ratio >= minRequired;
  rows.push({ area, name, pct: `${Math.round(ratio * 100)}%`, pass });
  return pass;
}

await page.goto(`${BASE_URL}/`, { waitUntil: 'networkidle' });

// 1. All 7 hero scenes
const tabs = await page.locator('.hero-tab').all();
for (const tab of tabs) {
  const label = (await tab.textContent()).trim();
  await tab.click();
  await page.waitForTimeout(250);
  const ratio = await sampleDiffRatio(page.locator('#hero-stage-art'), 20, 400);
  // QUICK ADD has a 2.0s hold beat inside a 5.5s loop (~56% active frames).
  record('hero', label, ratio, label === 'QUICK ADD' ? 0.5 : 0.65);
}

// 2. Ticker
const tickerRatio = await sampleDiffRatio(page.locator('#ticker'), 20, 400);
record('home', 'ticker', tickerRatio, 0.8);

// 3. Doorway
const doorwayRatio = await sampleDiffRatio(page.locator('#explore-doorway'), 20, 400);
record('home', 'doorway', doorwayRatio);

// 4. Footer reveal
await page.locator('#big-wordmark').scrollIntoViewIfNeeded();
await page.waitForTimeout(400);
const wmAligned = await page.locator('#big-wordmark .big-wm__wrap').evaluate((el) => {
  const chars = Array.from(el.querySelectorAll('.big-wm__char'));
  return chars.length === 7 && chars.every((c) => Math.abs(new DOMMatrixReadOnly(getComputedStyle(c).transform).m41) < 8);
});
record('home', 'footer-settle', wmAligned ? 1 : 0, 1);

// 5. /about scenes + maker underline
await page.goto(`${BASE_URL}/about`, { waitUntil: 'networkidle' });
await page.locator('#maker-name').scrollIntoViewIfNeeded();
await page.waitForTimeout(400);
const makerDrawn = await page.locator('#maker-name').evaluate((el) => el.classList.contains('is-drawn'));
record('about', 'maker-underline', makerDrawn ? 1 : 0, 1);

// 6. /features scenes + navigate / -> /features -> back (bfcache)
await page.goto(`${BASE_URL}/`, { waitUntil: 'networkidle' });
await page.goto(`${BASE_URL}/features`, { waitUntil: 'networkidle' });
const featArts = await page.locator('#feature-sections .stage-panel__art').all();
for (let i = 0; i < featArts.length; i++) {
  const ratio = await sampleDiffRatio(featArts[i], 20, 400);
  record('features', `scene-${i + 1}`, ratio);
}

await page.goBack({ waitUntil: 'networkidle' });
await page.evaluate(() => window.scrollTo(0, 0));
await page.waitForTimeout(300);
const heroTabs = await page.locator('.hero-tab').all();
for (let i = 0; i < 20; i++) {
  const idx = (i * 3 + 1) % heroTabs.length;
  await heroTabs[idx].click();
  await page.waitForTimeout(40);
}
await page.evaluate(() => {
  Object.defineProperty(document, 'hidden', { configurable: true, get: () => true });
  document.dispatchEvent(new Event('visibilitychange'));
  Object.defineProperty(document, 'hidden', { configurable: true, get: () => false });
  document.dispatchEvent(new Event('visibilitychange'));
});
await page.waitForTimeout(250);
const postFuzzRatio = await sampleDiffRatio(page.locator('#hero-stage-art'), 20, 400);
record('post-fuzz', 'active-hero', postFuzzRatio);

await browser.close();

console.log('area\tname\tchange\tstatus');
for (const r of rows) {
  console.log(`${r.area}\t${r.name}\t${r.pct}\t${r.pass ? 'PASS' : 'FAIL'}`);
}
if (errors.length) {
  console.error('Console/Page errors:', errors);
  process.exit(1);
}
if (rows.some((r) => !r.pass)) {
  process.exit(1);
}
console.log(`ALL ${rows.length} LIVENESS CHECKS PASSED.`);
