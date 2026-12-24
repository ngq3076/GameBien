"""Dựng đáy biển Vùng 1 từ game/data/zone_1.json rồi render nhìn thẳng từ trên xuống.

    python art/zone_1/build_sea_floor.py --scale 0.25 --samples 24     bản xem nhanh
    python art/zone_1/build_sea_floor.py                               bản thật

Cần Python có gói bpy, scipy, OpenEXR và Pillow. Đổi vị trí một ô trong file dữ liệu rồi
chạy lại thì hình đổi theo, nên bản đồ và hình không bao giờ lệch nhau.
"""
import argparse, json, math, pathlib, random, sys
import numpy as np
from scipy import ndimage

ROOT = pathlib.Path(__file__).resolve().parents[2]
ZONE = json.loads((ROOT / "game/data/zone_1.json").read_text(encoding="utf-8"))
W, H = ZONE["size"]
AREAS = {a["id"]: a for a in ZONE["areas"]}
UNIT = 100.0  # 100 điểm ảnh của game là một đơn vị trong Blender

args = argparse.ArgumentParser()
args.add_argument("--scale", type=float, default=1.5)
args.add_argument("--samples", type=int, default=56)
args.add_argument("--grid", type=int, default=1536)
args.add_argument("--tiles", type=int, default=2, help="chia ảnh thành mấy x mấy mảnh, máy ít RAM thì tăng lên")
args.add_argument("--out", default=str(ROOT / "art/zone_1/render"))
args = args.parse_args(sys.argv[1:] if "--" not in sys.argv else sys.argv[sys.argv.index("--") + 1:])
OUT = pathlib.Path(args.out); OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(20261224); random.seed(20261224)

GX = args.grid; GY = round(GX * H / W)
X, Y = np.meshgrid(np.linspace(0, W, GX), np.linspace(0, H, GY))


def noise(cell, octaves=5, gain=.5, ridged=False):
    total = np.zeros((GY, GX)); amp = 1.0; norm = 0.0
    for o in range(octaves):
        size = max(cell / 2**o, 2 * W / GX)
        gx, gy = int(W / size) + 4, int(H / size) + 4
        grid = rng.normal(size=(gy, gx))
        n = ndimage.map_coordinates(grid, [Y / size + 1, X / size + 1], order=3, mode="reflect")
        total += amp * ((1 - np.abs(n) * 1.4) if ridged else n); norm += amp; amp *= gain
    return total / norm


def smooth(edge0, edge1, x):
    t = np.clip((x - edge0) / (edge1 - edge0), 0, 1)
    return t * t * (3 - 2 * t)


def curve(a, b, bend, n=40):
    a, b = np.array(a, float), np.array(b, float)
    side = np.array([-(b - a)[1], (b - a)[0]]) * bend
    t = np.linspace(0, 1, n)[:, None]
    return (1 - t)**2 * a + 2 * (1 - t) * t * ((a + b) / 2 + side) + t**2 * b


def link_curve(p, q):
    """Đường cong giữa hai ô. Game và Blender dùng chung công thức này."""
    p, q = sorted((p, q))
    bend = ((sum(map(ord, p + q)) % 7) - 3) / 3 * .13
    return curve(AREAS[p]["at"], AREAS[q]["at"], bend)


# ---- Độ thoáng: 1 là lòng ô hoặc lối đi, 0 là đỉnh đá ----
warp = 46
wx, wy = X + warp * noise(300, 3), Y + warp * noise(300, 3)
openness = np.zeros((GY, GX)); lanes = np.zeros((GY, GX))
for a in AREAS.values():
    d = np.hypot(wx - a["at"][0], wy - a["at"][1])
    openness = np.maximum(openness, smooth(a["radius"] * 1.22, a["radius"] * .74, d))
done = set()
for a in AREAS.values():
    for other in a["links"]:
        if (other, a["id"]) in done: continue
        done.add((a["id"], other))
        pts = link_curve(a["id"], other)
        best = np.full((GY, GX), 1e9)
        for x, y in pts: best = np.minimum(best, np.hypot(wx - x, wy - y))
        narrow = "gap" in a["id"] or "gap" in other
        half = 62 if narrow else 88
        openness = np.maximum(openness, smooth(half * 1.75, half * .75, best) * .97)
        lanes = np.maximum(lanes, smooth(half * 1.3, 0, best))

floor = .10 * noise(420, 4) + .05 * noise(120, 3)
deep = {"whirl_pit": 1.5, "blind_hollow": .9, "abyss_door": 7.0, "deep_run": .7, "lower_run": .6, "open_sky": -.25, "sun_step": -.45, "rock_cleft": -.2}
for id_, depth in deep.items():
    a = AREAS[id_]; d = np.hypot(wx - a["at"][0], wy - a["at"][1])
    floor -= depth * smooth(a["radius"] * 1.25, a["radius"] * (.15 if id_ == "abyss_door" else .3), d)
rock = noise(520, 6, .55, True); lumps = noise(210, 5, .55)
ridge = 2.1 + 1.15 * rock + .55 * lumps
step = .34
terraced = (np.floor(ridge / step) + smooth(.62, 1, ridge / step - np.floor(ridge / step))) * step
ridge = .45 * ridge + .55 * terraced + .05 * noise(40, 3)
height = floor + (ridge - floor) * (1 - openness)**1.35
# Vành phẳng, tròn đều quanh Cửa Vực: nền của một công trình cũ
gate = AREAS["abyss_door"]; far = np.hypot(X - gate["at"][0], Y - gate["at"][1]) / gate["radius"]
height = height + (.12 - height) * smooth(.98, 1.03, far) * smooth(1.34, 1.26, far)
height = ndimage.gaussian_filter(height, .7)
np.savez_compressed(OUT / "height.npz", height=height.astype(np.float32), openness=openness.astype(np.float32))

import bpy
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def mesh_from(name, verts, faces, smooth_shade=True):
    m = bpy.data.meshes.new(name); m.from_pydata([tuple(v) for v in verts], [], faces); m.update()
    if smooth_shade: m.polygons.foreach_set("use_smooth", [True] * len(m.polygons))
    return m


def grid_mesh():
    m = bpy.data.meshes.new("floor")
    co = np.empty((GX * GY, 3), np.float32)
    co[:, 0] = X.ravel() / UNIT; co[:, 1] = -Y.ravel() / UNIT; co[:, 2] = height.ravel()
    i = np.arange((GX - 1) * (GY - 1)); r = i // (GX - 1); c = i % (GX - 1); v = r * GX + c
    quads = np.stack([v, v + GX, v + GX + 1, v + 1], 1).astype(np.int32)
    m.vertices.add(len(co)); m.vertices.foreach_set("co", co.ravel())
    m.loops.add(quads.size); m.loops.foreach_set("vertex_index", quads.ravel())
    m.polygons.add(len(quads)); m.polygons.foreach_set("loop_start", np.arange(0, quads.size, 4, dtype=np.int32))
    m.update(calc_edges=True); m.polygons.foreach_set("use_smooth", np.ones(len(quads), bool))
    moss = np.zeros((GY, GX))
    for id_, k in (("moss_shelf", 1.), ("slant", .5), ("gravel_flat", .35), ("before_gap", .4), ("sun_step", .6), ("rock_cleft", .45)):
        a = AREAS[id_]; d = np.hypot(X - a["at"][0], Y - a["at"][1]); moss = np.maximum(moss, k * smooth(a["radius"] * 1.5, a["radius"] * .3, d))
    layer = np.stack([openness, moss, lanes, np.ones_like(moss)], -1).astype(np.float32)
    attr = m.color_attributes.new("mask", "FLOAT_COLOR", "POINT"); attr.data.foreach_set("color", layer.reshape(-1, 4).ravel())
    return m


class Nodes:
    def __init__(self, name):
        self.mat = bpy.data.materials.new(name); self.mat.use_nodes = True
        self.t = self.mat.node_tree; self.t.nodes.clear()

    def add(self, kind, inputs=None, **props):
        n = self.t.nodes.new(kind)
        for k, v in props.items(): setattr(n, k, v)
        for k, v in (inputs or {}).items():
            if isinstance(v, bpy.types.NodeSocket): self.t.links.new(v, n.inputs[k])
            else: n.inputs[k].default_value = v
        return n

    def noise(self, scale, detail=6, rough=.6, dist=0.):
        pos = self.add("ShaderNodeNewGeometry").outputs["Position"]
        return self.add("ShaderNodeTexNoise", {"Vector": pos, "Scale": scale, "Detail": detail, "Roughness": rough, "Distortion": dist}).outputs["Fac"]

    def ramp(self, fac, stops):
        n = self.add("ShaderNodeValToRGB", {"Fac": fac}); e = n.color_ramp.elements
        while len(e) < len(stops): e.new(.5)
        for el, (p, c) in zip(e, stops): el.position = p; el.color = (*c, 1) if len(c) == 3 else c
        return n.outputs["Color"]

    def mix(self, fac, a, b):
        n = self.add("ShaderNodeMix", data_type="RGBA"); self.t.links.new(fac, n.inputs[0]) if isinstance(fac, bpy.types.NodeSocket) else setattr(n.inputs[0], "default_value", fac)
        for s, v in ((n.inputs[6], a), (n.inputs[7], b)):
            if isinstance(v, bpy.types.NodeSocket): self.t.links.new(v, s)
            else: s.default_value = (*v, 1)
        return n.outputs[2]

    def math(self, op, a, b=0.):
        n = self.add("ShaderNodeMath", operation=op)
        for s, v in zip(n.inputs, (a, b)):
            if isinstance(v, bpy.types.NodeSocket): self.t.links.new(v, s)
            else: s.default_value = v
        return n.outputs[0]

    def finish(self, color, rough=.8, bump=None, strength=.4, dist=.05, emit=None, power=0., sss=0.):
        p = self.add("ShaderNodeBsdfPrincipled", {"Roughness": rough})
        self.t.links.new(color, p.inputs["Base Color"]) if isinstance(color, bpy.types.NodeSocket) else setattr(p.inputs["Base Color"], "default_value", (*color, 1))
        if bump is not None:
            b = self.add("ShaderNodeBump", {"Height": bump, "Strength": strength, "Distance": dist}); self.t.links.new(b.outputs[0], p.inputs["Normal"])
        if emit: p.inputs["Emission Color"].default_value = (*emit, 1); p.inputs["Emission Strength"].default_value = power
        if sss: p.inputs["Subsurface Weight"].default_value = sss; p.inputs["Subsurface Radius"].default_value = (.08, .05, .03)
        o = self.add("ShaderNodeOutputMaterial"); self.t.links.new(p.outputs[0], o.inputs[0]); return self.mat


def floor_material():
    n = Nodes("floor")
    mask = n.add("ShaderNodeSeparateColor", {"Color": n.add("ShaderNodeAttribute", attribute_name="mask").outputs["Color"]})
    open_, moss = mask.outputs[0], mask.outputs[1]
    geo = n.add("ShaderNodeNewGeometry"); up = n.add("ShaderNodeSeparateXYZ", {"Vector": geo.outputs["Normal"]}).outputs["Z"]
    grain = n.noise(24, 4); big = n.noise(1.1, 5, .55)
    sand = n.mix(n.ramp(grain, [(.38, (0, 0, 0)), (.66, (1, 1, 1))]), (.21, .175, .13), (.44, .385, .30))
    sand = n.mix(n.ramp(n.noise(60, 2), [(.68, (0, 0, 0)), (.74, (1, 1, 1))]), sand, (.60, .57, .50))
    sand = n.mix(n.math("MULTIPLY", big, .55), sand, (.12, .105, .085))
    crack = n.add("ShaderNodeTexVoronoi", {"Vector": geo.outputs["Position"], "Scale": 2.6}, feature="DISTANCE_TO_EDGE").outputs["Distance"]
    stone = n.ramp(n.noise(3.4, 8, .68, .6), [(.25, (.020, .024, .028)), (.55, (.070, .078, .082)), (.80, (.165, .165, .155))])
    crust = n.ramp(n.noise(1.7, 6, .6, 1.2), [(.0, (.03, .05, .055)), (.46, (.05, .075, .075)), (.55, (.20, .075, .12)), (.63, (.27, .13, .055)), (.72, (.07, .16, .14)), (1., (.10, .20, .17))])
    stone = n.mix(n.ramp(n.noise(2.3, 7, .65), [(.46, (0, 0, 0)), (.60, (1, 1, 1))]), stone, crust)
    stone = n.mix(n.ramp(crack, [(.0, (1, 1, 1)), (.05, (0, 0, 0))]), stone, (.012, .014, .016))
    flat = n.math("MULTIPLY", n.ramp(up, [(.62, (0, 0, 0)), (.86, (1, 1, 1))]), n.ramp(n.math("ADD", open_, n.math("MULTIPLY", n.math("SUBTRACT", n.noise(4, 5), .5), .8)), [(.50, (0, 0, 0)), (.74, (1, 1, 1))]))
    color = n.mix(flat, stone, sand)
    green = n.ramp(n.noise(5.5, 7, .7), [(.40, (.035, .060, .022)), (.66, (.115, .165, .055))])
    color = n.mix(n.math("MULTIPLY", moss, n.ramp(n.noise(2.8, 6, .65), [(.40, (0, 0, 0)), (.58, (1, 1, 1))])), color, green)
    wave = n.add("ShaderNodeTexWave", {"Vector": geo.outputs["Position"], "Scale": 1.5, "Distortion": 7., "Detail": 3., "Detail Scale": 1.1}, wave_type="BANDS").outputs["Fac"]
    bump = n.math("ADD", n.math("MULTIPLY", wave, n.math("MULTIPLY", flat, .55)), n.math("ADD", n.math("MULTIPLY", n.noise(9, 9, .7), .8), n.math("MULTIPLY", grain, .22)))
    return n.finish(color, .86, bump, .75, .09)


def simple(name, a, b, scale=6., bump=.5, sss=0., emit=None, power=0., rough=.75):
    n = Nodes(name); return n.finish(n.mix(n.ramp(n.noise(scale, 6, .65), [(.36, (0, 0, 0)), (.66, (1, 1, 1))]), a, b), rough, n.noise(scale * 4, 5), bump, .04, emit, power, sss)


# ---- Vật mẫu, mỗi loại vài kiểu ----
def blob(radius, seed, rough=.35, sub=3, squash=.7):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=1); o = bpy.context.object; m = o.data
    v = np.empty(len(m.vertices) * 3, np.float32); m.vertices.foreach_get("co", v); v = v.reshape(-1, 3)
    r = np.random.default_rng(seed); k = r.normal(size=(7, 3)) * np.array([1.2, 1.9, 2.6, 3.4, 4.6, 6, 8])[:, None]; ph = r.uniform(0, 6.28, 7)
    d = sum(np.sin(v @ k[i] + ph[i]) / (1.4 + i * .8) for i in range(7))
    v = v * (1 + rough * d[:, None] * .5); v[:, 2] *= squash; v *= radius
    m.vertices.foreach_set("co", v.ravel().astype(np.float32)); m.update(); m.polygons.foreach_set("use_smooth", [True] * len(m.polygons))
    bpy.data.objects.remove(o); return m


def tube(points, radii, sides=8):
    verts, faces = [], []; pts = [np.array(p, float) for p in points]
    for i, p in enumerate(pts):
        t = pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]; t = t / (np.linalg.norm(t) + 1e-9)
        a = np.cross(t, [0, 0, 1]) if abs(t[2]) < .95 else np.cross(t, [1, 0, 0]); a /= np.linalg.norm(a) + 1e-9; b = np.cross(t, a)
        for k in range(sides):
            w = 2 * math.pi * k / sides; verts.append(p + radii[i] * (math.cos(w) * a + math.sin(w) * b))
    for i in range(len(pts) - 1):
        for k in range(sides):
            a, b = i * sides + k, i * sides + (k + 1) % sides; faces.append((a, b, b + sides, a + sides))
    faces.append(tuple(range((len(pts) - 1) * sides, len(pts) * sides))); return verts, faces


def join(parts):
    verts, faces = [], []
    for v, f in parts: base = len(verts); verts += list(v); faces += [tuple(i + base for i in q) for q in f]
    return verts, faces


def coral(seed):
    r = random.Random(seed); parts = []
    def grow(p, d, rad, level):
        pts, rs = [p], [rad]
        for i in range(4):
            d = d + np.array([r.gauss(0, .16), r.gauss(0, .16), r.gauss(.05, .07)]); d /= np.linalg.norm(d); p = p + d * (.075 + .03 * level); pts.append(p); rs.append(rad * (1 - .09 * (i + 1)))
        parts.append(tube(pts, rs, 7))
        if level > 0:
            for _ in range(r.choice([2, 2, 3])):
                nd = d + np.array([r.gauss(0, .75), r.gauss(0, .75), r.gauss(.1, .2)]); grow(p, nd / np.linalg.norm(nd), rad * .68, level - 1)
    for _ in range(r.choice([4, 5, 6])): grow(np.zeros(3), np.array([r.gauss(0, .55), r.gauss(0, .55), .8]), .078, 2)
    return mesh_from(f"coral{seed}", *join(parts))


def sponge(seed):
    r = random.Random(seed); parts = []
    for _ in range(r.randint(5, 9)):
        a, d = r.uniform(0, 6.28), r.uniform(.02, .26); h = r.uniform(.22, .55); w = r.uniform(.05, .10); lean = np.array([math.cos(a), math.sin(a), 0]) * r.uniform(.05, .3)
        base = np.array([math.cos(a) * d, math.sin(a) * d, -.05]); prof = [(0, .8), (.3, 1), (.7, 1.08), (1, 1.16), (1.0, .82), (.72, .66), (.5, .3)]
        pts = [base + lean * t * h * 2 + np.array([0, 0, h * t]) for t, _ in prof]; parts.append(tube(pts, [w * k for _, k in prof], 12))
    return mesh_from(f"sponge{seed}", *join(parts))


def grass(seed, tall=.75):
    r = random.Random(seed); verts, faces = [], []
    for _ in range(34):
        a, d = r.uniform(0, 6.28), abs(r.gauss(0, .2)); x, y = math.cos(a) * d, math.sin(a) * d; h = r.uniform(.45, 1) * tall; dirx, diry = math.cos(a + r.gauss(0, .9)), math.sin(a + r.gauss(0, .9)); w = r.uniform(.012, .024)
        for i in range(6):
            t = i / 5; bend = t * t * h * r.uniform(.75, .95) if i == 5 else t * t * h * .8; cx, cy = x + dirx * bend, y + diry * bend; k = w * (1 - t * .9)
            verts += [(cx - diry * k, cy + dirx * k, h * (t - .25 * t * t)), (cx + diry * k, cy - dirx * k, h * (t - .25 * t * t))]
            if i: b = len(verts); faces.append((b - 4, b - 3, b - 1, b - 2))
    return mesh_from(f"grass{seed}", verts, faces)


def anemone(seed):
    r = random.Random(seed); parts = [tube([(0, 0, -.05), (0, 0, .12)], [.13, .12], 14)]
    for i in range(46):
        a = r.uniform(0, 6.28); d = .03 + .09 * math.sqrt(r.random()); out = r.uniform(.12, .30); p = np.array([math.cos(a) * d, math.sin(a) * d, .11]); v = np.array([math.cos(a), math.sin(a), 0]); s = r.gauss(0, .5)
        pts = [p + v * out * t + np.array([-v[1], v[0], 0]) * s * out * t * t * .7 + np.array([0, 0, .13 * math.sin(t * 2.4)]) for t in (0, .3, .6, .85, 1)]; parts.append(tube(pts, [.017, .015, .013, .012, .014], 6))
    return mesh_from(f"anemone{seed}", *join(parts))


def plate(seed):
    r = random.Random(seed); parts = []
    for tier in range(r.choice([1, 2, 3])):
        verts, faces = [], []; rings, sides = 9, 56; cx, cy = r.gauss(0, .14), r.gauss(0, .14); size = r.uniform(.30, .46) * (1 - .18 * tier); ph = [r.uniform(0, 6.28) for _ in range(4)]
        for i in range(rings):
            for k in range(sides):
                a = 2 * math.pi * k / sides; edge_ = 1 + .10 * math.sin(3 * a + ph[0]) + .06 * math.sin(7 * a + ph[1]) + .03 * math.sin(17 * a + ph[2]); q = i / (rings - 1)
                verts.append((cx + math.cos(a) * size * q * edge_, cy + math.sin(a) * size * q * edge_, .16 + .15 * tier + .07 * q * q + .010 * math.sin(26 * a + ph[3]) * q))
        for i in range(rings - 1):
            for k in range(sides): a, b = i * sides + k, i * sides + (k + 1) % sides; faces.append((a, a + sides, b + sides, b))
        parts.append((verts, faces)); parts.append(tube([(cx, cy, -.1), (cx, cy, .17 + .15 * tier)], [.07, .05], 8))
    return mesh_from(f"plate{seed}", *join(parts))


def slab():
    """Khối của người dựng trạm: cạnh thẳng, góc vuông, thứ không có trong tự nhiên."""
    v = [(x, y, z) for z in (-.6, .5) for y in (-.5, .5) for x in (-.5, .5)]
    f = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    m = mesh_from("slab", v, f, False); return m


def urchin(seed):
    r = random.Random(seed); parts = [tube([(0, 0, -.02), (0, 0, .03), (0, 0, .06), (0, 0, .075)], [.05, .07, .05, .01], 10)]
    for i in range(90):
        z = r.uniform(.0, 1); a = r.uniform(0, 6.28); s = math.sqrt(1 - z * z); v = np.array([s * math.cos(a), s * math.sin(a), z]); parts.append(tube([v * .05 + np.array([0, 0, .03]), v * r.uniform(.16, .24) + np.array([0, 0, .03])], [.006, .0012], 4))
    return mesh_from(f"urchin{seed}", *join(parts))


M = {
    "rock": simple("rock", (.030, .034, .038), (.135, .135, .125), 5, .8),
    "coral_a": simple("coral_a", (0.270, 0.109, 0.128), (0.474, 0.263, 0.226), 9, .35, .25), "coral_b": simple("coral_b", (0.131, 0.174, 0.236), (0.289, 0.388, 0.425), 9, .35, .25),
    "coral_c": simple("coral_c", (0.313, 0.252, 0.140), (0.530, 0.462, 0.307), 9, .35, .25), "sponge_a": simple("sponge_a", (0.315, 0.178, 0.092), (0.521, 0.360, 0.186), 14, .6, .2),
    "sponge_b": simple("sponge_b", (0.169, 0.101, 0.212), (0.353, 0.242, 0.403), 14, .6, .2), "grass": simple("grass", (0.041, 0.065, 0.031), (0.147, 0.202, 0.094), 7, .15, .2),
    "anemone": simple("anemone", (0.390, 0.216, 0.254), (0.646, 0.498, 0.473), 12, .1, .5), "urchin": simple("urchin", (0.026, 0.019, 0.035), (0.084, 0.056, 0.096), 20, .1, rough=.35),
    "metal": simple("metal", (0.027, 0.031, 0.033), (0.091, 0.094, 0.091), 3, .35, rough=.45), "lamp": simple("lamp", (0.686, 0.438, 0.252), (0.772, 0.524, 0.338), 3, 0, 0, (0.741, 0.382, 0.184), 9.),
    "glow_a": simple("glow_a", (.1, .5, .5), (.2, .8, .8), 9, 0, 0, (.12, .85, .95), 7.), "glow_b": simple("glow_b", (.2, .5, .3), (.3, .8, .5), 9, 0, 0, (.25, .95, .55), 5.),
}
KIT = {
    "rock": [(blob(1, s, .55, 3, .72), "rock") for s in range(8)], "coral": [(coral(s), ["coral_a", "coral_b", "coral_c"][s % 3]) for s in range(9)],
    "sponge": [(sponge(s), ["sponge_a", "sponge_b"][s % 2]) for s in range(6)], "grass": [(grass(s), "grass") for s in range(6)],
    "anemone": [(anemone(s), "anemone") for s in range(4)], "urchin": [(urchin(s), "urchin") for s in range(3)],
    "plate": [(plate(s), ["coral_a", "coral_b", "coral_c", "sponge_b"][s % 4]) for s in range(8)], "slab": [(slab(), "metal")], "lamp": [(blob(1, 62, .02, 2, 1), "lamp")],
    "brain": [(blob(1, 40 + s, .22, 4, .62), ["coral_c", "coral_b"][s % 2]) for s in range(4)], "glow": [(blob(1, 60, .1, 2, 1), "glow_a"), (blob(1, 61, .1, 2, 1), "glow_b")],
}
for kind in KIT.values():
    for i, (m, mat) in enumerate(kind): m.materials.clear(); m.materials.append(M[mat])
layer = scene.collection


def put(kind, x, y, scale, sink=.12, tilt=.25, lift=0.):
    gx, gy = min(int(x / W * (GX - 1)), GX - 1), min(int(y / H * (GY - 1)), GY - 1); mesh, _ = random.choice(KIT[kind])
    o = bpy.data.objects.new(kind, mesh); o.location = (x / UNIT, -y / UNIT, height[gy, gx] - sink * scale + lift)
    o.rotation_euler = (random.gauss(0, tilt), random.gauss(0, tilt), random.uniform(0, 6.28)); o.scale = (scale * random.uniform(.85, 1.15), scale * random.uniform(.85, 1.15), scale); layer.objects.link(o)


def scatter(kind, count, weight, low, high, clump=0, **more):
    p = np.clip(weight, 0, None).ravel(); p = p / p.sum(); picks = rng.choice(p.size, count, p=p)
    for i in picks:
        x, y = X.ravel()[i], Y.ravel()[i]
        for _ in range(1 + (random.randint(0, clump) if clump else 0)):
            put(kind, float(np.clip(x + random.gauss(0, 34 if clump else 3), 0, W - 1)), float(np.clip(y + random.gauss(0, 34 if clump else 3), 0, H - 1)), random.uniform(low, high) * random.uniform(.7, 1.1), **more)


def near(id_, reach=1.3):
    a = AREAS[id_]; return smooth(a["radius"] * reach, a["radius"] * .5, np.hypot(X - a["at"][0], Y - a["at"][1]))


edge = smooth(.18, .45, openness) * smooth(.88, .6, openness); top = smooth(.25, .05, openness); clear = 1 - smooth(.55, .8, lanes) * .9
gy, gx = np.gradient(height); steep = np.hypot(gx, gy) / (W / GX / UNIT); calm = smooth(1.6, .5, steep)
patch = smooth(-.1, .5, noise(380, 3)); patch2 = smooth(-.1, .5, noise(330, 3)); abyss = 1 - near("abyss_door", 1.5)
scatter("rock", 620, edge * clear * abyss, .10, .42, 2, sink=.3)
scatter("rock", 420, openness * clear * abyss * .6 + edge * .2, .03, .10, 3, sink=.2)
scatter("rock", 130, top, .35, .95, 0, sink=.45)
scatter("coral", 120, (top * calm * patch + edge * calm * .45 * patch) * abyss, .55, 1.15, 1)
scatter("plate", 150, (top * calm * smooth(-.05, .5, noise(300, 3)) + edge * calm * .3) * abyss, .5, 1.5, 1, sink=.05, tilt=.12)
scatter("brain", 90, (top * calm + edge * calm * .5) * patch2 * abyss, .16, .46, 1, sink=.25)
scatter("sponge", 170, (edge + top * .6) * calm * patch2 * abyss + near("warm_pool", 1.5) * edge * 1.5, .7, 1.5, 1)
scatter("anemone", 120, (edge * 1.2 + top * .4) * calm * patch * abyss, .6, 1.3, 1)
scatter("urchin", 42, edge * calm * abyss, .7, 1.2, 1, sink=.02)
scatter("grass", 620, near("moss_shelf", 1.5) * calm * (1.4 - lanes) + near("sun_step", 1.4) * calm * .5 + near("gravel_flat", 1.5) * edge * .8 + near("before_gap", 1.5) * edge * .6 + near("slant", 1.5) * edge * .5, .7, 1.5, 2, sink=.05, tilt=.12)
scatter("glow", 210, (top * .35 + edge * .8) * smooth(.1, .8, noise(260, 3)), .009, .021, 5, sink=-.6)

# Vành tròn quanh Cửa Vực: hai mươi tám khối cách đều nhau, hai khối còn sáng đèn.
ring = gate["radius"] * 1.15
for k in range(28):
    if k in (5, 6, 17): continue
    a = 2 * math.pi * k / 28; x, y = gate["at"][0] + math.cos(a) * ring, gate["at"][1] + math.sin(a) * ring
    if not (0 < x < W and 0 < y < H): continue
    o = bpy.data.objects.new("slab", KIT["slab"][0][0]); o.location = (x / UNIT, -y / UNIT, -.02 + random.gauss(0, .05)); o.rotation_euler = (random.gauss(0, .05), random.gauss(0, .05), -a + random.gauss(0, .03)); o.scale = (.50, .46, .80); layer.objects.link(o)
    if k in (10, 22):
        o = bpy.data.objects.new("lamp", KIT["lamp"][0][0]); o.location = (x / UNIT, -y / UNIT, .46); o.scale = (.05, .05, .05); layer.objects.link(o)

obj = bpy.data.objects.new("floor", grid_mesh()); obj.data.materials.append(floor_material()); layer.objects.link(obj)


def light(kind, name, loc, rot, energy, color, **more):
    d = bpy.data.lights.new(name, kind); d.energy = energy; d.color = color
    for k, v in more.items(): setattr(d, k, v)
    o = bpy.data.objects.new(name, d); o.location = loc; o.rotation_euler = rot; layer.objects.link(o)


at = lambda id_, z: (AREAS[id_]["at"][0] / UNIT, -AREAS[id_]["at"][1] / UNIT, z)
light("SUN", "moon", (0, 0, 20), (math.radians(50), 0, math.radians(38)), 2.2, (.46, .74, 1.), angle=math.radians(4))
light("SUN", "fill", (0, 0, 20), (math.radians(35), 0, math.radians(215)), .28, (.30, .55, .85), angle=math.radians(60))
light("SPOT", "sky", at("open_sky", 17), (0, 0, 0), 5200, (.72, .93, 1.), spot_size=math.radians(26), spot_blend=.9, shadow_soft_size=1.4)
light("SPOT", "step", at("sun_step", 15), (0, 0, 0), 1700, (.78, .95, .95), spot_size=math.radians(20), spot_blend=1., shadow_soft_size=1.2)
light("SPOT", "nest", at("rock_cleft", 13), (0, 0, 0), 1500, (1., .80, .55), spot_size=math.radians(27), spot_blend=1., shadow_soft_size=1.)
light("SPOT", "start", at("warm_pool", 13), (0, 0, 0), 900, (1., .84, .62), spot_size=math.radians(28), spot_blend=1., shadow_soft_size=1.)
world = bpy.data.worlds.new("sea"); scene.world = world; world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (.045, .115, .17, 1); world.node_tree.nodes["Background"].inputs[1].default_value = .55

cam = bpy.data.cameras.new("top"); cam.type = "ORTHO"; cam.ortho_scale = W / UNIT; cam.clip_end = 60
co = bpy.data.objects.new("top", cam); co.location = (W / 2 / UNIT, -H / 2 / UNIT, 30); layer.objects.link(co); scene.camera = co
scene.render.engine = "CYCLES"; c = scene.cycles; c.device = "CPU"; c.samples = args.samples; c.use_denoising = True; c.max_bounces = 4; c.diffuse_bounces = 2; c.use_adaptive_sampling = True; c.adaptive_threshold = .03
scene.render.resolution_x = round(W * args.scale); scene.render.resolution_y = round(H * args.scale); scene.render.threads_mode = "AUTO"
view = scene.view_layers[0]; view.use_pass_z = True; view.use_pass_normal = True; view.use_pass_diffuse_color = True; view.use_pass_emit = True
scene.view_settings.view_transform = "Standard"
scene.render.image_settings.media_type = "MULTI_LAYER_IMAGE" if hasattr(scene.render.image_settings, "media_type") else None
scene.render.image_settings.file_format = "OPEN_EXR_MULTILAYER"; scene.render.image_settings.color_depth = "16"
# Khử nhiễu cả ảnh 4K một lúc tốn hơn 7 GB RAM, nên làm từng mảnh, chừa mép chồng lên nhau 40 điểm ảnh
RX, RY, N = scene.render.resolution_x, scene.render.resolution_y, args.tiles
scene.render.use_border = N > 1; scene.render.use_crop_to_border = N > 1
for j in range(N):
    for i in range(N):
        file = OUT / f"sea_floor_{i}_{j}.exr"
        if file.exists(): continue
        x0, x1 = max(0, RX * i // N - 40), min(RX, RX * (i + 1) // N + 40); y0, y1 = max(0, RY * j // N - 40), min(RY, RY * (j + 1) // N + 40)
        scene.render.border_min_x, scene.render.border_max_x = x0 / RX, x1 / RX
        scene.render.border_min_y, scene.render.border_max_y = 1 - y1 / RY, 1 - y0 / RY
        scene.render.filepath = str(file); bpy.ops.render.render(write_still=True); print("xong mảnh", i, j, flush=True)
(OUT / "tiles.json").write_text(json.dumps({"size": [RX, RY], "tiles": N, "overlap": 40}))
print("Đã render", RX, "x", RY, "vật", len(layer.objects), flush=True)
