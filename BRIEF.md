# Brief: 麻婆豆腐 scroll-story website

Written 2026-12-09 by Claude for whichever agent builds this. Michael is the director: he approves the sample and the final.

## What to build

A live, single-page website where scrolling cooks a bowl of 麻婆豆腐 (mapo tofu), step by step, the way
**"Maison Crumb"** bakes a croissant. The reference is Viktor Oddy's X post of 2026-12-08:
https://x.com/viktoroddy/status/2130488528811548980 ("Nano Banana 3 is an insane upgrade for web designers! Goodbye Figma.").

**How the reference was made** (confirmed by the author's reply, which Michael read):
1. **Nano Banana 3 made the images.** These are still product-photo images on one shared backdrop. The author did not use a video model.
2. **One MotionSites prompt turned them into the animated scrolling site in Claude Code.**

All the motion is **code moving still layers on scroll**. Read the reference with that in mind:
- The egg is separate cut-outs: two shell halves slide apart and the yolk drops.
- The butter "ribbons" and the croissant browning in the oven are **crossfades between two images** (before → after). The browning comes in steps, not smoothly.
- The flour stream is one image that slides and scales.
- Every section has a big serif headline, a short paragraph, a number (01–06) and a dot rail for the steps.

## Reference files (in `ref/`)

| File | What |
|---|---|
| `maison-crumb.mp4` | the post's 7 s screen capture, 1440×810, 60 fps |
| `maison-crumb-sheet.jpg` | 16 frames spread across the capture: every section and transition |
| `maison-crumb-hero.jpg` | the 01 hero: "FOLD THE BUTTER.", butter and egg over a glass bowl |
| `strip-egg-butter-flour.jpg` | 0.2–1.8 s at 10 fps: how layers move (egg cracks, butter curls, flour pours) |
| `strip-shape-oven.jpg` | 4.0–5.6 s: the section change into the oven and the raw → baked crossfade |

Put your build next to these frames for comparison. That's the quality bar.

## Open-source code to use

**MotionSites Web Builder skill**: https://github.com/Motionsites-AI/claude-skill
- Made by MotionSites, Viktor Oddy's site (https://motionsites.ai). It has ~3k stars. Checked at commit `a57e6d2` (2026-11-23).
- License: the skill's instructions and code are **MIT**. The example prompts and media are © MotionSites and may be used in sites built with the skill. **Don't ship their media**: every image in our site is ours.
- Contents (under `plugins/motionsites-web-builder/skills/motionsites-web-builder/`):
  - `SKILL.md`: the workflow. Pick a design, make it yours, build, screenshot, one round of fixes.
  - `references/techniques/scroll.md`: the scroll recipes. **Most relevant:**
    - **§2 "Sticky cinematic stage with CSS-variable choreography (scroll windows, split-frame parting, depth-of-field, tint)"** is the core of this site: a pinned stage whose layers are driven by scroll windows.
    - §1 is staggered reveals for the text panels.
    - §5 is sticky stacking cards, if you want the 06 info cards.
  - `references/craft.md`: type scale, spacing, colour and motion-timing rules with numbers. `references/review.md`: the QA checklist. `references/spec-template.md`: how to write a design spec.
  - `examples/freight-scroll-hero.md`: a full scroll-driven prompt. It's video-scrubbed, so use only its structure, not the video.
  - `scripts/shoot.py`: screenshot + QA. **Don't run it as is.** It launches a local headless Chrome, and on Michael's machines browser work goes through homebrowser (`hb-connect --gpu -- …`, see `~/tools/homebrowser/docs/recipes.md`). Adapt the idea, or screenshot through homebrowser.
- **How to use it:** clone it into this project (`vendor/claude-skill`, pinned to `a57e6d2`) and read `SKILL.md` plus the files above, as a third-party skill should be read before use. Then follow its workflow by hand. You don't need to install it as a plugin. Its "Prompt mode" can also write the one big prompt the reference used. Keep that prompt as `site/PROMPT.md`.
- Related lessons on motionsites.ai, for background only:
  - https://motionsites.ai/lesson/build-scroll-animated-website-with-ai
  - https://motionsites.ai/lesson/build-3d-scroll-animated-website-with-ai

**Stack:** the reference uses React + Vite + TypeScript + Tailwind + Motion (Framer Motion). That's fine. The skill's single-file `index.html` (vanilla JS + CSS scroll windows) is also fine and easier to host. Choose one, and say why in your report.

## The story: 6 sections

The look: a dark slate stone surface, warm side light, a deep red-oil and brown palette with green-onion green as the accent. It's the inverse of Maison Crumb's cream, but with the same calm, product-photo, single-light quality. Headlines are a heavy serif in Chinese and English, for example 思源宋体 Heavy + a display serif. The copy below is a draft: improve it and keep it short.

| # | Headline | What happens on scroll |
|---|---|---|
| 01 | **一刀一块 · CUT IT SOFT.** | A block of soft tofu falls onto the board, a cleaver comes down, and the block crossfades into 2 cm cubes that scatter slightly |
| 02 | **焯水 · BLANCH.** | The cubes drop into a pot of simmering salted water, steam rises (a steam layer that moves up and fades), the cubes lift out |
| 03 | **红油 · BLOOM THE OIL.** | Minced beef falls into a hot wok, raw crossfades to browned, a spoon of 郫县豆瓣 drops in, the oil crossfades to red; garlic, ginger and fermented black beans fall in |
| 04 | **下豆腐 · SIMMER.** | The tofu slides into the red sauce, stock bubbles, the slurry pours in, and thin sauce crossfades to glossy |
| 05 | **麻 · 辣 · 烫.** | Poured into a bowl, ground roasted 花椒 and green onion sprinkle down, steam rises |
| 06 | **麻婆豆腐** | The hero bowl next to a bowl of rice, three small cards (麻 numbing · 辣 hot · 烫 hot to the touch), a button |

## Images: about 25, no video model

| Kind | Examples | ~Count |
|---|---|---|
| Backdrops (full frame) | slate surface; board; wok on the flame; pot; table with a bowl of rice | 4–5 |
| Objects (cut-outs, transparent PNG) | tofu block, cubes, cleaver, mince, a spoon of doubanjiang, garlic/ginger, black beans, dried chilies, 花椒, green onion, the slurry pour, steam wisps | ~12 |
| Before/after pairs (crossfades) | white → red-sauced tofu, raw → browned mince, plain → red oil, thin → glossy sauce | ~8 |
| Hero | finished bowl, top and three-quarter view | 2 |

**Engines** (see `~/studio/TOOLS.md` and `~/studio/tools/notes/images.md`):
- **MiniMax-H3-Image** (`h3-image-render`, local, 2K ~31 s) for backdrops, objects and heroes. Use one shared style line in every prompt (light, lens, surface, palette).
- **Qwen-Image 2.1 Turbo edits** (`qwen-image-turbo-render -i before.png --mode edit --size <src WxH>`, ~30–70 s) to make each "after" image from its "before". This step keeps the bowl, wok and light identical across a pair, which is the consistency the reference gets from Nano Banana 3.
- **Gemini / Nano Banana: don't plan on it.** The key was out of quota (429) on 2026-12-09. If it works again, a short A/B against H3 is welcome, but it isn't required.
- **Cut-outs:** render each object alone on a flat, evenly lit background of one colour and key it out in code (numpy / OpenCV). If edges come out bad, `uv run --with rembg` (BiRefNet) is allowed for matting. Check the edges against a dark and a light backdrop. `~/studio/tools/puppet/cutout.py` is for jointed figures, not for this.
- **GPU rules:** run every render as `gpu-lease --label "mapo <what>" -- <cmd>`, one heavy job at a time.

## Process

1. **Sample first** (studio rule). Build **section 01 only**: about 5 images (board backdrop, tofu block, cleaver, cubes, the scattered-cubes state), plus the scroll section with headline, number and rail. Measure how long each image took, compare a screenshot with `ref/maison-crumb-hero.jpg` side by side, and record a short scroll capture through homebrowser (the recipes doc covers recording a page). Show Michael the sample and the numbers, **then** do the other 5 sections.
2. Build sections 02–06, then do one screenshot-and-fix pass per the skill's `review.md`.
3. Performance: WebP/AVIF images, lazy-load everything after 01, keep total image weight under ~8 MB, and test the mobile layout at 390 px wide.

## Acceptance (measured, not claimed)

- All 6 sections scroll smoothly, with no jank in a 60 fps capture.
- No console errors and no failed requests.
- Layers in a crossfade pair line up: the wok, bowl and board don't shift between before and after. Check with a difference image of each pair.
- Cut-out edges are clean against the backdrop: no halos at 2× zoom.
- A side-by-side of our 01/03/06 against the reference's 01/03/06 sections, in `review/`.
- Copy: Chinese and English both correct, and no made-up claims.

## Deliver

- `site/`: the site and its `PROMPT.md`.
- `assets/`: every generated image with its prompt and seed in `assets/prompts.json`.
- `review/`: screenshots, the side-by-sides and the scroll capture.
- `REPORT.md`: what was built, timings per image and in total, what still falls short.

Don't publish or deploy anywhere without Michael's yes.
