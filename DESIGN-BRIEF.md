# SETTLIV Design Brief

## A. OWNER VERDICT ON THE CURRENT SITE (fix all of it)
Looks like generic boxes. Grid-line hero background reads as AI slop. Orbit/circle/dot identity is everywhere. Navy+emerald is flat and dead. Illustrations are decorative, undetailed and unrelated to the text beside them. Cursor movement over illustrations glitches. The wordmark top-left is too small and basic. The hero H1 has crushed letter-spacing (-0.05em) and an oversized gap between its two lines, and its period colour is inconsistent. The hero stage has a lot of dead space and the scene is tiny. The target: premium, modern, smooth, professional. Not childish, not corporate-dead, not template-looking. It must make a visitor think "this team is serious".

## B. VISUAL SYSTEM (hard constraints)
Palette (tokens in one CSS file):
- graphite base #08090D, surface-1 #0E1016, surface-2 #151823, hairline rgba(255,255,255,0.08)
- text #F4F6FA, muted #9AA3B5
- light bands: paper #EDEFF3 with ink text #0B0D14
- emerald #19E3A1 (deep #0AA878), coral #FF6A55
- pearl-chrome gradient for display accents and glass edges: linear-gradient(135deg,#fff 0%,#C9D1E0 35%,#8E98AE 55%,#E9EDF5 80%,#fff 100%)
- Emerald and coral are used as LIGHT (blurred glows at 25% opacity or less behind glass) and as semantic money direction (emerald = owed to you, coral = you owe). Never as flat section fills. No navy, no blue/teal/purple backgrounds, no green-to-blue gradients, no beige, no lime, no grain/noise.
Shape language: rectangles with 0-6px radius, one-corner chamfers (14-20px, via clip-path with a separate hairline layer so borders are not clipped), parallelograms (skewX -10deg), ruled lines, stacked planes, perspective plates. BANNED as decoration or identity: circle, ellipse, pill, ring, orbit, blob, dot. Functional UI exceptions only (focus ring, radio input).
Liquid glass spec: fill rgba(255,255,255,0.04-0.07) over layered glow; backdrop-filter blur(18px) saturate(140%) (add the -webkit- prefix); 1px edge gradient (bright top-left rgba(255,255,255,0.35) fading to 0.04, via mask-composite); 1px inner top highlight; shadow 0 30px 80px -30px rgba(0,0,0,0.6). Max 4 backdrop-filter elements visible at once. Optional SVG feDisplacementMap edge refraction only on static panels, with a no-filter fallback.
Motion blur: text and word reveals use blur 10px->0 plus a 12px translate, staggered by line (GSAP, vendored); tickers get velocity-based blur capped at 3px; scene transitions use a directional (x-only) gaussian blur. Animate only transform, opacity and filter. No layout-property animation.
Quality tiers: detect prefers-reduced-motion, navigator.hardwareConcurrency <= 4, deviceMemory <= 4. Lite tier = no SVG displacement, max 2 backdrop-filters, 30fps scene cap. Reduced motion means REDUCE, never freeze (slower and simpler, still alive).
Type: Bricolage Grotesque variable (display, wght 800, wdth animated), Instrument Serif italic (ONE accent word per headline), Plus Jakarta Sans (body 17px), JetBrains Mono (labels). Hero H1 <= 84px (clamp(44px,6.2vw,84px)), line-height 0.98, letter-spacing -0.02em; section titles <= 56px.
Copy rules: concrete and specific; no sample names or amounts; no emoji; no section numbers; no stock words (seamless, powerful, effortless, revolutionary, all-in-one, unlock, supercharge, reimagine, journey, level up, next-gen, "say goodbye to", "your money, simplified"). No repeated three-item lists as a crutch. Never use the words "AI" or "machine learning". Never claim "fewest transfers". Every factual claim on public pages must be verified in code and listed in CLAIMS.md (claim, file, line). Remove any claim you cannot verify. Explicitly check the hero caption "Fewer payments. Debts are netted before anyone pays.": keep only the netting sentence if "fewer" cannot be shown from BalanceEngine behaviour.
Sign-up pressure: none. No popups, no sticky sign-up bar, no exit-intent. At most one primary CTA per viewport. The final CTA appears only at the end.

## C. BRAND IDENTITY (replaces the orbit mark everywhere)
1. Wordmark: SETTLIV in Bricolage 800, letter-spacing 0.02em, text #F4F6FA with a subtle pearl gradient. Join the two T crossbars into one continuous bar: wrap letters in spans, tune kerning until the bars touch exactly, and verify at 3 sizes (desktop nav 28px, mobile nav 22px, footer). No layout shift on font load (size-adjusted fallback).
2. Motif "Ledger Step": two parallelogram slabs (opposite skew, flat edges, NO curves, NO S-shaped monogram, NO circles), emerald and coral, separated by a 4-unit seam. They start offset by 6 units and slide into alignment once on load ("settled"). It is used in: the favicon/manifest icons, the loader, the section divider, small bullets. It is NOT a logo next to every heading.
3. Lockup: motif 26px + wordmark, gap 10px, nav height 76px desktop / 64px mobile. Must read as clearly more important than a nav link, without looking oversized.
4. Replace every orbit/dot/circle brand asset in the landing and the favicon. If the old mark also appears inside the signed-in app (splash/header), replace only the asset and report it to me; do not change any dashboard layout.
