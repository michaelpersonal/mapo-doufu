"""Composite each keyed cut-out over the dark backdrop and a light card (2x zoom crops)
so halo/fringe review has real evidence. Usage: edgecheck.py <bg.webp> <cut-dir> <out-dir>"""
import sys
from PIL import Image

bg_path, cut_dir, out_dir = sys.argv[1], sys.argv[2], sys.argv[3]
bg = Image.open(bg_path).convert("RGBA")
W, H = bg.size

names = ["tofu-block", "cleaver", "cubes", "cubes-scatter"]
rows = []
for name in names:
    fg = Image.open(f"{cut_dir}/raw-{name}.png").convert("RGBA")
    # place at ~1/3 width, centred horizontally, sitting on the board (~62% down)
    scale = (W // 3) / fg.width
    fg = fg.resize((int(fg.width * scale), int(fg.height * scale)), Image.LANCZOS)
    for bgim, tag in ((bg, "dark"), (Image.new("RGBA", bg.size, (238, 232, 222, 255)), "light")):
        comp = bgim.copy()
        comp.alpha_composite(fg, (W // 2 - fg.width // 2, int(H * 0.62) - fg.height))
        rows.append((name, tag, comp))

# contact sheet: 2 rows (dark/light) x 4 cols
cell_w, cell_h = W // 2, H // 2
sheet = Image.new("RGB", (cell_w * len(names), cell_h * 2), (20, 20, 20))
for i, (name, tag, comp) in enumerate(rows):
    r, c = (0 if tag == "dark" else 1), i // 2
    sheet.paste(comp.convert("RGB").resize((cell_w, cell_h), Image.LANCZOS), (c * cell_w, r * cell_h))
sheet.save(f"{out_dir}/edges-sheet.jpg", quality=88)

# 2x zoom on the subject edge of each cut-out over dark, for halo inspection
for name in names:
    fg = Image.open(f"{cut_dir}/raw-{name}.png").convert("RGBA")
    scale = (W // 3) / fg.width
    fg = fg.resize((int(fg.width * scale), int(fg.height * scale)), Image.LANCZOS)
    comp = bg.copy()
    ox, oy = W // 2 - fg.width // 2, int(H * 0.62) - fg.height
    comp.alpha_composite(fg, (ox, oy))
    bbox = fg.getbbox()
    x0, y0 = ox + bbox[0], oy + bbox[1]
    crop = comp.crop((x0, y0 + bbox[3] // 2 - 200, x0 + 400, y0 + bbox[3] // 2 + 200))
    crop = crop.resize((crop.width * 2, crop.height * 2), Image.NEAREST).convert("RGB")
    crop.save(f"{out_dir}/edge-{name}-2x.jpg", quality=90)
print("edgecheck done")