// B5: Playwright DOM Contrast Audit (composite alpha up ancestors; >= 4.5:1 body, >= 3:1 large text)
import { chromium } from './e2e/node_modules/playwright/index.mjs';
import { spawn } from 'node:child_process';

const PORT = 5176;
const BASE = `http://127.0.0.1:${PORT}`;

function startServer() {
  return new Promise((resolve, reject) => {
    const proc = spawn('node', ['tools/serve-dist.mjs'], {
      env: { ...process.env, PORT: String(PORT) },
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    const timer = setTimeout(() => reject(new Error('serve-dist timeout')), 8000);
    proc.stdout.on('data', (c) => {
      if (String(c).includes(String(PORT))) { clearTimeout(timer); resolve(proc); }
    });
  });
}

const TARGETS = [
  { path: '/', width: 1440, height: 900 },
  { path: '/features', width: 1440, height: 900 },
  { path: '/about', width: 1440, height: 900 },
  { path: '/zzz-404', width: 1440, height: 900 },
  { path: '/', width: 390, height: 844 },
];

const srv = await startServer();
let totalFails = 0;
try {
  const browser = await chromium.launch();
  for (const t of TARGETS) {
    const page = await browser.newPage({ viewport: { width: t.width, height: t.height } });
    await page.goto(`${BASE}${t.path}`, { waitUntil: 'networkidle' });
    await page.waitForTimeout(300);

    const res = await page.evaluate(() => {
      const parseRgba = (str) => {
        const m = str.match(/rgba?\(([^)]+)\)/);
        if (!m) return [8, 9, 13, 1];
        const parts = m[1].split(',').map((x) => parseFloat(x.trim()));
        return [parts[0], parts[1], parts[2], parts.length === 4 ? parts[3] : 1];
      };
      const blend = (fg, bg) => {
        const a = fg[3];
        return [fg[0] * a + bg[0] * (1 - a), fg[1] * a + bg[1] * (1 - a), fg[2] * a + bg[2] * (1 - a), 1];
      };
      const lum = ([r, g, b]) => {
        const a = [r, g, b].map((v) => { v /= 255; return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4); });
        return 0.2126 * a[0] + 0.7152 * a[1] + 0.0722 * a[2];
      };
      const ratio = (c1, c2) => {
        const l1 = lum(c1), l2 = lum(c2);
        return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
      };
      const effectiveBg = (el) => {
        const chain = [];
        let cur = el;
        while (cur && cur.nodeType === 1) {
          chain.unshift(parseRgba(getComputedStyle(cur).backgroundColor));
          cur = cur.parentElement;
        }
        let bg = [8, 9, 13, 1];
        for (const layer of chain) {
          if (layer[3] > 0) bg = blend(layer, bg);
        }
        return bg;
      };

      const failures = [];
      const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
      let node;
      while ((node = walker.nextNode())) {
        if (!node.nodeValue || !node.nodeValue.trim()) continue;
        const el = node.parentElement;
        if (!el || el.closest('.sr-only') || el.closest('svg')) continue;
        const cs = getComputedStyle(el);
        if (cs.display === 'none' || cs.visibility === 'hidden' || parseFloat(cs.opacity) < 0.1) continue;
        // Skip gradient-clipped pearl-chrome text (background-clip: text makes color transparent)
        if (cs.webkitBackgroundClip === 'text' || cs.backgroundClip === 'text') continue;
        const r = el.getBoundingClientRect();
        if (r.width === 0 || r.height === 0) continue;

        const fg = parseRgba(cs.color);
        if (fg[3] < 0.1) continue;
        const bg = effectiveBg(el);
        const fgBlended = fg[3] < 1 ? blend(fg, bg) : fg;
        const cr = ratio(fgBlended, bg);
        const fs = parseFloat(cs.fontSize);
        const fw = parseInt(cs.fontWeight, 10) || 400;
        const isLarge = fs >= 24 || (fs >= 18.66 && fw >= 700);
        const minReq = isLarge ? 3.0 : 4.5;
        if (cr < minReq) {
          failures.push({
            text: node.nodeValue.trim().slice(0, 40),
            ratio: Number(cr.toFixed(2)),
            req: minReq,
            fg: cs.color,
            bg: bg.map((x) => Math.round(x)).join(','),
          });
        }
      }
      return { failures };
    });

    console.log(`${t.path} (${t.width}px): ${res.failures.length} failures`);
    if (res.failures.length) {
      totalFails += res.failures.length;
      console.log(JSON.stringify(res.failures.slice(0, 8), null, 2));
    }
    await page.close();
  }
  await browser.close();
} finally {
  srv.kill();
}
if (totalFails > 0) process.exit(1);
