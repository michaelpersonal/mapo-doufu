"""Split the keyed pile cut-outs into single pieces the site can pour one by one.

    uv run --with pillow --with numpy --with scipy python -I assets/pieces.py <project root>

Each piece is a connected blob of the cut-out's alpha. Heaps that come out as one blob
(the peppercorns) are cut into grid chunks. Writes site/assets/p/<kind>-NN.webp and
site/assets/p/pieces.json ({kind: [[file, w, h], ...]}).
"""
import json
import pathlib
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(sys.argv[1])
OUT = ROOT / "site/assets/p"
OUT.mkdir(parents=True, exist_ok=True)

# kind: (source cut-out, min blob area px, max pieces, chunk size for oversized blobs, erosion px)
KINDS = {
    "cube": ("cubes-scatter", 4000, 18, None, 6),
    "arom": ("aromatics", 150, 40, None, 2),
    "pepper": ("pepper", 200, 30, 70, 2),
    "onion": ("scallion", 300, 30, None, 2),
}


def blobs(alpha, min_area, chunk, erode):
    # seeds from an eroded hard mask split pieces that only touch at soft edges;
    # each seed then grows back over the full mask (nearest seed wins)
    seeds, n = ndimage.label(ndimage.binary_erosion(alpha > 200, iterations=erode))
    full = alpha > 40
    _, (iy, ix) = ndimage.distance_transform_edt(seeds == 0, return_indices=True)
    lab = np.where(full, seeds[iy, ix], 0)
    out = []
    for i, sl in enumerate(ndimage.find_objects(lab), 1):
        mask = lab[sl] == i
        if mask.sum() < min_area:
            continue
        h, w = mask.shape
        if chunk and max(h, w) > 2 * chunk:
            for y in range(0, h, chunk):
                for x in range(0, w, chunk):
                    sub = mask[y:y + chunk, x:x + chunk]
                    yy, xx = np.ogrid[:sub.shape[0], :sub.shape[1]]
                    sub = sub & (((yy - chunk / 2) ** 2 + (xx - chunk / 2) ** 2) < (chunk / 2.2) ** 2)  # round clusters, no tile edges
                    if sub.sum() > 0.45 * chunk * chunk:
                        out.append((slice(sl[0].start + y, sl[0].start + y + sub.shape[0]),
                                    slice(sl[1].start + x, sl[1].start + x + sub.shape[1]), sub))
        else:
            out.append((sl[0], sl[1], mask))
    return out


# the largest blob of these is the leftover heap, not a piece
SKIP_LARGEST = {"cube", "arom", "onion"}

manifest = {}
for kind, (src, min_area, limit, chunk, erode) in KINDS.items():
    im = Image.open(ROOT / f"assets/cut/raw-{src}.png").convert("RGBA")
    a = np.asarray(im)
    pieces = blobs(a[..., 3], min_area, chunk, erode)
    pieces.sort(key=lambda p: -int(p[2].sum()))
    if kind in SKIP_LARGEST:
        pieces = pieces[1:]
    manifest[kind] = []
    for k, (ys, xs, mask) in enumerate(pieces[:limit]):
        rgba = a[ys, xs].copy()
        rgba[..., 3] = np.where(mask, rgba[..., 3], 0)
        piece = Image.fromarray(rgba).crop(Image.fromarray(rgba[..., 3]).getbbox())
        piece.thumbnail((160, 160))
        name = f"{kind}-{k:02d}.webp"
        piece.save(OUT / name, quality=82, method=6)
        manifest[kind].append([name, piece.width, piece.height])
    print(kind, len(pieces), "blobs ->", len(manifest[kind]), "pieces")

(OUT / "pieces.json").write_text(json.dumps(manifest))
