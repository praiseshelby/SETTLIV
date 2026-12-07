// Shared Brand Identity: Ledger Step motif + SETTLIV wordmark with joined TT crossbars

export function ledgerStepSvg({ size = 26, className = 'ledger-step', animated = true } = {}) {
  return `
    <svg class="${className}${animated ? ' is-anim' : ''}" width="${size}" height="${size}" viewBox="0 0 28 28" aria-hidden="true">
      <polygon class="ledger-step__slab ledger-step__slab--e" points="5,5 12,5 10,23 3,23" fill="var(--emerald)" />
      <polygon class="ledger-step__slab ledger-step__slab--c" points="16,5 23,5 25,23 18,23" fill="var(--coral)" />
    </svg>
  `;
}

export function wordmarkHtml({ className = 'lockup__wordmark', sizePx } = {}) {
  const styleAttr = sizePx ? ` style="font-size: ${sizePx}px;"` : '';
  return `<span class="${className}"${styleAttr}><span>S</span><span>E</span><span class="wm-t1">T</span><span class="wm-t2">T</span><span>L</span><span>I</span><span>V</span></span>`;
}
