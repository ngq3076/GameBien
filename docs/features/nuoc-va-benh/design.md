# Nước và bệnh

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Nước không chỉ là nền. Nóng, tối, sâu và thiếu khí quyết định ai đi được tới đâu. Bệnh thì quyết định đàn đông tới mức nào là quá chật.

## Bốn thước của nước

| Thước | Lệch một mức | Lệch hai mức | Chịu được nhờ |
| --- | --- | --- | --- |
| Nhiệt | Lạnh: Vùng 5 và 6 | Nóng: vùng nhiệt, ô bị Kỷ Dung Nham đánh trúng | Dấu Chịu nóng và hệ Nham chịu Nóng. Lớp Mỡ chịu Lạnh |
| Sâu | Sâu hơn nấc đã quen 1 nấc | Sâu hơn từ 2 nấc | Ở 4 mùa cho quen. Túi Khí bớt 1 nấc |
| Khí | Thiếu: hang kín, ô kề nơi Kỷ Nước Chết đánh trúng | Cạn: vùng chết, ô bị Kỷ Nước Chết đánh trúng | Mang Kép chịu Thiếu. Dấu Chịu độc và hệ Kim chịu Cạn. Túi Khí nhịn được 2 mùa |

Luật chung, dễ nhớ: **lệch một mức thì tính là kỵ, lệch hai mức thì −30% Máu, Công và mất 5% quân mỗi mùa.** Con số −30% và 5% là của vùng nhiệt và vùng chết trong [Địa hình](../noi-cu-tru/design.md), trang này chỉ dùng lại. Phái Anh Vũ luôn được tính nhẹ đi một mức ở Sâu và Khí.

### Sáng

Thước thứ tư khác ba thước kia, vì tối không giết ai. Rừng tảo là Mờ, vùng tối và Kỷ Đêm Dài là Tối. Cả hai chỉ trừ Lý trí, đúng như trong Địa hình. Hang cũng tối, nhưng chật tới mức không cần nhìn nên không tính. Nhìn được trong tối nhờ giác quan Quang, dấu Chịu tối, hệ Dạ, Mắt Lớn hoặc Đốm Sáng.

### Sâu

- Vùng 1 và 2 là nấc 0, mỗi vùng sau thêm 1 nấc, nên Vùng 6 là nấc 4.
- Loài nào cũng có một nấc đã quen, lúc đầu là 0. Ở nấc mới 4 mùa thì quen.
- Con non sinh ở nấc nào thì quen sẵn nấc đó. Đời cháu của Vùng 1 có thể sống ở Vùng 6 mà chưa từng thấy ánh sáng.

### Khí

Ở ô Thiếu thì đào và kiếm ăn −20% thay vì −10%, vì đó là hai việc tốn sức nhất.

## Năm loại bệnh

| Bệnh | Sinh ra khi | Dấu hiệu | Mức | Cách riêng |
| --- | --- | --- | --- | --- |
| Mốc Trắng | Một nơi cư trú đầy trên 90% trong 4 mùa | Con non bỏ ăn, vảy lốm đốm | Nhẹ | Giãn bớt sang tổ khác |
| Sốt Đỏ | Tổ nằm trong ô có vết Máu từ 3 suốt 3 mùa | Nước quanh tổ âm ấm | Vừa | Rửa vết Máu |
| Mất Tiếng | Trao đổi với tộc đang bệnh | Con bệnh thôi đáp lại lời gọi | Vừa | Ngừng trao đổi 4 mùa |
| Mù Biển | Ở ô Tối 4 mùa mà không có gì giúp nhìn trong tối | Đi va vào nhau | Không chết. Lý trí −10 trong 6 mùa | Đưa ra chỗ sáng |
| Thối Ruột | Ăn xác của con chết bệnh | Bụng trương, bơi nghiêng | Nặng | Rễ Xương và Dạ Dày Đá không mắc |

Biến cố Dịch trong [Kỷ và biến cố](../ky-va-bien-co/design.md) là một trong năm bệnh này tới sớm hơn bình thường.

## Xử lý thế nào

Máy thử 3.000 lần cho mỗi ô: đàn 80 con chia đều 5 tổ. Mỗi ô ghi phần đàn mất và số mùa kéo dài.

| Cách | Bệnh nhẹ | Bệnh vừa | Bệnh nặng | Phải trả |
| --- | --- | --- | --- | --- |
| Mặc kệ | 2%, 5 mùa | 7%, 7 mùa | 35%, 11 mùa | Không gì cả, ngoài mạng |
| Cấm qua lại giữa các tổ | 1%, 4 mùa | 3%, 4 mùa | 10%, 6 mùa | Không săn, không đánh, không thám hiểm |
| Thêm con ấp chăm sóc | 1%, 3 mùa | 3%, 4 mùa | 13%, 7 mùa | 8 con không làm việc khác |
| Trạm dọn của Vây Lụa | 1%, 3 mùa | 2%, 4 mùa | 8%, 5 mùa | Phải có phái Vây Lụa |
| Diệt cả ổ bệnh ngay mùa đầu | 20%, 1 mùa | 20%, 1 mùa | 20%, 1 mùa | Cả một tổ, cả con lành. Xem [Lựa chọn tàn nhẫn](../lua-chon-tan-nhan/design.md) |

Diệt ổ không bao giờ là cách ít người chết nhất. Nó là cách **nhanh nhất**. Người chơi chỉ thấy cần nó khi có quân địch ở cửa, và đó mới là lúc khó chọn.

Con khỏi bệnh thì 12 mùa không mắc lại. Biết sớm một mùa thì số con mất trong bệnh nặng giảm từ 10% xuống 8%, nên giác quan Xúc và phái Vây Lụa đáng giá cả lúc không có trận.

## Ký sinh thành cộng sinh

Có ba kẻ bám vào đàn mà không giết ai. Gỡ thì mất 1 điểm lệnh. Chịu được 8 mùa mà trong quần xã có một phái nhánh Rêu thì hai bên quen nhau, và cái hại hóa thành cái lợi.

| Kẻ bám | Lúc đầu | Sau 8 mùa |
| --- | --- | --- |
| Rận Vây | Tốc −1 | Dọn vết thương: sau mỗi trận cứu 5% số con chết |
| Giun Tim | Ăn thêm 15% | Con mang nó không ngủ: số con gác được tính gấp rưỡi |
| Nấm Da | Giáp −2 | Phát sáng nhẹ, nhìn được trong vùng tối mà không để vết Sáng |

## Làm lúc nào

Bản chơi thử chỉ có Nóng ở miệng phun. Sâu và Khí chờ tới Vùng 3 ở Chặng 8, vì hai vùng đầu đều ở nấc 0 và đủ khí. Năm loại bệnh cũng để Chặng 8, lúc đàn đã chia ra nhiều tổ.

## Lấy ý từ đâu

- Subnautica: độ sâu vừa là tiến trình vừa là nỗi sợ.
- Niche: bệnh lây trong bầy, và đa dạng là cách chống tốt nhất.

## History

- 2026-12-24: trang mới, chưa có code.
