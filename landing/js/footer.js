import { APP_URL, COPY, appLink } from './site-config.js';

export function initFooter() {
  const footerHost = document.getElementById('site-footer');
  if (!footerHost) return;

  footerHost.className = 'site-footer';
  footerHost.innerHTML = `
    <div class="container">
      <div class="site-footer__wordmark" aria-label="Settliv">SETTLIV</div>
      <div class="site-footer__row">
        <div class="site-footer__links">
          <a href="/features">${COPY.nav.features}</a>
          <a href="/about">${COPY.nav.about}</a>
          <a href="${appLink('explore')}">Explore without an account</a>
          <a href="${appLink('signin')}">${COPY.nav.signIn}</a>
          <a href="${appLink('signup')}">${COPY.nav.createAccount}</a>
          <a href="${APP_URL}/privacy">Privacy policy</a>
        </div>
        <div>${COPY.footer.copyright}</div>
      </div>
    </div>
  `;
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initFooter);
} else {
  initFooter();
}
