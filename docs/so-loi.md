# Sổ lỗi

Mỗi lỗi một dòng, ghi theo cách ở [Kiểm thử](kiem-thu.md). Mục đích là thấy lỗi hay sinh ra ở khâu nào, để chặn từ khâu đó.

| Mã | Tìm ra | Người chơi thấy gì | Gốc | Sinh ra ở khâu | Vì sao lọt | Giờ bắt ở đâu |
|---|---|---|---|---|---|---|
| L-001 | Người thiết kế, bản 4.5 | Chơi lại rồi bấm qua màn chia điểm: biển mất, có nhóm 4, 5, 6 tên `<null>`, nút hiện hai lần | Bấm hai lần lúc máy khựng thì cả hai cú tới cùng một hình, và màn nuôi đàn bị dựng hai lần. Chưa ai quy ước nút một chiều chỉ được nhận một lần. Chặng một có chốt chặn, lúc chép sang chặng hai thì sót | Thiết kế, rồi sơ suất khi chép | Test gọi thẳng tín hiệu của nút đúng một lần, không bao giờ bấm như tay người | `game/tests/every_button.gd` ở chỗ points, luật đổi màn trong `tools/kiem_tra.py` |
| L-002 | Người quậy, 4.5 | Bấm cho nhanh lúc mở đầu thì cả game chạy nhanh 2,6 lần tới hết mùa sau | Tốc độ là thứ dùng chung cả game, bật ở một nơi, tắt ở nơi khác, và có đường không đi qua chỗ tắt | Thiết kế code | Máy tự chơi luôn đợi tới lượt mới bấm, không bao giờ sốt ruột | `game/tests/watch.gd` xem tốc độ, `tools/kiem_tra.py` giữ số nơi được đổi |
| L-003 | Người quậy, 4.5 | Bật Chữ to trong trận rồi tạm dừng hay đổi cửa sổ thì tên nhóm và lời báo biến mất | Hàm vẽ sửa luôn dữ liệu nó đang vẽ, vẽ lần hai thì dữ liệu đã khác | Viết code | Chưa test nào vừa bật Chữ to vừa dừng giữa trận | Luật hàm vẽ trong `tools/kiem_tra.py`, `game/tests/monkey.gd` |
| L-004 | Chơi lại mười lần, 4.5 | Không thấy ngay. Mỗi lần chơi lại ở màn chia điểm bỏ sót 32 thứ trong bộ nhớ, chơi lâu thì nặng dần | Các bảng được tạo sẵn từ đầu nhưng chỉ gắn vào màn khi bắt đầu chơi, rời đi sớm thì không ai dọn | Thiết kế code | Chưa có phép đo nào sau khi rời màn | Phần chơi lại mười lần của `game/tests/every_button.gd` |
| L-005 | Rà theo gốc của L-001 | Bấm đúp Lùi một mùa mất hai lượt, mà lượt lùi có hạn | Không hỏi trước xem thứ có hạn thì bấm đúp tính mấy lần | Thiết kế | Như L-001 | Câu 7 trong `docs/kiem-thu.md`, chỗ fallen của `game/tests/every_button.gd` |
| L-006 | Rà theo gốc của L-001 | Đang bấm dồn cho qua cảnh diễn thì cú bấm rơi trúng nút vừa hiện, có thể là Làm lại từ đầu | Game cho bấm để tua nhanh, rồi lại đặt nút không quay lại được ngay dưới chuột | Thiết kế | Chưa có câu hỏi này trong bất kỳ trang thiết kế nào | Câu 3 trong `docs/kiem-thu.md`, `game/tests/watch.gd` xem lựa chọn mới có lớp che chưa |
| L-007 | Rà theo gốc của L-001 | Bấm Bắt đầu rồi bấm ngay Tập đánh lúc màn đầu đang tan thì nhảy sang trận tập | Nút đang mờ dần vẫn nhận bấm, và mười lăm chỗ tự đổi màn, không chỗ nào biết đang đổi dở | Thiết kế code | Như L-001 | Cặp nút bấm liền nhau trong `game/tests/every_button.gd`, và `tools/kiem_tra.py` chỉ cho `game/ui/passage.gd` đổi màn |

## Nhìn cả sổ

- **Sáu trong bảy lỗi sinh ra từ khâu thiết kế**, chỉ L-003 là do viết code ẩu. Năm trong sáu lỗi đó (trừ L-004) thiếu cùng một câu hỏi: người chơi làm khác điều mình nghĩ thì sao. Vì vậy cửa 1 giờ là bắt buộc.
- **Lỗ hổng lớn nhất của phần kiểm cũ:** máy tự chơi quá ngoan. Nó đợi đúng lúc, bấm một lần, và đi đúng đường.
