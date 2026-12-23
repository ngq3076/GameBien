"""Luật trận đánh viết thành code, bản gốc để so với code trong game.

Chạy:  python tools/tran_dau.py
In ra từng con số trong docs/features/chien-dau/design.md và số vừa chạy được.
Chỉ cần Python, không cần cài thêm gì. Tên trong code theo docs/tu-dien.md.
"""
import math
import random
import sys
from dataclasses import dataclass

CELL = dict(health=6, attack=2, armor=0, speed=2, reason=6, guile=6, luck=10)
BODY = {
    "crawler": dict(health=16, attack=5, armor=2, speed=3, reason=12, guile=14, luck=10),
    "dome": dict(health=20, attack=4, armor=4, speed=2, reason=14, guile=8, luck=10),
    "glider": dict(health=13, attack=5, armor=1, speed=5, reason=12, guile=12, luck=10),
}
TIER_UP = {2: 1.45, 3: 1.40, 4: 1.35}  # nhân dồn vào Máu, Công, Giáp khi lên bậc
EDGE = {("claw", "fang"): 1.15, ("fang", "moss"): 1.05, ("moss", "claw"): 1.32}  # ba nhánh khắc nhau vòng tròn
FIGHTERS = {"open_water": 120, "reef": 60, "cave": 20}  # số con đánh được cùng lúc
CURRENT = 0.18  # nước thuận hay ngược đổi sát thương chừng này
FORTUNE = 0.38  # Vận: sát thương mỗi nhịp từ 0,62 tới 1,38
MORALE_LOSS = 290  # mất hết quân thì tụt chừng này Khí thế, trước khi trừ Lý trí

PRESS = {1: (1.25, 1.00), 0: (1.12, 1.12), -1: (1.00, 1.30)}  # Dồn: (gây, nhận) theo nước thuận, đứng, ngược
HOLD = {1: (0.70, 0.90), 0: (0.80, 0.80), -1: (0.85, 0.60)}  # Giữ


def species(tier, body="dome", branch=None, sense=None, **scale):
    s = dict(CELL if tier == 0 else BODY[body])
    if tier >= 2:
        if branch == "fang":
            s["attack"] *= 1.45
            s["health"] *= 1.10
        elif branch == "moss":
            s["health"] *= 1.30
        elif branch == "claw":
            s["armor"] = s["armor"] * 1.60 + 3
            s["health"] *= 1.20
            s["speed"] -= 1
    if tier >= 3:
        if sense == "sight":
            s["reason"] += 12
        elif sense == "hearing":
            s["guile"] += 13
        elif sense == "touch":
            s["luck"] += 10
            s["reason"] += 4
    for t in range(2, tier + 1):
        for k in ("health", "attack", "armor"):
            s[k] *= TIER_UP[t]
    for k, v in scale.items():
        s[k] = s[k] + v if k in ("reason", "guile", "luck") else s[k] * v
    s["branch"] = branch if tier >= 2 else None
    s["sense"] = sense if tier >= 3 else None
    return s


@dataclass
class Row:
    """Một hàng quân. pool là tổng Máu còn lại của cả hàng."""
    s: dict
    n: int
    pool: float = 0.0

    def __post_init__(self):
        self.pool = self.n * self.s["health"]

    def alive(self):
        return max(0, math.ceil(self.pool / self.s["health"] - 1e-9))


def hit_chance(a, d):
    return min(0.97, max(0.35, 0.75 + 0.01 * (a["reason"] - d["guile"])))


def crit_chance(a):
    return min(0.35, 0.05 + 0.003 * a["luck"])


def fortune(luck, rng):
    return 1 - FORTUNE + 2 * FORTUNE * rng.random() ** (10 / max(3, luck))


def damage(a, d, n):
    base = n * a["attack"] * hit_chance(a, d) * (1 + 0.75 * crit_chance(a)) * 20 / (20 + d["armor"])
    return base * EDGE.get((a["branch"], d["branch"]), 1)


def strike(rows, target, fighters):
    """Hàng thứ ba trở đi chỉ đánh được 60%, trừ loài có giác quan Âm."""
    room, total = fighters, 0.0
    for i, r in enumerate(rows):
        n = min(r.alive(), room)
        room -= n
        total += damage(r.s, target.s, n) * (1 if i < 2 or r.s["sense"] == "hearing" else 0.6)
    return total


def settle(rows, hurt):
    """Trừ Máu. Hàng vỡ thì phần dư dồn sang hàng kế, rồi Rêu đứng sau hồi Máu cho hàng trước."""
    rows[hurt[0]].pool -= hurt[1]
    for i, r in enumerate(rows):
        if r.pool < 0:
            j = i + 1 if i + 1 < len(rows) else i - 1
            if 0 <= j < len(rows):
                rows[j].pool += r.pool
            r.pool = 0
        if i and r.s["branch"] == "moss" and r.alive() and rows[0].alive():
            rows[0].pool = min(rows[0].n * rows[0].s["health"], rows[0].pool + 0.06 * r.alive() * r.s["health"])


def battle(mine, foe, rng, terrain="open_water", aura=1.0, guard=1.0, order=None, flank=0.0):
    """guard < 1 là sát thương nhận khi giữ đất nhà. order(nhịp, nước) trả về (gây, nhận).
    flank > 0 là vòng sườn: đánh hàng cuối của địch, dùng xong nghỉ 2 nhịp."""
    n_mine, n_foe = sum(r.n for r in mine), sum(r.n for r in foe)
    mean = lambda rows, k, n: sum(r.s[k] * r.n for r in rows) / n
    morale_mine = morale_foe = 100.0
    swing = rng.gauss(0, 0.13) * 0.5  # thế trận, tung một lần cho cả trận
    up_mine, up_foe, rest, beat = aura * (1 + swing), 1 - swing, 0, 0
    for beat in range(1, 11):
        a, b = [r for r in mine if r.alive()], [r for r in foe if r.alive()]
        if not a or not b:
            break
        water = rng.choice((-1, 0, 1))
        deal, take = order(beat, water) if order else (1, 1)
        target = 0
        if flank and rest <= 0:
            target, deal, rest = len(b) - 1, deal * flank, 3
        rest -= 1
        to_foe = strike(a, b[target], FIGHTERS[terrain]) * up_mine / up_foe * fortune(mean(mine, "luck", n_mine), rng) * (1 + CURRENT * water) * deal
        to_mine = strike(b, a[0], FIGHTERS[terrain]) * up_foe / up_mine * fortune(mean(foe, "luck", n_foe), rng) * (1 - CURRENT * water) * take * guard
        was_a, was_b = sum(r.alive() for r in a), sum(r.alive() for r in b)
        settle(b, (target, to_foe))
        settle(a, (0, to_mine))
        dead_a, dead_b = was_a - sum(r.alive() for r in a), was_b - sum(r.alive() for r in b)
        morale_mine -= MORALE_LOSS * max(0, dead_a) / n_mine * (1 - mean(mine, "reason", n_mine) / 100) * guard
        morale_foe -= MORALE_LOSS * max(0, dead_b) / n_foe * (1 - mean(foe, "reason", n_foe) / 100)
        if morale_mine <= 0 or morale_foe <= 0:
            break
    lost_mine = 1 - sum(r.alive() for r in mine) / n_mine
    lost_foe = 1 - sum(r.alive() for r in foe) / n_foe
    won = morale_mine - 60 * lost_mine > morale_foe - 60 * lost_foe
    if won:
        lost_foe = min(1, lost_foe + 0.12)  # bên thua bị truy đuổi
    else:
        lost_mine = min(1, lost_mine + 0.12)
    return won, lost_mine, lost_foe, beat


def trial(mine, foe, runs=5000, seed=7, **k):
    rng = random.Random(seed)
    won = lost_mine = lost_foe = 0.0
    for _ in range(runs):
        r = battle([Row(s, n) for s, n in mine], [Row(s, n) for s, n in foe], rng, **k)
        won += r[0]
        lost_mine += r[1]
        lost_foe += r[2]
    return [100 * x / runs for x in (won, lost_mine, lost_foe)]


FANG, MOSS, CLAW = (species(2, "dome", b) for b in ("fang", "moss", "claw"))
read_right = lambda beat, water: PRESS[1] if water > 0 else HOLD[-1] if water < 0 else (1, 1)
read_wrong = lambda beat, water: HOLD[1] if water > 0 else PRESS[-1] if water < 0 else (1, 1)
one_skill = lambda beat, water: (1.5, 1) if beat == 2 else (1, 1)


def report():
    """Mỗi dòng: tên, các số trong sổ thiết kế, các số vừa chạy."""
    forty = [(FANG, 40)]
    rows = []
    for share, want in ((0.5, (0, 72, 13)), (0.8, (11, 58, 30)), (1, (48, 48, 48)), (1.25, (89, 32, 60)), (1.5, (99, 22, 65)), (2, (100, 14, 71))):
        rows.append((f"Quân bằng {share:.0%} địch", want, trial([(FANG, round(40 * share))], forty)))
    for name, mix, want in (("Càng trước, Nanh sau", [(CLAW, 16), (FANG, 24)], 78), ("Càng trước, Nanh giữa, Rêu sau", [(CLAW, 14), (FANG, 18), (MOSS, 8)], 74), ("Toàn Nanh", forty, 50), ("Rêu trước, Càng sau", [(MOSS, 16), (CLAW, 24)], 30)):
        rows.append((name, (want,), trial(mix, forty)))
    for name, order, want in (("Đọc đúng dòng nước", read_right, 72), ("Kỹ năng thủ lĩnh một lần", one_skill, 64), ("Không ra lệnh gì", None, 50), ("Đọc sai dòng nước", read_wrong, 30)):
        rows.append((name, (want,), trial(forty, forty, order=order)))
    rows.append(("36 con đọc đúng, gặp 40 con", (50,), trial([(FANG, 36)], forty, order=read_right)))
    for name, a, b, want in (("Càng gặp Nanh", CLAW, FANG, 64), ("Nanh gặp Rêu", FANG, MOSS, 75), ("Rêu gặp Càng", MOSS, CLAW, 61)):
        rows.append((name, (want,), trial([(a, 40)], [(b, 40)])))
    for level, guard, want in ((0, 1, 2), (1, 0.9, 5), (2, 0.8, 17), (3, 0.65, 59)):
        rows.append((f"40 con giữ hang cấp {level}, gặp 80 con", (want,), trial(forty, [(FANG, 80)], terrain="cave", guard=guard)))
    home, away = dict(health=1.1, attack=1.1), dict(health=0.9, attack=0.9)
    rows.append(("Lướt gặp Vòm ngoài nước mở, có vòng sườn", (69,), trial([(species(2, "glider", "fang", **home), 40)], [(species(2, "dome", "fang", **away), 40)], flank=1.3)))
    rows.append(("Lướt gặp Vòm trong rạn", (8,), trial([(species(2, "glider", "fang", **away), 40)], [(species(2, "dome", "fang", **home), 40)], terrain="reef", flank=1.3)))
    rows.append(("Kém 8 Lý trí", (32,), trial([(species(2, "dome", "fang", reason=-8), 40)], forty)))
    rows.append(("Hào quang 10%", (68,), trial(forty, forty, aura=1.10)))
    return rows


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    print(f"{'Thắng %, rồi mình mất %, địch mất %':44}{'sổ':>14}{'chạy':>16}")
    worst = 0
    for name, want, got in report():
        gap = max(abs(w - g) for w, g in zip(want, got))
        worst = max(worst, gap)
        show = lambda xs: " ".join(f"{x:3.0f}" for x in xs)
        print(f"{name:44}{show(want):>14}{show(got[:len(want)]):>16}{'   lệch ' + format(gap, '.0f') if gap > 3 else ''}")
    print(f"Lệch nhiều nhất: {worst:.1f} điểm phần trăm")
