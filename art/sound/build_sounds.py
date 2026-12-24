"""Tạo toàn bộ âm thanh của Năm phút đầu bằng công thức, không dùng mẫu của ai.

    python art/sound/build_sounds.py [thư mục xuất]

Tiếng vòng được dựng trên trục thời gian khép kín, nên nối đầu với đuôi không nghe thấy mối.
"""
import pathlib, subprocess, sys, tempfile
import numpy as np
from scipy.io import wavfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
out = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "game/art/sound"
out.mkdir(parents=True, exist_ok=True)
SR = 44100
rng = np.random.default_rng(12)
TAU = 2 * np.pi


def t_of(sec): return np.arange(int(sec * SR)) / SR
def stereo(a, pan=0.0): return np.stack([a * np.cos((pan + 1) * np.pi / 4), a * np.sin((pan + 1) * np.pi / 4)], 0) * 1.414
def sweep(f): return np.cumsum(f) / SR * TAU
def fade(n, a, b): x = np.ones(n); na, nb = int(a * SR), int(b * SR); x[:na] *= np.linspace(0, 1, na) ** 2; x[n - nb:] *= np.linspace(1, 0, nb) ** 2; return x


def band(x, lo, hi, soft=.35):
    """Lọc dải trong miền tần số. Tín hiệu coi như khép vòng."""
    n = x.shape[-1]; f = np.fft.rfftfreq(n, 1 / SR); g = np.ones_like(f)
    if lo: g *= 1 / (1 + (lo / np.maximum(f, 1e-3)) ** (2 / soft))
    if hi: g *= 1 / (1 + (f / hi) ** (2 / soft))
    return np.fft.irfft(np.fft.rfft(x) * g, n)


def room(sec, dark, seed=1):
    r = np.random.default_rng(seed); n = int(sec * SR); t = np.arange(n) / SR
    ir = r.standard_normal((2, n)) * np.exp(-t * 6.9 / sec) * (1 - np.exp(-t * 60))
    ir = band(ir, 140, dark)
    return ir / np.sqrt((ir ** 2).sum(-1, keepdims=True))


HALL, CAVE = room(5.0, 2600), room(2.2, 1800, 2)


def wet(x, ir, amount, loop=False):
    n = x.shape[-1]
    if loop:
        k = np.zeros((2, n)); m = min(n, ir.shape[-1]); k[:, :m] = ir[:, :m]
        if ir.shape[-1] > n: k += 0
        return x + amount * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(k), n)
    size = n + ir.shape[-1]
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size)
    y *= amount; y[:, :n] += x
    return y


def save(name, x, peak=.8, loop=False, q=4):
    x = x / np.abs(x).max() * peak
    if not loop:
        level = np.abs(x).max(0); last = np.nonzero(level > .0012)[0][-1]
        x = x[:, :last + 1] * fade(last + 1, .0005, min(.25, last / SR / 3))
    with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
        wavfile.write(tmp.name, SR, (np.clip(x.T, -1, 1) * 32767).astype(np.int16))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", str(q), str(out / f"{name}.ogg")], check=True)
    print(f"{name:10s} {x.shape[-1] / SR:5.1f} giây  {(out / f'{name}.ogg').stat().st_size // 1024} KB")


# --- Nền: nước tối ---------------------------------------------------------
L = 48.0; t = t_of(L); n = len(t); lfo = lambda k, ph=0.0: .5 + .5 * np.sin(TAU * k * t / L + ph)
cyc = lambda f: round(f * L) / L          # ép về số chu kỳ nguyên để khép vòng
bed = np.zeros((2, n))
for f, a, k, ph in [(41.2, .50, 2, 0), (61.7, .30, 3, 1.1), (82.4, .20, 5, 2.0), (123.5, .08, 4, .4), (164.8, .045, 7, 3.0)]:
    for d, pan in [(-.07, -.6), (.07, .6)]:
        bed += stereo(np.sin(TAU * cyc(f + d) * t + ph + pan) * a * (.35 + .65 * lfo(k, ph)), pan)
for lo, hi, a, k in [(60, 260, .85, 3), (260, 900, .20, 5), (1200, 4200, .020, 7)]:
    hiss = band(rng.standard_normal((2, n)), lo, hi); hiss /= hiss.std()
    bed += hiss * a * .30 * (.30 + .70 * lfo(k, k * 1.3) * lfo(k + 4, k))
calls = np.zeros((2, n))
for at, f0, f1, sec, pan in [(6.0, 233, 175, 3.6, -.7), (11.5, 196, 220, 2.6, -.4), (27.0, 156, 117, 4.4, .75), (39.0, 262, 208, 2.2, .3)]:
    s = t_of(sec); m = len(s); bend = f0 + (f1 - f0) * (s / sec) ** 1.6 + 3.0 * np.sin(TAU * 4.6 * s) * (s / sec)
    v = (np.sin(sweep(bend)) + .32 * np.sin(sweep(bend * 2.01)) + .12 * np.sin(sweep(bend * 3.02))) * np.sin(np.pi * s / sec) ** 1.4
    i = int(at * SR); calls[:, i:i + m] += stereo(v, pan)
bed += band(wet(calls * .05, HALL, 1.7, True), 0, 900)
drops = np.zeros((2, n))
for i in range(26):
    s = t_of(rng.uniform(.03, .08)); f = rng.uniform(420, 1100); v = np.sin(sweep(f * (1 + 1.4 * s / s[-1]))) * np.exp(-s * 45)
    j = int(rng.uniform(0, L - .2) * SR); drops[:, j:j + len(s)] += stereo(v, rng.uniform(-.9, .9)) * rng.uniform(.3, 1)
bed += wet(drops * .030, HALL, .9, True)
save("deep", bed, .62, True)

# --- Khoảng Trời: lớp nhạc mở ra khi có nắng --------------------------------
L = 32.0; t = t_of(L); n = len(t); cyc = lambda f: round(f * L) / L
pad = np.zeros((2, n)); half = L / 2
for c, notes in enumerate([[82.41, 123.47, 185.0, 207.65, 311.13, 415.3], [69.3, 138.59, 164.81, 207.65, 246.94, 370.0]]):
    shape = np.clip(np.cos(TAU * (t - half * (c + .5)) / L) * 1.5 + .5, 0, 1) ** 1.2
    for i, f in enumerate(notes):
        for d, pan in [(-.22, -.8), (.0, .1), (.22, .8)]:
            for h, a in [(1, 1), (2, .26), (3, .10), (4, .035)]:
                pad += stereo(np.sin(TAU * cyc(f * h + d * h) * t + i * 1.7 + h + pan) * a * shape * .22 / (1 + .35 * i) * (.7 + .3 * np.sin(TAU * (i + 2) * t / L + i)), pan)
bells = np.zeros((2, n)); scale = [415.3, 493.88, 554.37, 622.25, 739.99, 830.61, 987.77]
for i in range(22):
    s = t_of(2.2); f = scale[rng.integers(len(scale))] * rng.choice([1, 2], p=[.7, .3])
    v = (np.sin(TAU * f * s) + .3 * np.sin(TAU * f * 2.76 * s) * np.exp(-s * 5)) * np.exp(-s * 2.6) * (1 - np.exp(-s * 160))
    j = int(rng.uniform(0, L) * SR); idx = (j + np.arange(len(s))) % n; bells[:, idx] += stereo(v, rng.uniform(-.9, .9)) * rng.uniform(.25, .8)
save("sky", wet(band(pad, 70, 1900) * .8 + bells * .10, HALL, 1.1, True), .60, True)

# --- Nguy: nhịp tim, chỉ nghe khi có bầy săn kề bên ---------------------------
L = 2.4; t = t_of(L); n = len(t); beat = np.zeros(n)
for at, a in [(.10, 1.0), (.42, .62), (1.30, 1.0), (1.62, .62)]:
    s = t_of(.5); v = np.sin(sweep(34 + 46 * np.exp(-s * 26))) * np.exp(-s * 9.5) * (1 - np.exp(-s * 300)) * a
    i = int(at * SR); beat[i:i + len(s)] += v
grit = band(rng.standard_normal(n), 60, 210); grit /= grit.std()
save("danger", wet(stereo(beat) + stereo(grit) * .045, CAVE, .22, True), .85, True, 3)


# --- Tiếng ngắn ------------------------------------------------------------
def bell(f, sec, bright=1.0, soft=180.0):
    s = t_of(sec); k = 3.4 / sec * 1.5
    return (np.sin(TAU * f * s) + .42 * bright * np.sin(TAU * f * 2.756 * s) * np.exp(-s * 6) + .22 * bright * np.sin(TAU * f * 5.404 * s) * np.exp(-s * 14)) * np.exp(-s * k) * (1 - np.exp(-s * soft))


def place(parts, sec):
    x = np.zeros((2, int(sec * SR)))
    for at, v, pan, gain in parts:
        i = int(at * SR); m = min(len(v), x.shape[1] - i); x[:, i:i + m] += stereo(v[:m], pan) * gain
    return x


def bubble(f, sec, up=1.6, k=26): s = t_of(sec); return np.sin(sweep(f * (1 + up * s / sec))) * np.exp(-s * k) * (1 - np.exp(-s * 900))
def puff(sec, lo, hi, shape): x = band(rng.standard_normal(int(sec * SR)), lo, hi); return x / x.std() * .3 * shape(np.linspace(0, 1, len(x)))


hump = lambda p, a=.35: np.where(p < a, (p / a) ** 1.5, ((1 - p) / (1 - a)) ** 1.8)
for i, f in enumerate([622.25, 739.99, 830.61]):
    save(f"eat_{i + 1}", wet(place([(0, bubble(300 + 40 * i, .11, 2.2), -.1, .9), (.05, bubble(430 + 60 * i, .08, 1.8), .15, .5), (.07, bell(f, 1.5, .7), 0, .34), (.14, bell(f * 1.5, 1.2, .4), .2, .13)], 1.8), HALL, .30), .55)
stretch = t_of(.9); groan = np.sin(sweep(92 + 110 * (stretch / .9) ** 2 + 5 * np.sin(TAU * 21 * stretch))) * hump(stretch / .9, .8) * .5
save("split", wet(place([(0, groan, 0, .7), (.85, bubble(210, .16, 3.2, 18), 0, 1.0), (.90, bell(415.3, 2.4, .6), -.35, .32), (1.02, bell(622.25, 2.4, .6), .35, .30), (1.18, bell(830.61, 2.2, .5), 0, .16)], 3.4), HALL, .42), .70)
save("move", wet(place([(0, puff(1.3, 160, 900, hump), -.15, .8), (.05, puff(1.1, 900, 2600, lambda p: hump(p, .3)), .2, .10)], 1.4), CAVE, .25), .42)
save("wait", wet(place([(0, puff(.8, 140, 600, hump), 0, .7)], .9), CAVE, .25), .28)
save("current", wet(place([(0, puff(2.0, 90, 700, lambda p: hump(p, .45)), -.4, .9), (.2, puff(1.8, 500, 1900, lambda p: hump(p, .5)), .5, .16)], 2.2), HALL, .30), .50)
save("blood", wet(place([(0, puff(1.6, 50, 240, lambda p: hump(p, .15)), 0, 1.0), (0, bubble(140, .3, -.45, 9), 0, .6)], 1.8), HALL, .40), .50)
rattle = np.zeros(int(1.1 * SR)); s = t_of(.030)
for i in range(26):
    at = .02 + .9 * (i / 26) ** .82; v = np.sin(TAU * (1250 + 900 * (i % 3) + rng.uniform(-60, 60)) * s) * np.exp(-s * 190) * np.sin(np.pi * (i + 1) / 27) ** .7; j = int(at * SR); rattle[j:j + len(s)] += v
save("scent", wet(place([(0, rattle, -.2, .42), (.02, rattle, .5, .22), (0, puff(1.0, 60, 260, hump), 0, .55)], 1.2), CAVE, .60), .50)
s = t_of(.7); snap = np.sin(sweep(45 + 190 * np.exp(-s * 34))) * np.exp(-s * 8)
save("bite", wet(place([(0, snap, 0, 1.0), (.0, puff(.10, 700, 4200, lambda p: (1 - p) ** 3), -.2, 1.1), (.055, puff(.12, 500, 3000, lambda p: (1 - p) ** 3), .25, .9), (.10, puff(.7, 60, 320, lambda p: (1 - p) ** 2), 0, .7)], 1.0), CAVE, .40), .88)
save("refuse", wet(place([(0, bell(98, .5, .2, 500), 0, .8), (.11, bell(87.3, .6, .2, 500), 0, .7)], .8), CAVE, .30), .42)
save("hover", wet(place([(0, bubble(760, .035, .5, 90), 0, 1.0)], .08), CAVE, .25), .16)
chord = [(0, 207.65, -.5), (.10, 311.13, .5), (.22, 415.3, -.25), (.36, 493.88, .3), (.52, 622.25, 0), (.72, 830.61, .1), (.95, 987.77, -.2)]
save("nest", wet(place([(a, bell(f, 4.4, .45, 60), p, .30) for a, f, p in chord] + [(0, np.sin(TAU * 103.83 * t_of(5)) * hump(t_of(5) / 5, .25), 0, .40)], 6.0), HALL, .75), .72)
s = t_of(8.5); p = s / 8.5
low = np.sin(sweep(31 + 13 * np.sin(np.pi * p) ** 2 + .8 * np.sin(TAU * 5.2 * s))); call = np.sin(sweep(62 + 38 * np.sin(np.pi * p ** .7) ** 2 + 1.6 * np.sin(TAU * 5.2 * s)))
rasp = band(rng.standard_normal(len(s)), 60, 420); rasp /= rasp.std()
giant = np.tanh((low * 1.0 + call * .55 + call * low * .5 + rasp * .16 * (.5 + .5 * np.sin(TAU * 10.4 * s))) * 1.4) * hump(p, .30)
save("giant", wet(stereo(giant), HALL, .85), .92)
save("reborn", wet(place([(0, bell(155.56, 3.2, .3, 40), 0, .5), (.5, bell(233.08, 3.0, .3, 40), .2, .30), (1.0, bell(311.13, 2.8, .3, 40), -.2, .22)], 4.2), HALL, .70), .46)
save("page", wet(place([(0, bubble(520, .05, .4, 60), 0, 1.0)], .1), CAVE, .3), .22)
