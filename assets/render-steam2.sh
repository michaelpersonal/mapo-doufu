#!/bin/zsh
set -u
cd "$(dirname "$0")"
LOG=render-log.tsv
LOOK="photorealistic studio photograph, warm directional side light from the upper left, muted natural tones, nothing beneath the subject"
t0=$(python3 -c 'import time;print(time.time())')
h3-image-render -p "$LOOK. Only a single tall wisp of white vapour: one delicate semi-transparent plume of pure steam curling gently upward, glowing softly, fading to nothing at the top and bottom. The steam is the ONLY thing in the frame: no cup, no mug, no glass, no bowl, no container, no object of any kind, just the vapour itself, set against a flat solid pure black background (#000000) filling the entire frame edge to edge." --size 1152x1536 --seed 4143 -o raw-steam-black.png >/dev/null 2>&1
rc=$?
t1=$(python3 -c 'import time;print(time.time())')
dt=$(python3 -c "print(round($t1-$t0,1))")
printf '%s\t%s\t%s\t%s\t%s\n' steam-black 4143 1152x1536 "$dt" "$rc" >> "$LOG"
echo "done steam-black ${dt}s rc=$rc"
