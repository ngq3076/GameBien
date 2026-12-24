"""Đo xem hình có đọc được không: thứ cần thấy có nổi khỏi nền không, người mù màu còn phân biệt được không.

    godot --path game --fixed-fps 24 --script res://tests/film.gd -- out=/tmp/phim every=1.0
    python tools/soi_hinh.py /tmp/phim

Thoát 0 khi mọi mục đạt. Cần: pip install pillow numpy
Ngưỡng lấy từ checklist trong skill art-direction-and-readability và ui-ux-and-feedback:
thứ quan trọng nhất phải là chỗ tương phản mạnh nhất, và không tín hiệu nào chỉ dựa vào màu.
"""
import json, pathlib, sys
import numpy as np
from PIL import Image, ImageFilter

sys.stdout.reconfigure(encoding="utf-8")
folder = pathlib.Path(sys.argv[1])
NAMES = {"me": "Đàn của mình", "prey": "Hạt Trôi (ăn được)", "hunter": "Bầy săn", "blood": "Máu"}
# Độ nổi tối thiểu so với vành nền quanh nó (đơn vị màu Lab, 10 là thấy rõ), và phần ảnh phải đạt
NEED = {"me": 25, "prey": 22, "hunter": 12, "blood": 12}
BLIND = {  # Machado 2009, mức nặng nhất
    "mù đỏ": [[.152286, 1.052583, -.204868], [.114503, .786281, .099216], [-.003882, -.048116, 1.051998]],
    "mù lục": [[.367322, .860646, -.227968], [.280085, .672501, .047413], [-.011820, .042940, .968881]]}


def lab(rgb):
    xyz = rgb @ np.array([[.4124, .2126, .0193], [.3576, .7152, .1192], [.1805, .0722, .9505]]) / np.array([.9505, 1, 1.089])
    f = np.where(xyz > .008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def stand_out(img, one):
    """Phần nổi nhất bên trong vật thể khác nền quanh nó bao nhiêu."""
    h, w = img.shape[:2]; r = max(one["r"], 5); x0, x1 = int(max(0, one["x"] - 3 * r)), int(min(w, one["x"] + 3 * r)); y0, y1 = int(max(0, one["y"] - 3 * r)), int(min(h, one["y"] + 3 * r))
    part = img[y0:y1, x0:x1]; yy, xx = np.mgrid[y0:y1, x0:x1]; far = np.hypot(xx - one["x"], yy - one["y"]) / r
    ring = np.median(part[(far > 1.7) & (far < 3)], 0); inside = part[far < 1.0]
    return float(np.percentile(np.linalg.norm(inside - ring, axis=-1), 85)), np.median(inside, 0)


score = {k: {m: [] for m in ("thường", *BLIND)} for k in NEED}; tint = {m: {} for m in ("thường", *BLIND)}; eye = []
shots = sorted(folder.glob("*.json"))
for note in shots:
    who = json.loads(note.read_text())
    small = Image.open(note.with_suffix(".jpg")).convert("RGB").filter(ImageFilter.GaussianBlur(1.2))
    srgb = np.asarray(small, np.float32) / 255; lin = np.where(srgb <= .04045, srgb / 12.92, ((srgb + .055) / 1.055) ** 2.4)
    if srgb.mean() < .02: continue
    who = [o for o in who if o["kind"] != "me"] + sorted((o for o in who if o["kind"] == "me"), key=lambda o: -o["r"])[:1]   # đàn thì xét con dẫn đầu
    for mode in ("thường", *BLIND):
        view = lab(np.clip(lin @ np.array(BLIND[mode]).T, 0, 1) if mode in BLIND else lin)
        for one in who:
            value, color = stand_out(view, one); score[one["kind"]][mode].append(value); tint[mode].setdefault(one["kind"], []).append(color)
    # Điểm sáng nhất màn hình có rơi vào thứ cần nhìn không
    light = np.asarray(small.convert("L").filter(ImageFilter.GaussianBlur(5)), np.float32); peak = np.unravel_index(light.argmax(), light.shape)
    if any(o["kind"] == "me" for o in who): eye.append(any(np.hypot(peak[1] - o["x"], peak[0] - o["y"]) < 1.8 * o["r"] + 12 for o in who))

bad = 0
print(f"{len(shots)} ảnh\n\n{'Thứ cần thấy':22}{'cần':>6}" + "".join(f"{m:>12}" for m in ("thường", *BLIND)))
for kind, modes in score.items():
    if not modes["thường"]: continue
    line = f"{NAMES[kind]:22}{NEED[kind]:>6}"
    for mode, values in modes.items():
        low = float(np.percentile(values, 15)); fail = low < NEED[kind] * (1 if mode == "thường" else .8); bad += fail
        line += f"{low:>10.0f}{' ✗' if fail else '  '}"
    print(line)
print("\nHai thứ dễ nhầm còn cách nhau bao nhiêu (cần 15):")
for a, b in (("prey", "hunter"), ("prey", "blood"), ("me", "hunter")):
    if a in tint["thường"] and b in tint["thường"]:
        line = f"  {NAMES[a]} và {NAMES[b]}:"
        for mode in tint:
            gap = float(np.linalg.norm(np.median(tint[mode][a], 0) - np.median(tint[mode][b], 0))); fail = gap < 15; bad += fail; line += f"  {mode} {gap:.0f}{' ✗' if fail else ''}"
        print(line)
share = 100 * np.mean(eye) if eye else 0; bad += share < 60
print(f"\nĐiểm sáng nhất màn hình rơi vào thứ cần nhìn: {share:.0f}% số ảnh (cần 60%){' ✗' if share < 60 else ''}")
print("\nĐẠT" if not bad else f"\nCÒN {bad} CHỖ CHƯA ĐẠT")
sys.exit(1 if bad else 0)
