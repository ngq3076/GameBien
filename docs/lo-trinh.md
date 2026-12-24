# Lộ trình

**Mở trang này đầu tiên để biết đang ở đâu.** Trang này chỉ ghi thứ tự và tiến độ. Bản nào gồm những gì nằm ở [Các bản](GDD.md#các-bản), tiêu chí từng việc nằm ở `backlog/`, chuyện đang dở và lý do nằm ở [Bàn giao](ban-giao.md).

## Đang ở đây

**Bản 1 đã xong phần của máy. Đang chờ cổng 50:** người thiết kế chơi rồi trả lời ba câu. Góp ý đầu tiên, 24/12: "cần một sự dẫn dắt rõ ràng hoặc hướng dẫn vì ban đầu không biết nên làm gì. thêm thoại dẫn dắn". Đã thêm người dẫn đường (`ban-1.1`), đang chờ chơi lại.

## Đường chính

Dấu: ✓ xong, ▶ đang ở đây, ○ chưa tới, ⛩ cổng cần người thiết kế.

| | Mốc | Việc | Xong thì có gì | Dấu mốc trong git |
|---|---|---|---|---|
| ✓ | Bản 1. Năm phút đầu | 49 | Chơi trọn từ vi khuẩn tới Khe Đá, chuột hoặc cảm ứng | `ban-1` |
| ✓ | Bản 1.1 Người dẫn đường | 50 | Lời dẫn, việc cần làm, mũi tên chỉ chỗ | `ban-1.1` |
| ▶⛩ | Cổng Bản 1 | 50 | Ba câu trả lời: lúc nào thấy khôn, dừng lại nhìn, muốn tắt | |
| ○ | 2.1 Ba nhóm trên một bàn cờ | 51 | Mỗi mùa ba nước đi, xem trước cả ba cùng lúc | `ban-2.1` |
| ○ | 2.2 Đầu đàn có tên | 52 | Ba con khác dáng, chết thì mất chiêu, có con kế thừa | `ban-2.2` |
| ○ | 2.3 Hai phái đầu | 53 | Đột kích và Rút xương | `ban-2.3` |
| ○ | 2.4 Ba thế cờ | 54 | Mỗi thế giải được theo hai đường | `ban-2.4` |
| ○⛩ | Cổng Bản 2 | 55 | Người thiết kế kể được hai phái khác nhau chỗ nào | `ban-2` |
| ○ | 3.1 Luật trận ba hàng | 56 | Trận chạy trong game, khớp `tools/tran_dau.py` | `ban-3.1` |
| ○ | 3.2 Kẻ Nuốt | 57 | Ba đòn, báo trước một nhịp | `ban-3.2` |
| ○ | 3.3 Màn trận đánh | 58 | Đẹp ngang bản đồ | `ban-3.3` |
| ○ | 3.4 Đầu đàn đổi hình | 59 | Phần thưởng nhìn thấy được | `ban-3.4` |
| ○⛩ | Cổng Bản 3 | 60 | Thua thì biết vì sao | `ban-3` |
| ○ | 4.1 Nối thành một mạch | 61 | Mười lăm phút liền | `ban-4.1` |
| ○ | 4.2 Lưu game | 62 | Tắt giữa chừng, mở lại đúng chỗ | `ban-4.2` |
| ○ | 4.3 Nhạc từng phái | 63 | Mỗi phái một nhạc cụ | `ban-4.3` |
| ○⛩ | Cổng Bản 4 | 64 | Năm người lạ chơi thử | `ban-4` |
| ○ | Bản 5, 6, 7 | nháp 12, 13, 14 | Chia việc nhỏ sau cổng Bản 4 | |

Hai việc lặt vặt không chặn đường chính: cài công cụ trên máy (1), sao lưu lên GitHub riêng tư (2).

## Mỗi khi xong một mốc

1. `python tools/kiem_tra.py` báo 0 hỏng. Có phần nhìn thấy được thì qua `soi-game` và `python tools/dong_goi.py`.
2. Ở trang này: đổi dấu của mốc vừa xong, dời ▶, sửa mục Đang ở đây. Cập nhật [Bàn giao](ban-giao.md).
3. Commit, tên bắt đầu bằng tên mốc, rồi `git tag -a <dấu mốc> -m "<ra được gì>"`.

Muốn xem lại bản cũ: `git switch --detach ban-1`. Quay về: `git switch main`.

## Nhánh phụ

Nảy ra ý mới giữa chừng thì không chen vào đường chính:

1. Ghi vào nháp: `backlog draft create "..."`, rồi bàn với người thiết kế.
2. Chốt làm thì mở nhánh `git switch -c phu/<tên-ngắn>` từ mốc gần nhất và thêm một dòng vào bảng dưới.
3. Thử thấy hay thì nhập vào `main`, thêm một thứ thì bớt một thứ. Không hay thì ghi lý do rồi để đó, không xóa nhánh.

| Nhánh | Ý | Rẽ từ | Tình trạng |
|---|---|---|---|
| Chưa có nhánh nào | | | |

## Chờ người thiết kế quyết

| Trước mốc | Câu hỏi |
|---|---|
| 2.1 | Ba câu của cổng Bản 1, và đi tiếp hay sửa lõi |
| 2.2 | Đầu đàn chết thì 3 mùa sau mới có con kế thừa, được không |
| 2.3 | Hai phái đầu là Mũi Lao và Rễ Xương, được không |
| 4.3 | Có thêm nút chỉnh riêng nhạc và tiếng động không. Kế hoạch cũ có, kế hoạch mới bị rơi |
| 4, cổng | Có giữ tiêu chí 60 hình mỗi giây trên laptop không. Cũng bị rơi như trên |
