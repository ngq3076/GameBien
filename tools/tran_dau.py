"""Luật trận đánh viết thành code, bản gốc để so với code trong game.

Chạy:  python tools/tran_dau.py         so từng con số trong sổ thiết kế với số vừa chạy
       python tools/tran_dau.py phai    in bảng chín phái đấu nhau ở ba bậc
       python tools/tran_dau.py quai    in Sức và màu của quái hai vùng đầu so với đàn
       python tools/tran_dau.py mau     ghi lại 1.000 trận mẫu để test trong game đánh lại từng trận
Chỉ cần Python, không cần cài thêm gì. Tên trong code theo docs/tu-dien.md.
"""
import json
import math
import random
import sys
from dataclasses import dataclass
from pathlib import Path

# Bậc 1: chỉ có thân, chưa thành phái.
BODY = {
    "crawler": dict(health=16, attack=5, armor=2, speed=3, reason=12, guile=14, luck=10),
    "dome": dict(health=20, attack=4, armor=4, speed=2, reason=14, guile=8, luck=10),
    "glider": dict(health=13, attack=5, armor=1, speed=5, reason=12, guile=12, luck=10),
}
# Bậc 2: chín phái. (thân, cách sống, Máu, Công, Giáp, Tốc, Lý trí, Biến ảo, Cơ duyên)
LINEAGE = {
    "sand_maw": ("crawler", "fang", 27, 9, 2, 3, 12, 14, 10),
    "bone_root": ("crawler", "moss", 34, 7, 3, 3, 10, 14, 10),
    "cave_wright": ("crawler", "claw", 25, 8, 8, 2, 12, 12, 10),
    "venom_bloom": ("dome", "fang", 25, 7, 4, 2, 14, 8, 12),
    "coral": ("dome", "moss", 38, 6, 5, 2, 14, 8, 10),
    "stone_shell": ("dome", "claw", 28, 6, 12, 1, 14, 6, 10),
    "lance_fin": ("glider", "fang", 24, 10, 2, 6, 12, 12, 10),
    "silk_fin": ("glider", "moss", 26, 7, 3, 5, 12, 18, 10),
    "nautilus": ("glider", "claw", 24, 8, 5, 4, 14, 12, 10),
}
NAMES = dict(zip(LINEAGE, ("Hàm Cát", "Rễ Xương", "Thợ Hang", "Hoa Nọc", "San Hô", "Mai Đá", "Mũi Lao", "Vây Lụa", "Anh Vũ")))
CELL = dict(health=6, attack=2, armor=0, speed=2, reason=6, guile=6, luck=10)  # bậc 0
# Quái và trùm của Vùng 1, Vùng 2. (số con một nhóm, Máu, Công, Giáp, Tốc, Lý trí, Biến ảo)
CREATURE = {
    "drifter": (1, 2, 1, 0, 2, 4, 4),
    "leech_pack": (6, 5, 2, 0, 3, 8, 10),
    "sand_lurker": (1, 60, 14, 3, 1, 12, 14),
    "leaf_fish": (4, 4, 1, 0, 6, 6, 14),
    "kelp_spine": (6, 14, 4, 3, 2, 10, 8),
    "strangler": (1, 110, 22, 4, 1, 12, 16),
    "swallower": (1, 90, 24, 5, 3, 12, 8),
    "scythe": (1, 500, 140, 5, 6, 12, 16),
}
CREATURE_NAMES = dict(zip(CREATURE, ("Hạt Trôi", "Bầy Mút", "Kẻ Rình Cát", "Cá Lá", "Gai Tảo", "Dây Thắt", "Kẻ Nuốt", "Lưỡi Hái")))
CREATURE_MOVE = {  # đòn riêng
    "sand_lurker": dict(ambush=True), "strangler": dict(ambush=True), "kelp_spine": dict(venom=0.015),
    "swallower": dict(swallow=2), "scythe": dict(pounce=True),
}
LONE = 1.6  # kẻ đi một mình đánh đủ sức tới lúc chết, nên Sức nhân thêm chừng này
TIER_UP = {3: 1.40, 4: 1.35}  # nhân dồn vào Máu, Công, Giáp khi lên bậc
HOME = {"open_water": "glider", "stream": "glider", "reef": "dome", "cave": "crawler", "sand": "crawler", "kelp": None}
FIT = 0.10  # hợp +10%, kỵ -10% vào Máu và Công: nhà, mùa, kỷ mỗi thứ tính một lần rồi cộng lại
BRANCH_EDGE = 1.15  # Càng khắc Nanh, Nanh khắc Rêu, Rêu khắc Càng
BODY_EDGE = 1.10  # Trườn khắc Lướt, Lướt khắc Vòm, Vòm khắc Trườn
ASPECT_EDGE = 1.20  # sáu hệ khắc nhau một vòng, hệ đứng trước khắc hệ đứng sau
BRANCH_RING = ("claw", "fang", "moss")
BODY_RING = ("crawler", "glider", "dome")
ASPECT_RING = ("storm", "metal", "magma", "night", "echo", "titan")

GRAB, GRAB_FADE = 1.6, 0.8  # Hàm Cát: nhịp 1 lôi hàng giữa, từ nhịp 4 hụt hơi
FEED, FEED_CAP = 0.25, 0.10  # Rễ Xương: hồi một phần tư Máu của xác, mỗi nhịp tối đa 10%
TRENCH = 0.70  # Thợ Hang: nhịp 1 cả đội nhận ít hơn 30%
VENOM = 0.04  # Hoa Nọc: mỗi tầng nọc rút 4% Máu còn lại, tối đa 3 tầng
REGROW = 0.05  # San Hô: mỗi nhịp tự hồi 5%
CLOSE_SHELL = 0.70  # Mai Đá: Khí thế dưới 50 thì nhận ít hơn 30%
PIERCE, PIERCE_REST = 1.45, 1  # Mũi Lao: vòng sườn mạnh hơn, nghỉ 1 nhịp
SOOTHE, NERVE = 0.92, 0.80  # Vây Lụa: nhận ít hơn 8%, Khí thế cả đội tụt chậm 20%
SPIN = 0.90  # Anh Vũ: nhận ít hơn 10%, đội có nó không bị vòng sườn
TEND = 0.06  # nhánh Rêu đứng sau: hồi cho hàng trước bằng 6% Máu của mình

FIGHTERS = {"open_water": 120, "stream": 120, "sand": 120, "reef": 60, "kelp": 60, "cave": 20}  # số con đánh cùng lúc
CURRENT = 0.18  # nước thuận hay ngược đổi sát thương chừng này
FORTUNE = 0.38  # Vận: sát thương mỗi nhịp từ 0,62 tới 1,38
MORALE_LOSS = 290  # mất hết quân thì tụt chừng này Khí thế, trước khi trừ Lý trí
FLANK, FLANK_REST = 1.30, 2
FLOOR = 0.25  # giảm sát thương cộng dồn kiểu gì thì một đòn vẫn còn ít nhất chừng này
PRESS = {1: (1.25, 1.00), 0: (1.12, 1.12), -1: (1.00, 1.30)}  # Dồn: (gây, nhận) theo nước thuận, đứng, ngược
HOLD = {1: (0.70, 0.90), 0: (0.80, 0.80), -1: (0.85, 0.60)}  # Giữ


def species(lineage, tier=2, sense=None, aspect=None, fit=0, **extra):
    """Chỉ số một con. fit là số lần hợp trừ số lần kỵ. extra cộng hoặc nhân thêm, dùng cho cơ quan và thử nghiệm."""
    body, branch, *numbers = LINEAGE[lineage]
    s = dict(zip(("health", "attack", "armor", "speed", "reason", "guile", "luck"), numbers))
    for t in range(3, tier + 1):
        for k in ("health", "attack", "armor"):
            s[k] *= TIER_UP[t]
    if sense == "sight":
        s["reason"] += 12
    elif sense == "hearing":
        s["guile"] += 13
    elif sense == "touch":
        s["luck"] += 10
        s["reason"] += 4
    if aspect == "storm":
        s["attack"] *= 1.30
    elif aspect == "night":
        s["reason"] += 10
    elif aspect == "magma":
        s["armor"] += 8
    elif aspect == "echo":
        s["guile"] += 14
    elif aspect == "titan":
        s["health"] *= 1.60
        s["speed"] -= 1
    s["health"] *= 1 + FIT * fit
    s["attack"] *= 1 + FIT * fit
    effects = dict(thorns=0.0, venom=0.0, dodge=0.0, corrode=5.0 if aspect == "metal" else 0.0, revive=0.0)
    for k, v in extra.items():
        if k in effects:
            effects[k] = v
        elif k in ("health", "attack"):
            s[k] *= v
        else:
            s[k] += v
    return dict(s, **effects, lineage=lineage, body=body, branch=branch, sense=sense, aspect=aspect)


def plain(stats, body=None, **move):
    """Con chưa thành phái: vi khuẩn, bậc 1 và quái."""
    return dict(stats, **{**dict(thorns=0.0, venom=0.0, dodge=0.0, corrode=0.0, revive=0.0), **move}, lineage=None, body=body, branch=None, sense=None, aspect=None)


def creature(name):
    count, *numbers = CREATURE[name]
    return plain(dict(zip(("health", "attack", "armor", "speed", "reason", "guile"), numbers), luck=10), **CREATURE_MOVE.get(name, {})), count


def power(side, lone=False):
    """Sức hiện trên bản đồ: số con × căn của Công × Máu, tính cả đánh trúng, chí mạng và Giáp."""
    total = 0.0
    for s, n in side:
        attack = s["attack"] * (0.75 + 0.01 * (s["reason"] - 10)) * (1 + 0.75 * crit_chance(s))
        health = s["health"] * (20 + s["armor"]) / 20 * (1 + 0.01 * (s["guile"] - 10))
        total += n * math.sqrt(attack * health)
    return total * (LONE if lone else 1)


@dataclass
class Row:
    """Một hàng quân. pool là tổng Máu còn lại của cả hàng."""
    s: dict
    n: int
    pool: float = 0.0
    stacks: int = 0
    revived: bool = False

    def __post_init__(self):
        self.pool = self.n * self.s["health"]

    def alive(self):
        return max(0, math.ceil(self.pool / self.s["health"] - 1e-9))

    def heal(self, amount):
        self.pool = min(self.n * self.s["health"], self.pool + amount)


def after(ring, x):
    return ring[(ring.index(x) + 1) % len(ring)]


def edge(a, d):
    e = 1.0
    if a["branch"] and after(BRANCH_RING, a["branch"]) == d["branch"]:
        e *= BRANCH_EDGE
    if a["body"] and after(BODY_RING, a["body"]) == d["body"]:
        e *= BODY_EDGE
    if a["aspect"] and d["aspect"] and after(ASPECT_RING, a["aspect"]) == d["aspect"]:
        e *= ASPECT_EDGE
    return e


def hit_chance(a, d, beat=9):
    dodge = d["dodge"] if beat == 1 else 0
    return min(0.97, max(0.35, 0.75 + 0.01 * (a["reason"] - d["guile"] - dodge)))


def crit_chance(a):
    return min(0.35, 0.05 + 0.003 * a["luck"])


def fortune(luck, rng):
    return 1 - FORTUNE + 2 * FORTUNE * rng.random() ** (10 / max(3, luck))


def damage(a, d, n, beat=9):
    return n * a["attack"] * hit_chance(a, d, beat) * (1 + 0.75 * crit_chance(a)) * 20 / (20 + d["armor"]) * edge(a, d)


def strike(rows, target, middle, fighters, beat):
    """Trả về (sát thương vào hàng đang bị đánh, sát thương Hàm Cát lôi hàng giữa).
    Hàng thứ ba chỉ đánh được 60%, trừ giác quan Âm và phái Hoa Nọc."""
    room, total, grabbed = fighters, 0.0, 0.0
    for i, r in enumerate(rows):
        n = min(r.alive(), room)
        room -= n
        k = 1 if i < 2 or r.s["sense"] == "hearing" or r.s["lineage"] == "venom_bloom" else 0.6
        if r.s["lineage"] == "sand_maw" and beat == 1 and middle:
            grabbed += damage(r.s, middle.s, n, beat) * k * GRAB
            continue
        if r.s["lineage"] == "sand_maw":
            k *= GRAB if beat == 1 and target.s["body"] != "dome" else GRAB_FADE if beat >= 4 else 1
        total += damage(r.s, target.s, n, beat) * k
    return total, grabbed


def soften(row, morale):
    """Phần sát thương hàng này thật sự nhận, theo bản năng của phái."""
    k = 1.0
    if row.s["lineage"] == "stone_shell" and morale < 50:
        k *= CLOSE_SHELL
    if row.s["lineage"] == "nautilus":
        k *= SPIN
    if row.s["lineage"] == "silk_fin":
        k *= SOOTHE
    return k


def settle(rows, target, hurt):
    """Trừ Máu. Hàng vỡ thì phần dư dồn sang hàng kế, rồi Rêu đứng sau hồi Máu cho hàng trước."""
    rows[target].pool -= hurt
    for i, r in enumerate(rows):
        if r.pool < 0:
            j = i + 1 if i + 1 < len(rows) else i - 1
            if 0 <= j < len(rows):
                rows[j].pool += r.pool
            r.pool = 0
        if i and r.s["branch"] == "moss" and r.alive() and rows[0].alive():
            rows[0].heal(TEND * r.alive() * r.s["health"])


def battle(mine, foe, rng, terrain="kelp", aura=1.0, guard=1.0, order=None, flank=True, watch=True):
    """guard < 1 là sát thương nhận khi giữ đất nhà. order(nhịp, nước) trả về (gây, nhận).
    flank: bên nhanh hơn tự vòng sườn, đánh hàng cuối của địch.
    watch: có người gác hoặc giác quan Âm. Không có thì gặp kẻ phục kích là nhịp đầu không đánh trả được."""
    sides = (mine, foe)
    n = [sum(r.n for r in side) for side in sides]
    mean = lambda side, k: sum(r.s[k] * r.n for r in sides[side]) / n[side]
    has = lambda side, name: any(r.s["lineage"] == name for r in sides[side])
    speed = [mean(0, "speed"), mean(1, "speed")]
    calm = [1 - (1 - NERVE) * min(1, 1.5 * sum(r.n for r in side if r.s["lineage"] == "silk_fin") / n[i]) for i, side in enumerate(sides)]
    trench = [TRENCH if has(i, "cave_wright") else 1 for i in (0, 1)]
    morale, rest = [100.0, 100.0], [0, 0]
    swing = rng.gauss(0, 0.065)  # thế trận, tung một lần cho cả trận
    up = (aura * (1 + swing), 1 - swing)
    surprised = not watch and any(r.s.get("ambush") for r in foe)
    swallowed = beat = 0
    for beat in range(1, 11):
        live = [[r for r in side if r.alive()] for side in sides]
        if not live[0] or not live[1]:
            break
        water = rng.choice((-1, 0, 1))
        deal, take = order(beat, water) if order else (1, 1)
        plan = []
        for i in (0, 1):
            j = 1 - i
            target, push = 0, 1.0
            if flank and speed[i] > speed[j] + 0.5 and rest[i] <= 0 and not has(j, "nautilus"):
                quick = has(i, "lance_fin")
                target, push = len(live[j]) - 1, PIERCE if quick else FLANK
                rest[i] = (PIERCE_REST if quick else FLANK_REST) + 1
            rest[i] -= 1
            if beat == 1 and any(r.s.get("pounce") for r in live[i]):
                target = len(live[j]) - 1
            middle = live[j][1] if len(live[j]) > 1 and live[j][1].s["body"] != "dome" else None
            straight, grabbed = strike(live[i], live[j][target], middle, FIGHTERS[terrain], beat)
            k = up[i] / up[j] * fortune(mean(i, "luck"), rng) * (1 + CURRENT * (water if i == 0 else -water)) * push
            k *= (0 if surprised and beat == 1 else deal) if i == 0 else 1
            shield = (take * guard if i == 1 else 1) * (trench[j] if beat == 1 else 1)
            felt = lambda row: max(FLOOR, shield * soften(row, morale[j]))
            plan.append((target, straight * k * felt(live[j][target]), grabbed * k * (felt(middle) if middle else 1), middle))
        before = [sum(r.alive() for r in rows) for rows in live]
        back = [0.0, 0.0]
        for i in (0, 1):  # nọc, phản đòn, bào giáp
            j = 1 - i
            target, straight, grabbed, middle = plan[i]
            hit = live[j][target]
            poison = VENOM * min(1, 1.5 * sum(r.alive() for r in live[i] if r.s["lineage"] == "venom_bloom") / before[i])
            poison += max(r.s["venom"] for r in live[i])
            if poison:
                hit.stacks = min(3, hit.stacks + 1)
                straight += hit.pool * poison * hit.stacks
            back[j] = straight * hit.s["thorns"]
            plan[i] = (target, straight, grabbed, middle)
            corrode = max(r.s["corrode"] for r in live[i])
            if corrode:
                hit.s = dict(hit.s, armor=max(0, hit.s["armor"] - corrode))
        for i in (0, 1):
            j = 1 - i
            target, straight, grabbed, middle = plan[i]
            if middle and grabbed:
                taken = min(grabbed, middle.pool)
                middle.pool -= taken
                straight += grabbed - taken
            settle(live[j], target, straight + back[i])
        gulp = max(r.s.get("swallow", 0) if r.alive() else 0 for r in live[1])
        front = next((r for r in live[0] if r.alive()), None)
        if gulp and beat % 2 == 0 and front:  # Kẻ Nuốt: cứ 2 nhịp nuốt sống vài con hàng trước
            gulp = min(gulp, front.alive())
            front.pool = max(0, front.pool - gulp * front.s["health"])
            swallowed += gulp
        after_beat = [sum(r.alive() for r in rows) for rows in live]
        dead = [max(0, before[i] - after_beat[i]) for i in (0, 1)]
        corpses = sum(dead[i] * sides[i][0].s["health"] for i in (0, 1))
        for i in (0, 1):
            for r in live[i]:
                if not r.alive():
                    continue
                if r.s["lineage"] == "bone_root":
                    r.heal(min(FEED_CAP * r.alive() * r.s["health"], FEED * corpses))
                elif r.s["lineage"] == "coral":
                    r.heal(REGROW * r.alive() * r.s["health"])
                if r.s["revive"] and not r.revived and r.alive() < r.n / 2:
                    r.heal(r.s["revive"] * r.n * r.s["health"])
                    r.revived = True
            morale[i] -= MORALE_LOSS * dead[i] / n[i] * (1 - mean(i, "reason") / 100) * calm[i] * (guard if i == 0 else 1)
        if morale[0] <= 0 or morale[1] <= 0:
            break
    lost = [1 - sum(r.alive() for r in sides[i]) / n[i] for i in (0, 1)]
    if swallowed and lost[1] == 1:  # hạ được thì chúng thoát ra
        lost[0] -= swallowed / n[0]
    won = morale[0] - 60 * lost[0] > morale[1] - 60 * lost[1]
    loser = 1 if won else 0
    if not has(loser, "nautilus"):  # có Anh Vũ thì rút lui không bị truy đuổi
        lost[loser] = min(1, lost[loser] + 0.12)
    return won, lost[0], lost[1], beat


def trial(mine, foe, runs=2000, seed=7, **k):
    """mine, foe là danh sách (chỉ số, số con) xếp từ hàng trước ra sau. Trả về (thắng, mình mất, địch mất) tính bằng %."""
    rng = random.Random(seed)
    won = lost_mine = lost_foe = 0.0
    for _ in range(runs):
        r = battle([Row(dict(s), n) for s, n in mine], [Row(dict(s), n) for s, n in foe], rng, **k)
        won += r[0]
        lost_mine += r[1]
        lost_foe += r[2]
    return [100 * x / runs for x in (won, lost_mine, lost_foe)]


def mirror(ratio=1.0, runs=600, mine=None, tier=2, **k):
    """Trung bình của chín phái, phái nào gặp đúng phái đó. ratio là quân mình so với 40 con của địch."""
    rows = [trial([(species(x, tier, **(mine or {})), round(40 * ratio))], [(species(x, tier), 40)], runs, **k) for x in LINEAGE]
    return [sum(c) / 9 for c in zip(*rows)]


PLACES = {"open_water": 2, "reef": 2, "kelp": 2, "sand": 1, "cave": 1}  # cát và hang cùng là nhà của Trườn nên mỗi chỗ tính một nửa


def meeting(x, y, tier=3, runs=400, places=PLACES):
    """40 con phái x gặp 40 con phái y, trung bình các địa hình, có tính sân nhà."""
    total = 0
    for i, (t, weight) in enumerate(places.items()):
        fit = lambda z: 0 if HOME[t] is None else 1 if LINEAGE[z][0] == HOME[t] else -1
        total += weight * trial([(species(x, tier, fit=fit(x)), 40)], [(species(y, tier, fit=fit(y)), 40)], runs, 11 + i, terrain=t)[0]
    return total / sum(places.values())


read_right = lambda beat, water: PRESS[1] if water > 0 else HOLD[-1] if water < 0 else (1, 1)
read_wrong = lambda beat, water: HOLD[1] if water > 0 else PRESS[-1] if water < 0 else (1, 1)
one_skill = lambda beat, water: (1.5, 1) if beat == 2 else (1, 1)
army = lambda *names, tier=3: [(species(x, tier), n) for x, n in zip(names, (14, 14, 12))]


def report():
    """Mỗi dòng: tên, các số trong sổ thiết kế, các số vừa chạy."""
    rows = []
    for share, want in ((0.5, (0, 68, 12)), (0.8, (12, 55, 29)), (1, (50, 44, 44)), (1.25, (88, 29, 56)), (1.5, (98, 20, 61)), (2, (100, 15, 63))):
        rows.append((f"Quân bằng {share:.0%} địch", want, mirror(share)))
    for name, order, want in (("Đọc đúng dòng nước", read_right, 72), ("Kỹ năng thủ lĩnh một lần", one_skill, 64), ("Không ra lệnh gì", None, 50), ("Đọc sai dòng nước", read_wrong, 30)):
        rows.append((name, (want,), mirror(order=order)))
    rows.append(("36 con đọc đúng, gặp 40 con", (51,), mirror(0.9, order=read_right)))
    wall, silk, wait = army("stone_shell", "lance_fin", "silk_fin"), army("silk_fin", "lance_fin", "silk_fin"), army("cave_wright", "sand_maw", "nautilus")
    for name, a, b, want in (("Tường và lao gặp Kẻ chờ", wall, wait, 70), ("Kẻ chờ gặp Dòng lụa", wait, silk, 71), ("Dòng lụa gặp Tường và lao", silk, wall, 74)):
        rows.append((name, (want,), trial(a, b)))
    for gap, want in ((1, 70), (2, 85), (3, 94)):
        rows.append((f"Hợp hơn địch {gap} bậc", (want,), nine(lambda x: ([(species(x, fit=gap / 2), 40)], [(species(x, fit=-gap / 2), 40)]))))
    for level, guard, want in ((0, 1, 2), (1, 0.9, 7), (2, 0.8, 23), (3, 0.65, 66)):
        rows.append((f"40 con giữ hang cấp {level}, gặp 80 con", (want,), nine(lambda x: ([(species(x), 40)], [(species(x), 80)]), terrain="cave", guard=guard)))
    rows.append(("Kém 8 Lý trí", (32,), mirror(mine=dict(reason=-8))))
    rows.append(("Hào quang 10%", (69,), mirror(aura=1.10)))
    for a, want in zip(ASPECT_RING, (78, 59, 76, 71, 54, 73)):
        rows.append((f"Hệ {a} gặp {after(ASPECT_RING, a)}", (want,), nine(lambda x: ([(species(x, 3, aspect=a), 40)], [(species(x, 3, aspect=after(ASPECT_RING, a)), 40)]))))
    for name, tier, count, group, watch, want in (
        ("drifter", 0, 1, 1, True, 100), ("drifter", 0, 1, 2, True, 99), ("drifter", 0, 1, 3, True, 51),
        ("leech_pack", 0, 8, None, True, 80), ("sand_lurker", 1, 5, None, True, 58), ("sand_lurker", 1, 5, None, False, 28),
        ("kelp_spine", 1, 5, None, True, 46), ("strangler", 1, 10, None, True, 74), ("strangler", 1, 10, None, False, 40),
        ("swallower", 1, 10, None, True, 31), ("swallower", 1, 15, None, True, 98), ("scythe", 2, 30, None, True, 50), ("scythe", 2, 40, None, True, 95),
    ):
        label = f"{count} con bậc {tier} gặp {f'{group} ' if group else ''}{CREATURE_NAMES[name]}{'' if watch else ', không có gác'}"
        rows.append((label, (want,), against(name, tier, count, group, watch=watch)[1:2]))
    return rows


def herd(tier, count):
    """Các đàn cùng số con ở một bậc: vi khuẩn, ba thân, hoặc chín phái."""
    if tier == 0:
        return [[(plain(CELL), count)]]
    if tier == 1:
        return [[(plain(BODY[b], b), count)] for b in BODY]
    return [[(species(x, tier), count)] for x in LINEAGE]


def against(name, tier, count, group=None, runs=1500, **k):
    """Đàn gặp một nhóm quái. Trả về (tỉ số Sức, thắng, mình mất) trung bình của các đàn."""
    s, size = creature(name)
    foe = [(s, group or size)]
    strength = power(foe, lone=foe[0][1] == 1 and name != "drifter")
    rows = [[power(side) / strength, *trial(side, foe, runs, **k)[:2]] for side in herd(tier, count)]
    return [sum(c) / len(rows) for c in zip(*rows)]


def shade(ratio):
    return "xanh" if ratio >= 1.5 else "vàng" if ratio >= 0.9 else "đỏ"


def zoo():
    squads = [(0, 1), (0, 4), (0, 12), (1, 5), (1, 10), (1, 20), (2, 5), (2, 10), (2, 20), (2, 30), (2, 40)]
    print("Sức: " + ", ".join(f"{n} con bậc {t} {sum(power(h) for h in herd(t, n)) / len(herd(t, n)):.0f}" for t, n in squads))
    for name in CREATURE:
        s, size = creature(name)
        print(f"\n{CREATURE_NAMES[name]}, {size} con, Sức {power([(s, size)], lone=size == 1 and name != 'drifter'):.0f}")
        for t, n in squads:
            ratio, won, lost = against(name, t, n, runs=300)
            blind = f"   không có gác: thắng {against(name, t, n, runs=300, watch=False)[1]:3.0f}%" if s.get("ambush") else ""
            print(f"  {n:3} con bậc {t}  {ratio:6.2f} lần {shade(ratio):5} thắng {won:3.0f}%, mất {lost:3.0f}%{blind}")


def nine(pair, runs=600, **k):
    """pair(phái) trả về hai đội. Trả về tỉ lệ thắng trung bình của chín phái."""
    return [sum(trial(*pair(x), runs, **k)[0] for x in LINEAGE) / 9]


def wheel():
    for tier in (2, 3, 4):
        print(f"\nBậc {tier}: hàng gặp cột, 40 con mỗi bên, trung bình các địa hình\n{'':10}" + "".join(f"{NAMES[y][:8]:>9}" for y in LINEAGE) + "       TB")
        for x in LINEAGE:
            got = [50 if x == y else meeting(x, y, tier) for y in LINEAGE]
            print(f"{NAMES[x]:10}" + "".join(f"{v:9.0f}" for v in got) + f"{(sum(got) - 50) / 8:9.1f}")


SAMPLES = Path(__file__).resolve().parent.parent / "game" / "tests" / "battles.json"


class Recorder:
    """Ghi lại mọi lần tung, để game đánh lại đúng trận đó dù bộ ngẫu nhiên của hai bên khác nhau."""

    def __init__(self, rng):
        self.rng, self.swing, self.water, self.luck = rng, 0, [], []

    def gauss(self, middle, spread):
        self.swing = round(self.rng.gauss(middle, spread), 6)
        return self.swing

    def choice(self, options):
        self.water.append(self.rng.choice(options))
        return self.water[-1]

    def random(self):
        self.luck.append(round(self.rng.random(), 6))
        return self.luck[-1]


def draw_row(rng):
    """Một hàng bất kỳ: [loại, tên, bậc, hợp, số con, chỉ số khác thường], kèm chỉ số thật."""
    count, kind = rng.randint(3, 40), rng.random()
    if kind < 0.08:
        return ["cell", "", 0, 0, count, {}], plain(CELL)
    if kind < 0.2:
        name = rng.choice(list(BODY))
        return ["body", name, 1, 0, count, {}], plain(BODY[name], name)
    name, tier, fit, extra = rng.choice(list(LINEAGE)), rng.choice((2, 2, 3, 4)), rng.randint(-2, 2), {}
    if rng.random() < 0.3:
        extra = dict(aspect=rng.choice(ASPECT_RING), sense=rng.choice(("sight", "hearing", "touch")))
    if rng.random() < 0.2:
        extra |= rng.choice((dict(thorns=0.2), dict(venom=0.03), dict(dodge=15), dict(revive=0.15)))
    usual, real = species(name, tier, fit=fit), species(name, tier, fit=fit, **extra)
    return ["lineage", name, tier, fit, count, {k: v for k, v in real.items() if v != usual[k]}], real


def samples(count=1000, seed=2024):
    """Các trận mẫu, mỗi trận một dòng: hai bên, hoàn cảnh, mọi lần tung, lệnh từng nhịp, kết quả."""
    rng, lines = random.Random(seed), []
    for i in range(count):
        mine = [draw_row(rng) for _ in range(rng.randint(1, 3))]
        foe = [draw_row(rng) for _ in range(rng.randint(1, 3))]
        if i % 4 == 0:
            name = rng.choice(list(CREATURE))
            stats, size = creature(name)
            foe = [(["beast", name, 0, 0, size, {}], stats)]
        orders = [rng.choice(("", "press", "hold")) for _ in range(10)]
        if rng.random() < 0.5:
            orders[rng.randint(0, 3)] = "leader_skill"
        given = {"press": PRESS, "hold": HOLD}
        order = lambda beat, water: (1.5, 1) if orders[beat - 1] == "leader_skill" else given[orders[beat - 1]][water] if orders[beat - 1] else (1, 1)
        terrain, aura, guard = rng.choice(list(FIGHTERS)), rng.choice((1.0, 1.1)), rng.choice((1.0, 1.0, 0.8))
        flank, watch, dice = rng.random() < 0.8, rng.random() < 0.7, Recorder(rng)
        rows = lambda side: [Row(dict(s), r[4]) for r, s in side]
        won, lost, killed, _ = battle(rows(mine), rows(foe), dice, terrain, aura, guard, order, flank, watch)
        lines.append(json.dumps(dict(
            mine=[r for r, _ in mine], foe=[r for r, _ in foe], terrain=terrain, aura=aura, guard=guard, flank=flank, watch=watch,
            swing=dice.swing, water=dice.water, luck=dice.luck, orders=orders[:len(dice.water)],
            won=won, lost=[round(lost, 6), round(killed, 6)]), separators=(",", ":")))
    return "[\n" + ",\n".join(lines) + "\n]\n"


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    if sys.argv[1:] == ["mau"]:
        SAMPLES.write_text(samples(), encoding="utf-8", newline="\n")
        print(f"Đã ghi {SAMPLES.name}")
        sys.exit()
    if sys.argv[1:] in (["phai"], ["quai"]):
        wheel() if sys.argv[1] == "phai" else zoo()
        sys.exit()
    print(f"{'Thắng %, rồi mình mất %, địch mất %':44}{'sổ':>14}{'chạy':>16}")
    worst = 0
    for name, want, got in report():
        gap = max(abs(w - g) for w, g in zip(want, got))
        worst = max(worst, gap)
        show = lambda xs: " ".join(f"{x:3.0f}" for x in xs)
        print(f"{name:44}{show(want):>14}{show(got[:len(want)]):>16}{'   lệch ' + format(gap, '.0f') if gap > 3 else ''}")
    print(f"Lệch nhiều nhất: {worst:.1f} điểm phần trăm")
