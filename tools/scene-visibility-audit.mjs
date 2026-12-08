import { chromium } from './e2e/node_modules/playwright/index.mjs';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';

const distDir = path.resolve('dist');
const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.json': 'application/json',
  '.woff2': 'font/woff2',
  '.ttf': 'font/ttf',
};

function startServer() {
  return new Promise((resolve) => {
    const server = http.createServer((req, res) => {
      const urlPath = (req.url || '/').split('?')[0];
      let filePath = path.join(distDir, urlPath === '/' ? 'index.html' : urlPath);
      if (!fs.existsSync(filePath) || fs.statSync(filePath).isDirectory()) {
        if (fs.existsSync(filePath + '.html')) filePath += '.html';
        else if (fs.existsSync(path.join(filePath, 'index.html'))) filePath = path.join(filePath, 'index.html');
        else filePath = path.join(distDir, '404.html');
      }
      const ext = path.extname(filePath);
      res.writeHead(200, { 'Content-Type': MIME[ext] || 'application/octet-stream' });
      fs.createReadStream(filePath).pipe(res);
    });
    server.listen(0, '127.0.0.1', () => resolve(server));
  });
}

async function analyzePngBuffer(page, pngBuffer) {
  const b64 = pngBuffer.toString('base64');
  return page.evaluate((dataUrl) => new Promise((res) => {
    const img = new Image();
    img.onload = () => {
      const c = document.createElement('canvas');
      c.width = img.width;
      c.height = img.height;
      const ctx = c.getContext('2d');
      ctx.drawImage(img, 0, 0);
      const { data, width, height } = ctx.getImageData(0, 0, c.width, c.height);
      const lums = new Float32Array(width * height);
      for (let i = 0; i < lums.length; i++) {
        const o = i * 4;
        lums[i] = 0.2126 * data[o] + 0.7152 * data[o + 1] + 0.0722 * data[o + 2];
      }
      const sorted = Float32Array.from(lums).sort();
      const p2 = sorted[Math.floor(sorted.length * 0.02)];
      const p50 = sorted[Math.floor(sorted.length * 0.5)];
      const p98 = sorted[Math.floor(sorted.length * 0.98)];
      const lumContrast = Math.max(Math.abs(p98 - p50), Math.abs(p50 - p2));

      let sum = 0;
      let sumSq = 0;
      let count = 0;
      for (let y = 1; y < height - 1; y++) {
        for (let x = 1; x < width - 1; x++) {
          const idx = y * width + x;
          const lap =
            lums[idx - width] +
            lums[idx + width] +
            lums[idx - 1] +
            lums[idx + 1] -
            4 * lums[idx];
          sum += lap;
          sumSq += lap * lap;
          count++;
        }
      }
      const mean = sum / count;
      const lapVar = sumSq / count - mean * mean;
      res({ lumContrast, lapVar });
    };
    img.src = dataUrl;
  }), `data:image/png;base64,${b64}`);
}

const server = await startServer();
const port = server.address().port;
const base = `http://127.0.0.1:${port}`;
const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });

const results = [];
let failures = 0;

// 1. Hero Dark (7 scenes x 5 timeline positions)
await page.goto(`${base}/`);
await page.waitForTimeout(450);

const tabs = await page.locator('.hero-tab').all();
for (let i = 0; i < tabs.length; i++) {
  const name = (await tabs[i].innerText()).trim().toLowerCase();
  await tabs[i].click();
  await page.waitForTimeout(450); // wait for 340ms entrance transition to complete

  const wrapperState = await page.evaluate(() => {
    const el = document.getElementById('hero-stage-art');
    const cs = getComputedStyle(el);
    return { filter: cs.filter, opacity: cs.opacity, transform: cs.transform };
  });
  if (wrapperState.filter !== 'none' || wrapperState.opacity !== '1' || wrapperState.transform !== 'none') {
    console.error(`WRAPPER INVARIANT FAIL on hero ${name}:`, wrapperState);
    failures++;
  }

  for (let p = 0; p < 5; p++) {
    await page.waitForTimeout(260);
    const png = await page.locator('#hero-stage-art').screenshot();
    const m = await analyzePngBuffer(page, png);
    results.push({ context: 'hero-dark', scene: name, pos: p, ...m });
  }
}

// Doorway scene on Home dark band
const doorway = page.locator('#explore-doorway');
await doorway.scrollIntoViewIfNeeded();
await page.waitForTimeout(500);
for (let p = 0; p < 5; p++) {
  await page.waitForTimeout(350);
  const png = await doorway.screenshot();
  const m = await analyzePngBuffer(page, png);
  results.push({ context: 'home-dark', scene: 'doorway', pos: p, ...m });
}

// 2. Features dark & paper placements
await page.goto(`${base}/features`);
await page.waitForTimeout(500);
const featPlacements = [
  { id: 'splitting', scene: 'split', ctx: 'features-paper' },
  { id: 'settle-upi', scene: 'upi', ctx: 'features-dark' },
  { id: 'quick-add', scene: 'quickadd', ctx: 'features-dark' },
  { id: 'paste-sms', scene: 'sms', ctx: 'features-paper' },
  { id: 'groups', scene: 'groups', ctx: 'features-dark' },
  { id: 'insights', scene: 'insights', ctx: 'features-paper' },
];

for (const fp of featPlacements) {
  const sec = page.locator(`#${fp.id} .feature__art, #${fp.id} .stage-panel__art`).first();
  await sec.scrollIntoViewIfNeeded();
  await page.waitForTimeout(450);
  for (let p = 0; p < 5; p++) {
    await page.waitForTimeout(260);
    const png = await sec.screenshot();
    const m = await analyzePngBuffer(page, png);
    results.push({ context: fp.ctx, scene: fp.scene, pos: p, ...m });
  }
}

const refRows = results.filter((r) => r.context === 'hero-dark' && r.scene === 'split');
const refLum = refRows.reduce((a, r) => a + r.lumContrast, 0) / refRows.length;
const refLap = refRows.reduce((a, r) => a + r.lapVar, 0) / refRows.length;

console.log(`Reference (hero split): lumContrast=${refLum.toFixed(2)}, lapVar=${refLap.toFixed(2)}`);
console.log('context\tscene\tminLum%\tminLap%\tstatus');

const groups = new Map();
for (const r of results) {
  const k = `${r.context}|${r.scene}`;
  if (!groups.has(k)) groups.set(k, []);
  groups.get(k).push(r);
}

for (const [k, rows] of groups.entries()) {
  const [ctx, scene] = k.split('|');
  const minLumPct = Math.min(...rows.map((r) => (r.lumContrast / refLum) * 100));
  const minLapPct = Math.min(...rows.map((r) => (r.lapVar / refLap) * 100));
  const ok = minLumPct >= 70 && minLapPct >= 70;
  if (!ok) failures++;
  console.log(`${ctx}\t${scene}\t${minLumPct.toFixed(1)}%\t${minLapPct.toFixed(1)}%\t${ok ? 'PASS' : 'FAIL'}`);
}

await browser.close();
server.close();
if (failures > 0) {
  console.error(`Scene visibility audit failed: ${failures} failures`);
  process.exit(1);
}
console.log('Scene visibility audit: 0 failures');
