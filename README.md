# The Abyss

Game chiến thuật theo lượt dưới đáy biển, chơi bằng tiếng Việt hoặc tiếng Anh. Nuôi một con vi khuẩn thành quần xã có linh trí, rồi quyết định số phận của chúng.

## Chơi

Chơi ngay trên trình duyệt: https://gamebien.vercel.app

Bấm đúp `build/NamPhutDau.html`, game mở trong Chrome hoặc Edge. Không cần cài gì, không cần mạng.

Chuột trái để đi, ăn và chờ. Rê chuột vào một chỗ là thấy trước mùa sau. Esc để tạm dừng, tắt tiếng, tắt rung.

Tải mã nguồn từ GitHub về thì chưa có file này, đóng nó bằng `python tools/dong_goi.py`. Lệnh này cần Godot 4.8 và bộ mẫu xuất Web.

Muốn xem lại các bản cũ: bảng dấu mốc trong [Lộ trình](docs/lo-trinh.md).

## Muốn cùng làm

1. Mở thư mục này bằng Claude Code.
2. Gõ: **làm tiếp**

Lần đầu, Claude Code sẽ xem máy còn thiếu gì (Godot 4.8, Node, Python, Git), hỏi bạn rồi cài.

Làm tiếp từ một máy mới, hoặc muốn biết dự án đang ở đâu: đọc [Bàn giao](docs/ban-giao.md). Đổi sang tài khoản Claude khác: đọc [Tài khoản mới](docs/tai-khoan-moi.md).

## Ba câu hay dùng

| Bạn gõ | Claude Code làm |
|---|---|
| làm tiếp | Lấy việc kế trên bảng, làm tới khi chạy được |
| đổi luật: ... | Sửa luật ở đúng một chỗ, kéo theo mọi chỗ dùng nó |
| kết phiên | Kiểm, lưu, ghi lại đang ở đâu |

Gõ lệnh cũng được: `/lam-tiep`, `/doi-luat`, `/ket-phien`.

Nảy ra ý mới lúc đang làm việc khác thì gõ **ghi vào nháp: ...**. Ý đó nằm chờ trong Nháp, không chen ngang.

## Xem đang tới đâu

- Bảng việc: chạy `backlog browser`, trình duyệt sẽ mở bảng với từng bản.
- Game: mở Godot, bấm Import, chọn `game/project.godot`, rồi bấm F5.
- Mọi thứ còn ổn không: `python tools/kiem_tra.py`.
- Đóng thành một file để gửi bạn bè chơi: `python tools/dong_goi.py`.

## Cái gì nằm ở đâu

| Thư mục | Trong đó |
|---|---|
| `build/` | Bản chơi mới nhất, một file html, không nằm trên GitHub |
| `docs/GDD.md` | Game là gì, bản đầu gồm gì, danh sách tính năng, quyết định đã chốt |
| `docs/kho.md` | Thứ để dành cho các chương sau |
| `docs/features/` | Luật và số của từng tính năng, mỗi tính năng một thư mục |
| `docs/tu-dien.md` | Tên trong game đi với tên trong code |
| `docs/skill.md` | Skill đang dùng, skill để dành |
| `backlog/` | Bảng việc |
| `game/` | Dự án Godot |
| `art/` | File Blender, hình và âm thanh gốc |
| `tools/` | Lệnh kiểm tra dự án, đo hình, đóng gói bản chơi |
| `licenses/` | Giấy phép của các skill tải về |
