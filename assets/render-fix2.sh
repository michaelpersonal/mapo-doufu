#!/bin/zsh
# Landed states for the 2026-12-09 fix: the pieces that fall in each section, now inside
# the pot / wok / bowl. Qwen edits of the frame they crossfade from, so cookware stays put.
set -u
cd "$(dirname "$0")"
LOG=render-log.tsv
KEEP="Keep the camera, framing, lighting, the dark slate surface and the cookware exactly as they are in the input photo. Change only what is described. Photorealistic, same style as the input."

edit() {
  local name=$1 src=$2 seed=$3 prompt=$4
  local t0=$(python3 -c 'import time;print(time.time())')
  qwen-image-turbo-render -i "raw-$src.png" --mode edit --size 2048x1152 --seed "$seed" \
    -p "$prompt $KEEP" -o "raw-$name.png" >/dev/null 2>&1
  local rc=$?
  local t1=$(python3 -c 'import time;print(time.time())')
  local dt=$(python3 -c "print(round($t1-$t0,1))")
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$seed" 2048x1152 "$dt" "$rc" >> "$LOG"
  echo "done $name ${dt}s rc=$rc"
}

edit pot-tofu     bg-pot       4301 "About fifteen small white tofu cubes, each about 2 cm, now float in the simmering water inside the pot, spread loosely across the middle of the water surface, partly submerged, with bubbles around them. All of them are inside the pot."
edit browned-3    browned-2    4302 "Minced garlic, thin ginger slivers and a small handful of black fermented soybeans are scattered on top of the red mince mound in the wok, just landed, all inside the wok."
edit bowl-garnish bowl-full    4303 "A light scattering of whole reddish-brown Sichuan peppercorns and extra fresh bright-green sliced green onion rings sit on top of the mapo tofu in the middle of the bowl, all inside the bowl."
echo ALLDONE
