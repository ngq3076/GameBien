"""Trồng san hô vào các ô rạn: lấy đúng những cụm san hô đã có trong ảnh nền, dời vào quanh mép ô rạn.

    python art/zone_1/plant_reef.py

Chạy đúng một lần sau develop.py. Không xoay, không lật, để hướng nắng và bóng đổ vẫn khớp.
"""
import json, pathlib, sys
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parents[2]
ART = ROOT / "game/art/zone_1"
SRC = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ART
zone = json.loads((ROOT / "game/data/zone_1.json").read_text(encoding="utf-8"))
load = lambda n: np.asarray(Image.open(SRC / f"{n}.webp").convert("RGB")).astype(np.float32)
light, color, shape = load("floor_light"), load("floor_color"), load("floor_shape")
H, W = color.shape[:2]
K = zone["size"][0] / W
Y, X = np.mgrid[0:H, 0:W].astype(np.float32) * K
near = np.stack([np.hypot(X - a["at"][0], Y - a["at"][1]) - a["radius"] for a in zone["areas"]]).min(0)

# Tìm từng cụm san hô: màu tươi, sáng, đứng riêng một khối
smooth = ndimage.gaussian_filter(color, (1.2, 1.2, 0))
fresh = smooth.max(-1) - smooth.min(-1)
coral = (fresh > 34) & (smooth.max(-1) > 128) & (smooth[..., 1] < smooth[..., [0, 2]].max(-1) + 4)
coral = ndimage.binary_opening(ndimage.binary_closing(coral, iterations=2), iterations=1)
label, count = ndimage.label(coral)
found = []
for i, box in enumerate(ndimage.find_objects(label), 1):
    h, w = box[0].stop - box[0].start, box[1].stop - box[1].start
    full = (label[box] == i).sum()
    if 26 <= max(h, w) <= 92 and full > 420 and full / (h * w) > 0.36 and min(box[0].start, box[1].start) > 12 and box[0].stop < H - 12 and box[1].stop < W - 12 and near[box].min() > 30:
        found.append((i, box, full))
print("cụm tìm được", len(found))
rng = np.random.default_rng(5)
# Hồng, tím, ngọc lam, cam đào, xanh dương, hồng tím. Tránh đỏ máu, vàng của đàn và bạc hà của mồi
HUES = [(2.10, 0.86, 1.20), (1.15, 0.80, 1.75), (0.50, 1.30, 1.45), (2.10, 1.20, 0.74), (0.60, 0.95, 1.75), (1.85, 0.70, 1.50)]
new = [light.copy(), color.copy(), shape.copy()]
taken = [(a["at"][0] / K, a["at"][1] / K, 0) for a in []]
for a in zone["areas"]:
    if not a["terrain"] in ["reef", "nest"]:
        continue
    reef = a["terrain"] == "reef"
    lanes = [np.array([b["at"][0] - a["at"][0], b["at"][1] - a["at"][1]]) for b in zone["areas"] if b["id"] in a["links"]]
    lanes = [np.arctan2(v[1], v[0]) for v in lanes]
    put, tries = 0, 0
    while put < round(a["radius"] / (5.2 if reef else 11)) and tries < 6000:
        tries += 1
        turn = rng.uniform(-np.pi, np.pi)
        out = a["radius"] * (np.sqrt(rng.uniform(0.02, 1.15)) if reef else rng.uniform(0.52, 1.04))
        # Đừng mọc chắn ngay lối bơi sang ô kề
        if min(abs((turn - l + np.pi) % (2 * np.pi) - np.pi) for l in lanes) < (0.10 if reef else 0.30) and out > a["radius"] * 0.6:
            continue
        x, y = (a["at"][0] + np.cos(turn) * out) / K, (a["at"][1] + np.sin(turn) * out) / K
        i, box, full = found[rng.integers(len(found))]
        size = max(box[0].stop - box[0].start, box[1].stop - box[1].start) / 2
        if any(np.hypot(x - u, y - v) < (size + r) * (0.80 if reef else 0.86) for u, v, r in taken):
            continue
        pad = 8
        ys, xs = slice(box[0].start - pad, box[0].stop + pad), slice(box[1].start - pad, box[1].stop + pad)
        h, w = ys.stop - ys.start, xs.stop - xs.start
        top, left = int(y - h / 2), int(x - w / 2)
        if top < 0 or left < 0 or top + h > H or left + w > W:
            continue
        cut = np.clip(ndimage.gaussian_filter((label[ys, xs] == i).astype(np.float32), 0.9) * 1.7 - 0.25, 0, 1)
        shade = np.clip(ndimage.shift(ndimage.gaussian_filter((label[ys, xs] == i).astype(np.float32), 3.5), (3, 4), order=1), 0, 1) * 0.55
        for n, scale in ((0, 2), (1, 1), (2, 1)):
            big = lambda m: ndimage.zoom(m, scale, order=1) if scale > 1 else m
            hole = (slice(top * scale, (top + h) * scale), slice(left * scale, (left + w) * scale))
            piece = [light, color, shape][n][ys.start * scale:ys.stop * scale, xs.start * scale:xs.stop * scale]
            ground = new[n][hole]
            if reef and n < 2:
                # Mỗi cụm một màu riêng, giữ nguyên sáng tối của ảnh gốc
                tone = np.array(HUES[put % len(HUES)], np.float32)
                deep = piece @ np.array([0.3, 0.5, 0.2], np.float32)
                piece = np.clip(piece * 0.34 + deep[..., None] * tone * 0.50, 0, 255)
            if n == 0:
                ground = ground * (1 - big(shade)[..., None])
            m = big(cut)[..., None]
            new[n][hole] = ground * (1 - m) + piece * m
        taken.append((x, y, size))
        put += 1
    print(a["name"], put)
for name, pic, q in (("floor_light", new[0], 88), ("floor_color", new[1], 84), ("floor_shape", new[2], 90)):
    Image.fromarray(np.clip(pic + .5, 0, 255).astype(np.uint8)).save(ART / f"{name}.webp", quality=q, method=6)
    print(name, (ART / f"{name}.webp").stat().st_size // 1024, "KB")
