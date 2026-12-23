# Quái và quần xã đối thủ

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Quái dạy người chơi cách đánh, còn các quần xã khác buộc người chơi chọn mình là kẻ nào.

## Quái nhỏ

| Vùng | Mồi | Đi theo bầy | Đi một mình |
| --- | --- | --- | --- |
| 1 | Hạt Trôi | Bầy Mút | Kẻ Rình Cát |
| 2 | Cá Lá | Gai Tảo | Dây Thắt, nấp rồi siết |
| 3 | Tôm Đèn | Cá Dao, rất nhanh | Ốc Gõ, giáp rất dày |
| 4 | Giun Xương | Bầy Rỉa | Cua Mộ |
| 5 | Cặn Sáng | Mắt Quét, máy tuần | Kẻ Bắt Mẫu |
| 6 | Đốm Nhử, thực ra là bẫy | Sợi Câm, làm loài Âm không nghe được | Hàm Không Đáy |

Mồi là thức ăn của bầy, bầy là thức ăn của kẻ đi một mình. Số con của từng loài nằm ở [Lưới thức ăn](../luoi-thuc-an/design.md). Ăn đủ 12 con của một loài thì học được [cơ quan](../co-quan/design.md) của nó.

## Loài nào theo vết gì

Cách vết sinh ra và trôi đi nằm ở [Vết trong nước](../vet-nuoc/design.md).

| Loài | Theo vết | Tầm | Tránh vết |
| --- | --- | --- | --- |
| Hạt Trôi, Cá Lá |  |  | Sợ, Độc, Mùi của kẻ săn |
| Bầy Mút | Máu | 2 ô | Sợ từ 3 |
| Kẻ Rình Cát | Tiếng | Ô kề, nằm yên đợi | Không sợ gì |
| Gai Tảo | Mùi con non | 2 ô | Sợ từ 3 |
| Dây Thắt | Tiếng | Ô kề, nằm yên đợi | Sáng |
| Kẻ Nuốt | Máu | 3 ô | Độc từ 3 |
| Lưỡi Hái | Mùi tổ | 4 ô | Sợ từ 4 |

## Năm trùm

| Trùm | Sức ngang với | Đòn riêng | Dạy người chơi |
| --- | --- | --- | --- |
| Kẻ Nuốt | 5 con bậc 2 | Cứ 2 nhịp nuốt sống 2 con hàng trước, hạ được thì chúng thoát ra | Xếp ai đứng trước |
| Lưỡi Hái | 30 con bậc 2 | Nhịp đầu lao từ chỗ nấp vào hàng sau | Đặt gác, dùng giác quan Âm |
| Bão Mù Rạn | 60 con bậc 3 | Nghìn con nhỏ như một, đánh lan cả ba hàng | Vòng sườn |
| Linh Canh | 90 con bậc 4 | Không có Khí thế, không tháo chạy. Lặp một lệnh 2 nhịp liền là bị phản đòn | Đổi lệnh liên tục |
| Mẹ Vực | 100 con bậc 4 | Cứ 2 nhịp đẻ thêm 10 con bậc 2, ánh sáng kéo loài Quang lên hàng trước | Mọi thứ đã học |

Mẹ Vực là cá thể cuối cùng còn sống của mẻ thử số 5. Nó giữ cửa Phòng Điều Khiển vì không muốn mẻ nào sau nó biết sự thật rồi chết theo.

## Các quần xã

| Quần xã | Sức | Tính cách | Cách thu phục |
| --- | --- | --- | --- |
| Bầy Vỏ Vàng | 14 con bậc 2 | Nhát, đông con | Đỡ đòn Lưỡi Hái thay chúng một lần |
| Tộc Kìm Vây | 44 con bậc 2 | Hiếu chiến, chỉ nể kẻ mạnh | Thủ lĩnh thắng tay đôi |
| Tộc Tóc Rong | 40 con bậc 3 | Hiền, giỏi chữa thương | Trao đổi đều 10 mùa, không đánh ai cạnh vườn |
| Tộc Ăn Xương | 90 con bậc 3 | Cơ hội, luôn theo kẻ thắng | Có Sức gấp đôi chúng |
| Máy canh Vòm Cổ | 120 con bậc 3 | Không nói chuyện được | Loài Nghe tín hiệu tắt được một nửa số máy |
| Quần xã đã thả | Cỡ 80 con bậc 3 | Nhớ cách từng bị đối xử | Nói chuyện nếu từng che chở chúng |
| Bầy Dị Loại | Mỗi con bằng 4 con cũ | Căm đàn cũ, không nói chuyện | Hạ được thì 2 con quay về |

Các quần xã dùng đúng luật của người chơi: ăn, sinh, tiến hóa và chiếm đất. Mỗi mùa mỗi quần xã làm một việc lớn. Mỗi tộc cũng thuộc một hai phái, nên cũng có mùa yếu và kẻ khắc, xem [Phái hệ](../phai-he/design.md).

## Quan hệ

| Mức quan hệ | Họ làm gì |
| --- | --- |
| Dưới −50 | Chủ động cướp bãi ăn và đánh nơi cư trú |
| −50 tới 0 | Đuổi quân mình khỏi đất của họ |
| 0 tới 50 | Cho đi qua, chịu trao đổi |
| 50 tới 90 | Liên minh, góp 25% quân khi mình bị đánh |
| Từ 90 | Xin nhập đàn |

Cứu một lần được +30, trao đổi +10, đi vào đất họ −15, đánh họ −40, ăn con non của họ −60.

## Hai cách có thêm đồng minh

- **Thắng rồi tha:** 22% số con thua theo về ngay. Nhanh, nhưng nhóm này về với sẵn 40 Oán.
- **Để họ xin nhập:** cả quần xã về cùng thủ lĩnh, nơi cư trú và loài riêng. Chậm, nhưng không phản.

## History

- 2026-12-24: thêm loài nào theo vết gì, nối với phái, lưới thức ăn và cơ quan.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
