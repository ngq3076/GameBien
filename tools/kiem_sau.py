"""Kiểm sâu, chạy trước mỗi lần giao bản. Mất chừng mười phút, vì thử cả hai thứ tiếng.

Chạy:  python tools/kiem_sau.py [số seed mỗi chỗ, mặc định 4]
1. Bấm dồn vào từng nút ở mọi chỗ trong game (every_button.gd), và chơi lại mười lần liền.
2. Người chơi quậy (monkey.gd) với seed mới mỗi ngày, để mỗi ngày đi một đường khác. Lỗi nào cũng in seed để lặp lại.
3. Đóng gói rồi mở file .html thật bằng Chromium (thu_trinh_duyet.js). Máy không có Playwright thì nói rõ là chưa kiểm.
Thoát 0 khi không có lỗi và không có phần nào bị bỏ qua.
"""
import datetime
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

from kiem_tra import ROOT, find_godot, run_godot, text, wild_faults

PLACES = ("boot", "start", "first:4", "first:9", "door", "tour", "board", "points", "trip1:0", "trip1:7", "trip2:10", "trip3:15", "others1:11", "others3:12", "team:2", "team:3", "lesson:1", "lesson:3", "battle:0", "battle:3", "rivals:0", "rivals:3", "battle:99", "puzzles", "puzzle", "drill")


def in_browser(godot):
    """Trả về (câu tóm tắt, danh sách lỗi)."""
    node = shutil.which("node")
    if not node:
        return "chưa kiểm", ["Không có Node nên chưa thử trên trình duyệt thật"]
    spot = re.search(r"NÚT CHƠI LẠI (\d+,\d+)", run_godot(godot, "--fixed-fps", "24", "--script", "res://tests/where.gd")[1])
    if not spot:
        return "hỏng", ["Không tìm thấy nút Chơi lại trong menu tạm dừng"]
    subprocess.run([sys.executable, str(ROOT / "tools" / "dong_goi.py")], check=True, capture_output=True)
    # Chơi thật một lượt, và mở ở từng mức đồ họa trên card chỉ có giới hạn thấp nhất. Hai việc chạy cùng lúc
    with ThreadPoolExecutor(2) as pool:
        done = list(pool.map(lambda how: subprocess.run([node, str(ROOT / "tools" / "thu_trinh_duyet.js"), str(ROOT / "build" / "NamPhutDau.html"), how], capture_output=True, timeout=400), (spot[1], "muc=1,5,2,3,4")))
    said, bad = [], []
    for one in done:
        log = (one.stdout + one.stderr).decode("utf-8", "replace")
        wrong = [line for line in log.splitlines() if line.startswith("LỖI")]
        if one.returncode and not wrong:
            wrong = ["Trình duyệt không chạy tới cuối: " + log.strip()[-400:]]
        bad += wrong
        said += re.findall(r"^xong (.+)$", log, re.M) or ["hỏng"]
    return "; ".join(said), bad


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    godot, seeds = find_godot(), int(sys.argv[1]) if len(sys.argv) > 1 else 4
    if not godot:
        sys.exit("Không thấy Godot")
    run_godot(godot, "--import")
    parts = len(re.search(r"PLACES: Array\[String\] = \[(.+)\]", text(ROOT / "game/tests/every_button.gd"))[1].split(","))
    today = int(datetime.date.today().strftime("%y%m%d")) * 100
    fast = ("--fixed-fps", "24", "--script")
    buttons = [(*fast, "res://tests/every_button.gd", "--", f"part={i}/{parts}", f"lang={tongue}") for tongue in ("vi", "en") for i in range(1, parts + 1)]
    wild = [(*fast, "res://tests/monkey.gd", "--", "from=" + place, f"seed={today + i}", "steps=300", "lang=" + ("en" if i % 2 else "vi")) for i in range(seeds) for place in PLACES]

    def one(args):
        try:
            return run_godot(godot, *args, patience=240)[1]
        except subprocess.TimeoutExpired:
            return "LỖI chạy quá 4 phút: " + " ".join(args)

    with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
        logs = list(pool.map(one, buttons + wild))
    tried = sum(int(n) for n in re.findall(r"bấm thử (\d+) lần", "\n".join(logs)))
    total = 0
    for name, size, bad in (("Từng nút", f"{tried} lần bấm dồn", [f for log in logs[:2 * parts] for f in wild_faults(log)]),
                            ("Người quậy", f"{len(wild)} ván bấm bừa", [f for log in logs[2 * parts:] for f in wild_faults(log)]),
                            ("Trình duyệt", *in_browser(godot))):
        total += len(bad)
        print(f"{name:12} {size:32} {'ổn' if not bad else str(len(bad)) + ' hỏng'}")
        for line in bad[:20]:
            print(f"             - {line}")
    print(f"Tổng cộng: {total} hỏng")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
