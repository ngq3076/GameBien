"""Tạo nhạc của từng phái từ nhạc cụ thu thật (CC0, xem instruments/NGUON.txt).

    python art/sound/build_music.py [thư mục xuất]

Mỗi phái một nhạc cụ và một cách chơi, để nhắm mắt vẫn phân biệt được:
Rễ Xương là kalimba trầm, khô, gõ thưa và đi xuống. Mai Đá là đàn ống trầm, ngân dài.
Mũi Lao là đàn hạc cao, chạy nhanh đi lên. Hàm Cát là dây piano rất trầm bị chặn tay: một tiếng, im, rồi dồn dập.
Hoa Nọc là chuông tay cao, ngân dài, rung như tua. Đàn chưa lên phái là ly thủy tinh, một hai nốt lẻ.
Mọi câu nhạc cùng nằm trong năm nốt Mi, Fa thăng, Sol thăng, Si, Đô thăng nên câu nào chồng lên câu nào cũng thuận.
"""
import functools, json, pathlib, subprocess, sys, tempfile
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly

ROOT = pathlib.Path(__file__).resolve().parents[2]
HERE = pathlib.Path(__file__).resolve().parent / "instruments"
out = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "game/art/sound/music"
out.mkdir(parents=True, exist_ok=True)
SR = 44100
TAU = 2 * np.pi
TUNING = json.loads((HERE / "tuning.json").read_text())


def t_of(sec): return np.arange(int(sec * SR)) / SR


def band(x, lo, hi, soft=.35):
    """Lọc dải trong miền tần số."""
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR); g = np.ones_like(f)
    if lo: g *= 1 / (1 + (lo / np.maximum(f, 1e-3)) ** (2 / soft))
    if hi: g *= 1 / (1 + (f / hi) ** (2 / soft))
    return np.fft.irfft(np.fft.rfft(x) * g, x.shape[-1])


def room(sec, dark, seed):
    r = np.random.default_rng(seed); t = t_of(sec)
    ir = band(r.standard_normal((2, len(t))) * np.exp(-t * 6.9 / sec) * (1 - np.exp(-t * 60)), 140, dark)
    return ir / np.sqrt((ir ** 2).sum(-1, keepdims=True))


HALL = room(4.0, 2600, 1)


def wet(x, amount, loop=False):
    """Vang như trong một khoang nước lớn. loop thì đuôi vang quay lại đầu vòng."""
    n = x.shape[-1]; size = n if loop else n + HALL.shape[-1]
    ir = HALL[:, :n] if loop else HALL
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(ir, size), size) * amount
    y[:, :n] += x
    return y


@functools.lru_cache(None)
def recording(tool, note):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(HERE / tool / f"{note}.mp3"), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"],
        check=True, capture_output=True).stdout
    x = np.frombuffer(raw, np.float32).astype(float)
    return resample_poly(x, 2, 1) / np.abs(x).max()


@functools.lru_cache(None)
def pitch(tool, note):
    """Nốt gần nhất đã thu, kéo nhanh chậm cho đúng cao độ."""
    near = min((int(k) for k in TUNING[tool]), key=lambda k: abs(k - note))
    rate = 2 ** ((note - near - TUNING[tool][str(near)] / 100) / 12)
    x = recording(tool, near)
    return np.interp(np.arange(0, len(x) - 1, 2 * rate), np.arange(len(x)), x)


def held(tool, note, sec, rise, fall):
    """Nốt ngân: vào từ từ, tan từ từ."""
    x = pitch(tool, note)
    n = int(sec * SR)
    if len(x) < n:
        # Nối đoạn giữa của nốt với chính nó cho đủ dài, chồng mờ nửa giây
        mid, lap = x[int(.5 * SR):-int(.3 * SR)], int(.5 * SR)
        ramp = np.linspace(0, 1, lap)
        while len(x) < n:
            x = np.concatenate([x[:-lap], x[-lap:] * np.sqrt(1 - ramp) + mid[:lap] * np.sqrt(ramp), mid[lap:]])
    x = x[:n].copy()
    a, b = int(rise * SR), int(fall * SR)
    x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2; x[n - b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return x


def place(parts, sec, loop=False):
    """parts: (lúc vào, tiếng, lệch trái phải, to nhỏ)."""
    n = int(sec * SR); x = np.zeros((2, n))
    for at, v, pan, gain in parts:
        two = np.stack([v * np.cos((pan + 1) * np.pi / 4), v * np.sin((pan + 1) * np.pi / 4)]) * gain
        i = int(at * SR)
        if loop:
            np.add.at(x, (slice(None), (i + np.arange(len(v))) % n), two)
        else:
            m = min(len(v), n - i); x[:, i:i + m] += two[:, :m]
    return x


def loudness(x):
    """Độ to tai nghe thấy ở những đoạn to nhất, dB. Lấy giữa hai thước: đường cong A coi nhẹ tiếng trầm,
    thước LUFS của phát thanh thì không. Chỉ theo một thước là đàn ống hoặc đàn hạc bị lệch hẳn."""
    f = np.fft.rfftfreq(x.shape[-1], 1 / SR); f2 = f ** 2
    a = 12194 ** 2 * f2 ** 2 / ((f2 + 20.6 ** 2) * np.sqrt((f2 + 107.7 ** 2) * (f2 + 737.9 ** 2)) * (f2 + 12194 ** 2)) * 1.2589
    z = np.exp(-1j * TAU * f / 48000)
    k = np.abs((1.5351 - 2.6917 * z + 1.1984 * z ** 2) / (1 - 1.6907 * z + .7325 * z ** 2) * (1 - 2 * z + z ** 2) / (1 - 1.99005 * z + .99007 * z ** 2))
    w = int(.4 * SR); both = []
    for curve in (a, k):
        y = np.fft.irfft(np.fft.rfft(x) * curve, x.shape[-1])
        both.append(10 * np.log10(np.percentile([(y[:, i:i + w] ** 2).mean() for i in range(0, max(1, y.shape[-1] - w), w // 2)], 90) + 1e-12))
    return sum(both) / 2


def save(name, x, loud, loop=False):
    if not loop:
        level = np.abs(x).max(0) / np.abs(x).max(); last = np.nonzero(level > .003)[0][-1]; tail = min(int(.5 * SR), last // 3)
        x = x[:, :last + 1].copy(); x[:, -tail:] *= np.linspace(1, 0, tail) ** 2
    x = x * 10 ** ((loud - loudness(x)) / 20)
    if np.abs(x).max() > .85: x *= .85 / np.abs(x).max()
    with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
        wavfile.write(tmp.name, SR, (x.T * 32767).astype(np.int16))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp.name, "-c:a", "libvorbis", "-q:a", "3", str(out / f"{name}.ogg")], check=True)
    print(f"{name:14s} {x.shape[-1] / SR:5.1f} giây  {(out / f'{name}.ogg').stat().st_size // 1024:4d} KB  to {loudness(x):6.1f} dB  đỉnh {np.abs(x).max():.2f}")


PHRASE, CALL = -27.5, -21.5
rng = np.random.default_rng(5)


# --- Rễ Xương: kalimba trầm, thưa, đi xuống, kèm tiếng xương gõ -----------------
def knock(f=420.0):
    s = t_of(.16)
    return (np.sin(TAU * f * s) + .6 * np.sin(TAU * f * 2.63 * s)) * np.exp(-s * 55) * (1 - np.exp(-s * 2500))


def bones(notes):
    parts = []
    for at, note, gain in notes:
        parts.append((at, pitch("kalimba", note), rng.uniform(-.45, .1), gain))
        parts.append((at - .012 if at else 0, knock(300 + 6 * note), .35, .10 * gain))
    return parts


for i, (notes, sec) in enumerate([
    ([(0, 61, .9), (.9, 59, .7), (1.35, 56, .8), (2.9, 52, 1.0)], 6.0),
    ([(0, 56, .8), (.28, 56, .5), (1.6, 54, .8), (2.7, 49, 1.0), (4.0, 49, .5)], 6.6),
    ([(0, 64, .7), (.7, 61, .7), (1.4, 59, .7), (2.1, 56, .8), (3.3, 52, 1.0), (3.3, 47, .6)], 6.6),
    ([(0, 52, 1.0), (1.8, 54, .7), (2.25, 52, .8), (4.0, 47, 1.0)], 7.0),
    ([(0, 59, .8), (.45, 56, .6), (.9, 59, .6), (2.4, 54, .9), (3.8, 49, 1.0), (3.95, 56, .4)], 7.0),
    ([(0, 49, 1.0), (.3, 56, .5), (2.2, 47, 1.0), (2.5, 54, .5), (4.4, 52, .9)], 7.4)]):
    save(f"bone_root_{i + 1}", wet(place(bones(notes), sec), .30), PHRASE)
save("bone_root_call_1", wet(place(bones([(0, 68, .9), (.13, 64, .9), (.30, 59, 1.0)]), 1.6), .22), CALL)
save("bone_root_call_2", wet(place(bones([(0, 66, .9), (.13, 61, .9), (.30, 56, 1.0)]), 1.6), .22), CALL)


# --- Mai Đá: đàn ống trầm, từng khối ngân dài -----------------------------------
def stones(chords):
    parts = []
    for at, notes, sec, gain in chords:
        for k, note in enumerate(notes):
            parts.append((at + .05 * k, held("organ", note, sec, sec * .28, sec * .42), (-.5, .5, 0)[k % 3], gain / (1 + .25 * k)))
    return parts


for i, (chords, sec) in enumerate([
    ([(0, [40, 47], 4.6, 1), (3.4, [44, 52], 4.8, .9)], 8.6),
    ([(0, [49, 56], 4.2, .9), (3.0, [47, 54], 4.2, .9), (6.0, [40, 52], 4.4, 1)], 10.8),
    ([(0, [40, 47, 56], 6.6, 1)], 7.0),
    ([(0, [42, 49], 4.4, 1), (3.4, [40, 47], 5.2, 1)], 9.0),
    ([(0, [37, 49], 5.0, 1), (3.8, [44, 51], 2.6, .7), (5.6, [40, 52], 4.4, 1)], 10.4),
    ([(0, [47, 54], 3.8, .8), (2.8, [49, 56], 5.6, 1)], 8.8)]):
    save(f"stone_shell_{i + 1}", wet(place(stones(chords), sec), .38), PHRASE)


def slab(f=74.0):
    s = t_of(.5)
    return np.sin(np.cumsum(f * (1 + .8 * np.exp(-s * 40))) / SR * TAU) * np.exp(-s * 11) * (1 - np.exp(-s * 700))


for i, (a, b) in enumerate([(40, 47), (44, 52)]):
    parts = [(0, slab(), 0, 1.0)] + [(0, held("organ", n, 1.5, .05, .9), p, .8) for n, p in [(a, -.3), (b, .3), (a + 12, 0)]]
    save(f"stone_shell_call_{i + 1}", wet(place(parts, 1.7), .30), CALL)


# --- Mũi Lao: đàn hạc cao, chạy nhanh đi lên ------------------------------------
LADDER = [52, 54, 56, 59, 61, 64, 66, 68, 71, 73, 76, 78, 80, 83, 85, 88]


def run(at, first, count, step=.115, way=1, gain=.55):
    return [(at + k * step * (1 - .012 * k), pitch("harp", LADDER[first + way * k]), -.6 + 1.2 * k / max(count - 1, 1), gain * (.75 + .45 * k / count)) for k in range(count)]


for i, (parts, sec) in enumerate([
    (run(0, 4, 8) + run(1.9, 6, 5) + run(3.4, 7, 7), 6.0),
    (run(0, 2, 10, .10) + [(2.4, pitch("harp", 80), .4, .6), (2.62, pitch("harp", 83), .5, .6)], 5.6),
    (run(0, 6, 4) + run(.8, 7, 4) + run(1.6, 8, 4) + run(2.4, 9, 6), 5.8),
    (run(0, 5, 6, .13) + run(1.5, 5, 9, .10), 5.6),
    (run(0, 9, 3, .16) + run(1.1, 7, 3, .16) + run(2.2, 4, 10, .095), 6.2),
    (run(0, 3, 5) + run(1.2, 6, 5) + run(2.4, 9, 5) + [(3.6, pitch("harp", 88), .2, .55)], 6.2)]):
    save(f"lance_fin_{i + 1}", wet(place(parts, sec), .28), PHRASE)
save("lance_fin_call_1", wet(place(run(0, 6, 7, .052, gain=.8), 1.6), .22), CALL)
save("lance_fin_call_2", wet(place(run(0, 8, 7, .052, gain=.8), 1.6), .22), CALL)


# --- Hàm Cát: dây piano rất trầm bị chặn, một tiếng, im thật lâu, rồi dồn dập như cú chộp ---
grit = np.random.default_rng(9)


def muted(note, gain):
    """Gõ rồi chặn dây ngay, kèm tiếng cát sột rất ngắn."""
    x = pitch("piano", note)[:int(.42 * SR)]
    s = np.arange(len(x)) / SR
    sand = band(grit.standard_normal(len(x)), 900, 3800) * np.exp(-s * 38) * .16
    return (x * np.exp(-s * 8.5) + sand) * gain


def pounce(at, notes, first=.30, last=.075):
    """Các nốt sát dần lại và to dần lên."""
    parts = []
    for k, note in enumerate(notes):
        u = k / max(len(notes) - 1, 1)
        parts.append((at, muted(note, .45 + .55 * u), -.35 + .7 * (k % 2), 1))
        at += first + (last - first) * u
    return parts


for i, (parts, sec) in enumerate([
    (pounce(0, [37]) + pounce(2.6, [37, 37, 40, 37, 37, 40, 42, 37, 32]), 5.6),
    (pounce(0, [35, 35], .16) + pounce(3.0, [35, 42, 35, 42, 35, 44, 35, 44, 47, 35]), 6.0),
    (pounce(0, [40]) + pounce(1.5, [40]) + pounce(3.6, [40, 40, 37, 40, 40, 37, 35, 35, 28]), 6.6),
    (pounce(0, [32, 44], .18) + pounce(2.8, [32, 32, 32, 44, 32, 32, 44, 47, 49, 44, 32], .24, .07), 5.6),
    (pounce(0, [42]) + pounce(2.2, [42, 37, 42, 37, 42, 37], .22, .09) + pounce(4.4, [37, 37, 30]), 6.0),
    (pounce(0, [28]) + pounce(3.2, [40, 42, 40, 44, 40, 47, 40, 49, 40, 28], .26, .08), 6.0)]):
    save(f"sand_maw_{i + 1}", wet(place(parts, sec), .16), PHRASE)
save("sand_maw_call_1", wet(place(pounce(0, [44, 44, 40, 37, 32], .12, .05), 1.5), .16), CALL)
save("sand_maw_call_2", wet(place(pounce(0, [47, 47, 42, 35, 35], .12, .05), 1.5), .16), CALL)


# --- Hoa Nọc: chuông tay cao, ngân dài, to nhỏ chập chờn như tua vẫy, thưa -----------
def tendril(note, sec, gain):
    x = pitch("chimes", note)
    x = np.pad(x, (0, max(0, int(sec * SR) - len(x))))[:int(sec * SR)].copy()
    s = np.arange(len(x)) / SR
    x *= 1 - (.16 + .30 * np.minimum(s / 1.5, 1)) * (.5 + .5 * np.sin(TAU * (5.6 - .5 * s) * s))
    x[-int(.5 * SR):] *= np.linspace(1, 0, int(.5 * SR))
    glow = held("bowedvibes", note - 12, sec, sec * .45, sec * .45)
    return (x + .30 * glow) * gain


for i, (notes, sec) in enumerate([
    ([(0, 80, 3.6, .8), (2.9, 85, 4.2, .9)], 7.6),
    ([(0, 88, 3.2, .7), (.34, 83, 3.8, .8), (4.2, 78, 4.0, .9)], 8.6),
    ([(0, 76, 4.0, .9), (3.6, 78, 1.8, .6), (4.4, 83, 4.0, .8)], 8.8),
    ([(0, 85, 3.4, .8), (3.2, 80, 4.4, .9)], 8.0),
    ([(0, 78, 3.6, .8), (.40, 85, 3.4, .7), (4.6, 88, 3.4, .7)], 8.4),
    ([(0, 83, 5.0, .9), (4.4, 76, 4.0, .8)], 8.8)]):
    parts = [(at, tendril(note, long, gain), (-.55, .55, 0)[k % 3], .8) for k, (at, note, long, gain) in enumerate(notes)]
    save(f"venom_bloom_{i + 1}", wet(place(parts, sec), .42), PHRASE)
for i, (a, b) in enumerate([(88, 83), (85, 78)]):
    save(f"venom_bloom_call_{i + 1}", wet(place([(0, tendril(a, 1.7, .9), -.3, 1), (.10, tendril(b, 1.7, .9), .3, 1)], 1.8), .30), CALL)


# --- Đàn chưa lên phái: ly thủy tinh, một hai nốt lẻ -----------------------------
for i, (notes, sec) in enumerate([
    ([(0, 76, 4.5), (2.6, 71, 5.0)], 8.0), ([(0, 73, 5.5)], 6.0), ([(0, 68, 4.0), (2.4, 76, 5.0)], 7.8),
    ([(0, 71, 4.0), (2.2, 73, 3.6), (4.2, 68, 4.6)], 9.2), ([(0, 80, 4.0), (1.6, 76, 5.0)], 7.0), ([(0, 66, 4.2), (2.6, 68, 5.0)], 8.0)]):
    parts = [(at, held("glasses", note, long, 1.0, long * .5), rng.uniform(-.6, .6), .8) for at, note, long in notes]
    save(f"cell_{i + 1}", wet(place(parts, sec), .5), PHRASE - 2)


# --- Tiếng gọi xa: trước nằm trong vòng nền nên cứ 48 giây lại y như cũ -----------
for i, (f0, f1, sec, pan) in enumerate([(233, 175, 3.6, -.7), (196, 220, 2.6, -.4), (156, 117, 4.4, .75), (262, 208, 2.2, .3)]):
    s = t_of(sec); bend = np.cumsum(f0 + (f1 - f0) * (s / sec) ** 1.6 + 3 * np.sin(TAU * 4.6 * s) * (s / sec)) / SR * TAU
    v = (np.sin(bend) + .32 * np.sin(bend * 2.01) + .12 * np.sin(bend * 3.02)) * np.sin(np.pi * s / sec) ** 1.4
    save(f"far_{i + 1}", band(wet(place([(0, v * .3, pan, 1)], sec), 2.2), 0, 900), -37.0)


# --- Bầy săn kề bên: hai nốt sát nhau cọ vào nhau, không có giai điệu ---------------
L = 24.0
parts = []
for k, (note, pan) in enumerate([(52, -.6), (53, .6), (46, -.2), (52, .5), (53, -.5), (47, .2)]):
    parts.append((k * 4.0, held("bowedvibes", note, 6.5, 2.6, 3.2), pan, .8))
    parts.append((k * 4.0 + 1.0, held("organ", note - 12, 6.0, 2.4, 3.0), -pan, .35))
save("hunt", wet(place(parts, L, True), .8, True), -28.0, True)

# --- Trận Kẻ Nuốt: hai lớp cùng dài, lớp sau vào khi nó đã yếu ------------------------
BEAT = .625; L = 32 * BEAT


def drum(f):
    s = t_of(.8)
    return np.sin(np.cumsum(f * (1 + 1.1 * np.exp(-s * 32))) / SR * TAU) * np.exp(-s * 6.5) * (1 - np.exp(-s * 900))


low = []
for bar in range(8):
    at = bar * 4 * BEAT
    for beat, f, gain in [(0, 52, 1.0), (1.5, 62, .55), (2, 52, .8), (3.5, 74, .5)] + ([(3.0, 74, .5), (3.25, 82, .4)] if bar % 4 == 3 else []):
        low.append((at + beat * BEAT, drum(f), 0, gain))
    for beat, step in [(.5, 0), (1, 2), (2.5, 1), (3, 0)]:
        note = [[49, 52, 56], [49, 52, 56], [45, 52, 54], [47, 54, 56]][bar // 2][step]
        low.append((at + beat * BEAT, pitch("kalimba", note), (-.5, .5, 0)[step], .40))
save("war_low", wet(place(low, L, True), .16, True), -26.0, True)
high = []
for part, (chord, arp) in enumerate([([37, 49, 56], [61, 64, 68, 73]), ([37, 49, 52], [61, 64, 68, 76]), ([45, 52, 57], [61, 64, 69, 73]), ([47, 54, 59], [63, 66, 71, 75])]):
    at = part * 8 * BEAT
    for k, note in enumerate(chord):
        high.append((at, held("organ", note, 8 * BEAT + 1.2, .8, 1.3), (-.5, .5, 0)[k], .5))
    for k in range(16):
        high.append((at + k * BEAT / 2, pitch("harp", arp[[0, 1, 2, 3, 2, 1, 2, 3][k % 8]]), (-.5, .5)[k % 2], .30 if k % 4 else .45))
save("war_high", wet(place(high, L, True), .25, True), -26.5, True)
