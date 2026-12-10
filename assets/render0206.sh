#!/bin/zsh
# Sections 02-06, H3 batch: backdrops, cut-outs, pair bases. Seeds 4121+.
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

# --- 02 blanch ---
render bg-pot        4121 2048x1152 "$STYLE. A large black cast-iron pot of simmering water on the slate surface, small gentle bubbles breaking the surface, a faint haze of steam above it, $SCENE, nothing else in the scene"
render steam         4131 1152x1536 "$LOOK. One tall soft wisp of white steam, delicate and semi-transparent, curling gently upward, a single vertical plume. $GREEN"
# --- 03 bloom the oil (pair base, edited by Qwen afterwards) ---
render bg-wok        4122 2048x1152 "$STYLE. An empty black cast-iron wok on the slate surface over a low warm flame, a thin sheen of clear rippling oil inside, $SCENE, nothing else in the scene"
render mince-raw     4123 2048x1152 "$STYLE. The same black cast-iron wok on the slate surface over a low warm flame, now holding one loose mound of raw pink ground pork mince, soft-clumped and pale, in the center of the wok, $SCENE"
render doubanjiang   4132 1536x1152 "$LOOK. A small white porcelain spoon holding coarse deep-red doubanjiang chili bean paste with visible chili flakes and a gloss of red oil, held level as if mid-pour. $GREEN"
render aromatics     4133 1536x1152 "$LOOK. A small loose scatter of minced garlic pieces, a few thin ginger slices and a handful of dark fermented black beans, grouped together as one falling handful. $GREEN"
# --- 04 simmer ---
render slurry        4134 1152x1536 "$LOOK. A thin steady stream of creamy white cornstarch slurry pouring down from the rim of a small white ceramic bowl held above, the stream vertical and smooth. $GREEN"
# --- 05 ma la tang ---
render bg-bowl-empty 4124 2048x1152 "$STYLE. An empty deep white porcelain bowl on the slate surface, $SCENE, nothing else in the scene"
# --- 06 hero ---
render bg-table      4125 2048x1152 "$STYLE. The finished mapo tofu scene: a deep white porcelain bowl full of glossy red mapo tofu sprinkled with green onion, beside a small white bowl of steamed white rice, both on the slate surface, $SCENE"
render hero-top      4126 2048x1152 "$STYLE. Directly overhead top-down view of the finished mapo tofu: a deep white porcelain bowl full of glossy deep-red mapo tofu with minced beef and scattered green onion rings, centered, $SCENE"
render pepper        4135 1536x1152 "$LOOK. A small loose pile of roasted Sichuan peppercorns, dark reddish-brown split husks with a few black seeds, finely ground-coarse texture. $GREEN"
render scallion      4136 1536x1152 "$LOOK. A small loose pile of finely sliced fresh green scallion rings, bright green and crisp, scattered as a handful would fall. $GREEN"
render chili-dried   4137 1536x1152 "$LOOK. Two or three dried red chilies, wrinkled deep-red skins with stems, lying together as one small group. $GREEN"
echo ALLDONE