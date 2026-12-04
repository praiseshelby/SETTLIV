import { APP_URL, COPY, appLink } from './site-config.js';

export function initFooter() {
  const host = document.getElementById('site-footer');
  if (!host) return;
  host.className = 'site-footer';
  host.innerHTML = `
    <div class="container site-footer__slim">
      <div class="site-footer__brand">
        <a href="/" class="lockup" aria-label="Settliv home">
          <svg class="lockup__svg" viewBox="0 0 28 28" aria-hidden="true">
            <circle class="lockup__ring" cx="14" cy="14" r="11" />
            <circle cx="25" cy="14" r="3" fill="var(--emerald)" />
            <circle cx="3" cy="14" r="3" fill="var(--coral)" />
          </svg>
          <span class="lockup__wordmark" style="font-size: 20px;">SETTLIV</span>
        </a>
        <span class="mono-label">${COPY.footer.copyright}</span>
      </div>

      <div class="site-footer__groups mono-label">
        <div class="site-footer__group">
          <span class="site-footer__glabel">Product</span>
          <a href="/features">${COPY.nav.features}</a>
          <a href="/about">${COPY.nav.about}</a>
          <a href="${appLink('explore')}">Explore without an account</a>
        </div>
        <div class="site-footer__group">
          <span class="site-footer__glabel">Account</span>
          <a href="${appLink('signin')}">${COPY.nav.signIn}</a>
          <a href="${appLink('signup')}">${COPY.nav.createAccount}</a>
        </div>
        <div class="site-footer__group">
          <span class="site-footer__glabel">Legal</span>
          <a href="${APP_URL}/privacy">Privacy policy</a>
        </div>
      </div>
    </div>
  `;
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initFooter);
} else {
  initFooter();
}
