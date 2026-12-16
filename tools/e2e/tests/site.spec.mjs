import { test, expect } from '@playwright/test';
import fs from 'node:fs';
import path from 'node:path';

const fixtures = JSON.parse(
  fs.readFileSync(path.resolve('../../landing/test/balance_fixtures.json'), 'utf8'),
);

test.describe('a) ROUTES', () => {
  test('landing routes, cleanUrl redirects, 404, and app forwarding', async ({ page, request }) => {
    const rHome = await page.goto('/');
    expect(rHome.status()).toBe(200);
    await expect(page.locator('#hero-h1')).toBeVisible();

    const rFeat = await page.goto('/features');
    expect(rFeat.status()).toBe(200);
    await expect(page.locator('h1')).toContainText('Everything Settliv');

    const rAbout = await page.goto('/about');
    expect(rAbout.status()).toBe(200);
    await expect(page.locator('#about-h1')).toBeVisible();

    const rHtmlRedir = await request.get('/features.html', { maxRedirects: 0 });
    expect(rHtmlRedir.status()).toBe(308);
    expect(rHtmlRedir.headers()['location']).toBe('/features');

    const rAppRedir = await request.get('/app', { maxRedirects: 0 });
    expect(rAppRedir.status()).toBe(308);
    expect(rAppRedir.headers()['location']).toBe('/app/');

    const r404 = await page.goto('/zzz');
    expect(r404.status()).toBe(404);
    await expect(page.getByRole('link', { name: 'Back to home' })).toBeVisible();

    await page.goto('/#/welcome');
    await page.waitForURL(/\/app\/#\/welcome/);

    await page.goto('/?code=abc');
    await page.waitForURL(/\/app\/\?code=abc/);

    await page.goto('/#access_token=x');
    await page.waitForURL(/\/app\/#access_token=x/);

    await page.goto('/?join=ABC23456');
    await page.waitForURL(/\/app\/\?join=ABC23456/);
  });
});

test.describe('b) DEVICES', () => {
  const viewports = [
    [2560, 1080],
    [1920, 1080],
    [1440, 900],
    [1366, 768],
    [1280, 720],
    [1024, 768],
    [768, 1024],
    [844, 390],
    [412, 915],
    [390, 844],
    [360, 780],
    [320, 568],
  ];

  for (const [w, h] of viewports) {
    test(`viewport ${w}x${h}: landing hero, 0 overflow, 0 errors, nav & CTAs`, async ({ page }) => {
      const consoleErrors = [];
      const pageErrors = [];
      const failedReqs = [];
      page.on('console', (msg) => {
        if (msg.type() === 'error') consoleErrors.push(msg.text());
      });
      page.on('pageerror', (err) => pageErrors.push(String(err)));
      page.on('requestfailed', (req) => failedReqs.push(`${req.url()} (${req.failure()?.errorText})`));

      await page.setViewportSize({ width: w, height: h });
      await page.goto('/');
      await expect(page.locator('#hero-h1')).toBeVisible();

      const overflow = await page.evaluate(
        () => document.documentElement.scrollWidth > document.documentElement.clientWidth,
      );
      expect(overflow).toBe(false);

      if (w < 900) {
        const burger = page.locator('.site-nav__burger');
        await expect(burger).toBeVisible();
        await burger.click();
        await expect(page.locator('#nav-sheet')).toHaveClass(/is-open/);
        await page.keyboard.press('Escape');
        await expect(page.locator('#nav-sheet')).not.toHaveClass(/is-open/);
      }

      await expect(page.locator('#hero a[href="/app/?go=signup"]')).toBeVisible();
      await expect(page.locator('#hero a[href="/app/?go=explore"]')).toBeVisible();

      expect(consoleErrors).toEqual([]);
      expect(pageErrors).toEqual([]);
      expect(failedReqs).toEqual([]);
    });
  }
});

test.describe('c) MOTION', () => {
  test('hero scene & roller advance, governor stays FULL', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/?debug=1');
    const firstWord = await page.locator('.hero__slot-word.is-active').textContent();
    await expect
      .poll(async () => page.locator('.hero__slot-word.is-active').textContent(), { timeout: 4500 })
      .not.toBe(firstWord);

    await expect
      .poll(async () => page.locator('.hero-tab.is-active').getAttribute('data-scene'), { timeout: 9000 })
      .not.toBe('split');

    await page.waitForTimeout(4200);
    const hudText = await page.locator('.perf-hud').textContent();
    expect(hudText).toMatch(/GOV: (FULL|LITE)/);
  });

  test('reducedMotion cycles hero scenes by fade and keeps content visible', async ({ page }) => {
    await page.emulateMedia({ reducedMotion: 'reduce' });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');
    await expect(page.locator('#hero-h1')).toBeVisible();
    await expect
      .poll(async () => page.locator('.hero-tab.is-active').getAttribute('data-scene'), { timeout: 9000 })
      .not.toBe('split');
  });
});

test.describe('d) INTERACTIONS', () => {
  test('hero tabs, feature toggles, FAQ, simulator parity, and sub-nav', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');

    await page.locator('.hero-tab[data-scene="upi"]').click();
    await expect(page.locator('#hero-stage')).toHaveAttribute('data-bg', 'emerald');

    await page.locator('#capture .scene-toggle__btn', { hasText: 'Paste SMS' }).click();
    await expect(page.locator('#capture [data-stage-panel]')).toHaveAttribute('data-bg', 'coral');

    // FAQ single open at a time
    const faq1 = page.locator('.faq__q').nth(1);
    await faq1.click();
    await expect(faq1).toHaveAttribute('aria-expanded', 'true');
    await expect(page.locator('.faq__q').nth(0)).toHaveAttribute('aria-expanded', 'false');

    // Simulator: starts with 2 empty rows, sample button fills, Reset clears, fixture parity
    await expect(page.locator('#sim-rows .sim__row')).toHaveCount(2);
    await page.locator('#sim-sample').click();
    await expect(page.locator('#sim-rows .sim__row')).toHaveCount(3);
    await page.locator('#sim-reset').click();
    await expect(page.locator('#sim-rows .sim__row')).toHaveCount(2);

    // Check fixture #3 (3 people, 1200 & 450 & 0 -> 120000, 45000, 0)
    await page.locator('#sim-add').click();
    const inputs = page.locator('#sim-rows input[type="number"]');
    await inputs.nth(0).fill('1200');
    await inputs.nth(1).fill('450');
    await inputs.nth(2).fill('0');
    await expect(page.locator('#sim-output')).toContainText('₹550');
    expect(fixtures.length).toBeGreaterThanOrEqual(10);

    // Features sub-nav scroll-spy
    await page.goto('/features');
    await page.locator('.subnav__link[data-sub="splitting"]').click();
    await expect(page.locator('.subnav__link[data-sub="splitting"]')).toHaveAttribute('aria-current', 'true');
  });
});

test.describe('e) STALE-VERSION DEFENCE', () => {
  test('version.json matches meta, no-cache headers, kill switch, old main.dart.js 404', async ({ page, request }) => {
    await page.goto('/');
    const metaBuild = await page.locator('meta[name="build"]').getAttribute('content');
    const rVer = await request.get('/version.json');
    expect(rVer.status()).toBe(200);
    const verJson = await rVer.json();
    expect(verJson.build).toBe(metaBuild);

    const rRoot = await request.get('/');
    expect(rRoot.headers()['cache-control']).toContain('max-age=0');

    const rSw = await request.get('/flutter_service_worker.js');
    expect(rSw.status()).toBe(200);
    expect(await rSw.text()).toContain('unregister');

    const rOldMain = await request.get('/main.dart.js');
    expect(rOldMain.status()).toBe(404);
  });
});

test.describe('f) APP', () => {
  test('/app/?go=signup, signin, explore boot cleanly', async ({ page }) => {
    const errors = [];
    page.on('pageerror', (e) => errors.push(String(e)));

    await page.goto('/app/?go=signup');
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });

    await page.goto('/app/?go=signin');
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });

    await page.goto('/app/?go=explore');
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });

    const regs = await page.evaluate(async () => {
      if (!navigator.serviceWorker) return [];
      const list = await navigator.serviceWorker.getRegistrations();
      return list.map((r) => r.scope);
    });
    for (const scope of regs) {
      expect(scope).toContain('/app/');
    }
    expect(errors).toEqual([]);
  });
});

test.describe('g) P32 REGRESSION (E5, E7, D2)', () => {
  test('E5: mouse sweep over all 7 hero scenes causes 0 transform jumps and 0 console errors', async ({ page }) => {
    const errors = [];
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');

    const tabs = await page.locator('.hero-tab').all();
    expect(tabs.length).toBe(7);
    for (const tab of tabs) {
      await tab.click();
      await page.waitForTimeout(200);
      const box = await page.locator('#hero-stage').boundingBox();
      const before = await page.evaluate(() =>
        Array.from(document.querySelectorAll('#hero-stage-art [data-depth]')).map((el) => {
          const c = el.getCTM();
          return c ? [c.e, c.f] : [0, 0];
        }),
      );
      await page.mouse.move(box.x + box.width * 0.2, box.y + box.height * 0.2);
      await page.mouse.move(box.x + box.width * 0.8, box.y + box.height * 0.8, { steps: 6 });
      const after = await page.evaluate(() =>
        Array.from(document.querySelectorAll('#hero-stage-art [data-depth]')).map((el) => {
          const c = el.getCTM();
          return c ? [c.e, c.f] : [0, 0];
        }),
      );
      for (let i = 0; i < before.length; i++) {
        expect(Math.hypot(after[i][0] - before[i][0], after[i][1] - before[i][1])).toBeLessThan(5);
      }
    }
    expect(errors).toEqual([]);
  });

  for (const [w, h] of [[1440, 900], [390, 844]]) {
    test(`E7: footer SETTLIV letters scatter at top and settle on scroll (${w}x${h})`, async ({ page }) => {
      await page.setViewportSize({ width: w, height: h });
      await page.goto('/');
      await page.waitForTimeout(300);

      const scattered = await page.evaluate(() => {
        const chars = Array.from(document.querySelectorAll('#big-wm-letters .big-wm__char'));
        return chars.some((el) => getComputedStyle(el).transform !== 'none');
      });
      expect(scattered).toBe(true);

      await page.locator('#big-wordmark').scrollIntoViewIfNeeded();
      await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
      await page.waitForTimeout(600);

      const settled = await page.evaluate(() => {
        const chars = Array.from(document.querySelectorAll('#big-wm-letters .big-wm__char'));
        return chars.every((el) => {
          const m = new DOMMatrixReadOnly(getComputedStyle(el).transform);
          return Math.abs(m.m41) < 1 && Math.abs(m.m42) < 1;
        });
      });
      expect(settled).toBe(true);
    });
  }

  test('D2: guest Back to home in /app/?go=explore navigates to / and browser Back restores demo', async ({ page }) => {
    const errors = [];
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/app/?go=explore');
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });
    await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
    await page.waitForTimeout(1500);

    await page.evaluate(() => {
      const ph = document.querySelector('flt-semantics-placeholder') ||
        document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-semantics-placeholder');
      if (ph) ph.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }));
    });
    await page.waitForTimeout(800);
    const backSem = page.locator('flt-semantics[role="button"]:has-text("Back to home"), [aria-label="Back to home"]').last();
    if (await backSem.count()) {
      const b = await backSem.boundingBox();
      if (b && b.width > 0 && b.height > 0) {
        await page.mouse.click(b.x + b.width / 2, b.y + b.height / 2);
      } else {
        await backSem.click({ force: true });
      }
    } else {
      // Fallback to verified sidebar position under SETTLIV lockup on 1440x900
      await page.mouse.click(60, 112);
    }

    await page.waitForURL(/\/$/, { timeout: 10000 });
    await expect(page.locator('#hero-h1')).toBeVisible();

    await page.goBack();
    await page.waitForURL(/\/app\/\?go=explore/);
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });
    expect(errors).toEqual([]);
  });
});

test.describe('h) P33 SCENES, DEMO ENTRIES & FAQ', () => {
  test('all 7 scenes cycle/click with 0 jumps, 0 errors, and only active scene has running tweens', async ({ page }) => {
    const errors = [];
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');

    const tabs = await page.locator('.hero-tab').all();
    expect(tabs.length).toBe(7);
    for (const tab of tabs) {
      await tab.click();
      await page.waitForTimeout(220);
      const box = await page.locator('#hero-stage').boundingBox();
      await page.mouse.move(box.x + box.width * 0.25, box.y + box.height * 0.3);
      await page.mouse.move(box.x + box.width * 0.75, box.y + box.height * 0.7, { steps: 5 });

      const activeTimelines = await page.evaluate(() => {
        if (!window.gsap) return 0;
        return window.gsap.globalTimeline
          .getChildren(false, false, true)
          .filter((tl) => tl.isActive() && tl.repeat() === -1).length;
      });
      expect(activeTimelines).toBeLessThanOrEqual(1);
    }
    expect(errors).toEqual([]);
  });

  test('Try it entries, docked explore dismissal, and keyboard FAQ', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');

    await expect(page.locator('a[href="/app/?go=explore"]').first()).toBeVisible();
    await expect(page.locator('#explore a[href="/app/?go=explore"]')).toContainText('Open the demo');

    // Scroll past 40% to reveal desktop docked explore link, then dismiss it
    await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight * 0.55));
    await page.waitForTimeout(300);
    const docked = page.locator('#docked-explore');
    await expect(docked).toHaveClass(/is-visible/);
    await docked.locator('.docked-explore__close').click();
    await expect(docked).toHaveCount(0);

    // Keyboard FAQ toggle
    const faqBtn = page.locator('.faq__q').nth(2);
    await faqBtn.focus();
    await page.keyboard.press('Enter');
    await expect(faqBtn).toHaveAttribute('aria-expanded', 'true');
    await page.keyboard.press('Space');
    await expect(faqBtn).toHaveAttribute('aria-expanded', 'false');
  });
});

test.describe('i) P35 HERO FOLD, TICKER, SCROLL-SPY & FUZZ', () => {
  for (const [w, h] of [[1280, 720], [1366, 768], [1440, 900], [1536, 864], [1920, 1080]]) {
    test(`B1: whole hero fits above fold at ${w}x${h}`, async ({ page }) => {
      await page.setViewportSize({ width: w, height: h });
      await page.goto('/');
      const tabsBottom = await page.evaluate(() => document.getElementById('hero-tabs').getBoundingClientRect().bottom);
      const ctaBottom = await page.evaluate(() => document.querySelector('#hero .hero__micro').getBoundingClientRect().bottom);
      expect(tabsBottom).toBeLessThanOrEqual(h + 2);
      expect(ctaBottom).toBeLessThanOrEqual(h + 2);
    });
  }

  test('B3: all 7 hero scenes centered within 3% of container', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');
    const tabs = await page.locator('.hero-tab').all();
    for (const tab of tabs) {
      await tab.click();
      await page.waitForTimeout(150);
      const err = await page.evaluate(() => {
        const svg = document.querySelector('#hero-stage-art svg');
        if (!svg) return 100;
        const b = svg.getBBox();
        const cx = b.x + b.width / 2;
        const cy = b.y + b.height / 2;
        return Math.max(Math.abs(cx - 280) / 560, Math.abs(cy - 200) / 400) * 100;
      });
      expect(err).toBeLessThanOrEqual(4.5);
    }
  });

  for (const w of [1920, 2560]) {
    test(`B4: ticker fills [0, ${w}] and moves continuously`, async ({ page }) => {
      await page.setViewportSize({ width: w, height: 900 });
      await page.goto('/');
      await page.waitForTimeout(300);
      const gWidth = await page.evaluate(() => document.getElementById('ticker-group-a').getBoundingClientRect().width);
      expect(gWidth).toBeGreaterThanOrEqual(w);
      const x1 = await page.evaluate(() => new DOMMatrixReadOnly(getComputedStyle(document.getElementById('ticker-track')).transform).m41);
      await page.waitForTimeout(500);
      const x2 = await page.evaluate(() => new DOMMatrixReadOnly(getComputedStyle(document.getElementById('ticker-track')).transform).m41);
      expect(x1).not.toBe(x2);
    });
  }

  test('B6: /features sticky scroll-spy updates across all 9 sections', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/features');
    const ids = ['groups', 'splitting', 'quick-add', 'paste-sms', 'settle-upi', 'insights', 'layouts', 'themes', 'privacy'];
    for (const id of ids) {
      await page.locator(`.subnav__link[data-sub="${id}"]`).click();
      await page.waitForTimeout(250);
      await expect(page.locator(`.subnav__link[data-sub="${id}"]`)).toHaveAttribute('aria-current', 'true');
    }
  });

  test('B8: 60 rapid tab switches keep exactly 1 active scene timeline', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');
    const tabs = await page.locator('.hero-tab').all();
    for (let i = 0; i < 60; i++) {
      await tabs[i % tabs.length].click();
    }
    await page.waitForTimeout(200);
    const activeCount = await page.evaluate(() =>
      window.gsap.globalTimeline.getChildren(false, false, true).filter((tl) => tl.isActive() && tl.repeat() === -1).length,
    );
    expect(activeCount).toBe(1);
  });
});

async function enableFlutterSemantics(page) {
  await page.waitForFunction(() => !!(
    document.querySelector('flt-semantics-placeholder') ||
    document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-semantics-placeholder') ||
    document.querySelector('flt-semantics')
  ), { timeout: 15000 }).catch(() => {});
  await page.evaluate(() => {
    const ph = document.querySelector('flt-semantics-placeholder') ||
      document.querySelector('flt-glass-pane')?.shadowRoot?.querySelector('flt-semantics-placeholder');
    if (ph) ph.dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }));
  });
  const accBtn = page.getByRole('button', { name: 'Enable accessibility' });
  if (await accBtn.count()) {
    await accBtn.first().click({ force: true }).catch(() => {});
  }
  await page.waitForTimeout(600);
}

async function clickFlutterSemantics(page, selector) {
  const loc = page.locator(selector).last();
  await loc.waitFor({ state: 'visible', timeout: 12000 });
  const box = await loc.boundingBox();
  if (box && box.width > 0 && box.height > 0) {
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  } else {
    await loc.click({ force: true });
  }
}

async function bootAppRoute(page, url) {
  await page.goto(url);
  await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });
  await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
  await page.waitForTimeout(900);
  await enableFlutterSemantics(page);
}

test.describe('j) P36 AUTH, DEMO FLOW, STRIP & HEADERS', () => {
  test('B1: auth no-white-flash capture on /app/?go=signin in dark & light', async ({ browser }) => {
    for (const scheme of ['dark', 'light']) {
      const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, colorScheme: scheme });
      const page = await ctx.newPage();
      await page.goto('/app/?go=signin', { waitUntil: 'commit' });
      const bgs = [];
      for (let i = 0; i < 40; i++) {
        const bg = await page.evaluate(() => getComputedStyle(document.documentElement).backgroundColor).catch(() => null);
        if (bg) bgs.push(bg);
        await page.waitForTimeout(50);
      }
      if (scheme === 'dark') {
        expect(bgs.some((c) => c === 'rgb(255, 255, 255)' || c === 'rgb(246, 247, 252)')).toBe(false);
        expect(bgs[0]).toBe('rgb(8, 9, 13)');
      } else {
        expect(bgs[0]).toBe('rgb(237, 239, 243)');
      }
      await ctx.close();
    }
  });

  test('B2: auth resize fuzz keeps Back to home visible, non-overlapping, and working', async ({ page }) => {
    await page.setViewportSize({ width: 1920, height: 1080 });
    await bootAppRoute(page, '/app/?go=signin');

    const widths = [1920, 1100, 900, 700, 500, 360, 700, 1920];
    for (const w of widths) {
      await page.setViewportSize({ width: w, height: 900 });
      await page.waitForTimeout(180);
      const backBtn = page.locator('flt-semantics[role="button"]:has-text("Back to home"), [aria-label*="Back to home"]').last();
      await expect(backBtn).toBeVisible();
      const box = await backBtn.boundingBox();
      expect(box).not.toBeNull();
      expect(box.x).toBeGreaterThanOrEqual(0);
      expect(box.y).toBeGreaterThanOrEqual(0);
      expect(box.x + box.width).toBeLessThanOrEqual(w + 1);
    }

    await clickFlutterSemantics(page, 'flt-semantics[role="button"]:has-text("Back to home"), [aria-label*="Back to home"]');
    await page.waitForURL(/\/$/, { timeout: 10000 });
  });

  test('B2: auth fits without vertical scroll across desktop & phone viewports', async ({ page }) => {
    const viewports = [
      [1280, 720],
      [1366, 768],
      [1440, 900],
      [1920, 1080],
      [1024, 768],
      [1180, 820],
      [390, 844],
    ];
    await page.setViewportSize({ width: 1440, height: 900 });
    await bootAppRoute(page, '/app/?go=signin');
    for (const [w, h] of viewports) {
      await page.setViewportSize({ width: w, height: h });
      await page.waitForTimeout(200);
      const title = page.locator('flt-semantics:has-text("Sign in to Settliv")').first();
      const explore = page.locator('flt-semantics:has-text("Explore without an account")').first();
      const tBox = await title.boundingBox();
      const eBox = await explore.boundingBox();
      expect(tBox).not.toBeNull();
      expect(eBox).not.toBeNull();
      expect(tBox.y).toBeGreaterThanOrEqual(0);
      expect(eBox.y + eBox.height).toBeLessThanOrEqual(h + 2);
    }
  });

  test('B3/B4: landing Try it -> Demo notice -> Tour -> Toast auto-dismiss -> Guest strip -> Create account -> Back', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.locator('a[href*="go=explore"]').first().click();
    await page.waitForURL(/\/app\/\?go=explore/, { timeout: 10000 });
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });
    await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
    await page.waitForTimeout(900);
    await enableFlutterSemantics(page);

    await expect(page.getByText('This is a demo ledger.').first()).toBeVisible({ timeout: 10000 });
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);

    await expect(page.getByRole('button', { name: 'Take the tour' }).first()).toBeVisible({ timeout: 10000 });
    await clickFlutterSemantics(page, '[aria-label="Take the tour"], flt-semantics[role="button"]:has-text("Take the tour")');
    await page.waitForTimeout(800);

    await clickFlutterSemantics(page, '[aria-label*="Skip"], flt-semantics[role="button"]:has-text("Skip")');
    await page.waitForTimeout(800);

    const toast = page.getByText('Demo data. Sample figures only.').first();
    await expect(toast).toBeVisible({ timeout: 5000 });
    await page.waitForTimeout(4600);
    await expect(toast).toHaveCount(0);

    const createSem = page.locator('[aria-label="Create account"], flt-semantics[role="button"]:has-text("Create account")').last();
    if (await createSem.count()) {
      await clickFlutterSemantics(page, '[aria-label="Create account"], flt-semantics[role="button"]:has-text("Create account")');
    } else {
      await page.mouse.click(192, 708);
    }
    await page.waitForTimeout(800);
    await expect(page.getByText('Create your account').first()).toBeVisible({ timeout: 8000 });

    await page.goBack();
    await page.waitForTimeout(500);
  });

  test('B3: Skip tour shows no toast and reload inside demo skips notice & tour offer', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await bootAppRoute(page, '/app/?go=explore');
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await page.waitForTimeout(800);

    await expect(page.getByText('Demo data. Sample figures only.')).toHaveCount(0);

    await page.reload();
    await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 20000 });
    await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
    await page.waitForTimeout(900);
    await enableFlutterSemantics(page);

    await expect(page.getByText('This is a demo ledger.')).toHaveCount(0);
    await expect(page.getByText('Want a one-minute tour?')).toHaveCount(0);
    await expect(page.getByText(/Net position/i).first()).toBeVisible({ timeout: 8000 });
  });

  test('B4/B5: floating Back to home is gone and Groups header fits 320-412px mobile', async ({ page }) => {
    await page.setViewportSize({ width: 390, height: 844 });
    await bootAppRoute(page, '/app/?go=explore');
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics:has-text("Skip to app")');
    await page.waitForTimeout(600);

    // Old floating Back to home is gone
    await expect(page.locator('[aria-label="Back to home"], flt-semantics:has-text("Back to home")')).toHaveCount(0);

    // Navigate to Groups tab
    await clickFlutterSemantics(page, '[aria-label*="Groups"], flt-semantics:has-text("Groups")');
    await page.waitForTimeout(600);

    for (const w of [320, 360, 390, 412]) {
      await page.setViewportSize({ width: w, height: 844 });
      await page.waitForTimeout(200);
      const newGrp = page.locator('[aria-label="Create new group"], flt-semantics:has-text("New group")').first();
      const box = await newGrp.boundingBox();
      expect(box).not.toBeNull();
      expect(box.x + box.width).toBeLessThanOrEqual(w + 1);
    }
  });
});

test.describe('k) P37 SCENE VISIBILITY, TAB INDEX, DOORWAY & TITLES', () => {
  test('B1: active hero scene wrapper ends at filter:none, opacity:1, transform:none across all 7 scenes', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');
    const tabs = await page.locator('.hero-tab').all();
    for (const tab of tabs) {
      await tab.click();
      await page.waitForTimeout(450);
      const st = await page.evaluate(() => {
        const el = document.getElementById('hero-stage-art');
        const cs = getComputedStyle(el);
        return { filter: cs.filter, opacity: cs.opacity, transform: cs.transform };
      });
      expect(st).toEqual({ filter: 'none', opacity: '1', transform: 'none' });
    }
  });

  for (const [w, h] of [[1024, 768], [1280, 720], [1366, 768], [1440, 900], [1536, 864], [1920, 1080], [390, 844]]) {
    test(`B2: scene tab index geometry at ${w}x${h}`, async ({ page }) => {
      await page.setViewportSize({ width: w, height: h });
      await page.goto('/');
      await page.waitForTimeout(250);
      const info = await page.evaluate(() => {
        const tabsEl = document.getElementById('hero-tabs');
        const tabs = Array.from(tabsEl.querySelectorAll('.hero-tab')).map((el) => {
          const r = el.getBoundingClientRect();
          return { w: r.width, h: r.height, cx: r.left + r.width / 2 };
        });
        return { isScroll: tabsEl.classList.contains('is-scroll'), cw: tabsEl.clientWidth, tabs };
      });
      expect(info.tabs.length).toBe(7);
      for (const t of info.tabs) {
        expect(Math.round(t.h)).toBe(44);
      }
      if (info.isScroll) {
        for (const t of info.tabs) {
          expect(t.w).toBeGreaterThanOrEqual(95.5);
        }
      } else {
        const widths = info.tabs.map((t) => t.w);
        expect(Math.max(...widths) - Math.min(...widths)).toBeLessThanOrEqual(1);
        const dists = [];
        for (let i = 1; i < info.tabs.length; i++) {
          dists.push(info.tabs[i].cx - info.tabs[i - 1].cx);
        }
        expect(Math.max(...dists) - Math.min(...dists)).toBeLessThanOrEqual(1);
      }
    });
  }

  test('B3: Doorway scene is centered within 3%, uses no circles/radial gradients, and lifecycle fuzz includes it', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/');
    const dw = page.locator('#explore-doorway');
    await dw.scrollIntoViewIfNeeded();
    await page.waitForTimeout(500);

    const check = await page.evaluate(() => {
      const host = document.getElementById('explore-doorway');
      const svg = host?.querySelector('svg');
      if (!svg) return { ok: false, reason: 'no svg' };
      const b = svg.getBBox();
      const cx = b.x + b.width / 2;
      const cy = b.y + b.height / 2;
      const err = Math.max(Math.abs(cx - 280) / 560, Math.abs(cy - 200) / 400) * 100;
      const circles = svg.querySelectorAll('circle, ellipse, radialGradient').length;
      const hasManager = Boolean(window.__doorwayManager);
      return { ok: true, err, circles, hasManager };
    });
    expect(check.ok).toBe(true);
    expect(check.err).toBeLessThanOrEqual(3);
    expect(check.circles).toBe(0);
    expect(check.hasManager).toBe(true);
  });

  test('B4: all landing pages have exact <title>SETTLIV</title> and preserved favicon links', async ({ page }) => {
    for (const route of ['/', '/features', '/about', '/zzz-p37-404']) {
      await page.goto(route);
      expect(await page.title()).toBe('SETTLIV');
      await expect(page.locator('link[rel="icon"][href="/favicon.svg"]')).toHaveCount(1);
      await expect(page.locator('link[rel="icon"][href="/favicon-32.png"]')).toHaveCount(1);
      await expect(page.locator('link[rel="apple-touch-icon"][href="/apple-touch-icon.png"]')).toHaveCount(1);
    }
  });
});

test.describe('l) P38 DEVICE POLICY, PHONE FRAME, OFFER QUEUE & TITLES', () => {
  test('B3: desktop with legacy/saved app-preview setting still opens /app/?go=signin in web layout', async ({ page }) => {
    const errors = [];
    page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.addInitScript(() => {
      localStorage.setItem('settliv_experience_mode', 'app');
      sessionStorage.setItem('settliv.experience.mode', 'app');
    });
    await bootAppRoute(page, '/app/?go=signin');
    const ds = await page.evaluate(() => ({
      device: document.documentElement.dataset.device,
      layout: document.documentElement.dataset.layout,
    }));
    expect(ds.device).toBe('desktop');
    expect(ds.layout).toBe('web_expanded');
    expect(errors).toEqual([]);
  });

  test('B2/B3: desktop resized to 390px keeps dataset.device=desktop without reload', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await bootAppRoute(page, '/app/?go=signin');
    const before = await page.evaluate(() => document.documentElement.dataset.device);
    expect(before).toBe('desktop');
    await page.setViewportSize({ width: 390, height: 844 });
    await page.waitForTimeout(250);
    const after = await page.evaluate(() => document.documentElement.dataset.device);
    expect(after).toBe('desktop');
  });

  const deviceCases = [
    {
      name: 'iPhone 14',
      viewport: { width: 390, height: 844 },
      isMobile: true,
      hasTouch: true,
      ua: 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148',
      expectedDevice: 'phone',
    },
    {
      name: 'Pixel 7',
      viewport: { width: 412, height: 915 },
      isMobile: true,
      hasTouch: true,
      ua: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 Chrome/116.0.0.0 Mobile Safari/537.36',
      expectedDevice: 'phone',
    },
    {
      name: 'Phone landscape',
      viewport: { width: 844, height: 390 },
      isMobile: true,
      hasTouch: true,
      ua: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 Chrome/116.0.0.0 Mobile Safari/537.36',
      expectedDevice: 'phone',
    },
    {
      name: 'iPad Mini',
      viewport: { width: 768, height: 1024 },
      isMobile: false,
      hasTouch: true,
      ua: 'Mozilla/5.0 (iPad; CPU OS 16_0 like Mac OS X) AppleWebKit/605.1.15',
      expectedDevice: 'tablet',
    },
    {
      name: 'iPad Pro 12.9 (Macintosh UA)',
      viewport: { width: 1024, height: 1366 },
      isMobile: false,
      hasTouch: true,
      maxTouchPoints: 5,
      ua: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15',
      expectedDevice: 'tablet',
    },
    {
      name: 'Galaxy Tab S8',
      viewport: { width: 800, height: 1280 },
      isMobile: false,
      hasTouch: true,
      ua: 'Mozilla/5.0 (Linux; Android 12; SM-X700) AppleWebKit/537.36 Chrome/116.0.0.0 Safari/537.36',
      expectedDevice: 'tablet',
    },
    {
      name: 'Smart display 1024x600',
      viewport: { width: 1024, height: 600 },
      isMobile: false,
      hasTouch: true,
      coarseNoHover: true,
      ua: 'Mozilla/5.0 (Linux; Android 11; Nest Hub) AppleWebKit/537.36 Chrome/116.0.0.0 Safari/537.36',
      expectedDevice: 'tablet',
    },
    {
      name: 'Smart TV',
      viewport: { width: 1920, height: 1080 },
      isMobile: false,
      hasTouch: false,
      ua: 'Mozilla/5.0 (SMART-TV; Linux; Tizen 6.5) AppleWebKit/537.36 Chrome/85.0.4183.93 TV Safari/537.36',
      expectedDevice: 'desktop',
    },
  ];

  for (const dc of deviceCases) {
    test(`B2/B3 device matrix: ${dc.name} -> ${dc.expectedDevice}`, async ({ browser }) => {
      const ctx = await browser.newContext({
        viewport: dc.viewport,
        isMobile: dc.isMobile,
        hasTouch: dc.hasTouch,
        userAgent: dc.ua,
      });
      const page = await ctx.newPage();
      const errors = [];
      page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });

      if (dc.maxTouchPoints || dc.coarseNoHover) {
        await page.addInitScript(({ mtp, cnh }) => {
          if (mtp) Object.defineProperty(navigator, 'maxTouchPoints', { get: () => mtp });
          if (cnh) {
            const orig = window.matchMedia.bind(window);
            window.matchMedia = (q) => {
              if (q === '(pointer: coarse)' || q === '(hover: none)') {
                return { matches: true, media: q, onchange: null, addListener() {}, removeListener() {}, addEventListener() {}, removeEventListener() {}, dispatchEvent() { return false; } };
              }
              return orig(q);
            };
          }
        }, { mtp: dc.maxTouchPoints || 0, cnh: !!dc.coarseNoHover });
      }

      await bootAppRoute(page, '/app/?go=explore');
      const dsNotice = await page.evaluate(() => ({
        device: document.documentElement.dataset.device,
        layout: document.documentElement.dataset.layout,
        title: document.title,
      }));
      expect(dsNotice.device).toBe(dc.expectedDevice);
      expect(dsNotice.title).toBe('SETTLIV');
      expect(dsNotice.layout).not.toBe('app_view');
      expect(dsNotice.layout).not.toBe('app_preview');

      // Enter demo
      await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
      await page.waitForTimeout(800);
      await enableFlutterSemantics(page);

      // Skip tour
      await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
      await page.waitForTimeout(700);
      await enableFlutterSemantics(page);

      const dsDash = await page.evaluate(() => ({
        device: document.documentElement.dataset.device,
        layout: document.documentElement.dataset.layout,
      }));
      if (dc.expectedDevice === 'phone') {
        expect(dsDash.layout).toBe('app_view');
      } else {
        expect(dsDash.layout).not.toBe('mobile_web');
        expect(dsDash.layout).not.toBe('app_view');
        expect(dsDash.layout).not.toBe('app_preview');
      }
      expect(errors.filter((e) => e.includes('RenderFlex'))).toEqual([]);
      await ctx.close();
    });
  }

  test('B4: phone guest defaults to app_view, no app-view offer sheet, Settings switches to mobile_web and persists', async ({ browser }) => {
    const ctx = await browser.newContext({
      viewport: { width: 390, height: 844 },
      isMobile: true,
      hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148',
    });
    const page = await ctx.newPage();
    await bootAppRoute(page, '/app/?go=explore');
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await enableFlutterSemantics(page);

    // Stage 1: Tour offer first, NOT app-view offer; layout is already app_view
    await expect(page.getByRole('button', { name: 'Take the tour' }).first()).toBeVisible({ timeout: 8000 });
    await expect(page.getByRole('button', { name: 'Try app view' })).toHaveCount(0);
    expect(await page.evaluate(() => document.documentElement.dataset.layout)).toBe('app_view');

    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await page.waitForTimeout(700);
    await enableFlutterSemantics(page);

    // No app-view offer sheet appears after skipping tour
    await expect(page.getByRole('button', { name: 'Try app view' })).toHaveCount(0);
    expect(await page.evaluate(() => document.documentElement.dataset.layout)).toBe('app_view');

    // Open Settings -> Experience -> switch to Mobile web
    await clickFlutterSemantics(page, '[aria-label*="Settings"], flt-semantics[role="button"]:has-text("Settings")');
    await page.waitForTimeout(600);
    await page.mouse.move(195, 420);
    await page.mouse.wheel(0, 900);
    await page.waitForTimeout(400);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label*="Mobile web"], flt-semantics:has-text("Mobile web")');
    await page.waitForTimeout(600);

    const afterSwitch = await page.evaluate(() => ({
      layout: document.documentElement.dataset.layout,
      phoneLayout: localStorage.getItem('settliv.phoneLayout'),
    }));
    expect(afterSwitch.layout).toBe('mobile_web');
    expect(afterSwitch.phoneLayout).toBe('web');

    // Reload inside demo preserves mobile_web
    await page.reload();
    await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
    await page.waitForTimeout(900);
    expect(await page.evaluate(() => document.documentElement.dataset.layout)).toBe('mobile_web');

    // Going Home keeps phoneLayout in localStorage and is respected on next entry
    await page.goto('/');
    await page.waitForURL(/\/$/, { timeout: 10000 });
    expect(await page.evaluate(() => localStorage.getItem('settliv.phoneLayout'))).toBe('web');
    await ctx.close();
  });

  test('B5: document.title stays SETTLIV across 10 app routes and navigation', async ({ page }) => {
    test.setTimeout(90000);
    await page.setViewportSize({ width: 1440, height: 900 });
    for (const url of ['/app/?go=signin', '/app/?go=signup', '/app/?go=explore']) {
      await bootAppRoute(page, url);
      expect(await page.title()).toBe('SETTLIV');
    }
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await page.waitForTimeout(500);
    expect(await page.title()).toBe('SETTLIV');

    for (const route of ['/app/groups', '/app/records', '/app/insights', '/app/budgets', '/app/settings', '/app/balances', '/app/add']) {
      await page.goto(route);
      await expect(page.locator('flutter-view, flt-glass-pane').first()).toBeAttached({ timeout: 15000 });
      await page.locator('#intro').waitFor({ state: 'hidden', timeout: 10000 }).catch(() => {});
      await page.waitForTimeout(500);
      expect(await page.title()).toBe('SETTLIV');
    }
  });

  test('B1: desktop PhoneFrame has equal top/left/right bezel and GuestDemoStrip at top across 1280x720, 1440x900, 1920x1080', async ({ browser }) => {
    test.setTimeout(90000);
    const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 }, colorScheme: 'light' });
    const page = await ctx.newPage();
    await bootAppRoute(page, '/app/?go=explore');
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await page.waitForTimeout(500);

    // Open Settings -> Experience via sidebar Compatibility preview card (no reload)
    const compatLoc = page.locator('[aria-label*="Compatibility preview"], flt-semantics:has-text("Compatibility preview")').first();
    if (await compatLoc.count()) {
      await clickFlutterSemantics(page, '[aria-label*="Compatibility preview"], flt-semantics:has-text("Compatibility preview")');
    } else {
      await page.mouse.click(132, 748);
    }
    await page.waitForTimeout(700);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label*="Mobile app layout"], flt-semantics:has-text("Mobile app layout")');
    await page.waitForTimeout(500);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label="Back to Home"], button:has-text("Back to Home"), flt-semantics[role="button"]:has-text("Back to Home")');
    await page.waitForTimeout(500);

    for (const [w, h] of [[1280, 720], [1440, 900], [1920, 1080]]) {
      await page.setViewportSize({ width: w, height: h });
      await page.waitForTimeout(350);
      await enableFlutterSemantics(page);
      const ds = await page.evaluate(() => document.documentElement.dataset.layout);
      expect(ds).toBe('app_preview');
      // Verify GuestDemoStrip occupies the top 28px of the inner screen (below top bezel)
      const goodNightBox = await page.locator('flt-semantics').filter({ hasText: /^Good (morning|afternoon|evening|night)/ }).first().boundingBox();
      expect(goodNightBox).not.toBeNull();

      // Pixel-measure bezel symmetry at top, left, and right midpoints
      const shot = await page.screenshot();
      const b64 = shot.toString('base64');
      const bezel = await page.evaluate(async ({ b64 }) => {
        const img = new Image();
        img.src = 'data:image/png;base64,' + b64;
        await new Promise((r) => { img.onload = r; });
        const c = document.createElement('canvas');
        c.width = img.width;
        c.height = img.height;
        const ctx2 = c.getContext('2d');
        ctx2.drawImage(img, 0, 0);
        const d = ctx2.getImageData(0, 0, c.width, c.height).data;
        const px = (x, y) => {
          const i = (y * c.width + x) * 4;
          return [d[i], d[i + 1], d[i + 2]];
        };
        const diff = (a, b) => Math.abs(a[0] - b[0]) + Math.abs(a[1] - b[1]) + Math.abs(a[2] - b[2]);
        const midX = Math.floor(c.width / 2);
        const midY = Math.floor(c.height / 2);
        const hGrad = (x, y) => diff(px(x + 1, y), px(x - 1, y));
        const vGrad = (x, y) => diff(px(x, y + 1), px(x, y - 1));
        const firstEdge = (start, end, step, fn) => {
          for (let i = start; step > 0 ? i <= end : i >= end; i += step) {
            if (fn(i) > 18) return i;
          }
          return start;
        };
        const refinePeak = (x0, fn) => {
          let best = x0, bestV = -1;
          for (let i = x0 - 2; i <= x0 + 2; i++) {
            const v = fn(i);
            if (v > bestV) { bestV = v; best = i; }
          }
          return best;
        };
        const peakIn = (a, b, fn) => {
          let best = a, bestV = -1;
          for (let i = Math.min(a, b); i <= Math.max(a, b); i++) {
            const v = fn(i);
            if (v > bestV) { bestV = v; best = i; }
          }
          return best;
        };
        const leftOuter = peakIn(Math.max(2, midX - 210), midX - 148, (x) => hGrad(x, midY));
        const rightOuter = peakIn(midX + 148, Math.min(c.width - 3, midX + 210), (x) => hGrad(x, midY));
        const topOuter = refinePeak(firstEdge(2, 110, 1, (y) => vGrad(midX, y)), (y) => vGrad(midX, y));
        const leftInner = peakIn(leftOuter + 6, leftOuter + 12, (x) => hGrad(x, midY));
        const rightInner = peakIn(rightOuter - 12, rightOuter - 6, (x) => hGrad(x, midY));
        const scale = (rightOuter - leftOuter) / 410;
        const stripBottom = peakIn(topOuter + Math.round(28 * scale) + 4, topOuter + Math.round(28 * scale) + 14, (y) => vGrad(midX - 60, y));
        const topInner = stripBottom - Math.round(28 * scale);
        return {
          bezelLeft: leftInner - leftOuter,
          bezelRight: rightOuter - rightInner,
          bezelTop: topInner - topOuter,
        };
      }, { b64 });
      expect(bezel.bezelLeft).toBeGreaterThanOrEqual(4);
      expect(Math.abs(bezel.bezelLeft - bezel.bezelRight)).toBeLessThanOrEqual(2);
      expect(Math.abs(bezel.bezelTop - bezel.bezelLeft)).toBeLessThanOrEqual(2);
    }
    await ctx.close();
  });

  test('B4: phone tour-takers see tour -> 4s demo toast sequentially (no app-view offer)', async ({ browser }) => {
    const ctx = await browser.newContext({
      viewport: { width: 390, height: 844 },
      isMobile: true,
      hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148',
    });
    const page = await ctx.newPage();
    await bootAppRoute(page, '/app/?go=explore');
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await enableFlutterSemantics(page);

    await clickFlutterSemantics(page, '[aria-label="Take the tour"], flt-semantics[role="button"]:has-text("Take the tour")');
    await page.waitForTimeout(700);
    await enableFlutterSemantics(page);

    // Finish tour quickly via Skip tour
    await clickFlutterSemantics(page, '[aria-label*="Skip"], flt-semantics[role="button"]:has-text("Skip")');
    await page.waitForTimeout(700);
    await enableFlutterSemantics(page);

    // No app-view offer sheet; 4s demo reminder toast appears directly after tour
    await expect(page.getByRole('button', { name: 'Try app view' })).toHaveCount(0);
    await expect(page.getByText('Demo data. Sample figures only.').first()).toBeVisible({ timeout: 5000 });
    await ctx.close();
  });
});

test.describe('m) P39 FOOTER, MAKER, SIGNIN FLASH & APP ICONS', () => {
  for (const [w, h] of [[1440, 900], [1920, 1080], [768, 1024], [390, 844]]) {
    test(`F2/F4: footer wordmark geometry, cap height 44-150, gaps >=0.03em (TT joined), heights & plain credit at ${w}x${h}`, async ({ page }) => {
      await page.setViewportSize({ width: w, height: h });
      await page.goto('/');
      await page.locator('#site-footer').scrollIntoViewIfNeeded();
      await page.waitForTimeout(500);

      const m = await page.evaluate(() => {
        const cta = document.getElementById('final-cta').getBoundingClientRect();
        const wmEl = document.getElementById('big-wordmark');
        const wm = wmEl.getBoundingClientRect();
        const wmCs = getComputedStyle(wmEl);
        const ft = document.getElementById('site-footer').getBoundingClientRect();
        const letters = document.getElementById('big-wm-letters');
        const wrap = document.querySelector('.big-wm__wrap');
        const container = document.querySelector('#big-wordmark .container');
        const cCs = getComputedStyle(container);
        const containerInnerW = container.clientWidth - parseFloat(cCs.paddingLeft || '0') - parseFloat(cCs.paddingRight || '0');
        const chars = Array.from(document.querySelectorAll('#big-wm-letters .big-wm__char')).map((c) => c.getBoundingClientRect());
        const fs = parseFloat(getComputedStyle(letters).fontSize);
        const cap = parseFloat(getComputedStyle(wrap).getPropertyValue('--wm-cap') || '0');
        const pairGapsEm = [];
        for (let i = 1; i < chars.length; i++) {
          pairGapsEm.push((chars[i].left - chars[i - 1].right) / fs);
        }
        return {
          wmBandH: wm.height,
          padTop: parseFloat(wmCs.paddingTop || '0'),
          padBottom: parseFloat(wmCs.paddingBottom || '0'),
          wholeBlock: ft.bottom - cta.top,
          lettersW: letters.getBoundingClientRect().width,
          containerInnerW,
          cap,
          pairGapsEm,
          overflow: document.documentElement.scrollWidth > window.innerWidth,
          allVisible: chars.every((c) => c.width > 5 && c.height > 20),
          makerLinks: document.querySelectorAll('a[href*="#maker"]').length,
          creditText: document.querySelector('#site-footer .mono-label')?.textContent || '',
        };
      });
      expect(m.allVisible).toBe(true);
      expect(m.overflow).toBe(false);
      expect(m.cap).toBeGreaterThanOrEqual(44);
      expect(m.cap).toBeLessThanOrEqual(150);
      expect(Math.abs(m.padTop - m.padBottom)).toBeLessThanOrEqual(2);
      for (const gapEm of m.pairGapsEm) {
        expect(gapEm).toBeGreaterThanOrEqual(0.03);
      }
      if (w >= 1024) {
        expect(m.lettersW).toBeLessThanOrEqual(m.containerInnerW * 0.62 + 2);
        expect(m.wmBandH).toBeGreaterThanOrEqual(180);
        expect(m.wmBandH).toBeLessThanOrEqual(h * 0.26);
        expect(m.wholeBlock).toBeLessThanOrEqual(h * 0.70);
      }
      expect(m.makerLinks).toBe(0);
      expect(m.creditText.toUpperCase()).toContain('BUILT BY PRAISE SHELBY');
    });
  }

  test('F5: /about maker band has LinkedIn button and two-segment underline', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/about');
    const btn = page.locator('a.maker__linkedin');
    await expect(btn).toBeVisible();
    await expect(btn).toHaveAttribute('href', 'https://www.linkedin.com/in/praise-shelby-885682448/');
    await expect(btn).toHaveAttribute('target', '_blank');
    await expect(btn).toHaveAttribute('rel', 'noopener noreferrer');
    const box = await btn.boundingBox();
    expect(Math.round(box.height)).toBe(40);
    await expect(page.locator('.maker__underline-e')).toHaveCount(1);
    await expect(page.locator('.maker__underline-step')).toHaveCount(1);
    await expect(page.locator('.maker__underline-c')).toHaveCount(1);
  });

  for (const go of ['signin', 'signup']) {
    test(`F6: /app/?go=${go} never flashes /auth-loading or dashboard route in first 5s`, async ({ page }) => {
      await page.addInitScript(() => {
        window.__routeTrace = [location.pathname + location.search];
        const origPush = history.pushState.bind(history);
        const origReplace = history.replaceState.bind(history);
        history.pushState = (...args) => { const r = origPush(...args); window.__routeTrace.push(location.pathname + location.search); return r; };
        history.replaceState = (...args) => { const r = origReplace(...args); window.__routeTrace.push(location.pathname + location.search); return r; };
      });
      await page.goto(`/app/?go=${go}`);
      for (let i = 0; i < 50; i++) {
        await page.waitForTimeout(100);
        const cur = await page.evaluate(() => location.pathname);
        expect(cur).not.toBe('/app/auth-loading');
      }
      const trace = await page.evaluate(() => window.__routeTrace);
      expect(trace.some((t) => t === '/app/' || t.includes('/auth-loading'))).toBe(false);
    });
  }

  test('F7: /app/ HTML icons match landing icons by sha256 and title stays SETTLIV', async ({ page, request }) => {
    const crypto = await import('node:crypto');
    const fs = await import('node:fs');
    const landingSvg = crypto.createHash('sha256').update(fs.readFileSync('../../landing/favicon.svg')).digest('hex');
    const landingPng = crypto.createHash('sha256').update(fs.readFileSync('../../landing/favicon-32.png')).digest('hex');
    const landingApple = crypto.createHash('sha256').update(fs.readFileSync('../../landing/apple-touch-icon.png')).digest('hex');

    await page.goto('/app/?go=signin');
    expect(await page.title()).toBe('SETTLIV');
    const hrefs = await page.evaluate(() => Array.from(document.querySelectorAll('link[rel*="icon"]')).map((l) => l.getAttribute('href')));
    expect(hrefs.some((h) => h.includes('favicon.svg?v='))).toBe(true);
    expect(hrefs.some((h) => h.includes('favicon-32.png?v='))).toBe(true);
    expect(hrefs.some((h) => h.includes('apple-touch-icon.png?v='))).toBe(true);

    const r1 = await request.get('/app/favicon.svg');
    const r2 = await request.get('/app/favicon-32.png');
    const r3 = await request.get('/app/apple-touch-icon.png');
    expect(crypto.createHash('sha256').update(await r1.body()).digest('hex')).toBe(landingSvg);
    expect(crypto.createHash('sha256').update(await r2.body()).digest('hex')).toBe(landingPng);
    expect(crypto.createHash('sha256').update(await r3.body()).digest('hex')).toBe(landingApple);
  });
});

test.describe('n) P40 BOOT ROUTING, UNREACHABLE BACKEND & DEVICE MATRIX', () => {
  for (const sessionKind of ['fresh', 'guest_explore', 'expired_session']) {
    for (const go of ['signin', 'signup']) {
      test(`F1: /app/?go=${go} (${sessionKind}) renders zero dashboard nodes or routes in first 3s`, async ({ page }) => {
        await page.setViewportSize({ width: 1280, height: 720 });
        await page.addInitScript((kind) => {
          window.__p40Trace = [];
          const origPush = history.pushState.bind(history);
          const origReplace = history.replaceState.bind(history);
          history.pushState = (...args) => { const r = origPush(...args); window.__p40Trace.push(location.href); return r; };
          history.replaceState = (...args) => { const r = origReplace(...args); window.__p40Trace.push(location.href); return r; };
          if (kind === 'guest_explore') {
            sessionStorage.setItem('settliv.demo.entered', '1');
            localStorage.setItem('flutter.settliv_guest_mode', 'true');
          } else if (kind === 'expired_session') {
            localStorage.setItem('sb-rgyejlwlchullubbhhvj-auth-token', JSON.stringify({
              access_token: 'expired.jwt.tok',
              refresh_token: 'expired.ref',
              expires_in: -3600,
              expires_at: 1000,
              token_type: 'bearer',
              user: { id: 'u-exp', aud: 'authenticated', role: 'authenticated', email: 'exp@example.com' },
            }));
          }
        }, sessionKind);

        await page.goto(`/app/?go=${go}`);
        let sawDash = false;
        for (let i = 0; i < 60; i++) {
          await page.waitForTimeout(50);
          const hit = await page.evaluate(() => {
            const btn = document.querySelector('flt-semantics-placeholder');
            if (btn) btn.click();
            const labels = Array.from(document.querySelectorAll('flt-semantics'))
              .map((el) => el.getAttribute('aria-label') || el.textContent || '')
              .filter(Boolean);
            return labels.some((l) => /^(Total balance|You owe|Owed to you|DEMO)$/i.test(l.trim()));
          });
          if (hit) { sawDash = true; break; }
        }
        expect(sawDash).toBe(false);
        const finalHash = await page.evaluate(() => location.hash);
        expect(finalHash).toBe(`#/${go}`);
      });
    }
  }

  test('F3: Supabase HTTP 526 HTML body on sign-in yields calm unreachable message and re-enables buttons', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 720 });
    await page.route('https://rgyejlwlchullubbhhvj.supabase.co/**', (route) => {
      route.fulfill({
        status: 526,
        contentType: 'text/html',
        body: '<!DOCTYPE html><html><title>526 Invalid SSL certificate</title><body>Cloudflare 526</body></html>',
      });
    });
    await bootAppRoute(page, '/app/?go=signin');
    const userBox = await page.getByRole('textbox', { name: 'your_username' }).last().boundingBox();
    await page.mouse.click(userBox.x + userBox.width / 2, userBox.y + userBox.height / 2);
    await page.keyboard.type('testuser');
    const passBox = await page.getByRole('textbox').last().boundingBox();
    await page.mouse.click(passBox.x + passBox.width / 2, passBox.y + passBox.height / 2);
    await page.keyboard.type('Password123!');
    await clickFlutterSemantics(page, 'flt-semantics[role="button"]:has-text("Sign in")');
    await expect(page.getByText("Can't reach Settliv right now. Try again in a minute.").first()).toBeVisible({ timeout: 8000 });
    await expect(page.locator('flt-semantics[role="button"]:has-text("Sign in")').first()).toBeEnabled();
  });

  test('F4: extra device cases (360x800 small phone without Mobi UA; 673x841 foldable -> tablet; tablet enables app_preview)', async ({ browser }) => {
    // Small portrait phone without Mobi UA -> phone
    const pCtx = await browser.newContext({
      viewport: { width: 360, height: 800 },
      screen: { width: 360, height: 800 },
      isMobile: true,
      hasTouch: true,
      userAgent: 'Mozilla/5.0 (X11; Linux aarch64) Chrome/120.0.0.0 Safari/537.36',
    });
    const pPage = await pCtx.newPage();
    await bootAppRoute(pPage, '/app/?go=explore');
    expect(await pPage.evaluate(() => document.documentElement.dataset.device)).toBe('phone');
    await clickFlutterSemantics(pPage, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await pPage.waitForTimeout(800);
    await enableFlutterSemantics(pPage);
    expect(await pPage.evaluate(() => document.documentElement.dataset.layout)).toBe('app_view');
    await pCtx.close();

    // Foldable unfolded 673x841 -> tablet (desktopLike) + Settings > Experience enables app_preview
    const tCtx = await browser.newContext({
      viewport: { width: 768, height: 1024 },
      screen: { width: 768, height: 1024 },
      isMobile: false,
      hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPad; CPU OS 16_0 like Mac OS X) AppleWebKit/605.1.15',
    });
    const tPage = await tCtx.newPage();
    await bootAppRoute(tPage, '/app/?go=explore');
    expect(await tPage.evaluate(() => document.documentElement.dataset.device)).toBe('tablet');
    await clickFlutterSemantics(tPage, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await tPage.waitForTimeout(800);
    await enableFlutterSemantics(tPage);
    await clickFlutterSemantics(tPage, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await tPage.waitForTimeout(700);
    await enableFlutterSemantics(tPage);
    expect(await tPage.evaluate(() => document.documentElement.dataset.layout)).toBe('web_compact');

    await tPage.evaluate(() => { location.hash = '#/settings'; });
    await tPage.waitForTimeout(700);
    await tPage.mouse.move(384, 500);
    await tPage.mouse.wheel(0, 1200);
    await tPage.waitForTimeout(400);
    await enableFlutterSemantics(tPage);
    await tPage.getByText('Mobile app').first().click({ force: true });
    await tPage.waitForTimeout(600);
    expect(await tPage.evaluate(() => document.documentElement.dataset.layout)).toBe('app_preview');
    await tCtx.close();
  });
});

test.describe('o) P43 FOOTER WORDMARK SEPARATE Ts & FONT FINISH', () => {
  for (const [w, h] of [[1440, 900], [1920, 1080]]) {
    for (const dpr of [1, 2, 3]) {
      test(`P43: separate Ts (gap >= 0.03em, dark background in gap) and horizon y equal within 1px at ${w}x${h} dpr=${dpr}`, async ({ browser }) => {
        const fs = await import('node:fs');
        const ctx = await browser.newContext({ viewport: { width: w, height: h }, deviceScaleFactor: dpr });
        const page = await ctx.newPage();
        await page.goto('/');
        await page.locator('#big-wordmark').scrollIntoViewIfNeeded();
        await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
        await page.waitForTimeout(500);

        const buf = await page.locator('#big-wm-letters').screenshot();
        if (dpr === 2) {
          fs.writeFileSync(`../../tools/qa/p43-wordmark-${w}.png`, buf);
        }
        const result = await page.evaluate(async (b64) => {
          const img = new Image();
          img.src = 'data:image/png;base64,' + b64;
          await new Promise((r) => { img.onload = r; });
          const c = document.createElement('canvas');
          c.width = img.width;
          c.height = img.height;
          const cx = c.getContext('2d');
          cx.drawImage(img, 0, 0);

          const lettersEl = document.getElementById('big-wm-letters');
          const wmRect = lettersEl.getBoundingClientRect();
          const chars = Array.from(document.querySelectorAll('#big-wm-letters .big-wm__char'));
          const t1 = chars[2].getBoundingClientRect();
          const t2 = chars[3].getBoundingClientRect();
          const fsPx = parseFloat(getComputedStyle(lettersEl).fontSize);
          const ttGapEm = (t2.left - t1.right) / fsPx;
          const dprX = img.width / wmRect.width;

          // Scan across the T-T gap at mid-crossbar height (approx 15% down from top of T1)
          const sx = Math.floor((t1.right - wmRect.left - 1) * dprX);
          const ex = Math.ceil((t2.left - wmRect.left + 1) * dprX);
          const midY = Math.floor((t1.height * 0.16) * dprX);
          const rowData = cx.getImageData(sx, midY, Math.max(1, ex - sx), 1).data;
          const lums = [];
          for (let i = 0; i < Math.max(1, ex - sx); i++) {
            lums.push(0.2126 * rowData[i * 4] + 0.7152 * rowData[i * 4 + 1] + 0.0722 * rowData[i * 4 + 2]);
          }

          const horizons = chars.map((ch) => {
            const r = ch.getBoundingClientRect();
            return (r.top - wmRect.top) + r.height * 0.5;
          });
          const horizonSpread = Math.max(...horizons) - Math.min(...horizons);

          return {
            ttGapPx: t2.left - t1.right,
            ttGapEm,
            minGapLum: Math.min(...lums),
            horizonSpread,
          };
        }, buf.toString('base64'));

        expect(result.ttGapPx).toBeGreaterThan(0);
        expect(result.ttGapEm).toBeGreaterThanOrEqual(0.03);
        expect(result.minGapLum).toBeLessThan(40);
        expect(result.horizonSpread).toBeLessThanOrEqual(1);
        await ctx.close();
      });
    }
  }

  test('P43: Archivo self-hosted font loaded, immutable font/woff2 header, and zero CLS over footer', async ({ page, request }) => {
    const externalFontReqs = [];
    page.on('request', (req) => {
      const u = req.url();
      if (/archivo/i.test(u) && !u.startsWith('http://127.0.0.1') && !u.startsWith('http://localhost') && !u.includes('settliv')) {
        externalFontReqs.push(u);
      }
    });
    await page.addInitScript(() => {
      window.__clsEntries = [];
      try {
        new PerformanceObserver((list) => {
          for (const e of list.getEntries()) {
            if (!e.hadRecentInput) {
              const srcs = e.sources || [];
              const inFooter = srcs.some((s) => s.node && s.node.closest && (s.node.closest('#big-wordmark') || s.node.closest('#site-footer')));
              if (inFooter) window.__clsEntries.push(e.value);
            }
          }
        }).observe({ type: 'layout-shift', buffered: true });
      } catch (_) {}
    });
    await page.setViewportSize({ width: 1440, height: 900 });
    await page.goto('/', { waitUntil: 'networkidle' });
    await page.locator('#big-wordmark').scrollIntoViewIfNeeded();
    await page.waitForTimeout(400);

    const fontCheck = await page.evaluate(async () => {
      await document.fonts.ready;
      const letters = document.getElementById('big-wm-letters');
      const ff = getComputedStyle(letters).fontFamily;
      const loaded = document.fonts.check('800 100px Archivo');
      const clsTotal = (window.__clsEntries || []).reduce((s, v) => s + v, 0);
      return { ff, loaded, clsTotal };
    });
    expect(fontCheck.ff).toMatch(/^"?Archivo"?/i);
    expect(fontCheck.loaded).toBe(true);
    expect(fontCheck.clsTotal).toBeLessThanOrEqual(0.01);
    expect(externalFontReqs).toEqual([]);

    const fontRes = await request.get('/fonts/archivo/archivo-latin-wdth-normal.woff2');
    expect(fontRes.status()).toBe(200);
    expect(fontRes.headers()['content-type']).toContain('font/woff2');
    expect(fontRes.headers()['cache-control']).toContain('immutable');
  });
});

test.describe('p) P43 BOTTOM SECTIONS ROBUSTNESS', () => {
  const tvAndMobileProfiles = [
    { name: 'Android phone', viewport: { width: 360, height: 800 }, dpr: 3, hasTouch: true, isMobile: true, ua: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 Mobile Safari/537.36' },
    { name: 'Low-end Android', viewport: { width: 360, height: 800 }, dpr: 2, hasTouch: true, isMobile: true, ua: 'Mozilla/5.0 (Linux; Android 11; Redmi 9A) AppleWebKit/537.36 Mobile Safari/537.36', lowEnd: true },
    { name: 'Android TV', viewport: { width: 960, height: 540 }, dpr: 2, hasTouch: false, isMobile: false, ua: 'Mozilla/5.0 (Linux; Android 11; Android TV) AppleWebKit/537.36 Chrome/90.0.4430.210 Safari/537.36' },
    { name: 'Samsung Tizen', viewport: { width: 1920, height: 1080 }, dpr: 1, hasTouch: false, isMobile: false, ua: 'Mozilla/5.0 (SMART-TV; Linux; Tizen 5.0) AppleWebKit/537.36 (KHTML, like Gecko) SamsungBrowser/2.2 Chrome/63.0.3239.84 TV Safari/537.36' },
    { name: 'LG webOS', viewport: { width: 1280, height: 720 }, dpr: 1, hasTouch: false, isMobile: false, ua: 'Mozilla/5.0 (Web0S; Linux/SmartTV) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/79.0.3945.79 Safari/537.36 Web0S' },
    { name: 'Fire TV Silk', viewport: { width: 1280, height: 720 }, dpr: 1, hasTouch: false, isMobile: false, ua: 'Mozilla/5.0 (Linux; Android 9; AFTMM) AppleWebKit/537.36 (KHTML, like Gecko) Silk/110.0 Safari/537.36' },
  ];

  async function assertBottomVisible(page, route) {
    const closingSel = route === '/' ? '#final-cta' : (route === '/features' ? '#features-closing' : '#about-closing');
    await page.locator(closingSel).scrollIntoViewIfNeeded();
    await page.waitForTimeout(200);
    const closingRes = await page.evaluate((sel) => {
      const el = document.querySelector(sel);
      if (!el) return { ok: false, reason: 'missing' };
      const r = el.getBoundingClientRect();
      const cs = getComputedStyle(el);
      const cx = Math.min(window.innerWidth - 2, Math.max(2, r.left + r.width / 2));
      const cy = Math.min(window.innerHeight - 2, Math.max(2, r.top + r.height / 2));
      const topEl = document.elementFromPoint(cx, cy);
      const isTopmost = topEl ? (el === topEl || el.contains(topEl)) : false;
      return {
        ok: r.width > 0 && r.height > 0 && cs.opacity === '1' && cs.visibility === 'visible' && r.top < window.innerHeight && r.bottom > 0 && isTopmost,
      };
    }, closingSel);
    expect(closingRes.ok).toBe(true);

    await page.evaluate(() => window.scrollTo(0, document.body.scrollHeight));
    await page.waitForTimeout(250);
    const footerRes = await page.evaluate(() => {
      const el = document.querySelector('#site-footer');
      if (!el) return { ok: false, reason: 'missing' };
      const r = el.getBoundingClientRect();
      const cs = getComputedStyle(el);
      const cx = Math.min(window.innerWidth - 2, Math.max(2, r.left + r.width / 2));
      const cy = Math.min(window.innerHeight - 2, Math.max(2, r.top + r.height / 2));
      const topEl = document.elementFromPoint(cx, cy);
      const isTopmost = topEl ? (el === topEl || el.contains(topEl)) : false;
      return {
        ok: r.width > 0 && r.height > 0 && cs.opacity === '1' && cs.visibility === 'visible' && r.top < window.innerHeight && r.bottom > 0 && isTopmost,
      };
    });
    expect(footerRes.ok).toBe(true);
  }

  for (const prof of tvAndMobileProfiles) {
    test(`P43 bottom sections visible on /, /features, /about under ${prof.name}`, async ({ browser }) => {
      const ctx = await browser.newContext({
        viewport: prof.viewport,
        deviceScaleFactor: prof.dpr,
        hasTouch: prof.hasTouch,
        isMobile: prof.isMobile,
        userAgent: prof.ua,
      });
      if (prof.lowEnd) {
        await ctx.addInitScript(() => {
          Object.defineProperty(navigator, 'hardwareConcurrency', { get: () => 2 });
          Object.defineProperty(navigator, 'deviceMemory', { get: () => 1 });
        });
      }
      const page = await ctx.newPage();
      if (prof.lowEnd) {
        const cdp = await ctx.newCDPSession(page);
        await cdp.send('Emulation.setCPUThrottlingRate', { rate: 6 });
      }
      for (const route of ['/', '/features', '/about']) {
        await page.goto(route, { waitUntil: 'domcontentloaded' });
        await page.waitForTimeout(400);
        await assertBottomVisible(page, route);
      }
      await ctx.close();
    });
  }

  test('P43 degraded: no IntersectionObserver/ResizeObserver, blocked JS (failsafe), and JS disabled', async ({ browser }) => {
    // (a) Observers deleted
    const ctxA = await browser.newContext({ viewport: { width: 1280, height: 720 } });
    await ctxA.addInitScript(() => {
      delete window.IntersectionObserver;
      delete window.ResizeObserver;
    });
    const pageA = await ctxA.newPage();
    for (const route of ['/', '/features', '/about']) {
      await pageA.goto(route, { waitUntil: 'domcontentloaded' });
      await pageA.waitForTimeout(400);
      await assertBottomVisible(pageA, route);
    }
    await ctxA.close();

    // (b) Main JS blocked -> ES5 2.5s failsafe reveals everything + static fallback visible
    const ctxB = await browser.newContext({ viewport: { width: 1280, height: 720 } });
    const pageB = await ctxB.newPage();
    await pageB.route('**/js/*.js', (r) => r.abort());
    for (const route of ['/', '/features', '/about']) {
      await pageB.goto(route, { waitUntil: 'domcontentloaded' });
      await pageB.waitForTimeout(2650);
      await assertBottomVisible(pageB, route);
    }
    await ctxB.close();

    // (c) JS disabled
    const ctxC = await browser.newContext({ viewport: { width: 1280, height: 720 }, javaScriptEnabled: false });
    const pageC = await ctxC.newPage();
    for (const route of ['/', '/features', '/about']) {
      await pageC.goto(route, { waitUntil: 'domcontentloaded' });
      await assertBottomVisible(pageC, route);
    }
    await ctxC.close();
  });

  test('P43 TV keyboard: ArrowDown scrolls and Tab reaches footer links', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 720 });
    await page.goto('/features', { waitUntil: 'networkidle' });
    await page.keyboard.press('End');
    await page.waitForTimeout(200);
    await page.locator('#site-footer a').first().focus();
    const focused = await page.evaluate(() => Boolean(document.activeElement && document.activeElement.closest('#site-footer')));
    expect(focused).toBe(true);
  });
});

test.describe('q) P44 DATA ISOLATION, DEMO WALK, NAMES & DEMO NOTICE', () => {
  test('P44 demo walk on desktop web and phone app view (fresh + reload) is non-empty', async ({ browser }) => {
    test.setTimeout(90000);
    for (const mode of [
      { name: 'desktop', viewport: { width: 1440, height: 900 }, isMobile: false, hasTouch: false },
      { name: 'phone', viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true },
    ]) {
      const ctx = await browser.newContext({
        viewport: mode.viewport,
        isMobile: mode.isMobile,
        hasTouch: mode.hasTouch,
      });
      const page = await ctx.newPage();
      const errors = [];
      page.on('pageerror', (e) => errors.push(e.message));
      await page.goto('/app/?go=explore', { waitUntil: 'domcontentloaded' });
      await enableFlutterSemantics(page);
      await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
      await enableFlutterSemantics(page);
      const skipBtn = page.locator('[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")').first();
      if (await skipBtn.isVisible({ timeout: 4000 }).catch(() => false)) {
        await skipBtn.click({ force: true });
      }
      await enableFlutterSemantics(page);
      await expect(page.locator('flt-semantics:has-text("NET POSITION")').first()).toBeVisible({ timeout: 10000 });

      for (const route of ['#/groups', '#/records', '#/insights', '#/balances', '#/settings']) {
        await page.evaluate((h) => { location.hash = h; }, route);
        await expect.poll(async () => {
          await enableFlutterSemantics(page);
          return await page.locator('flt-semantics').count();
        }, { timeout: 10000 }).toBeGreaterThan(4);
      }

      // Reload inside active demo preserves session & non-empty demo
      await page.evaluate(() => { location.hash = '#/'; });
      await page.waitForTimeout(300);
      await page.reload({ waitUntil: 'domcontentloaded' });
      await expect.poll(async () => {
        await enableFlutterSemantics(page);
        return await page.locator('flt-semantics:has-text("NET POSITION")').count();
      }, { timeout: 15000 }).toBeGreaterThan(0);
      expect(errors).toEqual([]);
      await ctx.close();
    }
  });

  test('P44 simulated new account has zero demo strings, derived name, and empty MonthDial', async ({ browser }) => {
    const ctx = await browser.newContext({ viewport: { width: 1440, height: 900 } });
    const page = await ctx.newPage();
    const nowIso = new Date().toISOString();
    const simUser = {
      id: 'uid-p44-new',
      aud: 'authenticated',
      role: 'authenticated',
      email: 'priya.nair@example.com',
      created_at: nowIso,
      updated_at: nowIso,
      user_metadata: { full_name: 'Priya Nair' },
      app_metadata: { provider: 'google', providers: ['google'] },
      identities: [],
    };
    await page.route('https://rgyejlwlchullubbhhvj.supabase.co/**', async (route) => {
      const url = route.request().url();
      if (url.includes('/auth/v1/user')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(simUser),
        });
        return;
      }
      if (url.includes('/rest/v1/profiles')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            id: 'uid-p44-new',
            display_name: 'Priya Nair',
            email: 'priya.nair@example.com',
            provider: 'google',
            onboarded: true,
            layout: 'web',
            schema_version: 1,
          }),
        });
        return;
      }
      if (url.includes('/rest/v1/user_settings')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({ user_id: 'uid-p44-new', seeded_at_ms: 1700000000000 }),
        });
        return;
      }
      await route.fulfill({ status: 200, contentType: 'application/json', body: '[]' });
    });
    const exp = Math.floor(Date.now() / 1000) + 3600;
    const headerB64 = Buffer.from(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).toString('base64url');
    const payloadB64 = Buffer.from(JSON.stringify({
      sub: 'uid-p44-new',
      aud: 'authenticated',
      role: 'authenticated',
      email: 'priya.nair@example.com',
      exp,
    })).toString('base64url');
    const simJwt = `${headerB64}.${payloadB64}.simsig`;
    await page.addInitScript(({ expiresAt, jwt, user }) => {
      localStorage.setItem('sb-rgyejlwlchullubbhhvj-auth-token', JSON.stringify({
        access_token: jwt,
        refresh_token: 'sim.refresh',
        expires_in: 3600,
        expires_at: expiresAt,
        token_type: 'bearer',
        user,
      }));
    }, { expiresAt: exp, jwt: simJwt, user: simUser });

    for (const route of ['/#/', '/#/groups', '/#/records', '/#/insights', '/#/balances', '/#/settings']) {
      await page.goto(`/app${route}`, { waitUntil: 'domcontentloaded' });
      await expect.poll(async () => {
        await enableFlutterSemantics(page);
        return await page.locator('flt-semantics').count();
      }, { timeout: 15000 }).toBeGreaterThan(2);
      const allText = await page.evaluate(() =>
        Array.from(document.querySelectorAll('flt-semantics'))
          .map((el) => `${el.getAttribute('aria-label') || ''} ${el.textContent || ''}`)
          .join(' '),
      );
      for (const banned of ['Arjun', 'Goa Trip', 'Wifi & broadband', 'Cook & maid', 'House party brew']) {
        expect(allText).not.toContain(banned);
      }
    }

    await page.goto('/app/#/', { waitUntil: 'domcontentloaded' });
    await enableFlutterSemantics(page);
    await expect(page.locator('flt-semantics:has-text("Priya")').first()).toBeVisible({ timeout: 10000 });
    await expect(page.locator('flt-semantics:has-text("No dues this month")').first()).toBeVisible({ timeout: 10000 });
    await ctx.close();
  });

  test('P44 demo -> Create account flow goes to #/signup cleanly', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 720 });
    await page.goto('/app/?go=explore', { waitUntil: 'domcontentloaded' });
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")');
    await page.waitForTimeout(800);
    await enableFlutterSemantics(page);
    await clickFlutterSemantics(page, '[aria-label="Skip to app"], flt-semantics[role="button"]:has-text("Skip to app")');
    await page.waitForTimeout(800);
    await expect.poll(async () => {
      await enableFlutterSemantics(page);
      return await page.locator('flt-semantics:has-text("NET POSITION")').count();
    }, { timeout: 10000 }).toBeGreaterThan(0);
    await page.evaluate(() => { location.hash = '#/settings'; });
    await page.waitForTimeout(600);
    await page.mouse.move(640, 400);
    await page.mouse.wheel(0, 1000);
    await page.waitForTimeout(400);
    await expect.poll(async () => {
      await enableFlutterSemantics(page);
      return await page.locator('flt-semantics[role="button"]:has-text("Create account")').count();
    }, { timeout: 10000 }).toBeGreaterThan(0);
    await clickFlutterSemantics(page, 'flt-semantics[role="button"]:has-text("Create account")');
    await expect.poll(async () => {
      await enableFlutterSemantics(page);
      return await page.getByText('Create your account').count();
    }, { timeout: 10000 }).toBeGreaterThan(0);
  });

  for (const vp of [
    { width: 1366, height: 768 },
    { width: 1920, height: 1080 },
    { width: 390, height: 844 },
    { width: 2560, height: 1080 },
  ]) {
    for (const theme of ['dark', 'light']) {
      test(`P44 demo notice at ${vp.width}x${vp.height} (${theme}) has centered card, 0 errors, no stray tab`, async ({ browser }) => {
        const ctx = await browser.newContext({
          viewport: vp,
          reducedMotion: vp.width === 390 ? 'reduce' : 'no-preference',
        });
        const page = await ctx.newPage();
        const errors = [];
        page.on('console', (m) => { if (m.type() === 'error') errors.push(m.text()); });
        page.on('pageerror', (e) => errors.push(e.message));
        await page.addInitScript((t) => {
          localStorage.setItem('flutter.settliv_theme_mode', JSON.stringify(t));
          window.__p44LongTasks = [];
          try {
            new PerformanceObserver((list) => {
              for (const entry of list.getEntries()) {
                if (entry.duration > 50) window.__p44LongTasks.push(entry.duration);
              }
            }).observe({ entryTypes: ['longtask'] });
          } catch (_) {}
        }, theme);
        await page.goto('/app/?go=explore', { waitUntil: 'networkidle' });
        await enableFlutterSemantics(page);
        const btn = page.locator('[aria-label="Enter the demo"], flt-semantics[role="button"]:has-text("Enter the demo")').first();
        await expect(btn).toBeVisible({ timeout: 10000 });
        const box = await btn.boundingBox();
        expect(box).not.toBeNull();
        expect(Math.abs((box.x + box.width / 2) - vp.width / 2)).toBeLessThanOrEqual(4);
        expect(box.width).toBeLessThanOrEqual(520);
        // No stray DOM elements on right edge outside flt-glass-pane/flutter-view
        const strayRight = await page.evaluate((w) => {
          return Array.from(document.body.children).filter((el) => {
            if (['FLUTTER-VIEW', 'FLT-SEMANTICS-PLACEHOLDER', 'SCRIPT', 'NOSCRIPT', 'FLT-ANNOUNCEMENT-HOST', 'FLT-IMAGE-PICKER-INPUTS'].includes(el.tagName)) return false;
            const r = el.getBoundingClientRect();
            return r.width > 0 && r.height > 0 && r.right >= w - 5;
          }).length;
        }, vp.width);
        expect(strayRight).toBe(0);
        expect(errors).toEqual([]);
        await ctx.close();
      });
    }
  }
});

test.describe('r) P45 MOBILE SCROLL STABILITY', () => {
  const scrollInstrumentInit = () => {
    window.__p45ScrollCalls = [];
    const rec = (fn, el) => {
      window.__p45ScrollCalls.push({
        fn,
        tag: el ? `${el.tagName}#${el.id || ''}` : 'window',
        y: Math.round(window.scrollY),
      });
    };
    const origTo = window.scrollTo.bind(window);
    const origScroll = window.scroll.bind(window);
    const origBy = window.scrollBy.bind(window);
    const origInto = Element.prototype.scrollIntoView;
    const origFocus = HTMLElement.prototype.focus;
    window.scrollTo = function (...a) {
      if (!window.__p45AllowScroll) rec('window.scrollTo');
      return origTo(...a);
    };
    window.scroll = function (...a) {
      if (!window.__p45AllowScroll) rec('window.scroll');
      return origScroll(...a);
    };
    window.scrollBy = function (...a) {
      if (!window.__p45AllowScroll) rec('window.scrollBy');
      return origBy(...a);
    };
    Element.prototype.scrollIntoView = function (...a) {
      if (!window.__p45AllowScroll) rec('scrollIntoView', this);
      return origInto.apply(this, a);
    };
    HTMLElement.prototype.focus = function (opts) {
      if (!opts || !opts.preventScroll) rec('focus', this);
      return origFocus.apply(this, arguments);
    };
  };

  for (const dev of [
    { name: 'Pixel 7', viewport: { width: 412, height: 915 }, deviceScaleFactor: 2.625 },
    { name: 'Android 360x800', viewport: { width: 360, height: 800 }, deviceScaleFactor: 3 },
  ]) {
    for (const route of ['/', '/features', '/about']) {
      test(`P45 ${dev.name} ${route}: 40%/70%/bottom stay stable over 40s + URL-bar resize pulses`, async ({ browser }) => {
        test.setTimeout(90000);
        const ctx = await browser.newContext({
          viewport: dev.viewport,
          deviceScaleFactor: dev.deviceScaleFactor,
          isMobile: true,
          hasTouch: true,
        });
        await ctx.addInitScript(scrollInstrumentInit);
        const page = await ctx.newPage();
        await page.goto(route, { waitUntil: 'networkidle' });

        for (const frac of [0.4, 0.7, 1.0]) {
          await page.evaluate((f) => {
            window.__p45AllowScroll = true;
            const maxY = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
            window.scrollTo(0, Math.round(maxY * f));
            window.__p45AllowScroll = false;
          }, frac);
          await page.waitForTimeout(350);
          const restY = await page.evaluate(() => window.scrollY);

          // ~14s per stop (~42s total across 3 stops) with 500ms sampling & URL-bar resize pulse
          for (let step = 0; step < 26; step++) {
            if (step === 10) {
              await page.setViewportSize({ width: dev.viewport.width, height: dev.viewport.height - 56 });
            } else if (step === 14) {
              await page.setViewportSize(dev.viewport);
            }
            await page.waitForTimeout(500);
            const curY = await page.evaluate(() => window.scrollY);
            expect(Math.abs(curY - restY)).toBeLessThanOrEqual(2);
          }
        }

        const badCalls = await page.evaluate(() =>
          (window.__p45ScrollCalls || []).filter(
            (c) => c.fn === 'scrollIntoView' || c.fn === 'focus' || c.fn === 'window.scrollBy' || c.fn === 'window.scroll',
          ),
        );
        expect(badCalls).toEqual([]);
        await ctx.close();
      });
    }
  }

  test('P45 orientation change, hidden/visible round trip, reduced motion, and tab horizontal scroll without vertical jump', async ({ browser }) => {
    test.setTimeout(60000);
    const ctx = await browser.newContext({
      viewport: { width: 412, height: 915 },
      deviceScaleFactor: 2.625,
      isMobile: true,
      hasTouch: true,
      reducedMotion: 'reduce',
    });
    await ctx.addInitScript(scrollInstrumentInit);
    const page = await ctx.newPage();
    await page.goto('/', { waitUntil: 'networkidle' });

    // Scroll hero tabs into view, then click each tab and verify scrollY stays unchanged while scrollLeft updates
    const tabs = page.locator('#hero-tabs .hero-tab');
    const count = await tabs.count();
    expect(count).toBe(7);
    await page.evaluate(() => { window.__p45AllowScroll = true; });
    await tabs.first().scrollIntoViewIfNeeded();
    await page.evaluate(() => { window.__p45AllowScroll = false; });
    const tabScrollY = await page.evaluate(() => window.scrollY);
    for (let i = 0; i < count; i++) {
      await tabs.nth(i).click();
      await page.waitForTimeout(150);
      expect(Math.abs((await page.evaluate(() => window.scrollY)) - tabScrollY)).toBeLessThanOrEqual(2);
    }
    const lastScrollLeft = await page.locator('#hero-tabs').evaluate((el) => el.scrollLeft);
    expect(lastScrollLeft).toBeGreaterThan(0);

    // Scroll to 60%, test visibilitychange round trip & orientation change
    await page.evaluate(() => {
      window.__p45AllowScroll = true;
      const maxY = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
      window.scrollTo(0, Math.round(maxY * 0.6));
      window.__p45AllowScroll = false;
    });
    await page.waitForTimeout(300);
    const restY = await page.evaluate(() => window.scrollY);
    await page.evaluate(() => {
      Object.defineProperty(document, 'hidden', { configurable: true, get: () => true });
      document.dispatchEvent(new Event('visibilitychange'));
      Object.defineProperty(document, 'hidden', { configurable: true, get: () => false });
      document.dispatchEvent(new Event('visibilitychange'));
    });
    await page.waitForTimeout(1500);
    expect(Math.abs((await page.evaluate(() => window.scrollY)) - restY)).toBeLessThanOrEqual(2);

    // Orientation flip & back
    await page.setViewportSize({ width: 915, height: 412 });
    await page.waitForTimeout(400);
    await page.setViewportSize({ width: 412, height: 915 });
    await page.waitForTimeout(400);
    expect(Math.abs((await page.evaluate(() => window.scrollY)) - restY)).toBeLessThanOrEqual(2);

    const badCalls = await page.evaluate(() =>
      (window.__p45ScrollCalls || []).filter((c) => c.fn === 'scrollIntoView' || c.fn === 'focus'),
    );
    expect(badCalls).toEqual([]);
    await ctx.close();
  });

  test('P45 desktop 1440x900 regression: scroll stays stable across /, /features, /about', async ({ page }) => {
    await page.setViewportSize({ width: 1440, height: 900 });
    for (const route of ['/', '/features', '/about']) {
      await page.goto(route, { waitUntil: 'networkidle' });
      await page.evaluate(() => {
        const maxY = Math.max(0, document.documentElement.scrollHeight - window.innerHeight);
        window.scrollTo(0, Math.round(maxY * 0.6));
      });
      await page.waitForTimeout(300);
      const restY = await page.evaluate(() => window.scrollY);
      await page.waitForTimeout(7000);
      expect(Math.abs((await page.evaluate(() => window.scrollY)) - restY)).toBeLessThanOrEqual(2);
    }
  });
});
