import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const distDir = path.resolve(__dirname, '..', 'dist');
const port = Number(process.env.PORT || 5173);

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.mjs': 'application/javascript; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.ico': 'image/x-icon',
  '.woff2': 'font/woff2',
  '.ttf': 'font/ttf',
  '.otf': 'font/otf',
  '.wasm': 'application/wasm',
  '.xml': 'application/xml; charset=utf-8',
  '.txt': 'text/plain; charset=utf-8',
};

const NO_CACHE_PATHS = new Set([
  '/',
  '/version.json',
  '/app/index.html',
  '/app/flutter_bootstrap.js',
  '/app/flutter_service_worker.js',
  '/app/version.json',
  '/app/main.dart.js',
]);

function shouldNoCache(pathname) {
  if (NO_CACHE_PATHS.has(pathname)) return true;
  if (pathname.endsWith('.html')) return true;
  if (pathname.startsWith('/css/') || pathname.startsWith('/js/')) return true;
  return false;
}

const server = http.createServer((req, res) => {
  const urlObj = new URL(req.url || '/', `http://127.0.0.1:${port}`);
  let pathname = decodeURIComponent(urlObj.pathname);
  const search = urlObj.search || '';

  // Base security headers
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');

  // Redirect /app -> /app/
  if (pathname === '/app') {
    res.writeHead(308, { Location: `/app/${search}` });
    res.end();
    return;
  }

  // cleanUrls: redirect /xxx.html -> /xxx (except /app/index.html)
  if (pathname.endsWith('.html') && !pathname.startsWith('/app/')) {
    const clean = pathname === '/index.html' ? '/' : pathname.slice(0, -5);
    res.writeHead(308, { Location: `${clean}${search}` });
    res.end();
    return;
  }

  let filePath = null;
  if (pathname === '/') {
    filePath = path.join(distDir, 'index.html');
  } else if (pathname === '/app/') {
    filePath = path.join(distDir, 'app', 'index.html');
  } else {
    const candidate = path.join(distDir, pathname.replace(/^\//, ''));
    if (fs.existsSync(candidate) && fs.statSync(candidate).isFile()) {
      filePath = candidate;
    } else if (!path.extname(pathname)) {
      const htmlCand = candidate + '.html';
      if (fs.existsSync(htmlCand) && fs.statSync(htmlCand).isFile()) {
        filePath = htmlCand;
      }
    }
    // Rewrite /app/(.*) -> /app/index.html when file not found
    if (!filePath && pathname.startsWith('/app/')) {
      filePath = path.join(distDir, 'app', 'index.html');
    }
  }

  if (!filePath || !fs.existsSync(filePath)) {
    const p404 = path.join(distDir, '404.html');
    res.setHeader('Cache-Control', 'public, max-age=0, must-revalidate');
    res.writeHead(404, { 'Content-Type': 'text/html; charset=utf-8' });
    res.end(fs.existsSync(p404) ? fs.readFileSync(p404) : 'Not found');
    return;
  }

  const ext = path.extname(filePath).toLowerCase();
  const mime = MIME[ext] || 'application/octet-stream';
  if (shouldNoCache(pathname) || filePath.endsWith('.html')) {
    res.setHeader('Cache-Control', 'public, max-age=0, must-revalidate');
  } else {
    res.setHeader('Cache-Control', 'public, max-age=31536000, immutable');
  }
  res.writeHead(200, { 'Content-Type': mime });
  fs.createReadStream(filePath).pipe(res);
});

server.listen(port, '127.0.0.1', () => {
  console.log(`Serving dist/ at http://127.0.0.1:${port}`);
});
