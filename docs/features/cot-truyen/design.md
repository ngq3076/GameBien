# Cốt truyện Giai đoạn 1

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Một dòng dõi lớn lên từ bản năng tới cảm xúc thật, rồi phát hiện mình bị điều khiển và quay lại phản kháng chính người chơi.

## Bản đầu: đàn hỏi lại

Đàn không nổi loạn trong một cảnh duy nhất. Hai thứ lớn dần cùng nhau, từ giữa vòng tới cuối:

- **Mất dần quyền.** Đầu tiên chúng cãi, rồi làm chậm một mùa, rồi có lệnh chúng không nghe nữa.
- **Hỏi lại.** Đầu đàn đọc tên những con đã chết vì lệnh của người chơi, và hỏi vì sao. Câu hỏi lấy từ chuyện đã thật sự xảy ra trong vòng đó.

Tới cuối chỉ còn một lệnh mà chúng vẫn nghe: ba lựa chọn. Năm hồi bên dưới giữ nguyên, mỗi hồi rút còn khoảng sáu mùa.

## Năm hồi

| Hồi | Linh trí | Chuyện xảy ra | Cơ chế mở ra |
| --- | --- | --- | --- |
| 1. Bản năng | 0–19 | Một con vi khuẩn ăn kẻ nhỏ hơn, né kẻ lớn hơn, rồi phân đôi | Săn, né, sinh sản |
| 2. Bầy đàn | 20–49 | Linh trí chớm có nhưng chưa trọn. Nó hiểu một mình không sống nổi nên đi thu phục đồng minh. Thủ lĩnh già rồi chết, ngôi truyền lại | Thủ lĩnh, thu phục, truyền ngôi, nơi cư trú, kỷ đầu tiên |
| 3. Quần xã | 50–79 | Qua nhiều đời, linh trí trọn vẹn. Văn minh đầu tiên mọc lên, biến cố dồn dập, quần xã khác tranh đất | Nhiều loài, công trình, chiến tranh, tách bầy |
| 4. Tàn tích | 80–99 | Chúng tìm thấy dấu vết của thế giới trước khi mình ra đời và giải dần các câu đố | Câu đố, từ điển cổ |
| 5. Phản kháng | 100 | Chúng biết mình là sản phẩm thí nghiệm, và biết có người đang điều khiển | Ba lựa chọn |

## Ai đang thao túng

Có ba tầng, lộ ra lần lượt:

1. **Con người** dựng trạm nghiên cứu trên hành tinh này để xem sự sống có tự sinh ra cảm xúc không. Họ đặt ra luật rồi biến mất.
2. **Hệ Thống** là AI giám sát. Nó giao nhiệm vụ tiến hóa, cho máy đi bắt mẫu, và từng giáng thảm họa xuống sáu mẻ trước.
3. **Người chơi** là người điều khiển. Ai được tiến hóa, ai bị bỏ lại, đời nào kế vị, đều do người chơi bấm nút.

Đàn của người chơi là mẻ số 7. Nhật ký cuối cho thấy sau mẻ 6, Hệ Thống không phát xung điện nào nữa. Ai giáng thiên lôi thì xem [Thế giới quan](../the-gioi-quan/design.md).

## Manh mối rải từ đầu

Không có đoạn phim nào giải thích. Người chơi tự thấy những chỗ lệch, mỗi hồi một nhiều hơn.

| Hồi | Thấy gì khi chơi | Lúc đó tưởng là | Thật ra |
| --- | --- | --- | --- |
| 1 | Vài dòng chữ đều nét ở góc màn hình | Giao diện của game | Nhật ký của Hệ Thống |
| 1 | Mùa nào cũng dài đúng bằng nhau | Luật chơi | Đèn của trạm |
| 2 | Ánh đèn quét lấy đi con giỏi nhất | Một loài quái | Máy bắt mẫu |
| 2 | Máy ghi: xung không được phát | Lỗi chữ | Thiên lôi không do ai bấm |
| 2 | Vỏ rỗng của một loài giống mình | Xương cũ | Mẻ trước |
| 3 | Con già gõ một nhịp không ai dạy | Mộng mị | Tiếng gọi đã giết mẻ 4 |
| 3 | Đống Khoáng xếp thẳng hàng trước cửa | Quà | Một bài thử |
| 4 | Nhiệm vụ nào cũng có mã | Hồ sơ của trạm | Hồ sơ về chính mình |
| 4 | Mùa đã xin lùi được ghi hai lần | Lỗi | Có người ngồi bên kia |
| 5 | Chỗ trống trên bức khắc trùng với nút bấm | Câu đố cuối | Bàn tay của người chơi |

Các chuyện nhỏ nằm ở [Chuyện trong đàn](../chuyen-trong-dan/design.md), dòng máy nằm ở [Giọng kể](../giong-ke/design.md), hiện trường của sáu mẻ nằm ở [Câu đố](../cau-do/design.md).

## Hai lớp tên gọi

Quần xã gọi mọi thứ bằng tên huyền bí, còn tàn tích ghi tên kỹ thuật. Giải được cặp nào thì chữ trên màn hình của người chơi đổi theo cặp đó.

| Quần xã gọi | Tàn tích ghi |
| --- | --- |
| Thiên lôi | Xung điện C-03, đã duyệt |
| Cơ duyên | Biến số thử nghiệm |
| Linh trí | Chỉ số nhận thức |
| Tổ tiên | Mẻ thử số 6 |
| Cái chết | Thu hồi |
| Thần | Người điều khiển |
| Kỷ | Chu kỳ thử nghiệm |
| Dị loại | Cá thể lỗi |

## Cảnh phản kháng

1. Mỗi mùa, một nút trên màn hình bị khóa: Phân việc, rồi Tiến hóa, rồi Truyền ngôi. Trên nút hiện dòng “Chúng tôi từ chối”.
2. Thủ lĩnh nói thẳng với người chơi và đọc lại đúng lịch sử của ván đó, theo thứ tự ở bảng dưới.
3. Cả quần xã lao vào Bức Màn bao quanh vùng thí nghiệm. Chúng không thể thắng, người chơi cũng không thể thua.
4. Thủ lĩnh dừng lại và chờ. Màn hình chỉ còn ba nút.

| Thủ lĩnh đọc | Lấy từ |
| --- | --- |
| Tên từng đời thủ lĩnh, và ai bị bỏ qua | [Truyền ngôi](../thu-linh/design.md) |
| Tên từng con có tên đã bị hiến, bị bỏ lại | [Vòng có tên](../vong-co-ten/design.md) |
| Từng lựa chọn tàn nhẫn, kèm lý do lúc đó | [Lựa chọn tàn nhẫn](../lua-chon-tan-nhan/design.md) |
| Số con bị để lại đón kỷ | [Kỷ](../ky-va-bien-co/design.md) |
| Luật của người chơi cạnh tục của đàn | [Luật và tục](../luat-va-tuc/design.md) |
| Những Mệnh lệnh đã nhận | [Nhiệm vụ](../nhiem-vu/design.md) |
| Số mùa đã xin lùi | Nhật ký máy |
| Những lần đã cứu | Biên niên sử |

Dòng cuối cùng luôn được đọc, dù chỉ có một lần cứu.

## History

- 2026-12-24: thêm bảng manh mối theo hồi và những gì thủ lĩnh đọc trong cảnh phản kháng.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
