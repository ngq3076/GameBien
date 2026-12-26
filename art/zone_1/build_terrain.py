"""Bản đồ địa hình cho shader đáy biển: chỗ nào là cát, rạn, tảo, hang, nước mở, máng nước.

    python art/zone_1/build_terrain.py

Lấy thẳng từ game/data/zone_1.json, nên hình luôn khớp với luật mọc thân.
"""
import json, pathlib
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parents[2]
zone = json.loads((ROOT / "game/data/zone_1.json").read_text(encoding="utf-8"))
W, H = 960, 540
K = zone["size"][0] / W
Y, X = np.mgrid[0:H, 0:W].astype(np.float32) * K + K / 2
rng = np.random.default_rng(7)
soft = lambda cell: (lambda n: n / np.abs(n).max())(ndimage.gaussian_filter(rng.standard_normal((H, W)), cell, mode="wrap"))
bend = soft(14) * 46 + soft(5) * 16
kinds = ["sand", "reef", "kelp", "cave", "open_water", "stream"]
# Ô nào gần hơn thì chỗ đó là của ô ấy, và mềm dần ra mép
near = np.stack([np.hypot(X - a["at"][0], Y - a["at"][1]) - a["radius"] for a in zone["areas"]]) + bend
who = near.argmin(0)
edge = np.clip((40 - near.min(0)) / 130, 0, 1)
edge = edge * edge * (3 - 2 * edge)
layers = {k: np.zeros((H, W)) for k in kinds}
for i, a in enumerate(zone["areas"]):
    kind = {"whirl": "", "gap": "", "pass": ""}.get(a["terrain"], a["terrain"])
    if kind in layers:
        layers[kind] += np.where(who == i, edge, 0)
for name, group in {"terrain_a": kinds[:3], "terrain_b": kinds[3:]}.items():
    out = np.stack([ndimage.gaussian_filter(layers[k], 3) for k in group], -1)
    path = ROOT / f"game/art/zone_1/{name}.webp"
    Image.fromarray((np.clip(out, 0, 1) * 255 + .5).astype(np.uint8)).save(path, quality=88, method=6)
    print(path.name, path.stat().st_size // 1024, "KB")
