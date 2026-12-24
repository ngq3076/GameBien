# Âm thanh

**Status:** implemented · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Nhắm mắt vẫn phải biết phái nào vừa ra chiêu, và nghe thấy nguy trước khi nhìn thấy nguy.

## Mỗi phái một nhạc cụ

| Ai | Nhạc cụ | Cách chơi | Vì sao |
| --- | --- | --- | --- |
| Chưa lên phái | Ly thủy tinh miết tay | Một hai nốt lẻ | Còn mỏng, chưa thành hình |
| Rễ Xương | Kalimba trầm, kèm tiếng xương gõ | Thưa, khô, đi xuống | Thanh kim loại nảy trên gỗ, nghe như gõ vào xương |
| Mai Đá | Đàn ống trầm | Từng khối ngân dài, vào từ từ | Nặng, đứng yên |
| Mũi Lao | Đàn hạc cao | Chạy nhanh, đi lên | Lao vút |

Mới mọc thân thì mượn luôn nhạc cụ của phái mình sẽ thành. Mọi câu nhạc nằm trong năm nốt Mi, Fa thăng, Sol thăng, Si, Đô thăng, nên câu nào chồng lên câu nào cũng thuận tai.

Phái nào có thêm về sau thì phải khác ba phái này ở cả ba điểm: cao hay trầm, ngắn hay ngân, thưa hay dày.

## Khi nào nghe gì

| Lúc | Nghe |
| --- | --- |
| Đang chọn một nhóm | Câu nhạc của nhóm đó. Chuyển qua lại nhanh thì chưa đổi, đợi 1,2 giây |
| Bấm chọn nhóm | Tiếng gọi ngắn của phái, nhỏ |
| Lên phái, Đột kích, Rút xương, Khép tổ | Tiếng gọi ngắn của phái, to |
| Bầy săn ở kề nhóm đang chọn | Hai nốt sát nhau cọ vào nhau, thêm nhịp tim. Câu nhạc lùi xuống còn một phần năm |
| Bầy săn cách hai ô, hoặc kề một nhóm khác | Như trên nhưng thoáng qua |
| Xếp đội hình trước trận | Ba nhạc cụ luân phiên |
| Trong trận | Trống. Nó còn dưới nửa Máu, hoặc vừa bấm Dốc sức, thì đàn ống và đàn hạc cùng dâng lên |
| Ra lệnh trong trận | Dồn do Rễ Xương xướng, Giữ do Mai Đá, Vòng sườn do Mũi Lao. Phái đó ngã hết rồi thì im |

Luật tính xong một mùa là nhạc đổi ngay, lúc đó cả đàn còn chưa bơi. Vì vậy tai biết trước mắt.

## Nghe lâu không chán

- Không chạy vòng giai điệu. Mỗi phái có 6 câu, mỗi lần chọn một câu, không lấy lại ba câu vừa nghe.
- Giữa hai câu chừa 4 tới 10 giây. Cứ năm câu thì nghỉ 16 tới 30 giây.
- Tiếng gọi xa trước nằm trong vòng nền 48 giây nên lần nào cũng y như cũ. Giờ tách ra bốn tiếng, 35 tới 90 giây mới có một.

`test_music.gd` cho mỗi phái hát suốt 15 phút: không câu nào quay lại trong vòng 30 giây, và hơn một phần ba thời gian là im.

## Âm lượng

Trong menu có hai nút riêng, Nhạc và Tiếng động, mỗi nút bốn mức: to, vừa, nhỏ, tắt. Tiếng gọi của phái và nhịp tim báo nguy nằm bên Tiếng động, nên tắt nhạc vẫn không mất thông tin nào.

Độ to của câu nhạc được cân bằng máy, lấy giữa hai thước A và LUFS. Chỉ theo một thước thì đàn ống to gấp bốn đàn hạc.

## Nằm ở đâu

- Nhạc cụ thu thật, CC0: `art/sound/instruments/`, nguồn ghi trong `NGUON.txt`.
- Soạn câu nhạc: `art/sound/build_music.py`. Tiếng động và vòng nền bằng công thức: `art/sound/build_sounds.py`.
- Số: `game/data/music.json`. Chọn câu: `game/ui/music.gd`. Phát tiếng: `game/ui/sound_board.gd`.

## Chưa biết

- Claude soạn và cân bằng số đo, chưa nghe bằng tai. Hay hay dở, có hợp không, phải người thiết kế nghe.
- Kiểu nhạc và cặp phái với nhạc cụ là Claude chọn, người thiết kế chưa chốt.

## History

- 2026-12-24: trang mới, Bản 4.4.
