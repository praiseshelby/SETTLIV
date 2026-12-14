import { APP_URL, COPY, appLink } from './site-config.js';
import { getEffectiveReducedMotion, setMotionPref } from './governor.js';
import { ledgerStepSvg, wordmarkHtml } from './brand.js';

export function initFooter() {
  const host = document.getElementById('site-footer');
  if (!host || host.dataset.init === '1') return;
  host.dataset.init = '1';

  const hasSession = document.documentElement.classList.contains('has-session');
  const reduced = getEffectiveReducedMotion();
  const hasBigWordmark = Boolean(document.getElementById('big-wordmark'));

  host.className = 'site-footer';
  host.innerHTML = `
    <div class="container site-footer__slim">
      <div class="site-footer__brand">
        <a href="/" class="lockup" aria-label="Settliv home">
          ${ledgerStepSvg({ size: 22, animated: false })}
          ${wordmarkHtml({ sizePx: 20 })}
        </a>
        <span class="mono-label">${COPY.footer.copyright} &middot; BUILT BY PRAISE SHELBY</span>
      </div>
      <button type="button" id="motion-toggle" class="motion-toggle" aria-pressed="${reduced}">
        Motion: ${reduced ? 'Reduced' : 'Full'}
      </button>
      ${hasBigWordmark ? '' : `
      <div class="site-footer__groups mono-label">
        <div class="site-footer__group">
          <span class="site-footer__glabel">Product</span>
          <a href="/features">${COPY.nav.features}</a>
          <a href="/about">${COPY.nav.about}</a>
          <a href="${appLink('explore')}">Explore without an account</a>
        </div>
        <div class="site-footer__group">
          <span class="site-footer__glabel">Account</span>
          ${
            hasSession
              ? `<a href="${APP_URL}">Open Settliv</a>`
              : `<a href="${appLink('signin')}">${COPY.nav.signIn}</a><a href="${appLink('signup')}">${COPY.nav.createAccount}</a>`
          }
        </div>
        <div class="site-footer__group">
          <span class="site-footer__glabel">Legal</span>
          <a href="${APP_URL}#/privacy">Privacy policy</a>
        </div>
      </div>`}
    </div>
  `;

  const btn = host.querySelector('#motion-toggle');
  if (btn) {
    btn.addEventListener('click', () => {
      const nextPref = getEffectiveReducedMotion() ? 'full' : 'reduced';
      const nowReduced = setMotionPref(nextPref);
      btn.setAttribute('aria-pressed', String(nowReduced));
      btn.textContent = `Motion: ${nowReduced ? 'Reduced' : 'Full'}`;
    });
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initFooter);
} else {
  initFooter();
}
