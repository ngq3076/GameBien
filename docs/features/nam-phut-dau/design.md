# Năm phút đầu

**Status:** implemented · **Updated:** 2026-12-27 · [GDD](../../GDD.md)

> Bản 5.2 đổi cảnh cuối và sáu chỗ cho rõ. Vì sao đổi thì xem [Nuôi đàn](../nuoi-dan/design.md).

Bản chơi thật đầu tiên của game. Nó phải trả lời một câu trước khi làm tiếp bất cứ thứ gì: **đọc dòng máu để lừa bầy săn có vui không, và nhìn có đẹp không.**

## Màn vừa tải xong

Từ 5.2.13 (D-102). Nền tối gần như trống, không dạy gì. Có tên The Abyss, ba câu mô tả, nút **Khởi động**, nút **Cài đặt** và hai nút chọn tiếng.

- Cài đặt ở đây gồm lời dẫn, nhạc, tiếng động, rung, chữ to, trận thong thả, lia bằng mép, đồ họa, tốc độ một mùa. Cùng một chỗ lưu với phần Tạm dừng.
- Lần đầu mở thì theo tiếng của máy: máy tiếng Việt ra tiếng Việt, máy khác ra tiếng Anh. Người đã chơi bản cũ thì giữ tiếng Việt. Đã bấm chọn thì theo lựa chọn đó mãi.
- Bấm Khởi động thì sang màn đầu có Bắt đầu chơi, Tập đánh, Hướng dẫn chơi. Từ màn đó mở Tạm dừng, chọn Về màn đầu, thì quay lại đây để đổi tiếng.

## Người chơi trải qua gì

| Nhịp | Chuyện xảy ra | Học được | Nói cho biết bằng |
| --- | --- | --- | --- |
| 1. Vũng Ấm | Một con vi khuẩn trong nước tối, hai Hạt Trôi ở gần | Bấm là ăn, ăn đủ hai con thì tách đôi | Chỉ có hai đốm xanh sáng lên |
| 2. Bãi Sạn | Bơi ra khỏi chỗ an toàn | Mỗi cú bấm là một mùa | Ba đốm sáng quay ở ô bơi tới được |
| 3. Trước Khe | Bầy Mút chắn khe. Một con cá bị thương trôi qua, bầy bỏ khe đuổi theo máu của nó | Máu trôi theo dòng, bầy săn đi theo máu | Xem chuyện xảy ra với kẻ khác trước |
| 4. Khoảng Trời | Nắng rọi xuống, một đàn cá nhỏ rẽ ra khi mình tới | Không học gì. Đây là chỗ để thở | Nhạc mở ra, máy quay lùi lại |
| 5. Khe Thứ Hai | Bầy lớn hơn chắn khe, không có con cá nào giúp nữa | Tự tạo máu để kéo bầy đi | Xem trước mùa sau |
| 6. Khe Đá | Tới nơi an toàn, cả khe sáng lên | Mình đã làm được | Âm thanh và ánh sáng |
| 7. Cửa Vực (5.2) | Máu mình để lại đã trôi xuống vực và đánh thức Kẻ Nuốt. Nó to quá, không chui lên được, nên nằm chắn kín cửa và ở lại đó | Biển nhớ những gì mình làm, và đường đi tiếp đang bị chặn | Máy quay đi theo vệt máu của mình rồi lùi ra cho thấy mình nhỏ cỡ nào |

Bài ở nhịp 5 có hơn một lời giải: ăn ở Thềm Rêu cho máu trôi về Hốc Cụt, hoặc hy sinh vài con ở Bậc Nắng cho bầy no rồi lẻn qua.

## Người dẫn đường

Hai câu mở đầu nói mình là ai và đích ở đâu, bấm để đọc tiếp. Sau đó lúc nào cũng có một câu dẫn, một việc cần làm và một mũi tên, trong khung ở đáy màn hình. Tới Khe Thứ Hai thì chỉ nói cái đích. Loanh quanh 2 mùa thì nhắc máu trôi theo nước, 5 mùa thì chỉ thẳng Thềm Rêu. Bị cắn thì nói vì sao. Mũi tên không bao giờ chỉ vào chỗ bước tới là bị cắn, có phép thử giữ điều này. Code ở `game/ui/guide.gd`, chữ ở nhóm `guide` và `task`.

## Đủ 5 con mà mồi vẫn còn

Ở chặng này mồi nằm sẵn theo ô và mọc lại, để bài dụ Bầy Mút lúc nào cũng giải được. Vì vậy đàn đủ 5 con rồi mồi vẫn trôi tới, ăn thì chỉ thêm máu chứ không thêm con. Không ai nói thì người chơi tưởng game hỏng (D-095).

**Lý do trong truyện:** mồi có hạn. Chia cho năm con thì con nào cũng vừa đủ sống, không con nào dư sức mà tách. Cả năm cùng một thân nên tranh cùng một thứ mồi. Sau khi về tổ, mỗi nhóm mọc một thân khác, ăn ở vùng sống khác, nên cùng vùng nước đó nuôi được thêm nhóm nữa, mỗi nhóm cũng dừng ở 5.

| Khi nào | Ai nói | Câu |
| --- | --- | --- |
| Con thứ năm vừa tách ra | Người dẫn đường | Đã 5 con. Mồi vẫn trôi tới, nhưng chia ra thì con nào cũng chỉ vừa đủ sống. Không còn phần cho con thứ sáu. |
| Cùng lúc đó | Máy | M7. Số cá thể: 5 trên 5. |
| Đủ 5 con mà ăn thêm lần nữa | Người dẫn đường | Ăn thêm cũng không tách nữa, chỉ làm máu loang. Cùng một thân thì tranh cùng một thứ mồi. Muốn đông hơn, thân phải đổi khác. |

- Mỗi câu nói một lần trong một ván, tắt game mở lại cũng không lặp.
- Câu chỉ thay câu dẫn của đúng mùa đó. Việc cần làm và mũi tên giữ nguyên.
- Mùa đó vừa bị cắn thì câu báo bị cắn được nói trước.

## Chỉnh cho rõ ở bản 5.2

Claude chơi lại chặng này như người mới. Đi tới đích được sau khoảng 100 giây, nhưng vướng sáu chỗ:

| Thấy gì ở bản 5.1 | Sửa thành |
| --- | --- |
| Màn đầu là chữ trên nền đen, không biết game về cái gì | Vùng 1 đang sống ở phía sau, và một câu nói trọn mục tiêu ngay dưới tên game |
| Lời dẫn, giọng của đàn và giọng máy hiện cùng lúc | Mỗi lúc một giọng, thứ tự ở [Giọng kể](../giong-ke/design.md) |
| Gợi ý chỉ một nước đi mà không nói đang định làm gì | Nói định làm gì trước, rồi mới nói bước này |
| Tên chỗ nằm dưới nút và khung lời dẫn, đọc không ra | Tên tự né sang bên |
| Tới Khe Đá rồi mà dòng mục tiêu vẫn bảo đi về Khe Đá | Mục tiêu đổi ngay lúc đàn đặt chân tới |
| Về tới nơi an toàn thì bị đánh tan, mất sạch | Đàn ở lại nhà. Kẻ Nuốt chắn cửa để thấy luôn việc kế tiếp |

Từng màn trông thế nào và nói câu gì: [Từng màn](../nuoi-dan/man-hinh.md).

## Luật bản này dùng

- Mỗi cú bấm là một mùa. Bấm chỗ mình đang đứng là chờ, có mồi thì ăn.
- Rê chuột vào ô nào thì thấy đúng những gì sẽ xảy ra nếu bấm. Xem trước và chơi thật chạy cùng một đoạn code, có phép thử giữ cho hai thứ không bao giờ lệch nhau.
- Vết, bầy săn và mồi theo cột "Bản đang chơi" ở [Vết trong nước](../vet-nuoc/design.md) và [Quái](../quai-va-doi-thu/design.md). Mười sáu ô nằm ở [Bản đồ](../ban-do/design.md).
- Bị bắt thì mất nửa đàn, làm tròn lên. Con cuối cùng chết thì nước trả lại một con ở chỗ an toàn gần nhất, không có màn thua.
- Khe Đá chỉ nhận đàn có ít nhất **3 con**. Ít hơn thì người dẫn đường chỉ chỗ còn mồi. Vì sao là 3: sau đó có ba chuyến nuôi, mỗi chuyến một con rời tổ (5.2).
- Kẹt lâu thì một con cá bị thương khác trôi qua để giúp. Máy đã thử 40 thế cờ lộn xộn, thế nào cũng còn đường tới đích trong 30 mùa.

## Hình và màu

Mỗi màu dưới đây chỉ có một nghĩa, không dùng để trang trí:

| Màu | Nghĩa | Hình đi kèm, để người mù màu vẫn đọc được |
| --- | --- | --- |
| Vàng ấm | Mình | Nhân tròn sáng ở giữa |
| Xanh bạc hà | Ăn được | Con sứa bốn cánh, có râu |
| Đỏ | Máu và kẻ săn | Khói cuộn; thân dài có hai hàng đốm |
| Xanh nhạt | Đi được, và hướng nước chảy | Ba đốm quay, viền chấm. Nước thì là chùm sợi mảnh mờ, hiện rồi tan (D-061) |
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

Đàn ở lại Khe Đá, từ đây gọi là **Tổ**. Kẻ Nuốt nằm chắn lối đi tiếp, và đàn chưa có con nào đỡ được đòn của nó. Sang [Nuôi đàn](../nuoi-dan/design.md). Bản 5.1 thì khác: Kẻ Nuốt đánh đàn tan làm ba.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn `boot.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn vào Khởi động | Cú đầu được tính, hiện "Đang mở nước", các cú sau bị bỏ qua |
| Đổi tiếng rồi đóng game | Lần sau mở lại đúng tiếng đó, cả lời của trang web lúc đang tải |
| Trình duyệt chặn ghi nhớ | Vẫn đổi được tiếng trong lần chơi này, lần sau hỏi lại theo máy |
| Đang có ván lưu bằng tiếng Việt mà đổi sang tiếng Anh | Ván vẫn mở được. Tên người chơi tự đặt giữ nguyên, con chưa đặt tên thì gọi theo tiếng mới |
| Mở Cài đặt rồi bấm Esc hoặc Xong | Về lại đúng màn này, chưa vào ván |

Màn `main.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn lúc màn đầu vừa hiện | 0,6 giây đầu chưa nhận bấm, để cú bấm thừa từ màn trước không trúng nút nào |
| Bấm hai nút ở màn đầu liền nhau | Chỉ nút đầu được tính. Riêng Hướng dẫn chơi thì đọc xong chọn tiếp được |
| Bấm lúc đang diễn | Diễn nhanh hơn, hết diễn thì trở lại tốc độ thường |
| Chơi lại hoặc đóng game giữa chừng | Ván lưu ở mùa vừa xong vẫn còn, màn đầu có nút chơi tiếp |
| Bấm dồn lúc xem cảnh Kẻ Nuốt chắn cửa (5.2) | Cảnh chạy nhanh hơn. Ba câu thì mỗi cú bấm qua một câu, không nhảy cóc |
| Đóng game lúc đang xem cảnh đó (5.2) | Mở lại thì xem lại cảnh từ đầu, đàn không mất gì |

## History

- 2026-12-27: thêm màn vừa tải xong, tên The Abyss, chọn tiếng (D-102, D-103). Bản 5.2.13.
- 2026-12-27: nói vì sao đàn dừng ở 5 con dù mồi vẫn mọc (D-095). Bản 5.2.11.
- 2026-12-25: Kẻ Nuốt chắn cửa chứ không đánh tan đàn, và sáu chỗ chỉnh cho rõ. Bản 5.2.
- 2026-12-24: phải có 3 con mới vào được Khe Đá, để chặng sau có đàn thật mà nuôi.
- 2026-12-24: thêm người dẫn đường. Trước đó lời nhắc chữ nhỏ, đứng yên 8 giây mới hiện, và rê chuột là không hiện nữa.
- 2026-12-24: đoạn kết nhìn rõ đàn hơn, mép máu sáng hơn, thử xong màn cảm ứng. Luật không đổi.
- 2026-12-24: dựng xong bản đầu tiên. Máy đi thẳng một mạch thì hết 12 mùa, gần hai phút kể cả đoạn kết. Người chơi lần đầu mất bao lâu thì chưa đo.
