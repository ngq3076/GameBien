"""Rửa ảnh render thành các lớp mà game dùng: nền, màu thật của đá, hướng bề mặt, độ sâu.

    python art/zone_1/develop.py [thư mục render] [thư mục xuất]
"""
import json, pathlib, sys
import numpy as np
import OpenEXR
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parents[2]
src = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "art/zone_1/render"
out = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else ROOT / "game/art/zone_1"
out.mkdir(parents=True, exist_ok=True)
def read(path):
    with OpenEXR.File(str(path), separate_channels=True) as f:
        single = len(f.parts) == 1
        return {(k.split(".", 1)[-1] if single or k.count(".") > 1 else k): v.pixels.astype(np.float32) for p in f.parts for k, v in p.channels.items()}


# Ghép các mảnh lại, chỗ chồng lên nhau thì trộn dần để không thấy đường nối
info = json.loads((src / "tiles.json").read_text()); RX, RY = info["size"]; N, LAP = info["tiles"], info["overlap"]
ch, weight = {}, np.zeros((RY, RX), np.float32)
for j in range(N):
    for i in range(N):
        x0, x1 = max(0, RX * i // N - LAP), min(RX, RX * (i + 1) // N + LAP); y0, y1 = max(0, RY * j // N - LAP), min(RY, RY * (j + 1) // N + LAP)
        tile = read(src / f"sea_floor_{i}_{j}.exr"); h, w = next(iter(tile.values())).shape
        side = lambda n, start, end: np.minimum(np.where(start, np.linspace(0, n / (2 * LAP), n), 1), np.where(end, np.linspace(n / (2 * LAP), 0, n), 1)).clip(1e-4, 1)
        mask = side(h, y0 > 0, y1 < RY)[:, None] * side(w, x0 > 0, x1 < RX)[None]
        weight[y0:y0 + h, x0:x0 + w] += mask
        for k, v in tile.items(): ch.setdefault(k, np.zeros((RY, RX), np.float32))[y0:y0 + h, x0:x0 + w] += v * mask
for k in ch: ch[k] /= weight
get = lambda *names: np.stack([ch[n] for n in names], -1)
key = lambda word, c: next(k for k in ch if word.lower() in k.lower() and k.endswith("." + c))
rgb = get(*[key("Combined", c) for c in "RGB"])
albedo = get(*[key("Diffuse Color", c) if any("diffuse color" in k.lower() for k in ch) else key("DiffCol", c) for c in "RGB"])
normal = get(*[key("Normal", c) for c in "XYZ"])
z = ch[next(k for k in ch if ("depth" in k.lower() or k.lower().endswith("z.z") or k.lower() == "depth.z"))]
high = 30.0 - np.clip(z, 0, 45)
print("cao thấp", np.percentile(high, [0, 1, 25, 50, 75, 99, 100]).round(2), "sáng", np.percentile(rgb, [50, 90, 99, 100]).round(3))

# Nước nuốt ánh sáng: càng sâu càng xanh và tối.
sink = np.clip((0.3 - high) / 7.0, 0, 1)[..., None] ** .7
fog = np.array([.004, .016, .028])
lit = rgb * (1 - sink) + fog * sink
lit = lit / (1 + lit * .35)
srgb = lambda x: np.where(x <= .0031308, x * 12.92, 1.055 * np.clip(x, 1e-6, None) ** (1 / 2.4) - .055)
save = lambda name, a, q=88: Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(out / name, quality=q, method=6) if name.endswith("webp") else Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(out / name)
save("floor_light.webp", srgb(lit))
half = lambda a: ndimage.zoom(a, (.5, .5, 1), order=1)
save("floor_color.webp", srgb(half(np.clip(albedo, 0, 1))), 84)
n = half(normal); n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-6
relief = np.clip((half(high[..., None]) + 7.0) / 11.0, 0, 1)
save("floor_shape.webp", np.concatenate([n[..., :1] * .5 + .5, -n[..., 1:2] * .5 + .5, relief], -1), 90)
print("xong", lit.shape, [f"{p.name} {p.stat().st_size // 1024} KB" for p in sorted(out.iterdir())])
