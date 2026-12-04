import { COPY } from './site-config.js';
import { initEngine } from './engine.js';

export function initPoster() {
  initHeroRoller();
  initHeroReveal();

  const startEngine = async () => {
    const engine = await initEngine();
    initSettleChapter(engine);
  };

  if (document.readyState === 'complete') {
    requestAnimationFrame(() => setTimeout(startEngine, 50));
  } else {
    window.addEventListener('load', () => {
      requestAnimationFrame(() => setTimeout(startEngine, 50));
    }, { once: true });
  }
}

function initHeroRoller() {
  const h1 = document.getElementById('hero-h1');
  const slot = document.getElementById('hero-slot');
  const measure = document.getElementById('hero-measure');
  const rollerLine = document.getElementById('hero-roller-line');
  if (!h1 || !slot || !measure || !rollerLine) return;

  const words = COPY.hero.rollerWords;
  slot.innerHTML = words
    .map((w, i) => `<span class="hero__slot-word accent-emerald${i === 0 ? ' is-active' : ''}">${w}</span>`)
    .join('');

  const fitHeadline = () => {
    h1.style.fontSize = '';
    const copyCol = h1.parentElement;
    if (!copyCol) return;
    const avail = copyCol.clientWidth - 8;
    const cs = getComputedStyle(h1);
    measure.style.fontFamily = 'var(--font-serif)';
    measure.style.fontStyle = 'italic';
    measure.style.fontWeight = '400';
    measure.style.fontSize = cs.fontSize;
    measure.style.letterSpacing = cs.letterSpacing;

    let maxW = 0;
    for (const w of words) {
      measure.textContent = `${w}.`;
      maxW = Math.max(maxW, measure.getBoundingClientRect().width);
    }
    if (maxW > avail && avail > 200) {
      const basePx = parseFloat(cs.fontSize);
      const scaled = Math.floor(basePx * (avail / maxW) * 0.96);
      h1.style.fontSize = `${Math.max(40, scaled)}px`;
      measure.style.fontSize = `${Math.max(40, scaled)}px`;
    }
    const activeWord = slot.querySelector('.hero__slot-word.is-active');
    if (activeWord) {
      measure.textContent = activeWord.textContent;
      slot.style.width = `${Math.ceil(measure.getBoundingClientRect().width + 4)}px`;
    }
  };

  fitHeadline();
  window.addEventListener('resize', fitHeadline, { passive: true });

  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;

  const spans = Array.from(slot.querySelectorAll('.hero__slot-word'));
  let idx = 0;

  const step = () => {
    if (document.hidden) return;
    const prev = spans[idx];
    idx = (idx + 1) % spans.length;
    const next = spans[idx];

    measure.style.fontSize = getComputedStyle(h1).fontSize;
    measure.textContent = next.textContent;
    slot.style.width = `${Math.ceil(measure.getBoundingClientRect().width + 4)}px`;

    prev.classList.remove('is-active');
    prev.classList.add('is-exit');
    next.classList.remove('is-exit');
    next.classList.add('is-active');
    setTimeout(() => prev.classList.remove('is-exit'), 520);
  };

  const timer = window.setInterval(step, 2400);
  window.addEventListener('pagehide', () => window.clearInterval(timer), { once: true });
}

function initHeroReveal() {
  if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) return;
  if (!window.gsap) return;

  const gsap = window.gsap;
  const h1 = document.getElementById('hero-h1');
  const ctas = document.getElementById('hero-ctas');
  const nav = document.getElementById('site-nav');

  if (nav) {
    gsap.from(nav, { opacity: 0, duration: 0.6, ease: 'power2.out' });
  }

  if (h1 && window.SplitText) {
    gsap.registerPlugin(window.SplitText);
    const staticLines = h1.querySelectorAll('.hero__line--split');
    const split = new window.SplitText(staticLines, { type: 'lines', mask: 'lines' });
    gsap.from(split.lines, {
      yPercent: 105,
      opacity: 0,
      duration: 0.7,
      stagger: 0.05,
      delay: 0.4,
      ease: 'power3.out',
    });
  } else if (h1) {
    gsap.from(h1, { opacity: 0, y: 20, duration: 0.7, delay: 0.3, ease: 'power3.out' });
  }

  if (ctas) {
    gsap.from(ctas, { opacity: 0, y: 16, duration: 0.6, delay: 0.65, ease: 'power3.out' });
  }
}

function initSettleChapter(engine) {
  const section = document.getElementById('settle');
  if (!section) return;

  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduced || !window.gsap || !window.ScrollTrigger) {
    if (engine) {
      engine.setState({ chapter: 1.0, chaos: 0.25, repulseStrength: 0.0, leaderMix: 1.0 });
    }
    return;
  }

  const gsap = window.gsap;
  const ScrollTrigger = window.ScrollTrigger;
  gsap.registerPlugin(ScrollTrigger);

  let pulsed = false;

  ScrollTrigger.create({
    trigger: section,
    start: 'top top',
    end: 'bottom bottom',
    pin: '.chapter-settle__pin',
    scrub: 0.6,
    onUpdate: (self) => {
      const p = self.progress;
      const isUpi = p >= 0.8;
      section.classList.toggle('is-upi', isUpi);

      if (engine) {
        const leaderMix = p >= 0.75 ? Math.min(1.0, (p - 0.75) / 0.15) : 0.0;
        engine.setState({
          chapter: p,
          chaos: 1.0 - p * 0.72,
          repulseStrength: 0.0,
          leaderMix,
        });
        if (isUpi && !pulsed) {
          pulsed = true;
          engine.triggerPulse();
        } else if (p < 0.72) {
          pulsed = false;
        }
      }
    },
    onLeaveBack: () => {
      pulsed = false;
      section.classList.remove('is-upi');
      if (engine) {
        engine.setState({ chapter: 0.0, chaos: 1.0, repulseStrength: 1.0, leaderMix: 0.0 });
      }
    },
  });
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initPoster);
} else {
  initPoster();
}
