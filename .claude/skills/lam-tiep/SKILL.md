---
name: lam-tiep
description: Làm việc kế tiếp trên bảng việc của dự án game này. Dùng khi người dùng nói "làm tiếp", "tiếp tục", "làm việc tiếp theo", "giờ làm gì", hoặc mở phiên mới mà không nêu việc cụ thể.
---

# Làm tiếp

Mỗi lần gọi làm đúng một việc, từ lúc nhận tới lúc chạy được.

## 0. Đọc thứ tự ưu tiên, lộ trình và bàn giao

Đọc bảng Thứ tự ưu tiên ở đầu `CLAUDE.md`. Mở `docs/lo-trinh.md` để biết đang ở mốc nào, rồi `docs/ban-giao.md`. Mục Còn lại còn gì thì làm tiếp từ đó, theo đúng thứ tự, không quét lại cả dự án. Mục đó trống thì sang bước 1.

## 1. Chọn việc

```bash
backlog task list -s "In Progress"
backlog task list --ready
```

- Có việc đang dở thì làm nốt việc đó.
- Không có thì lấy việc sẵn sàng có số nhỏ nhất.
- Việc mang nhãn `cổng` có phần chỉ người thiết kế làm được. Làm hết phần của mình, nói họ cần thử gì, mở bằng lệnh nào, để ý điều gì, rồi dừng.
- Máy chưa có lệnh `backlog` thì việc đầu tiên là file `task-1` trong `backlog/tasks/`. Đọc thẳng file đó.

Nói một câu cho người thiết kế biết việc này sẽ ra cái gì.

## 2. Đọc trước khi viết

- `backlog task view <số>`: mô tả và tiêu chí xong. Còn câu hỏi chưa trả lời thì hỏi luôn, rồi ghi lại bằng `backlog task answer <số> <câu thứ mấy> "..."`.
- Mọi `design.md` mà việc đó trỏ tới.
- Việc có hình, hiệu ứng, con vật, cảnh hay tiếng: mở `docs/tai-nguyen.md`, xem dòng của bản đang làm ở bảng Theo từng bản. Có món hợp thì dùng, không có thì mới tự làm.
- Phần Chờ duyệt trong `docs/GDD.md`. Mục nào việc này đụng tới mà chưa chốt thì hỏi chốt luôn.
- Phần code trong `game/` mà việc này đụng vào.

Sổ thiết kế thiếu số hay thiếu luật thì đề xuất một phương án kèm lý do, hỏi gọn trong một lần. Được duyệt thì ghi vào `design.md` rồi viết code luôn tới lúc giao, không xin duyệt thêm (D-096).

## 3. Nhận việc

```bash
backlog task edit <số> -s "In Progress" --plan "3 tới 5 bước ngắn"
```

## 4. Làm

- Việc đổi thứ nhìn thấy trên màn hình thì dừng ở ảnh vẽ thử, đưa người thiết kế duyệt trước, theo Bậc 2 của `CLAUDE.md`. Mọi việc đổi luật hay game thì đi đủ sáu bước ở Bậc 1.
- Luật chơi vào `game/systems/`, số vào `game/data/`, test vào `game/tests/`.
- Viết test cho luật trước, dựng màn hình sau.
- Nảy ra ý ngoài phạm vi thì `backlog draft create "..."` rồi làm tiếp.

## 5. Kiểm

```bash
python tools/kiem_tra.py
godot --path game --fixed-fps 24 --script res://tests/film.gd -- out=<thư mục> every=1.0
```

- Lệnh thứ hai cho máy tự chơi và chụp lại. Việc có phần nhìn thấy được thì đi hết skill `soi-game`, không chỉ liếc một ảnh.
- Cần chụp riêng một cảnh thì dùng `res://tests/screenshot.gd -- res://ten-canh.tscn ten-anh`, ảnh nằm ở `game/.screenshots/`.
- Tích từng tiêu chí đã thấy đúng: `backlog task edit <số> --check-ac 1`.
- Tiêu chí cần người thiết kế thử thì để trống, nói rõ họ cần làm gì.

## 6. Khép việc

Dùng skill `ket-phien`.
