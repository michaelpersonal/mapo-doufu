#!/bin/zsh
# Section 01 sample renders — H3-Image, one shared style line, fixed seeds.
set -u
cd "$(dirname "$0")"
LOG=render-log.tsv
STYLE="photorealistic food product photography, dark charcoal slate stone surface, warm directional side light from the upper left, deep soft shadows, single-light setup, 85mm lens, shallow depth of field, calm premium cookbook mood, muted palette of charcoal grey, warm brown, deep chili red, no text, no watermark, no people"
GREEN="flat solid chroma-green background (#00B140) filling the whole frame, evenly lit with no gradient, subject alone and centered, soft even studio light on the subject, no shadow cast on the background"

render() { # name seed size prompt
  local name=$1 seed=$2 size=$3 prompt=$4
  local t0=$(python3 -c 'import time;print(time.time())')
  h3-image-render -p "$prompt" --size "$size" --seed "$seed" -o "raw-$name.png" >/dev/null 2>&1
  local rc=$?
  local t1=$(python3 -c 'import time;print(time.time())')
  local dt=$(python3 -c "print(round($t1-$t0,1))")
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$seed" "$size" "$dt" "$rc" >> "$LOG"
  echo "done $name ${dt}s rc=$rc"
}

render bg-board      4101 2240x1280 "$STYLE. Empty scene: a square dark walnut cutting board lying flat on the slate surface, centered in the lower half of the frame, generous empty slate space above it, wide composition, straight-on camera with a slight three-quarter elevation, nothing else in the scene"
render tofu-block    4102 1536x1152 "$STYLE. Cutout: one single 8 cm block of soft white silken tofu, smooth moist surface with a slight sheen. $GREEN"
render cleaver       4103 1536x1152 "$STYLE. Cutout: one Chinese cleaver, wide rectangular carbon-steel blade with a dark wooden handle, held at a slight diagonal as if mid-air. $GREEN"
render cubes         4104 1536x1152 "$STYLE. Cutout: about twenty even 2 cm cubes of white silken tofu gathered in one loose neat pile. $GREEN"
render cubes-scatter 4105 1536x1152 "$STYLE. Cutout: about twenty 2 cm cubes of white silken tofu scattered loosely over a small area, a few cubes apart and slightly rotated, as if just tossed from above. $GREEN"
echo ALLDONE