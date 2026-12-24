---
name: soi-game
description: Bước tự soi bắt buộc trước khi nói một bản chơi, một màn hình hay một con vật mới là xong. Dùng khi vừa dựng xong phần nhìn thấy được, khi người thiết kế nói "nhìn thô", "rối", "không hiểu phải làm gì", hoặc trước mỗi cổng.
---

# Soi game

Bản kế hoạch hay không cứu được một bản chơi thô. Skill này biến kinh nghiệm của dân làm game thành những câu hỏi trả lời được bằng cách nhìn và đo, không bằng cảm giác của người vừa làm ra nó.

## Cách làm

1. **Quay lại:** cho máy tự chơi và chụp.
   `godot --path game --fixed-fps 24 --script res://tests/film.gd -- out=<thư mục> every=1.0`
2. **Đo:** `python tools/soi_hinh.py <thư mục>`. Mọi mục phải đạt.
3. **Nhìn:** mở ít nhất tám ảnh trải đều từ đầu tới cuối, ở cỡ thật, rồi trả lời bảng dưới. Chưa mở ảnh thì chưa được trả lời.
4. **Sửa rồi quay lại từ bước 1.** Câu nào còn "không" thì bản đó chưa xong. Không sửa được thì nói thẳng với người thiết kế là còn câu nào.

## Mười hai câu

| | Câu hỏi | Trượt khi |
|---|---|---|
| **Nhìn** | | |
| 1 | Che hết chữ, liếc một giây có chỉ ra ngay mình ở đâu, ăn được gì, sợ cái gì? | Phải tìm |
| 2 | Tô đen mỗi con vật, còn nhận ra con nào là con nào? | Hai con trùng bóng |
| 3 | Chỗ sáng nhất màn hình có phải chỗ quan trọng nhất? | Nền hoặc đồ trang trí sáng hơn |
| 4 | Bốn màu tín hiệu có đang bị dùng cho việc khác không? | Có vật trang trí màu vàng ấm, đỏ, hay bạc hà |
| 5 | Đặt cạnh ảnh của bản trước, có chỗ nào tụt xuống không? | Có một con hay một góc thô hơn hẳn phần còn lại |
| **Hiểu** | | |
| 6 | Người không đọc chữ nào có tự tìm ra việc phải làm trong 60 giây? | Phải nhờ chữ mới biết |
| 7 | Luật mới có được thấy xảy ra với kẻ khác trước khi nó xảy ra với mình? | Lần đầu gặp là lần đầu bị phạt |
| 8 | Mỗi đoạn dạy đúng một điều mới? | Hai điều một lúc |
| 9 | Lúc thua, người chơi nói được vì sao trong 5 giây? | "Tự nhiên chết" |
| **Cảm** | | |
| 10 | Bấm vào là có phản hồi ngay, cả hình lẫn tiếng, trước khi con vật kịp di chuyển? | Bấm xong phải chờ mới thấy gì |
| 11 | Hiệu ứng mạnh nhất có được để dành cho chuyện lớn nhất? | Việc vặt cũng rung màn hình |
| 12 | Có một chỗ người chơi muốn dừng tay để ngắm? | Không có, hoặc có mà bị thứ khác cắt ngang |

Thêm khi có trận đánh: mỗi đòn nặng phải báo trước bằng dáng, bằng tiếng và bằng chỗ sắp trúng. Xem `combat-design`.

## Cần sâu hơn

Mỗi nhóm có một skill tiếng Anh đầy đủ lý do và ví dụ: `art-direction-and-readability`, `onboarding-and-teaching`, `game-feel-and-juice`, `ui-ux-and-feedback`, `combat-design`. Đọc `CHECKLIST.md` của skill đó khi một câu bị trượt mà chưa biết sửa thế nào. Phần nói về nội dung sinh tự động hàng loạt thì bỏ qua, dự án này làm bằng tay.

## Sau khi đạt

Đạt mười hai câu chỉ có nghĩa là không thô. Vui hay không thì chỉ người chơi trả lời được: gửi bản chơi cho người thiết kế, hỏi ba câu và ghi lại nguyên văn.

1. Lúc nào bạn thấy mình khôn?
2. Lúc nào bạn dừng lại để nhìn?
3. Lúc nào bạn muốn tắt?
