#!/bin/zsh
# Section 01 cut-outs, v2: no stone surface in the prompt (v1 put objects on slabs).
set -u
cd "$(dirname "$0")"
LOG=render-log.tsv
LOOK="photorealistic studio product photograph, warm directional side light from the upper left, soft realistic shadows on the subject only, muted natural tones, no props, no plate, no board, no table, nothing beneath the subject"
GREEN="the subject alone and centered, flat solid chroma-green background (#00B140) filling the entire frame edge to edge, evenly lit with no gradient, no shadow cast on the background"

render() {
  local name=$1 seed=$2 size=$3 prompt=$4
  local t0=$(python3 -c 'import time;print(time.time())')
  h3-image-render -p "$prompt" --size "$size" --seed "$seed" -o "raw-$name.png" >/dev/null 2>&1
  local rc=$?
  local t1=$(python3 -c 'import time;print(time.time())')
  local dt=$(python3 -c "print(round($t1-$t0,1))")
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$seed" "$size" "$dt" "$rc" >> "$LOG"
  echo "done $name ${dt}s rc=$rc"
}

render tofu-block    4112 1536x1152 "$LOOK. One single 8 cm block of soft white silken tofu, smooth moist surface with a slight sheen, viewed at a slight three-quarter elevation. $GREEN"
render cleaver       4113 1536x1152 "$LOOK. One Chinese cleaver, wide rectangular carbon-steel blade with a dark wooden handle, held at a slight diagonal as if suspended mid-air. $GREEN"
render cubes         4114 1536x1152 "$LOOK. About twenty even 2 cm cubes of white silken tofu gathered in one loose neat pile, slight three-quarter elevation. $GREEN"
render cubes-scatter 4115 1536x1152 "$LOOK. About twenty 2 cm cubes of white silken tofu scattered loosely over a small area, a few cubes apart and slightly rotated, as if just tossed from above, slight three-quarter elevation. $GREEN"
echo ALLDONE