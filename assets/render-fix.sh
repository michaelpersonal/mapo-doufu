#!/bin/zsh
# Re-renders: steam (v1 grew a mug), bg-bowl-empty (v1 came out filled). Seeds 4141+.
set -u
cd "$(dirname "$0")"
LOG=render-log.tsv
STYLE="photorealistic food product photography, dark charcoal slate stone surface, warm directional side light from the upper left, deep soft shadows, single-light setup, 85mm lens, shallow depth of field, calm premium cookbook mood, muted palette of charcoal grey, warm brown, deep chili red, no text, no watermark, no people"
LOOK="photorealistic studio product photograph, warm directional side light from the upper left, soft realistic shadows on the subject only, muted natural tones, no props, no plate, no board, no table, nothing beneath the subject"
GREEN="the subject alone and centered, flat solid chroma-green background (#00B140) filling the entire frame edge to edge, evenly lit with no gradient, no shadow cast on the background"
SCENE="wide composition, centered in the lower half of the frame, generous empty slate space above, straight-on camera with a slight three-quarter elevation"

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

render steam         4141 1152x1536 "$LOOK. Only a single tall wisp of white vapour: one delicate semi-transparent plume of pure steam curling gently upward, fading to nothing at the top and bottom. The steam is the ONLY thing in the frame: no cup, no mug, no glass, no bowl, no container, no object of any kind, just the vapour itself. $GREEN"
render bg-bowl-empty 4142 2048x1152 "$STYLE. An empty deep white porcelain bowl sitting on the slate surface, the bowl is completely empty: bare glossy white porcelain interior clearly visible inside, absolutely no food, no sauce, no ingredients inside the bowl, $SCENE, nothing else in the scene"
echo ALLDONE