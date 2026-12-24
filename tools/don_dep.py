"""Cất việc của kế hoạch cũ. Từ ngày 24/12/2026 bảng việc chia theo Bản, không chia theo Chặng nữa.

    python tools/don_dep.py

Việc nào trên bảng còn thuộc Chặng (m-0 tới m-9) thì chuyển vào backlog/archive, không xóa. Chạy lại nhiều lần cũng được.
"""
import pathlib, re, sys

sys.stdout.reconfigure(encoding="utf-8")
board = pathlib.Path(__file__).resolve().parent.parent / "backlog"
old = [f for f in (board / "tasks").glob("*.md") if re.search(r"\nmilestone: m-\d\n", f.read_text(encoding="utf-8"))]
old += [f for f in (board / "milestones").glob("*.md") if re.match(r"m-\d ", f.name)]
for file in old:
    home = board / "archive" / file.parent.name / file.name
    home.parent.mkdir(parents=True, exist_ok=True); file.replace(home)
for name in ("main.gd", "main.gd.uid"):  # khung tạm trước khi có Bản 1, vẫn còn trong lịch sử git
    (board.parent / "game" / name).unlink(missing_ok=True)
print(f"Đã cất {len(old)} file của kế hoạch cũ vào backlog/archive." if old else "Không còn việc nào của kế hoạch cũ.")
