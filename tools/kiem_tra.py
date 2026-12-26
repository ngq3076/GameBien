"""Kiểm tra cả dự án bằng một lệnh.

Chạy:  python tools/kiem_tra.py
Thoát 0 khi mọi phần đều ổn, thoát 1 khi có chỗ hỏng hoặc có phần chưa kiểm được.
Chỉ đọc file, không sửa gì. Chỉ cần Python và Godot 4.
"""
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
STATUSES = {"idea", "designed", "in progress", "implemented", "changed — code pending", "cut"}
PARTS = 4
text = lambda p: p.read_text(encoding="utf-8")


def broken_links(page):
    """Link và ảnh tương đối trỏ tới file không có."""
    bad = []
    for target in re.findall(r"\]\(([^)\s]+)\)", text(page)):
        if re.match(r"[a-z]+:|#", target):
            continue
        if not (page.parent / target.split("#")[0]).exists():
            bad.append(f"{page.relative_to(ROOT).as_posix()}: link hỏng {target}")
    return bad


def check_docs():
    """Mỗi tính năng có một dòng trong GDD.md và một design.md, hai nơi ghi cùng trạng thái."""
    bad, listed = [], {}
    for line in text(DOCS / "GDD.md").splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if line.startswith("|") and len(cells) >= 4 and cells[1] in STATUSES:
            link = re.search(r"features/([a-z0-9-]+)/design\.md", line)
            if link:
                listed[link.group(1)] = cells[1]
            elif cells[1] != "idea":
                bad.append(f"GDD.md: {cells[0]} đã {cells[1]} mà chưa có design.md")
    folders = {p.name for p in (DOCS / "features").iterdir() if p.is_dir()}
    bad += [f"docs/features/{s}: chưa có dòng trong GDD.md" for s in sorted(folders - set(listed))]
    bad += [f"GDD.md nhắc tới {s} nhưng không có thư mục" for s in sorted(set(listed) - folders)]
    for slug in sorted(folders & set(listed)):
        page = DOCS / "features" / slug / "design.md"
        found = re.search(r"\*\*Status:\*\* ([^·\n]+)", text(page)) if page.exists() else None
        if not found:
            bad.append(f"docs/features/{slug}: design.md thiếu dòng Status")
        elif found.group(1).strip() != listed[slug]:
            bad.append(f"docs/features/{slug}: design.md ghi {found.group(1).strip()}, GDD.md ghi {listed[slug]}")
    for page in [ROOT / "README.md", ROOT / "CLAUDE.md", *sorted(DOCS.rglob("*.md"))]:
        bad += broken_links(page)
    return f"{len(listed)} tính năng", bad


def check_board():
    """Việc nào cũng có tiêu chí xong, thuộc một bản và trỏ tới tài liệu có thật."""
    bad, tasks = [], sorted((ROOT / "backlog" / "tasks").glob("*.md"))
    for page in tasks:
        body, name = text(page), page.name.split(" - ")[0]
        head = body.split("---")[1]
        if "- [ ]" not in body and "- [x]" not in body:
            bad.append(f"{name}: chưa có tiêu chí xong")
        if "\nmilestone:" not in head:
            bad.append(f"{name}: chưa thuộc bản nào")
        block = re.search(r"\ndocumentation:\n((?:  - .+\n)+)", head)
        for doc in re.findall(r"- '?([^'\n]+)", block.group(1)) if block else []:
            if not (ROOT / doc).exists():
                bad.append(f"{name}: không có tài liệu {doc}")
    old = [t for t in tasks if re.search(r"\nmilestone: m-\d\n", text(t))]
    if old:
        bad.append(f"{len(old)} việc còn thuộc kế hoạch cũ chia theo Chặng. Chạy: python tools/don_dep.py")
    if not tasks:
        bad.append("Bảng việc trống")
    return f"{len(tasks)} việc", bad


def check_skills():
    """Skill nào cũng phải được ghi trong docs/skill.md, và ngược lại."""
    folders = {p.parent.name for p in (ROOT / ".claude" / "skills").glob("*/SKILL.md")}
    if not folders:
        return "chưa có", ["Thiếu thư mục .claude. Mở GameBien.zip, kéo thư mục .claude trong đó vào đây"]
    page = text(DOCS / "skill.md").split("## Để dành")[0]
    listed = set(re.findall(r"^\| `([a-z0-9-]+)`", page, flags=re.M))
    bad = [f"Skill {s} có trong thư mục nhưng chưa ghi vào docs/skill.md" for s in sorted(folders - listed)]
    bad += [f"docs/skill.md ghi {s} nhưng thư mục không có" for s in sorted(listed - folders)]
    return f"{len(folders)} skill", bad


def check_data():
    """File dữ liệu nào cũng ghi _source là design.md mà số được chép từ đó."""
    bad, files = [], sorted((ROOT / "game" / "data").glob("*.json"))
    for file in files:
        try:
            source = json.loads(text(file)).get("_source", "")
        except (ValueError, AttributeError) as error:
            bad.append(f"game/data/{file.name}: đọc không được, {error}")
            continue
        if not source or not (ROOT / source).exists():
            bad.append(f"game/data/{file.name}: _source trỏ tới chỗ không có: {source or 'trống'}")
    return f"{len(files)} file", bad


def check_battles():
    """Các trận mẫu trong game vẫn là của bản tính mẫu hiện giờ."""
    done = subprocess.run([sys.executable, "-B", "-c", "import sys, tran_dau; sys.stdout.reconfigure(encoding='utf-8', newline='\\n'); sys.stdout.write(tran_dau.samples())"],
                          cwd=ROOT / "tools", capture_output=True, timeout=120)
    fresh = done.stdout.decode("utf-8", "replace")
    file = ROOT / "game" / "tests" / "battles.json"
    same = done.returncode == 0 and file.exists() and text(file) == fresh
    return f"{fresh.count(chr(10)) - 2} trận", [] if same else ["Trận mẫu đã cũ so với tools/tran_dau.py. Chạy: python tools/tran_dau.py mau"]


def check_code():
    """Luật code rút ra từ lỗi đã gặp. Mỗi luật ghi mã lỗi trong docs/so-loi.md để biết vì sao có nó."""
    bad, files = [], sorted((ROOT / "game").rglob("*.gd"))
    owners = {"change_scene_to": {"passage.gd"}, "reload_current_scene": {"passage.gd"},
              "Engine.time_scale =": {"passage.gd", "first_minutes.gd", "trip_screen.gd"}}
    for file in files:
        code, name = text(file), file.relative_to(ROOT).as_posix()
        if "/ui/" not in name:
            continue
        for call, allowed in owners.items():
            if call in code and file.name not in allowed:
                bad.append(f"{name}: dùng {call.strip(' =')}, chỉ {', '.join(sorted(allowed))} được dùng (L-001, L-002)")
        if file.name not in ("helm.gd", "stage.gd", "sea_view.gd", "arena_view.gd") and re.search(r"sea\.(look|zoom|stiff) = ", code):
            bad.append(f"{name}: tự dời máy quay. Góc nhìn là của người chơi, muốn tới đâu thì gọi stage.go_to (L-008)")
        for held in re.findall(r"^var (\w+) := \w+\.new\(\)", code, re.M):
            if re.search(rf"^\t+{held} = ", code, re.M):
                bad.append(f"{name}: {held} tạo sẵn rồi lại bị thay, cái đầu nằm lại trong máy mãi (L-004)")
        for part in re.split(r"\n(?=(?:static )?func )", code):
            if re.match(r"func _\w+_mark\(", part) and re.search(r"[^.\w]draw_\w+\(|\(self,", part):
                bad.append(f"{name}: {part[5:part.index('(')]} vẽ ở lớp biển. Dấu báo trước phải vẽ lên captions, không thì máu che mất (L-013)")
            if re.match(r"(?:static )?func _draw", part):
                own = set(re.findall(r"\tvar (\w+)", part))
                bad += [f"{name}: hàm vẽ sửa dữ liệu, dòng {line.strip()} (L-003)" for line in part.splitlines()
                        if (found := re.match(r"\t+(\w+)\.\w+ [-+*/]?= ", line)) and found[1] not in own]
    # Card thật thường có 16 chỗ cho ảnh, Godot giữ bảy chỗ cuối và một chỗ đầu. Thừa thì ảnh vẽ sai mà không báo gì
    for file in sorted((ROOT / "game").rglob("*.gdshader")):
        whole = text(file) + "".join(text(ROOT / "game" / part) for part in re.findall(r'^#include "res://(.+?)"', text(file), re.M))
        many = len(re.findall(r"^uniform sampler2D", whole, re.M))
        if many > 7:
            bad.append(f"{file.relative_to(ROOT).as_posix()}: dùng {many} ảnh, nhiều nhất 7. Gộp ảnh nhỏ bằng tools/nen_bien/dung.py (L-029)")
    # Màn nào cũng phải có bảng trả lời trước: bấm dồn, chơi lại, thoát giữa chừng thì sao (L-001, L-006)
    answered = "".join(part for page in (DOCS / "features").glob("*/design.md")
                       for part in re.findall(r"\n## Tình huống xấu\n(.*?)(?=\n## |\Z)", text(page), re.S))
    for scene in sorted((ROOT / "game").glob("*.tscn")):
        if scene.name not in answered:
            bad.append(f"{scene.name}: chưa design.md nào có mục Tình huống xấu nhắc tới màn này")
    version = re.search(r'config/version="([^"]+)"', text(ROOT / "game" / "project.godot"))
    if not version or f"`ban-{version[1]}`" not in text(DOCS / "lo-trinh.md"):
        bad.append("Số bản trong project.godot chưa có dòng nào trong docs/lo-trinh.md")
    return f"{len(files)} file", bad


def check_bugs():
    """Lỗi đã đóng thì phải ghi đủ gốc, vì sao lọt và chỗ nào giờ bắt được nó, chỗ đó phải có thật."""
    bad, many = [], 0
    for line in text(DOCS / "so-loi.md").splitlines():
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if not re.match(r"L-\d+", cells[0]):
            continue
        many += 1
        if len(cells) != 7 or not all(cells):
            bad.append(f"{cells[0]}: thiếu ô, mỗi lỗi phải đủ bảy ô")
            continue
        for place in re.findall(r"`([\w/]+\.(?:gd|py|js|md))`", cells[6]):
            if not (ROOT / place).exists():
                bad.append(f"{cells[0]}: chỗ bắt lỗi {place} không có")
        if "`" not in cells[6]:
            bad.append(f"{cells[0]}: chưa chỉ ra chỗ nào bắt được lỗi này lần sau")
    return f"{many} lỗi đã ghi", bad


def check_maps():
    """Phiếu của map chưa dựng: dạng nào cũng qua được mà không bị cắn, không dùng chiêu thì không qua, đủ cách giải. Và hai phép tính còn khớp với luật."""
    node = shutil.which("node")
    if not node:
        return "chưa kiểm", ["Không có Node nên chưa đi thử được phiếu map"]
    runs = [subprocess.Popen([node, str(ROOT / "tools" / "mo_hinh_map" / name), *args], stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            for name, *args in (("kiem.js", "map-2", "60"), ("soat.js", "5", "40"), ("soat_trum.js",))]
    logs = [run.communicate(timeout=120)[0].decode("utf-8", "replace") for run in runs]
    log = logs[0]
    bad = [line.strip() for text in logs for line in text.splitlines() if "HỎNG" in line or line.startswith("SAI")]
    if any(run.returncode for run in runs) and not bad:
        bad = ["Phép soát phiếu không chạy tới cuối: " + " ".join(logs).strip()[-300:]]
    return f"{log.count('| bấm bừa')} dạng đi thử", bad


def find_godot():
    """Bản _console của Windows in được chữ ra cửa sổ lệnh nên thử trước."""
    for name in (os.environ.get("GODOT_BIN"), "godot_console", "godot", "godot4"):
        found = shutil.which(name) if name else None
        if found:
            return found
    # winget không tạo được lệnh tắt thì file vẫn nằm trong thư mục gói của nó.
    packages = Path(os.environ.get("LOCALAPPDATA", "")) / "Microsoft" / "WinGet" / "Packages"
    for pattern in ("GodotEngine.GodotEngine_*/Godot_v4*_console.exe", "GodotEngine.GodotEngine_*/Godot_v4*.exe"):
        found = sorted(packages.glob(pattern)) if packages.is_dir() else []
        if found:
            return str(found[-1])
    return None


def run_godot(godot, *args, patience=170):
    """Mỗi lần chạy có chỗ ghi riêng, để chạy cùng lúc không giẫm lên file lưu của nhau."""
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as home:
        done = subprocess.run([godot, "--headless", "--path", str(ROOT / "game"), *args], capture_output=True, timeout=patience,
                              env={**os.environ, "XDG_DATA_HOME": home, "APPDATA": home})
    return done.returncode, (done.stdout + done.stderr).decode("utf-8", "replace")


def wild_faults(log):
    """Lỗi mà Watch thấy, kèm việc vừa làm để lặp lại được."""
    lines = log.splitlines()
    bad = [line + (" | " + lines[i + 1].strip() if "vừa làm" in "".join(lines[i + 1:i + 2]) else "") for i, line in enumerate(lines) if line.startswith("LỖI")]
    bad += ["Người mới: " + line for line in lines if line.startswith("PHẢI ĐOÁN") or "KHÔNG tới đích" in line]
    if not any(word in log for word in ("quậy xong", "bấm thử", "người mới:")):
        bad.append("Người chơi quậy không chạy tới cuối")
    return bad[:5]


# Ba chuyến nuôi đi bằng những cách nào, và cách đó phải kết ở đâu
TRIPS = ((("touch=yes",), "ra Cửa Vực"),
         (("steps=tip", "aims=venom_bloom,lance_fin,sand_maw", "flock=3"), "ra Cửa Vực"),
         (("trips=1", "lesson=yes"), "vào buổi tập dome"),
         (("extra=venom_bloom,sand_maw",), "ra Cửa Vực"),
         (("steps=random:40:3",), "chuyến nuôi, random:40:3"),
         (("steps=random:40:8", "touch=yes"), "chuyến nuôi, random:40:8"))


def check_godot():
    godot = find_godot()
    if not godot:
        return "chưa cài", ["Không thấy Godot. Cài bằng: winget install GodotEngine.GodotEngine, rồi mở lại cửa sổ lệnh"]
    try:
        _, log = run_godot(godot, "--import")
        film = lambda name, *how: ("--fixed-fps", "20", "--script", f"res://tests/{name}.gd", "--", *how, "until=99999", "every=0")
        # Phép thử chia bốn phần chạy cùng lúc cho nhanh
        tests = [("--script", "res://tests/test_runner.gd", "--", f"part={i}/{PARTS}") for i in range(1, PARTS + 1)]
        runs = [*tests, ("--quit-after", "120")]
        # Bấm bừa rồi so màn hình với luật sau mỗi mùa: mấy con, ở đâu, còn bao nhiêu mồi, máu ở ô nào
        runs += [film("film", f"steps=random:60:{seed}") for seed in (3, 9, 12)]
        # Đi trọn ván bằng cách chạm như trên màn cảm ứng: lần đầu xem trước, lần hai mới đi
        runs += [film("film", "touch=yes")]
        # Ba chuyến nuôi: đi theo Gợi ý bằng chuột, bằng ngón tay và chọn ngả kia, rồi bấm bừa và lùi lại
        runs += [film("film_trip", *how) for how, _ in TRIPS]
        runs += [film("film_trip", "level=" + level, "kin=" + kin, touch)
                 for level, kin, touch in (("puzzle_1", "lance_fin", "touch=yes"), ("puzzle_2", "bone_root", "touch=yes"), ("puzzle_3", "venom_bloom", "touch="))]
        # Đánh Kẻ Nuốt bằng nút trên màn hình: đáp đúng thì thắng, không bấm gì thì thua rồi về nuôi tiếp, và buổi tập
        runs += [film("film_battle", *how) for how in (("orders=read", "touch=yes", "door=yes", "others=yes"), ("orders=late", "shape=ball"),
                 ("orders=guess", "seed=8", "shape=scatter", "swap=0,2"), ("drill=yes", "shape=wedge", "touch=yes"),
                 ("lesson=crawler",), ("lesson=glider", "touch=yes"),
                 ("learn=yes", "orders=slip"), ("nest=yes", "orders=read", "touch=yes"))]
        # Tắt rồi mở lại giữa từng chặng
        runs += [("--fixed-fps", "20", "--script", "res://tests/film_save.gd", "--", "at=" + at) for at in ("first:6", "board", "trip2:5", "lesson:2", "battle:4", "battle:99")]
        # Người chơi quậy, mỗi chỗ một ít cho nhanh. Bấm kỹ thì có tools/kiem_sau.py
        wild = [("--fixed-fps", "24", "--script", "res://tests/monkey.gd", "--", "from=" + place, "seed=1", "steps=120") for place in ("start", "tour", "trip1:2", "trip2:10", "others3:12", "team:3", "battle:3")]
        wild += [("--fixed-fps", "24", "--script", "res://tests/every_button.gd", "--", "only=" + place) for place in ("points", "naming", "fork", "fallen")]
        # Người mới chỉ làm điều màn hình đang mời, từ màn đầu tới lúc hạ Kẻ Nuốt. Người thứ hai vụng tay nên thua rồi nuôi lại
        wild += [("--fixed-fps", "24", "--script", "res://tests/newcomer.gd", "--", *how) for how in (("seed=1",), ("seed=3", "sure=0.1"))]
        # Lia map như tay người, đo xem máy có mượt và có tự đi không
        wild += [("--fixed-fps", "60", "--script", "res://tests/steer.gd")]
        runs += wild
        with ThreadPoolExecutor(min(4, os.cpu_count() or 1)) as pool:
            done = list(pool.map(lambda args: run_godot(godot, *args), runs))
        # Engine tự sập thì nói rõ lệnh nào, đừng để nó núp dưới câu "không chạy tới cuối"
        crashed = ["Engine sập khi chạy: " + " ".join(args[1:]) for args, (_, log_) in zip(runs, done) if "Program crashed" in log_]
        out, code = "\n".join(log_ for _, log_ in done[:PARTS]), any(code_ for code_, _ in done[:PARTS])
        play, *logs = [log_ for _, log_ in done[PARTS:]]
        blind, touch, logs = logs[:3], logs[3], logs[4:]
        trips, fights, saves = logs[:len(TRIPS) + 3], logs[len(TRIPS) + 3:len(TRIPS) + 11], logs[len(TRIPS) + 11:-len(wild)]
    except subprocess.TimeoutExpired as stuck:
        return "treo", ["Godot chạy quá 170 giây, có thể một test đang đợi mãi. Lệnh: " + " ".join(stuck.cmd[4:])]
    bad = crashed + [line[5:].strip() for line in out.splitlines() if line.startswith("HỎNG")]
    passed = [int(many) for many in re.findall(r"Results: (\d+) passed", out)]
    if len(passed) < PARTS:
        bad.append("Test không chạy tới cuối")
    elif code and not bad:
        bad.append("Test báo hỏng mà không nói chỗ nào")
    for chunk in blind:
        bad += [line for line in chunk.splitlines() if line.startswith("LỆCH")][:3]
        if "bấm bừa seed" not in chunk:
            bad.append("Bấm bừa 60 mùa thì phần diễn không chạy tới cuối")
    bad += [line for line in touch.splitlines() if line.startswith("LỆCH")][:3]
    if "chạm: tới Khe Đá" not in touch:
        bad.append("Đi bằng cách chạm thì không tới được Khe Đá")
    for chunk, wanted in zip(trips, [wanted for _, wanted in TRIPS] + ["thế cờ: cả đàn về tổ"] * 3):
        bad += ["Nuôi đàn: " + line for line in chunk.splitlines() if line.startswith(("LỆCH", "SCRIPT ERROR"))][:3]
        if wanted not in chunk:
            bad.append("Nuôi đàn hoặc thế cờ không chạy tới cuối")
    for chunk, wanted in zip(fights, ("trận xong: thắng", "trận xong: thua", "trận xong", "buổi tập xong", "buổi tập ngắn xong", "buổi tập ngắn xong", "trận xong", "trận xong: thắng")):
        bad += ["Trận Kẻ Nuốt: " + line for line in chunk.splitlines() if line.startswith(("LỆCH", "SCRIPT ERROR"))][:3]
        if wanted not in chunk:
            bad.append("Trận Kẻ Nuốt không ra kết quả đáng ra phải có")
    for chunk in saves:
        bad += ["Mở lại ván: " + line for line in chunk.splitlines() if line.startswith(("LỆCH", "SCRIPT ERROR"))][:3]
        if "mở lại" not in chunk:
            bad.append("Tắt rồi mở lại mà không vào được ván")
    for chunk in logs[-len(wild):]:
        bad += wild_faults(chunk)
    for name, chunk in (("nạp hình", log), ("mở game", play)):
        errors = [e.strip() for e in chunk.splitlines() if re.match(r"\s*(SCRIPT ERROR|ERROR|Parse Error):", e)]
        bad += [f"Lúc {name}: {e}" for e in errors[:5]]
    return f"{sum(passed)} phép thử đạt", bad


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    total = 0
    for name, check in (("Sổ thiết kế", check_docs), ("Bảng việc", check_board), ("Skill", check_skills), ("Dữ liệu", check_data), ("Trận mẫu", check_battles), ("Luật code", check_code), ("Sổ lỗi", check_bugs), ("Phiếu map", check_maps), ("Godot", check_godot)):
        try:
            size, bad = check()
        except (OSError, IndexError) as error:
            size, bad = "không đọc được", [str(error)]
        total += len(bad)
        print(f"{name:12} {size:22} {'ổn' if not bad else str(len(bad)) + ' hỏng'}")
        for line in bad:
            print(f"             - {line}")
    print(f"Tổng cộng: {total} hỏng")
    return 1 if total else 0


if __name__ == "__main__":
    sys.exit(main())
