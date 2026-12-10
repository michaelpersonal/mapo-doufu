# 麻婆豆腐 · House of Málà

**A scroll that cooks.** A six-section scroll-story website: scrolling doesn't just move a
page — it *cooks* a bowl of mapo tofu, one step per section: cut → blanch → bloom the oil →
simmer → 麻·辣·烫 → the bowl.

**Live:** https://michaelguo.vercel.app/mapo-doufu/

![storyboard](review/full-sheet-1.jpg)

Every visual is a **still image** — AI-generated, shot in one consistent look (charcoal slate,
warm side light, 85 mm). All motion is code moving those stills on scroll: crossfades between
before/after pairs, stepped browning, falling cut-outs, steam composited additively. No video,
no animation library — a single `index.html` (~36 KB) with vanilla JS that maps scroll
position to CSS custom properties.

---

# 麻婆豆腐 · House of Málà（中文）

**一段会"做菜"的滚动故事。** 六段式滚动叙事网站：滚动不止是翻页——它在"炒"一碗麻婆豆腐，
一段一个步骤：切 → 焯水 → 红油 → 下豆腐 → 麻·辣·烫 → 成碗。

**在线地址：** https://michaelguo.vercel.app/mapo-doufu/

所有画面都是**静态图像**——AI 生成，统一影调（炭黑石板、暖侧光、85mm 镜头）。
全部动效由代码在滚动中驱动：前后帧交叉淡化、阶梯式上色、下落物件、叠加混合的蒸汽。
无视频、无动画库——单个 `index.html`（约 36 KB），原生 JS 将滚动位置映射为 CSS 变量。

## How it was made / 制作方式

| Step | Tool |
|---|---|
| Backdrops & green-screen cut-outs | MiniMax H3-Image (local, 2K) |
| Before → after pairs (wok chain, bowl) | Qwen-Image-Turbo edit mode, one change per hop |
| Keying | studio chroma-key script (dominance key + despill + trim) |
| Motion | vanilla JS `runner()`: scroll px → smoothstep/segment/stepped → CSS vars, lerped 0.14/frame |

- Build spec: [`site/PROMPT.md`](site/PROMPT.md) — one big prompt, spec-template style
- Full report: [`REPORT.md`](REPORT.md) — pipeline, per-render timings, QA, shortfalls
- Prompts & seeds: [`assets/prompts.json`](assets/prompts.json) · timings: [`assets/render-log.tsv`](assets/render-log.tsv)
- Evidence: [`review/`](review/) — scroll captures, side-by-sides vs the reference, edge & alignment QC

Reference tone: the "Maison Crumb" croissant scroll (still AI images moved by code on scroll);
our palette is its inverse — deep chili red on charcoal, scallion green as accent.
参考基调：Maison Crumb 的可颂滚动页（静态 AI 图像 + 代码滚动驱动）；我们的配色是它的反相——
炭黑底上的深红油色，以葱花绿为点缀。

Verified: 60 fps full-page scroll, zero console errors, no 390 px overflow. 2.6 MB of images total.
实测：整页滚动 60 fps，零控制台报错，390px 无横向溢出；图片总计 2.6 MB。