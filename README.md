# Game Biển (tên tạm)

Nuôi một con vi khuẩn thành quần xã có linh trí, rồi quyết định số phận của chúng.

## Bắt đầu

1. Mở thư mục này bằng Claude Code.
2. Gõ: **làm tiếp**

Lần đầu, Claude Code sẽ xem máy còn thiếu gì (Godot 4.8, Node, Python, Git), hỏi bạn rồi cài.

## Ba câu hay dùng

| Bạn gõ | Claude Code làm |
|---|---|
| làm tiếp | Lấy việc kế trên bảng, làm tới khi chạy được |
| đổi luật: ... | Sửa luật ở đúng một chỗ, kéo theo mọi chỗ dùng nó |
| kết phiên | Kiểm, lưu, ghi lại đang ở đâu |

Gõ lệnh cũng được: `/lam-tiep`, `/doi-luat`, `/ket-phien`.

Nảy ra ý mới lúc đang làm việc khác thì gõ **ghi vào nháp: ...**. Ý đó nằm chờ trong Nháp, không chen ngang.

## Xem đang tới đâu

- Bảng việc: chạy `backlog browser`, trình duyệt sẽ mở bảng với từng chặng.
- Game: mở Godot, bấm Import, chọn `game/project.godot`, rồi bấm F5.
- Mọi thứ còn ổn không: `python tools/kiem_tra.py`.

## Cái gì nằm ở đâu

| Thư mục | Trong đó |
|---|---|
| `docs/GDD.md` | Game là gì, danh sách tính năng, quyết định đã chốt |
| `docs/features/` | Luật và số của từng tính năng, mỗi tính năng một thư mục |
| `docs/tu-dien.md` | Tên trong game đi với tên trong code |
| `docs/skill.md` | Skill đang dùng, skill để dành |
| `backlog/` | Bảng việc |
| `game/` | Dự án Godot |
| `art/` | File Blender, hình và âm thanh gốc |
| `tools/` | Lệnh kiểm tra dự án và vài công cụ nhỏ |
| `licenses/` | Giấy phép của các skill tải về |
