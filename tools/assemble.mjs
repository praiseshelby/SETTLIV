import fs from 'node:fs';
import path from 'node:path';
import { execSync } from 'node:child_process';

const root = process.cwd();
const landingDir = path.join(root, 'landing');
const appBuildDir = path.join(root, 'build', 'web');
const distDir = path.join(root, 'dist');
const distAppDir = path.join(distDir, 'app');

if (!fs.existsSync(appBuildDir)) {
  console.error('Missing build/web. Run: flutter build web --release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none');
  process.exit(1);
}

// Compute build id: <yyyyMMddHHmm>-<git short sha>
const now = new Date();
const pad = (n) => String(n).padStart(2, '0');
const stamp = `${now.getFullYear()}${pad(now.getMonth() + 1)}${pad(now.getDate())}${pad(now.getHours())}${pad(now.getMinutes())}`;
let sha = 'nogit';
try {
  sha = execSync('git rev-parse --short HEAD', { encoding: 'utf8' }).trim();
} catch (_) {}
const buildId = `${stamp}-${sha}`;

// Clean & rebuild dist/
fs.rmSync(distDir, { recursive: true, force: true });
fs.mkdirSync(distDir, { recursive: true });

const EXCLUDE_LANDING = new Set(['tools', 'test', 'README.md', 'vercel.json', '.vercel', 'node_modules']);

function copyRecursive(src, dst, filterRoot = false) {
  fs.mkdirSync(dst, { recursive: true });
  for (const entry of fs.readdirSync(src, { withFileTypes: true })) {
    if (filterRoot && EXCLUDE_LANDING.has(entry.name)) continue;
    const s = path.join(src, entry.name);
    const d = path.join(dst, entry.name);
    if (entry.isDirectory()) {
      copyRecursive(s, d, false);
    } else {
      fs.copyFileSync(s, d);
    }
  }
}

copyRecursive(landingDir, distDir, true);
copyRecursive(appBuildDir, distAppDir, false);

// Inject <meta name="build"> and console log into every landing HTML page
for (const name of ['index.html', 'features.html', 'about.html', '404.html']) {
  const htmlPath = path.join(distDir, name);
  if (!fs.existsSync(htmlPath)) continue;
  let html = fs.readFileSync(htmlPath, 'utf8');
  const injection = `  <meta name="build" content="${buildId}">\n  <script>console.info('Settliv build:', '${buildId}');</script>\n</head>`;
  html = html.replace('</head>', injection);
  fs.writeFileSync(htmlPath, html, 'utf8');
}

// Write dist/version.json
fs.writeFileSync(
  path.join(distDir, 'version.json'),
  JSON.stringify({ build: buildId, landing: buildId, app: buildId }, null, 2) + '\n',
  'utf8',
);

// Write dist/robots.txt and dist/sitemap.xml
fs.writeFileSync(
  path.join(distDir, 'robots.txt'),
  `User-agent: *\nAllow: /\n\nSitemap: https://settliv.vercel.app/sitemap.xml\n`,
  'utf8',
);
fs.writeFileSync(
  path.join(distDir, 'sitemap.xml'),
  `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n  <url><loc>https://settliv.vercel.app/</loc></url>\n  <url><loc>https://settliv.vercel.app/features</loc></url>\n  <url><loc>https://settliv.vercel.app/about</loc></url>\n</urlset>\n`,
  'utf8',
);

// Write dist/flutter_service_worker.js (old-version kill switch at root)
fs.writeFileSync(
  path.join(distDir, 'flutter_service_worker.js'),
  `// Kill switch for legacy root Flutter service worker (never touches /app/)
self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.map((k) => caches.delete(k)));
    await self.registration.unregister();
    const clients = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of clients) {
      if (client.navigate) {
        client.navigate(client.url);
      }
    }
  })());
});

self.addEventListener('fetch', (event) => {
  event.respondWith(fetch(event.request));
});
`,
  'utf8',
);

// Merge existing vercel.json + Step 2d rules into dist/vercel.json
const baseVercel = fs.existsSync(path.join(root, 'vercel.json'))
  ? JSON.parse(fs.readFileSync(path.join(root, 'vercel.json'), 'utf8'))
  : {};

const noCacheHeaders = [
  { key: 'Cache-Control', value: 'public, max-age=0, must-revalidate' },
];
const noCachePaths = [
  '/',
  '/(.*).html',
  '/css/(.*)',
  '/js/(.*)',
  '/version.json',
  '/app/index.html',
  '/app/flutter_bootstrap.js',
  '/app/flutter_service_worker.js',
  '/app/version.json',
  '/app/main.dart.js',
];

const distVercel = {
  ...baseVercel,
  cleanUrls: true,
  redirects: [
    { source: '/app', destination: '/app/', permanent: true },
  ],
  rewrites: [
    { source: '/app/(.*)', destination: '/app/index.html' },
  ],
  headers: [
    {
      source: '/(.*)',
      headers: [
        { key: 'X-Content-Type-Options', value: 'nosniff' },
        { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
      ],
    },
    ...noCachePaths.map((source) => ({ source, headers: noCacheHeaders })),
  ],
};

fs.writeFileSync(
  path.join(distDir, 'vercel.json'),
  JSON.stringify(distVercel, null, 2) + '\n',
  'utf8',
);

console.log(`Assembled dist/ (build: ${buildId})`);
