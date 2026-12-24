# Bàn giao: đọc trang này trước, khỏi quét lại dự án

**Dừng lúc 11 giờ ngày 24/12/2026**, người thiết kế bảo tạm nghỉ vì sắp hết quota. Phiên sau họ chỉ gõ "Tiếp tục": làm từ mục Còn lại, theo đúng thứ tự.

**Không thấy `game/ui/stage.gd`?** Thư mục này còn là bản cũ. Bản mới là `GameBien.zip` nằm cạnh thư mục. Mở PowerShell ở thư mục dự án, chạy hai lệnh dưới, xong thì `git status` phải sạch:

```
Expand-Archive ..\GameBien.zip .. -Force
python tools\don_dep.py
```

## Đang làm dở việc gì

Nguyên văn: "t cần một dự án thực sự chứ plan cao xa quá mà ra dự án không xứng, lệch, nhỏ và thô hẳn so với plan thì không được. Giờ bạn là kỹ sư trưởng rồi, tôi chỉ là trợ lý góp ý thôi." Họ đã trả lời 24 câu hỏi, kết quả là D-028 tới D-041 trong [GDD](GDD.md).

| Việc của đợt này | Tới đâu |
|---|---|
| 1. Chọn bộ quy tắc thiết kế, biến thành bước tự soi | Xong: 5 skill của gamestack, skill `soi-game`, `tools/soi_hinh.py` |
| 2. Gọt kế hoạch và bảng việc | Xong, cả ở đây lẫn trên bản web |
| 3. Dựng Bản 1, [Năm phút đầu](features/nam-phut-dau/design.md) | Chơi được từ đầu tới cuối, đã đóng thành một file html và gửi trong chat |
| 4. Kiểm lần cuối và quay phim | **Đang dở**, xem ngay dưới |

## Còn lại, làm đúng thứ tự

1. Quay lại phim cả ván, khoảng 15 phút máy chạy. Lần trước bị dừng giữa chừng:
   `godot --path game --write-movie phim.avi --fixed-fps 30 --script res://tests/film.gd -- out=<thư mục> every=1.0 until=112`
2. `python tools/soi_hinh.py <thư mục>` cho cả ván. Mới đo 39 giây đầu (đạt), chưa đo từ Khoảng Trời tới hết bằng màu đỏ mới.
3. Nhìn ảnh, trả lời mười hai câu của `soi-game`. Câu 6 và 9 chỉ người thiết kế trả lời được.
4. Kiểm phần tiếng của phim. Tiếng mới được đo bằng số, chưa ai nghe.
5. Đổi phim ra mp4, cắt đoạn kết đứng yên, gửi trong chat.
6. Thử chạm màn hình cảm ứng: chạm lần đầu là xem trước, chạm lại mới đi. Có code, chưa thử.
7. Tích tiêu chí 4 của việc 49 rồi đóng việc đó.
8. Hỏi người thiết kế ba câu của việc 50, có thể họ đã chơi rồi. **Chưa có câu trả lời thì chưa làm Bản 2.**

Sau đó là Bản 2 tới Bản 7, xem mục Các bản của [GDD](GDD.md). Việc cụ thể tới Bản 4 đã nằm trên bảng. Trước Bản 2 phải hỏi hai mục đầu của bảng Chờ duyệt.

## Đã định trước đây, nay đổi

| Từng định | Nay | Vì sao |
|---|---|---|
| Mười chặng, 46 việc, map xám trước | Bảy bản, bản nào cũng mở lên chơi được. Việc cũ ở `backlog/archive` | Có 43.000 chữ thiết kế mà mới 62 dòng code |
| Bản đầu có Vết và Cơ quan | Bản 1 chỉ có Vết, Cơ quan sang Bản 5 | Lõi phải vui trước rồi mới thêm |
| Ván đầu từ 8 giờ, chín phái | 60 tới 90 phút một vòng, 5 phái, 2 vùng. Phần còn lại ở [Kho](kho.md) | Mỗi tuần có 8 giờ, chỉ làm đẹp được chừng đó |

## Đã chọn gì, vì sao không chọn khác

| Đã chọn | Thay vì | Lý do |
|---|---|---|
| Lõi là bàn cờ nước, cho thấy trước mùa sau | Quản lý bầy hàng trăm con | Máu trôi và kẻ săn theo máu là ý riêng nhất của game, một phút là hiểu |
| Cả vết xuôi một ô rồi phai 1 | Chia đôi vết như sổ cũ | Nhìn đám máu là đoán được mùa sau nó ở đâu |
| Xem trước gọi chung hàm với chơi thật | Tính riêng cho phần xem trước | Game nói trước điều gì thì điều đó phải xảy ra |
| Sinh vật vẽ bằng shader | Mô hình AI 3D | Phát sáng, uốn lượn được, nhẹ. Tripo để dành cho tượng, xác, di tích |
| Nền render sẵn bằng Blender | Vẽ tay, ghép ô | Gần như phim tài liệu, dời một ô là dựng lại được |
| Đỏ sáng hơn, có mép hồng | Đỏ thẫm | Người mù màu đỏ nhìn đỏ thẫm thành đen |
| Đóng thành một file html | File exe | Máy người thiết kế có App Control, có thể chặn exe lạ |
| Giữ Godot, trận đánh ở màn riêng | Web bằng Three.js, đánh ngay trên bản đồ | Claude từng đề xuất, người thiết kế không chọn. Đừng đề xuất lại |

## Chỗ dễ vấp

- Render nền cả ảnh 4K thì hết RAM. `build_sea_floor.py` đã chia 2 × 2 mảnh, mất khoảng 25 phút.
- Ba file `game/art/zone_1/*.import` để nén mất dữ liệu ở 0,92. Để mặc định thì file html nặng gấp đôi.
- Tiếng vòng chỉ bật sau cú bấm đầu, vì trình duyệt cấm bật trước.
- Sửa phần diễn thì chạy `film.gd` với `steps=random:60:7`: nó so màn hình với luật sau mỗi mùa.

## Riêng cho Claude chạy trên mây

- Bản làm việc `/home/claude/kit/GameBien`. Đồ nghề ở `/home/claude/tools/`: `godot/`, `bl/bin/python` (có Blender), `node_modules/.bin/backlog`. Script phụ ở `/home/claude/kit/phu-tro/`, script nén là `/home/claude/kit/pack.py`. Mất hết thì dựng lại từ `GameBien.zip`.
- Không có màn hình thì chạy Godot qua `xvfb-run -a -s "-screen 0 1280x720x24"`, khoảng 4 tới 5 hình mỗi giây.
- Máy người thiết kế: `D:\Myfile\Project\GameBien`. Ở đó mới có `CLAUDE.md`, trang này và `build/`, còn lại vẫn là commit `5821f5e`. Họ chưa sửa gì.
- Bản web: https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE
