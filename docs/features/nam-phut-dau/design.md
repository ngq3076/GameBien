# Năm phút đầu

**Status:** implemented · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Bản chơi thật đầu tiên của game. Nó phải trả lời một câu trước khi làm tiếp bất cứ thứ gì: **đọc dòng máu để lừa bầy săn có vui không, và nhìn có đẹp không.**

## Người chơi trải qua gì

| Nhịp | Chuyện xảy ra | Học được | Nói cho biết bằng |
| --- | --- | --- | --- |
| 1. Vũng Ấm | Một con vi khuẩn trong nước tối, hai Hạt Trôi ở gần | Bấm là ăn, ăn đủ hai con thì tách đôi | Chỉ có hai đốm xanh sáng lên |
| 2. Bãi Sạn | Bơi ra khỏi chỗ an toàn | Mỗi cú bấm là một mùa | Ba đốm sáng quay ở ô bơi tới được |
| 3. Trước Khe | Bầy Mút chắn khe. Một con cá bị thương trôi qua, bầy bỏ khe đuổi theo máu của nó | Máu trôi theo dòng, bầy săn đi theo máu | Xem chuyện xảy ra với kẻ khác trước |
| 4. Khoảng Trời | Nắng rọi xuống, một đàn cá nhỏ rẽ ra khi mình tới | Không học gì. Đây là chỗ để thở | Nhạc mở ra, máy quay lùi lại |
| 5. Khe Thứ Hai | Bầy lớn hơn chắn khe, không có con cá nào giúp nữa | Tự tạo máu để kéo bầy đi | Xem trước mùa sau |
| 6. Khe Đá | Tới nơi an toàn, cả khe sáng lên | Mình đã làm được | Âm thanh và ánh sáng |
| 7. Cửa Vực | Máu mình để lại đã trôi xuống vực. Kẻ Nuốt chui lên | Biển nhớ những gì mình làm | Máy quay lùi ra cho thấy mình nhỏ cỡ nào |

Bài ở nhịp 5 có hơn một lời giải: ăn ở Thềm Rêu cho máu trôi về Hốc Cụt, hoặc hy sinh vài con ở Bậc Nắng cho bầy no rồi lẻn qua.

## Người dẫn đường

Hai câu mở đầu nói mình là ai và đích ở đâu, bấm để đọc tiếp. Sau đó lúc nào cũng có một câu dẫn, một việc cần làm và một mũi tên, trong khung ở đáy màn hình. Tới Khe Thứ Hai thì chỉ nói cái đích. Loanh quanh 2 mùa thì nhắc máu trôi theo nước, 5 mùa thì chỉ thẳng Thềm Rêu. Bị cắn thì nói vì sao. Mũi tên không bao giờ chỉ vào chỗ bước tới là bị cắn, có phép thử giữ điều này. Code ở `game/ui/guide.gd`, chữ ở nhóm `guide` và `task`.

## Luật bản này dùng

- Mỗi cú bấm là một mùa. Bấm chỗ mình đang đứng là chờ, có mồi thì ăn.
- Rê chuột vào ô nào thì thấy đúng những gì sẽ xảy ra nếu bấm. Xem trước và chơi thật chạy cùng một đoạn code, có phép thử giữ cho hai thứ không bao giờ lệch nhau.
- Vết, bầy săn và mồi theo cột "Bản đang chơi" ở [Vết trong nước](../vet-nuoc/design.md) và [Quái](../quai-va-doi-thu/design.md). Mười sáu ô nằm ở [Bản đồ](../ban-do/design.md).
- Bị bắt thì mất nửa đàn, làm tròn lên. Con cuối cùng chết thì nước trả lại một con ở chỗ an toàn gần nhất, không có màn thua.
- Khe Đá chỉ nhận đàn có ít nhất **3 con**. Ít hơn thì người dẫn đường chỉ chỗ còn mồi.
- Kẹt lâu thì một con cá bị thương khác trôi qua để giúp. Máy đã thử 40 thế cờ lộn xộn, thế nào cũng còn đường tới đích trong 30 mùa.

## Hình và màu

Mỗi màu dưới đây chỉ có một nghĩa, không dùng để trang trí:

| Màu | Nghĩa | Hình đi kèm, để người mù màu vẫn đọc được |
| --- | --- | --- |
| Vàng ấm | Mình | Nhân tròn sáng ở giữa |
| Xanh bạc hà | Ăn được | Con sứa bốn cánh, có râu |
| Đỏ | Máu và kẻ săn | Khói cuộn; thân dài có hai hàng đốm |
| Xanh nhạt | Đi được, và hướng nước chảy | Ba đốm quay, viền chấm, mũi tên trôi |
| Trắng tím lạnh | Máy. Chỉ có ở vòng đá quanh Cửa Vực | Nháy đều |

Nền dựng bằng Blender ở `art/zone_1/`, sinh vật vẽ bằng shader trong `game/ui/shaders/`, tiếng động tạo bằng công thức ở `art/sound/`. Nhạc thì từ Bản 4.4 dùng nhạc cụ thu thật, xem [Âm thanh](../am-thanh/design.md).

## Cách kiểm

| Kiểm gì | Bằng |
| --- | --- |
| Luật, hai bài đố, xem trước đúng như thật | `game/tests/test_first_minutes.gd` |
| Màn hình có đúng bằng luật không, kể cả khi bấm bừa 60 mùa | `film.gd` với `steps=random:60:7`, có sẵn trong `tools/kiem_tra.py` |
| Chơi được trên màn cảm ứng | `film.gd` với `touch=yes`, có sẵn trong `tools/kiem_tra.py` |
| Nhìn cả bản từ đầu tới cuối | `game/tests/film.gd` tự chơi và chụp lại |
| Thứ cần thấy có nổi khỏi nền, kể cả với người mù màu | `python tools/soi_hinh.py <thư mục ảnh>` |
| Mở lên có chơi được không | `python tools/dong_goi.py` rồi bấm đúp `build/NamPhutDau.html` |

## Sau đó

Đàn bị Kẻ Nuốt đánh tan, sang [Nuôi đàn](../nuoi-dan/design.md).

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn `main.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn lúc màn đầu vừa hiện | 0,6 giây đầu chưa nhận bấm, để cú bấm thừa từ màn trước không trúng nút nào |
| Bấm hai nút ở màn đầu liền nhau | Chỉ nút đầu được tính. Riêng Hướng dẫn chơi thì đọc xong chọn tiếp được |
| Bấm lúc đang diễn | Diễn nhanh hơn, hết diễn thì trở lại tốc độ thường |
| Chơi lại hoặc đóng game giữa chừng | Ván lưu ở mùa vừa xong vẫn còn, màn đầu có nút chơi tiếp |

## History

- 2026-12-24: phải có 3 con mới vào được Khe Đá, để chặng sau có đàn thật mà nuôi.
- 2026-12-24: thêm người dẫn đường. Trước đó lời nhắc chữ nhỏ, đứng yên 8 giây mới hiện, và rê chuột là không hiện nữa.
- 2026-12-24: đoạn kết nhìn rõ đàn hơn, mép máu sáng hơn, thử xong màn cảm ứng. Luật không đổi.
- 2026-12-24: dựng xong bản đầu tiên. Máy đi thẳng một mạch thì hết 12 mùa, gần hai phút kể cả đoạn kết. Người chơi lần đầu mất bao lâu thì chưa đo.
