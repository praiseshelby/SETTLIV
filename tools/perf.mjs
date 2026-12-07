// E8: Playwright + CDP performance check on / (scroll + mouse sweep for 10s, unthrottled & 4x CPU)
// Note: Headless Chromium software rendering is only a relative signal, not real GPU numbers.
import { chromium } from './e2e/node_modules/playwright/index.mjs';
import { spawn } from 'node:child_process';

const PORT = 5175;
const URL = `http://127.0.0.1:${PORT}/`;

function startServer() {
  return new Promise((resolve, reject) => {
    const proc = spawn('node', ['tools/serve-dist.mjs'], {
      env: { ...process.env, PORT: String(PORT) },
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    const timer = setTimeout(() => reject(new Error('serve-dist timeout')), 8000);
    proc.stdout.on('data', (chunk) => {
      if (String(chunk).includes(String(PORT))) {
        clearTimeout(timer);
        resolve(proc);
      }
    });
    proc.on('error', (err) => {
      clearTimeout(timer);
      reject(err);
    });
  });
}

async function runPass(browser, { cpuRate }) {
  const context = await browser.newContext({ viewport: { width: 1440, height: 900 } });
  const page = await context.newPage();
  const cdp = await context.newCDPSession(page);
  if (cpuRate > 1) {
    await cdp.send('Emulation.setCPUThrottlingRate', { rate: cpuRate });
  }

  await page.addInitScript(() => {
    window.__longTasks = [];
    window.__frameDeltas = [];
    new PerformanceObserver((list) => {
      for (const e of list.getEntries()) window.__longTasks.push(e.duration);
    }).observe({ entryTypes: ['longtask'] });
    let last = 0;
    const step = (now) => {
      if (last > 0) window.__frameDeltas.push(now - last);
      last = now;
      requestAnimationFrame(step);
    };
    requestAnimationFrame(step);
  });

  await page.goto(URL, { waitUntil: 'networkidle' });
  await page.waitForTimeout(500);

  const stageBox = await page.locator('#hero-stage').boundingBox();
  const start = Date.now();
  let dir = 1;
  while (Date.now() - start < 10000) {
    if (stageBox) {
      await page.mouse.move(
        stageBox.x + (dir > 0 ? stageBox.width * 0.25 : stageBox.width * 0.75),
        stageBox.y + stageBox.height * 0.5,
        { steps: 4 },
      );
    }
    await page.evaluate((d) => window.scrollBy(0, d * 240), dir);
    dir *= -1;
    await page.waitForTimeout(250);
  }

  const { deltas, longTasks } = await page.evaluate(() => ({
    deltas: window.__frameDeltas.slice(),
    longTasks: window.__longTasks.slice(),
  }));

  await context.close();
  deltas.sort((a, b) => a - b);
  const p95 = deltas.length ? deltas[Math.floor(deltas.length * 0.95)] : 0;
  const maxLong = longTasks.length ? Math.max(...longTasks) : 0;
  return { p95: Number(p95.toFixed(2)), maxLong: Number(maxLong.toFixed(2)), frames: deltas.length };
}

const srv = await startServer();
try {
  const browser = await chromium.launch();
  const unthrottled = await runPass(browser, { cpuRate: 1 });
  const throttled = await runPass(browser, { cpuRate: 4 });
  await browser.close();

  console.log('NOTE: Headless Chromium software rendering is only a relative signal, not real GPU numbers.');
  console.log('Unthrottled:', JSON.stringify(unthrottled));
  console.log('4x CPU Throttled:', JSON.stringify(throttled));
  if (unthrottled.maxLong > 120 || throttled.maxLong > 120) {
    console.warn('WARNING: Long task > 120ms detected');
  }
} finally {
  srv.kill();
}
