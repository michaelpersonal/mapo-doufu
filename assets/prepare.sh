#!/bin/zsh
# Key green-screen renders to RGBA, export site WebPs, build edge-check composites.
set -euo pipefail
cd "$(dirname "$0")"
ROOT=..
mkdir -p cut "$ROOT/site/assets" "$ROOT/review"

# 1. key out the green field (studio keyer: dominance key + feather + despill + trim)
uv run --quiet --with pillow ~/studio/tools/key/green.py \
  raw-tofu-block.png raw-cleaver.png raw-cubes.png raw-cubes-scatter.png \
  --out cut --hard 60 --soft 20 --pad 12

# 2. site WebPs: backdrop q82, cut-outs q80 with alpha
cwebp -q 82 -m 6 raw-bg-board.png -o "$ROOT/site/assets/bg-board.webp" >/dev/null
for n in tofu-block cleaver cubes cubes-scatter; do
  cwebp -q 80 -m 6 -alpha_q 80 "cut/raw-$n.png" -o "$ROOT/site/assets/$n.webp" >/dev/null
done

# 3. edge check: each cut-out over the dark board and over a light card
uv run --quiet --with pillow "$ROOT/assets/edgecheck.py" "$ROOT/site/assets/bg-board.webp" cut review
echo PREPARED