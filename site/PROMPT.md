# 麻婆豆腐 · House of Málà — a scroll that cooks

## 0. Brief
Build a six-section scroll-story landing page for **麻婆豆腐 / House of Málà**, a single-dish
mapo tofu story: scrolling literally cooks the dish, one section per step.
Aesthetic: dark premium cookbook, cinematic, editorial, warm-chili on charcoal.
Signature idea: **the scroll is the recipe** — every section is a sticky full-viewport stage on
which still AI-generated images are moved and crossfaded by scroll position, so the viewer
watches the dish being made (cut → blanch → bloom → simmer → serve → eat) without a single
frame of video.
Fidelity: build exactly as specified; add no sections, cards, badges, gradients or decorations
not listed here. Reference tone: the "Maison Crumb" croissant scroll (big serif headline left,
giant section number bottom-left, dot rail right, product cut-outs moved by code).

## 1. Stack & files
Single `index.html`, inline CSS + vanilla JS, no build step, no framework, no animation library.
All images are local WebP in `assets/` (23 files, 2.6 MB total). Fonts via Google Fonts CDN.
Rationale: the whole motion system is scroll-position → CSS custom properties; a library would
add bundle weight without adding capability. Deterministic capture hook: the page reads
`window.__mapoSnap === true` or `?snap=1` to disable smoothing for automated screenshots.

## 2. Fonts
| Role | Family | Weights/style | Used on |
|---|---|---|---|
| Display ZH | Noto Serif SC | 900 | Chinese headlines 焯水/红油/下豆腐/麻·辣·烫/麻婆豆腐, card glyphs, wordmark |
| Display EN | Playfair Display | 800 (+italic 500) | English headline pairs (BLANCH. / BLOOM THE OIL.), card labels, big numbers |
| Body/UI | Inter | 400/500/600 | nav, eyebrows, body copy, buttons, footer |

Load: `https://fonts.googleapis.com/css2?family=Noto+Serif+SC:wght@900&family=Playfair+Display:ital,wght@0,800;1,500&family=Inter:wght@400;500;600&display=swap`.
Fallbacks: `"Noto Serif SC", "Songti SC", serif` / `"Playfair Display", Georgia, serif` / `Inter, system-ui, sans-serif`.

## 3. Colour tokens
```css
:root{
  --bg:#161211;        /* matches the slate photo edge colour — no flash at section seams */
  --fg:#f2e9dc;        /* warm off-white, 100% on headlines */
  --muted:rgba(242,233,220,.62);
  --line:rgba(242,233,220,.14);
  --accent:#a9c37f;    /* scallion green — eyebrows, labels, card italics only */
  --oil:#b3402a;       /* chili red — CTA button, dot-rail active state only */
}
html,body{background:var(--bg);color:var(--fg)}   /* first rule: no white flash */
```
Text hierarchy over media: headlines fg 100% with `text-shadow:0 2px 24px rgba(0,0,0,.45)`;
nav 80%; body 62%; eyebrows accent 100%, letter-spacing .18em, 11px, uppercase.

## 4. Global utilities (verbatim)
```css
.layer{position:absolute;display:block;pointer-events:none;will-change:transform,opacity;max-width:none}
/* steam is rendered on black and composited additively — no keying artifacts */
.layer.steam{mix-blend-mode:screen}
.stage{position:sticky;top:0;height:100vh;height:100dvh;min-height:620px;overflow:hidden;isolation:isolate}
```
Grain: fixed full-viewport `::after` with an inline SVG `feTurbulence` data-URI, opacity .6,
`mix-blend-mode:overlay`, pointer-events none. Reduced motion: `prefers-reduced-motion` makes
the runner snap progress instantly (no lerp). Every `<img>` after section 01 is `loading="lazy"`.

## 5. Assets
All stills generated locally (MiniMax H3 + Qwen-Image-Turbo edits), keyed from chroma-green
with the studio keyer, exported WebP q80–82. See `assets/prompts.json` for prompts/seeds and
`REPORT.md` for timings.

| Slot | File | Kind | Notes |
|---|---|---|---|
| s01 board | `assets/bg-board.webp` | backdrop 2240×1280 | walnut board on slate, empty space above |
| s01 block | `assets/tofu-block.webp` | cut-out | falls in, gets chopped |
| s01 cleaver | `assets/cleaver.webp` | cut-out | Chinese cleaver, enters right |
| s01 cubes / cubes-scatter | `assets/cubes.webp`, `assets/cubes-scatter.webp` | cut-outs | swap at chop moment, then scatter |
| s02 pot | `assets/bg-pot.webp` | backdrop 2048×1152 | black pot, simmering water |
| s02/s05 steam | `assets/steam.webp` | additive layer | white wisp on **black**, `mix-blend-mode:screen` (keying semi-transparent steam fails) |
| s03–04 wok chain | `bg-wok` → `mince-raw` → `browned-1` → `browned-2` → `sauce-thin` → `sauce-glossy` .webp | 6 aligned backdrops | Qwen edit chain, one change per hop; wok/light/slate identical (verified by diff) |
| s03 spoon | `assets/doubanjiang.webp` | cut-out | porcelain spoon of豆瓣酱 |
| s03 aromatics | `assets/aromatics.webp` | cut-out | garlic/ginger/black-bean handful |
| s04 slurry | `assets/slurry.webp` | cut-out | cornstarch stream from bowl rim |
| s05 bowl | `assets/bg-bowl-empty.webp`, `assets/bowl-full.webp` | aligned pair | same bowl, empty → filled (edit chain) |
| s05 toppings | `assets/pepper.webp`, `assets/scallion.webp` | cut-outs | 花椒 pile, scallion rings |
| s06 table | `assets/bg-table.webp` | backdrop | finished bowl + rice |
| s06 ghost | `assets/hero-top.webp` | backdrop, 16% opacity | top-down hero, sits behind cards |
| s06 chili | `assets/chili-dried.webp` | cut-out | two dried chilies, bottom right |

Art direction: one shared style line (charcoal slate, warm key light upper-left, 85 mm,
shallow DOF); cut-outs share a props-free look line on chroma green `#00B140`.
Overlay policy: headlines carry text-shadow; no scrims.

## 6. Layers & root
Each `<section id="s0N">` is `height:calc(100vh + Runway)` with a `.stage` sticky inside.
Runways (desktop / mobile ≤760px): s01 3200/2600 · s02 2600/2200 · s03 3400/2800 ·
s04 3000/2500 · s05 2800/2300 · s06 1800/1500 px. Sections stack by `z-index:1…6` so each
new section slides over the last. Inside a stage, z-ladder: bg 1 → scene 5 (cut-outs) →
steam 7–8 → copy 10 → nav 20 → grain 100.
**Never put the steam `<img>` inside `.scene`** — `.scene` carries `transform` + `opacity`,
which would isolate the screen blend from the backdrop (dark rectangle bug).

## 7. Navbar & rail
Fixed top bar: wordmark 麻婆豆腐 + italic "House of Málà" left; links 起源 Origin / 步骤 Steps /
到店 Visit centre-right (13px, fg 80%, hover fg 100%); CTA pill 开饭 → right, `--oil` bg,
999px radius, 13px/600. Right edge: 6-dot rail (fixed, right 18px), active dot `--oil` and
scaled 1.4×, driven by which section owns the viewport. Mobile: links collapse, CTA stays.

## 8. Section choreography (reading order + motion)
All progress `s` = px scrolled inside the section, clamped to its runway; every value is a
`smoothstep(e0,e1,s)` unless noted. `stepped(p,n)` = round(p·n)/n for the reference's
stepwise cooking look. Smoothing: `smooth = lerp(smooth, target, 0.14)` per rAF.

**01 · 一刀一块 CUT IT SOFT.** Board+block drop in (`--drop` −78vh→0, rot −7°→0 over s 150–700).
Cleaver enters right at 800–1080 (`--cl-y` −70vh→−12vh, rot −16°→−1°), lands 1080–1180 with a
5% squash on the block, lifts 1240–1500. Block→cubes crossfade tight: 1180–1320. Cube pile
scatters 1380–1760 (+3% scale). Copy (嫩豆腐要稳刀：一块，两厘米见方。) rises 1650–2050.
Outro fade 3000–3200.

**02 · 焯水 BLANCH.** Head in 80–480. Cube pile drops −70vh→0 over 300–800, sinks 5px into
the water 800–1100, lifts out 1900–2400. Steam: `segment(s, 900,1300, 2000,2450)` → opacity
×0.85, translateY −130px, scale .9→1.15, origin bottom. Copy 2100–2500. Outro 2450–2600.

**03 · 红油 BLOOM THE OIL.** Wok chain crossfades: bg-wok → mince-raw (drops in 400–800,
−36px→0) → browned-1 `stepped((s−900)/700, 4)` → browned-2 `stepped((s−2000)/600, 5)` (red
oil blooms in steps, the reference's signature move). Spoon of doubanjiang sweeps in
1700–1950 (−50vh→−6vh, rot −24°→+10°), out by 2350. Aromatics handful falls 2500–2900
(−55vh→0, opacity ×1.6 clamp). Copy 2800–3200. Outro 3250–3400.

**04 · 下豆腐 SIMMER.** Cube pile slides in from −36vw (400–1000) onto browned-2. Slurry
stream pours 1100–1350 (−46vh→−6vh), out 1600–1800. sauce-thin crossfades 1500–1900, then
sauce-glossy `stepped((s−2100)/700, 5)` — the lacquer reduces in steps. Copy 2400–2800.
Outro 2850–3000.

**05 · 麻 · 辣 · 烫 NUMB · HOT · SEARING.** Empty bowl settles (scale 1.05→1, −24px→0) while
bowl-full crossfades in over 300–900. Pepper pile falls 1000–1400 (−55vh→0, rot 0→40°);
scallion rings 1200–1600 (−60vh→0, rot 0→−30°); both opacity ×1.5 clamped. Steam
`segment(s, 1500,1900, 2400,2750)` ×0.8. Copy 1900–2300. Outro 2650–2800.

**06 · 麻婆豆腐 — The bowl.** bg-table with hero-top ghost (right −6vw, top 6vh, 58vw wide,
opacity `--ghost-o`×.16, saturate .8) fades 200–800. Three glass cards (rgba(22,18,17,.72),
blur 10px, 22px radius, 172px wide) stagger up: c1 500–900, c2 750–1150, c3 1000–1400
(+46px→0 each). Dried chilies fade 700–1100 bottom-right. CTA 再做一碗 ↑ 1250–1550.
Footer under the stage: wordmark + credit line.

Mobile (≤760px): media bands re-anchor (`top:34vh; height:44vh` in s01, food anchor ~61vh),
headlines shrink (`clamp` floors), cards go 3-up with body text hidden, CTA moves bottom-left,
steam 30vw wide.

## 9. Logic (verbatim shape)
```js
function runner(id, fn){
  const section=document.getElementById(id), stage=section.querySelector('.stage');
  const reduce=matchMedia('(prefers-reduced-motion: reduce)');
  const snap=window.__mapoSnap===true||new URLSearchParams(location.search).has('snap');
  const set=(k,v)=>stage.style.setProperty(k,v);
  let target=0, smooth=0, init=false, pending=false;
  function update(){ pending=false;
    target=clamp(-section.getBoundingClientRect().top,0,section.offsetHeight-innerHeight);
    smooth=(!init||reduce.matches||snap)?target:lerp(smooth,target,0.14); init=true;
    if(Math.abs(smooth-target)<0.08) smooth=target;
    fn(smooth,set,{smoothstep,segment,stepped});
    if(Math.abs(smooth-target)>0.08) requestTick(); }
  addEventListener('scroll',requestTick,{passive:true});
  addEventListener('resize',requestTick); requestTick();
}
```
Constants: lerp 0.14; settle threshold 0.08px; all easing smoothstep (no CSS transitions on
scroll-driven values). Dot rail + nav state update from the same rAF loop.

## 10. Acceptance
- 60fps during scripted full-page scroll (measured 60.1), zero console errors, zero failed requests.
- Edit-chain pairs pass a difference check: cookware geometry fixed, only contents change.
- Cut-outs show no green halo at 2× on dark and light backgrounds.
- Total image weight < 8 MB (shipped 2.6 MB); no horizontal overflow at 390px.
- Copy is correct Simplified Chinese (煸 not 煰; no stray 包丁).