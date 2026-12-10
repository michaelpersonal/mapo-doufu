#!/bin/zsh
# Qwen-Image-Turbo edit chain for sections 03-05. Each edit keeps the wok/bowl,
# light and slate identical; only the described change happens. Seeds fixed.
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

edit mince-raw  bg-wok      4201 "Add to the wok one loose mound of raw pink ground pork mince, soft-clumped and pale pink, sitting in the center of the wok in the oil."
edit browned-1  mince-raw   4202 "The ground pork mince in the wok is now browned and broken into small crumbles, lightly seared golden-brown with a few darker edges, still a loose mound in the center of the wok."
edit browned-2  browned-1   4203 "A spoonful of coarse deep-red doubanjiang chili bean paste has been mixed into the browned mince: the whole mound is now coated in bubbling deep red chili oil with visible chili flakes, rich and glossy."
edit sauce-thin browned-2   4204 "Loose liquid has been added to the wok around the mince, forming a thin loose bubbling red sauce, and now a dozen pale white tofu cubes, each about 2 cm, rest partially submerged in the sauce in the center of the wok."
edit sauce-glossy sauce-thin 4205 "The red sauce in the wok has reduced to a thick glossy lacquer clinging to the tofu cubes and mince, deep red, shiny, with small bubbles, appetizing."
edit bowl-full  bg-bowl-empty 4206 "The white porcelain bowl is now filled with finished mapo tofu: glossy deep-red sauce with pale tofu cubes, minced meat and a sprinkle of green onion, mounded slightly above the rim."
echo ALLDONE
