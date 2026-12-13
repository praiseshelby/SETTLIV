const baseUrl = (process.argv[2] || '').replace(/\/$/, '');
const expectedBuild = process.argv[3] || '';

if (!baseUrl || !expectedBuild) {
  console.error('Usage: node tools/verify-live.mjs <base-url> <expected-build>');
  process.exit(1);
}

const results = [];
function check(name, ok, detail = '') {
  results.push({ name, ok, detail });
  console.log(`${ok ? 'PASS' : 'FAIL'} | ${name}${detail ? ` (${detail})` : ''}`);
}

const cb = `cb=${Date.now()}`;

const rHome = await fetch(`${baseUrl}/?${cb}`);
const homeHtml = await rHome.text();
check('GET / == 200', rHome.status === 200, `status=${rHome.status}`);
check('GET / has landing title', homeHtml.includes('We do the splitting'), '');
check('GET / has build meta', homeHtml.includes(`content="${expectedBuild}"`), expectedBuild);
const homeCc = rHome.headers.get('cache-control') || '';
check('GET / has no-cache header', homeCc.includes('no-store') || homeCc.includes('max-age=0'), homeCc);

const rVer = await fetch(`${baseUrl}/version.json?${cb}`);
const verJson = await rVer.json().catch(() => ({}));
check('GET /version.json matches expected build', rVer.status === 200 && verJson.build === expectedBuild, verJson.build || '');

const rFeat = await fetch(`${baseUrl}/features?${cb}`);
check('GET /features == 200', rFeat.status === 200, `status=${rFeat.status}`);

const rAbout = await fetch(`${baseUrl}/about?${cb}`);
check('GET /about == 200', rAbout.status === 200, `status=${rAbout.status}`);

const rFeatHtml = await fetch(`${baseUrl}/features.html`, { redirect: 'manual' });
check('GET /features.html redirects', rFeatHtml.status >= 300 && rFeatHtml.status < 400, `status=${rFeatHtml.status}`);

const rApp = await fetch(`${baseUrl}/app/?${cb}`);
const appHtml = await rApp.text();
check('GET /app/ == 200 & references flutter_bootstrap.js', rApp.status === 200 && appHtml.includes('flutter_bootstrap.js'), `status=${rApp.status}`);

const r404 = await fetch(`${baseUrl}/zzz?${cb}`);
const html404 = await r404.text();
check('GET /zzz == 404 branded page', r404.status === 404 && html404.includes('Back to home'), `status=${r404.status}`);

const rSw = await fetch(`${baseUrl}/flutter_service_worker.js?${cb}`);
const swText = await rSw.text();
check('GET /flutter_service_worker.js is kill switch', rSw.status === 200 && swText.includes('unregister'), `status=${rSw.status}`);

const rOldMain = await fetch(`${baseUrl}/main.dart.js?${cb}`);
check('GET /main.dart.js == 404', rOldMain.status === 404, `status=${rOldMain.status}`);

if (results.some((r) => !r.ok)) {
  process.exit(1);
}
console.log(`ALL ${results.length} LIVE CHECKS PASSED.`);
