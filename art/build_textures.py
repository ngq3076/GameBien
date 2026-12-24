"""Sinh các tấm hoa văn dùng chung: nhiễu, vân nước, bụi biển, khói mực, hướng dòng chảy.

    python art/build_textures.py
"""
import json, pathlib
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parents[1]
OUT = ROOT / "game/art/water"; OUT.mkdir(parents=True, exist_ok=True)
ZONE = json.loads((ROOT / "game/data/zone_1.json").read_text(encoding="utf-8"))
AREAS = {a["id"]: a for a in ZONE["areas"]}
rng = np.random.default_rng(7)


def tile_noise(n, falloff, low=1):
    """Nhiễu lặp được: lọc phổ của nhiễu trắng."""
    f = np.hypot(np.fft.fftfreq(n)[:, None], np.fft.rfftfreq(n)[None]) * n
    amp = np.where(f < low, 0, 1 / np.maximum(f, 1) ** falloff)
    x = np.fft.irfft2(np.fft.rfft2(rng.normal(size=(n, n))) * amp, s=(n, n))
    return (x - x.min()) / (x.max() - x.min())


def save(name, a): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(OUT / name)


n = 512
save("noise.png", np.stack([tile_noise(n, 1.7, 2), tile_noise(n, 1.7, 2), tile_noise(n, 1.25, 5), tile_noise(n, .8, 14)], -1))

# Vân nước: cho nắng khúc xạ qua mặt sóng thật rồi đếm chỗ nào tia sáng dồn lại. Ba kênh là ba thời điểm.
def caustics(phase, seed, m=2048):
    r = np.random.default_rng(seed); u = (np.arange(m) + .5) / m * 2 * np.pi; X, Y = np.meshgrid(u, u); dx = np.zeros((m, m)); dy = np.zeros((m, m))
    for i in range(22):
        ang = r.uniform(0, 2 * np.pi); size = r.uniform(3.0, 9.5); kx, ky = round(size * np.cos(ang)), round(size * np.sin(ang)); k = np.hypot(kx, ky)
        if k == 0: continue
        w = np.sin(kx * X + ky * Y + r.uniform(0, 2 * np.pi) + phase * (1 + i % 3)) * .115 / k ** .45; dx += w * kx / k; dy += w * ky / k
    px = np.mod((X + dx) / (2 * np.pi) * n, n).astype(np.int32) % n; py = np.mod((Y + dy) / (2 * np.pi) * n, n).astype(np.int32) % n
    hits = np.bincount((py * n + px).ravel(), minlength=n * n).reshape(n, n) / (m / n) ** 2
    return ndimage.gaussian_filter(hits, 1.1, mode="wrap")


web = np.stack([caustics(ph, 31) for ph in (0, 2.1, 4.2)], -1); print("vân nước", np.percentile(web, [5, 50, 90, 99, 100]).round(2))
save("caustics.png", (web - .62) / 3.4)

# Khói mực: nhiễu bẻ cong nhiễu hai lần, tính sẵn ở cỡ gấp đôi nên mịn, không lấm tấm. Đỏ là khói, lục là sợi.
def smoke(m=1024):
    g = lambda fall, low: tile_noise(m, fall, low) - .5
    yy, xx = np.mgrid[0:m, 0:m].astype(np.float32); pull = lambda a, dx, dy: ndimage.map_coordinates(a, [np.mod(yy + dy, m), np.mod(xx + dx, m)], order=1, mode="wrap")
    wx, wy, vx_, vy_, a, b_ = (g(2.6, 2), g(2.6, 2), g(2.5, 3), g(2.5, 3), g(2.0, 3), g(2.2, 3))
    vx_, vy_ = pull(vx_, wx * 420, wy * 420), pull(vy_, wx * 420, wy * 420)
    dx, dy = wx * 260 + vx_ * 300, wy * 260 + vy_ * 300
    body, line = pull(a, dx, dy), pull(b_, dx * 1.15 + 77, dy * 1.15 - 31)
    norm = lambda x: np.clip((x - np.percentile(x, 1)) / (np.percentile(x, 99) - np.percentile(x, 1)), 0, 1)
    body, line = norm(body), 1 - np.abs(norm(line) * 2 - 1)
    half = lambda x: x.reshape(m // 2, 2, m // 2, 2).mean((1, 3))
    return np.stack([half(ndimage.gaussian_filter(body, 1.2, mode="wrap")), half(ndimage.gaussian_filter(line, 1.2, mode="wrap")) ** 1.5, np.zeros((m // 2, m // 2))], -1)


save("smoke.png", smoke())

# Bụi biển: đốm tròn mềm, cỡ và độ sáng khác nhau
m = 1024; dust = np.zeros((m, m))
for _ in range(620):
    x, y = rng.integers(0, m, 2); r = rng.choice([1.0, 1.3, 1.8, 2.6], p=[.5, .3, .15, .05]); k = int(r * 4) + 2
    gy, gx = np.mgrid[-k:k + 1, -k:k + 1]; spot = np.exp(-(gx**2 + gy**2) / (2 * r * r)) * rng.uniform(.25, 1) ** 1.6
    np.add.at(dust, ((y + gy) % m, (x + gx) % m), spot)
save("dust.png", dust)

g = np.linspace(-1, 1, 128); d = np.hypot(*np.meshgrid(g, g))
save("puff.png", np.repeat((np.clip(1 - d, 0, 1) ** 2 * (3 - 2 * np.clip(1 - d, 0, 1)))[..., None], 4, -1))
save("halo.png", np.repeat((np.clip(1 - d, 0, 1) ** 2.6)[..., None], 4, -1))

# Hướng dòng: mỗi điểm ảnh lấy hướng của khúc dòng gần nó nhất
W, H = ZONE["size"]; gw, gh = 960, 540; X, Y = np.meshgrid((np.arange(gw) + .5) * W / gw, (np.arange(gh) + .5) * H / gh)


def link_curve(p, q, steps=26):
    a, b = sorted((p, q)); bend = ((sum(map(ord, a + b)) % 7) - 3) / 3 * .13
    A, B = np.array(AREAS[a]["at"], float), np.array(AREAS[b]["at"], float); mid = (A + B) / 2 + np.array([-(B - A)[1], (B - A)[0]]) * bend
    t = np.linspace(0, 1, steps)[:, None]; c = (1 - t)**2 * A + 2 * (1 - t) * t * mid + t**2 * B
    return c if a == p else c[::-1]


vx = np.zeros((gh, gw)); vy = np.zeros((gh, gw)); weight = np.full((gh, gw), 1e-6); force = np.zeros((gh, gw))
for a in AREAS.values():
    if a["flows_to"]:
        c = link_curve(a["id"], a["flows_to"]); t = np.gradient(c, axis=0); t /= np.linalg.norm(t, axis=1, keepdims=True)
        for (x, y), (tx, ty) in zip(c, t):
            w = np.exp(-((X - x)**2 + (Y - y)**2) / (2 * 78**2)); vx += tx * w; vy += ty * w; weight += w; force = np.maximum(force, w)
    else:  # nước đứng thì xoay tròn chầm chậm
        dx, dy = X - a["at"][0], Y - a["at"][1]; r = np.hypot(dx, dy) + 1e-6; w = np.exp(-(r / (a["radius"] * .8))**2) * .5
        vx += -dy / r * w; vy += dx / r * w; weight += w; force = np.maximum(force, w * .8)
vx /= weight; vy /= weight
save("flow.png", np.stack([vx * .5 + .5, vy * .5 + .5, np.clip(force, 0, 1)], -1))
print("xong", [f"{p.name} {p.stat().st_size // 1024}KB" for p in sorted(OUT.iterdir())])
