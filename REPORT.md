# 麻婆豆腐 · House of Málà — build report

## What was built
A single-page scroll story (`site/index.html`, ~36 KB, no build step) where scrolling cooks a
bowl of mapo tofu across six sticky full-viewport sections — cut, blanch, bloom the oil,
simmer, 麻·辣·烫, the final bowl — moving still AI-generated images by scroll position, in the
manner of the Maison Crumb croissant reference. Spec-level build document: `site/PROMPT.md`.

- 23 WebP images, **2.6 MB total** (budget < 8 MB), everything after section 01 lazy-loaded.
- Motion: one shared `runner()` — scroll px → smoothstep/segment/stepped helpers → CSS custom
  properties, lerped at 0.14 per frame. No libraries.
- Verified in headless Chrome: **60.1 fps** over a scripted full-page scroll, zero console
  errors, zero failed requests, no horizontal overflow at 390×844.

## Image pipeline
Two local engines under `gpu-lease`, swapped to keep one heavy runtime in memory:

1. **MiniMax H3-Image** (mlx-serve :11363, 2K) — all backdrops and chroma-green cut-outs.
   Prompts/seeds: `assets/prompts.json`; per-render timings: `assets/render-log.tsv`.
2. **Qwen-Image-Turbo** (:11312, edit mode, 2048×1152) — a six-hop chain for the wok sequence
   (`bg-wok → mince-raw → browned-1 → browned-2 → sauce-thin → sauce-glossy`) plus
   `bg-bowl-empty → bowl-full`. One change per hop keeps cookware, light and slate identical;
   verified with amplified difference images (`review/diff-pairs.jpg`) — geometry fixed,
   only contents move.
3. Cut-outs keyed with the studio keyer (`~/studio/tools/key/green.py`, dominance key +
   feather + despill + trim). Edge evidence: `review/edges-sheet*.jpg`, `review/edges-zoom-0206.jpg`
   — no green halo at 2× on dark or light.

### Reruns and what they taught
| Issue | Fix |
|---|---|
| s01 cut-outs v1 came back sitting on slate slabs | style line fought the green screen; props-free LOOK line (v2, seeds 4112–4115) |
| "steam" grew a coffee mug (seed 4131) | re-rolled with "no container of any kind" (4141) |
| keyed semi-transparent steam always tinted green | abandoned keying: rendered the wisp on **black**, composited with `mix-blend-mode:screen` (4143) |
| screen blend invisible — dark rectangle around steam | `.scene` transform isolated the blend; moved steam out of `.scene`, gated opacity by `--outro-o` |
| "empty" bowl rendered filled (4124) | re-rolled with explicit bare-porcelain language (4142) |
| H3 "raw mince in wok" didn't match `bg-wok` framing | dropped it; started the Qwen edit chain **from `bg-wok`** so the first crossfade is pixel-aligned |

## Timings
31 renders, **1418 s total** (~23.6 min GPU): 20 H3 backdrops/cut-outs incl. 3 reruns,
4 s01 v1 cut-outs (superseded), 6 Qwen edits + 1 superseded H3 mince. Typical render 37–60 s;
Qwen edits 46.5–50.1 s. Keying + WebP export adds ~1 s/image on CPU.

## Stack rationale
Single-file vanilla HTML/CSS/JS: the entire motion system is scroll-position → CSS variables,
which is ~40 lines of JS; React/GSAP would add bundle and build complexity for still layers
moved by one rAF loop. Sticky stages + `will-change` keep everything on the compositor —
hence 60 fps with 23 images in flight. Google Fonts is the only external dependency.

## Copy pass
Fixed 煰→**煸** (煸香肉末) and replaced 汁亮包丁 (包丁 = "kitchen knife", nonsense here) with
分三次勾芡，汁浓油亮. Full Chinese/English copy otherwise verified against the frames.

## Review artifacts (`review/`)
- `scroll-capture-full.mp4` — full-site scroll capture (34 frames, desktop 1280×800)
- `full-sheet-1/2/3.jpg`, `mobile-sheet-1/2.jpg` — every section, desktop + 390px
- `side-by-side-01/03/06.jpg` — vs the Maison Crumb reference
- `diff-pairs.jpg`, `edges-sheet*.jpg`, `keycheck-*.jpg` — asset QC
- `scroll-capture-s01.mp4` — section-01 sample approved before 02–06 were built

## Shortfalls / notes
- Steam is a single static wisp translated/scaled — a looping video would breathe more, but
  the brief ruled out shipping video media and weight was budgeted for stills.
- The reference's stepwise browning is reproduced with `stepped()` crossfades between edit
  frames; a true per-pixel morph would need optical flow (align_edit.py exists in the studio
  toolkit if a later pass wants it).
- s06 CTA slightly overlaps the giant "06" numeral on narrow screens — cosmetic, left as-is.
- Not published anywhere; per the brief, deployment needs Michael's explicit yes.
## Fix 2026-12-09: things fell out of the wok and bowl (Claude, at Michael's request)

**What was wrong.** In every section from 02 to 05, the poured items landed outside or on top of the cookware. 02's cubes
stacked as a tower above the pot, 03's aromatics landed on the burner, 04's cubes covered the front wall of the wok, and
05's garnish hung over the rim. There were two causes:
1. **The layers weren't anchored to the backdrop.** Cut-outs were placed in viewport % / `vw` while the backdrop was
   `object-fit:cover`, so the pot moved under them whenever the window's shape changed. The positions had been tuned at
   1440×810; the review capture ran at 960×600.
2. **There was no occlusion.** Cut-outs were drawn over the whole backdrop, so nothing could go *into* a container, and
   each falling heap (a pile of cubes, a mound of peppercorns) was one rigid picture.

The earlier checks (edges, pair diffs, fps) never asked whether things landed inside, so none of them caught it.

**What changed.**
- **The plate.** Each stage's backdrop and scene now sit in one box with the backdrop's own aspect (`.plate`, cover-scaled).
  Every layer is placed in % of that box, so it stays on the same spot of the picture at any window shape. On phones the
  plate is 150vw wide at 60% height.
- **Pouring.** The piles became single pieces (`assets/pieces.py` → `site/assets/p/`, 52 small WebPs: 1 cube, 10 aromatics,
  30 peppercorn clusters, 10 onion rings). A small engine in the page (`pour()`) drops them one at a time onto random
  spots inside each container's measured surface ellipse.
- **The rim mask.** Each `.pour` is masked to everything above the rim's centre line plus the rim ellipse
  (`data-rim`, measured in backdrop px), so the near rim hides whatever has dropped below it. The slurry pitcher sits
  inside the same mask.
- **The handoff.** When the pieces have landed, the scene crossfades to a Qwen edit that has them in place: `pot-tofu`,
  `browned-3` and `bowl-garnish`, each 37–39 s, seeds 4301–4303 (`assets/render-fix2.sh`). 04 now starts from
  `browned-3`, so the aromatics carry over.
- **Phone runways.** Phones now use the same runway heights as desktop. The choreography is timed in scroll px, and the
  shorter phone runways had cut off 03–05 before their steps finished.
- **Capture.** `scripts/cdp-shot.mjs` gained `stops` mode (shots at a section + offset), JPEG frames, and inlining for the
  pieces the page creates in JS.

**Checked.** I shot every pour and landed state at 1280×720, 960×600, 1920×1080 and 390×844. All pieces stay inside the
pot, wok and bowl, and the handoff frames match. The final capture is `review/scroll-capture-final.mp4`.

**Still open.** At 1280×720 the 05 headline overlaps the bowl. The faint top-down ghost bowl in 06 reads as a stray
dark shape. Both predate this fix; I left them as they are.

### Pacing pass (2026-12-09)
Michael found the steps too far apart. There were two causes: up to ~1,000 px of dead scroll after each section's last
step, and every section change was a black fade followed by the whole panel sliding up. The fix:
- **Shorter runways.** Each runway now ends ~350 px after its section's last step (01 3200→2400, 02 2600→2250,
  04 3000→2950, 05 2800→2500), and the 02/03/04/05 copy and steam timings are pulled in.
- **In-place crossfades.** Sections 02–06 overlap the previous one by 300 px (`margin-top: -(100vh + 300px)`), and the
  incoming stage fades in over the still-pinned one (`--in`). Each stage now has the page colour behind it. Scene changes
  now crossfade in place, as in the reference, instead of going black and sliding.

The total scroll dropped from ~20,600 px to ~14,100 px, and the capture from 30 s to 21 s at the same scroll speed.
