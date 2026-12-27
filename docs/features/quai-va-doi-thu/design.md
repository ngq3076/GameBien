# Quái và quần xã đối thủ

**Status:** in progress · **Updated:** 2026-12-27 · [GDD](../../GDD.md)

Quái dạy người chơi cách đánh, còn các quần xã khác buộc người chơi chọn mình là kẻ nào.

## Bản đang chơi

| Loài | Trong game |
| --- | --- |
| Hạt Trôi | Ăn được 1, để lại 3 vết Máu, 4 mùa sau mọc lại một con, lúc nuôi đàn thì 2 mùa |
| Bầy Mút | Mù, chỉ ngửi thấy Máu trong 2 ô, đi 2 ô mỗi mùa. Mất dấu thì tìm thêm 2 mùa rồi về chỗ cũ. Ăn no thì nằm yên 3 mùa |
| Con cá bị thương | Trôi qua và để lại 3 vết Máu mỗi ô. Bầy nào đuổi kịp thì no tới hết đoạn này |
| Kẻ Nuốt | Lướt qua ba lần trong lúc đàn lớn, rồi đánh ở [màn riêng](../chien-dau/design.md) |

**Bản 5.2 đổi ba điều:**

- **Hạt Trôi** trong chuyến nuôi mọc theo số nhóm còn thiếu, ở ô ngẫu nhiên (D-090, [Nuôi đàn](../nuoi-dan/design.md#ăn-và-về-tổ)).
- **Bầy Mút** trong chuyến nuôi thì ngủ say từ đầu và chỉ tỉnh khi có con lột xác. Tỉnh rồi mà 3 mùa không ngửi thấy gì thì ngủ lại 3 mùa. Đâm vào chỗ Khép tổ thì choáng 2 mùa.
- **Kẻ Nuốt** không lướt qua nữa. Nó nằm chắn Cửa Vực từ cuối chặng một, to quá nên không chui lên được, và ở đó cho tới lúc bị hạ.

**Bản 5.2.12 thêm:**

- **Bầy Mút** dính nọc thì run lên rồi chạy hai ô, đang ngủ cũng vậy ([luật](../phai-he/design.md#nọc-gặp-bầy-mút)). Gặp Mai Đá khép tổ thì lấy đà, đâm sầm vào vách, đá nứt và lún, bầy văng ra rồi mới choáng.
- **Kẻ Nuốt** hù dọa khi có nhóm bơi tới Hốc Cụt, ô duy nhất sát Cửa Vực. Nó há miệng hút nước, sóng cuốn về miệng, vùng vẫy rồi nằm im, chừng bốn giây.

### Con cá bị thương

Trôi vào thì nhìn từ trên xuống: lưng, hai mắt, vây xòe hai bên (D-100). Bầy cắn miếng đầu nó mới lật ngang, lộ sườn và vết thương. Ba miếng là hết thịt, máu và vụn thịt văng ra, bộ xương chìm rồi tan.

Bầy Mút chạm vào đàn thì đàn mất một nửa, làm tròn lên. Khi có [trận đánh](../chien-dau/design.md) thì luật này được thay bằng trận thật.

## Quái nhỏ

| Vùng | Mồi | Đi theo bầy | Đi một mình |
| --- | --- | --- | --- |
| 1 | Hạt Trôi | Bầy Mút | Kẻ Rình Cát |
| 2 | Cá Lá | Gai Tảo | Dây Thắt, nấp rồi siết |
| 3 | Tôm Đèn | Cá Dao, rất nhanh | Ốc Gõ, giáp rất dày |
| 4 | Giun Xương | Bầy Rỉa | Cua Mộ |
| 5 | Cặn Sáng | Mắt Quét, máy tuần | Kẻ Bắt Mẫu |
| 6 | Đốm Nhử, thực ra là bẫy | Sợi Câm, làm loài Âm không nghe được | Hàm Không Đáy |

Mồi là thức ăn của bầy, bầy là thức ăn của kẻ đi một mình. Số con của từng loài nằm ở [Lưới thức ăn](../luoi-thuc-an/design.md). Ăn đủ 12 con của một loài, hoặc 3 con nếu là kẻ săn đơn độc, thì học được [cơ quan](../co-quan/design.md) của nó.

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

## Con số của hai vùng đầu

Cột Sức tính theo công thức ở [Chỉ số](../thu-linh/design.md). Để so: một vi khuẩn có Sức 3, 10 con bậc 1 có 84, 10 con bậc 2 có 146.

| Loài | Một nhóm | Máu | Công | Giáp | Tốc | Lý trí | Biến ảo | Sức cả nhóm | Hạ cả nhóm được |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hạt Trôi | 1–3 con | 2 | 1 | 0 | 2 | 4 | 4 | 1–4 | Mỗi con 1 Dưỡng, 0,2 Gene |
| Bầy Mút | 6 con | 5 | 2 | 0 | 3 | 8 | 10 | 17 | 3 Gene, 5 Dưỡng |
| Kẻ Rình Cát | 1 con | 60 | 14 | 3 | 1 | 12 | 14 | 46 | 8 Gene, 10 Dưỡng |
| Cá Lá | 4 con | 4 | 1 | 0 | 6 | 6 | 14 | 7 | Mỗi con 1 Dưỡng, 0,2 Gene |
| Gai Tảo | 6 con | 14 | 4 | 3 | 2 | 10 | 8 | 43 | 8 Gene, 10 Dưỡng |
| Dây Thắt | 1 con | 110 | 22 | 4 | 1 | 12 | 16 | 80 | 14 Gene, 20 Dưỡng |
| Kẻ Nuốt | 1 con | 90 | 24 | 5 | 3 | 12 | 8 | 74 | 15 Gene, 1 Mảnh cổ |
| Lưỡi Hái | 1 con | 500 | 140 | 5 | 6 | 12 | 16 | 440 | 90 Gene, 2 Mảnh cổ |

- **Đi một mình thì Sức nhân 1,6.** Một con to đánh đủ sức tới lúc chết, còn một đàn thì yếu dần theo số con mất.
- **Phục kích:** Kẻ Rình Cát và Dây Thắt luôn nằm chờ. Đàn không có người gác, cũng không có giác quan Âm, thì nhịp đầu không đánh trả được.
- **Nọc của Gai Tảo** rút 1,5% Máu còn lại mỗi nhịp, chồng tối đa 3 tầng.
- Cơ duyên của mọi loài là 10.

Màu trên map phải khớp với kết quả thật, nên máy đã thử:

| Đàn | Gặp | Sức gấp | Thắng |
| --- | --- | --- | --- |
| 1 vi khuẩn | 1, 2 rồi 3 Hạt Trôi | 2,5, 1,3 rồi 0,8 | 100%, 99% rồi 51% |
| 8 vi khuẩn | Bầy Mút | 1,4 | 80% |
| 5 con bậc 1 | Kẻ Rình Cát | 0,9 | 58%, không có gác thì 28% |
| 5 con bậc 1 | Gai Tảo | 1,0 | 46% |
| 10 con bậc 1 | Dây Thắt | 1,0 | 74%, không có gác thì 40% |
| 10 con bậc 1 | Kẻ Nuốt | 1,1 | 31% |
| 15 con bậc 1 | Kẻ Nuốt | 1,7 | 98% |
| 30 con bậc 2 | Lưỡi Hái | 1,0 | 50% |
| 40 con bậc 2 | Lưỡi Hái | 1,3 | 95% |

Kẻ Nuốt khó hơn màu của nó, vì cứ 2 nhịp nó nuốt mất 2 con. Đó là bài học của nó: đông hơn, đứng trước khỏe hơn, hoặc dắt nó đi chỗ khác. Chạy lại bảng này bằng `python tools/tran_dau.py quai`.

## Năm trùm

| Trùm | Sức ngang với | Đòn riêng | Dạy người chơi | Linh trí | Mảnh cổ |
| --- | --- | --- | --- | --- | --- |
| Kẻ Nuốt | 5 con bậc 2 | Cứ 2 nhịp nuốt sống 2 con hàng trước, hạ được thì chúng thoát ra | Xếp ai đứng trước | 3 | 1 |
| Lưỡi Hái | 30 con bậc 2 | Nhịp đầu lao từ chỗ nấp vào hàng sau | Đặt gác, dùng giác quan Âm | 3 | 2 |
| Bão Mù Rạn | 60 con bậc 3 | Nghìn con nhỏ như một, đánh lan cả ba hàng | Vòng sườn | 4 | 3 |
| Linh Canh | 90 con bậc 4 | Không có Khí thế, không tháo chạy. Lặp một lệnh 2 nhịp liền là bị phản đòn | Đổi lệnh liên tục | 4 | 5 |
| Mẹ Vực | 100 con bậc 4 | Cứ 2 nhịp đẻ thêm 10 con bậc 2, ánh sáng kéo loài Quang lên hàng trước | Mọi thứ đã học | 8 | 8 |

### Sáu cảnh của một trùm

Áp cho mọi trùm, mọi tầng (D-099). Thiếu một cảnh là trùm chưa xong.

| Cảnh | Phải thấy gì |
| --- | --- |
| Xuất hiện | Nó từ đâu ra, to cỡ nào, vì sao chưa đánh được ngay |
| Nằm chờ | Còn sống: thở, đảo mắt, cựa mình |
| Hù dọa | Kiểu của riêng nó, xem dưới |
| Ra đòn | Dấu hiệu trước mỗi đòn, đủ rõ để chọn chiêu |
| Trúng đòn | Biết đã trúng và trúng nặng hay nhẹ |
| Chết | Một cảnh riêng, và cửa nó chắn mở ra |

Luật của cảnh hù dọa:

1. **Mỗi con một kiểu**, lấy từ đòn riêng và chỗ nó nằm. Không dùng lại kiểu của con khác.
2. **Chỉ là cảnh.** Không mất con, không mất lượt, không đẩy ai, không đổi vết trong nước.
3. **Chỉ khi có nhóm vừa tới gần:** ô sát chỗ nó nằm. Đứng yên ở đó thì không diễn lại.
4. **Không chặn người chơi.** Bấm đi tiếp được ngay. Máy quay nhích vừa đủ thấy cả nhóm lẫn con trùm, người chơi đang tự lia thì để yên.
5. **Phải thấy vì sao nó chưa ăn được mình.** Kẻ Nuốt thì mắc bụng ở miệng hố, vùng vẫy mà không thoát.
6. Đủ mọi [mức đồ họa](../do-hoa/design.md), mức thấp chỉ bớt số vệt nước.

| Trùm | Kiểu hù dọa |
| --- | --- |
| Kẻ Nuốt | Há miệng hút nước, sóng cuốn về miệng, vùng vẫy rồi nằm im. Đã có trong game |
| Lưỡi Hái, Bão Mù Rạn, Linh Canh, Mẹ Vực | Nghĩ lúc thiết kế từng con, đưa duyệt cùng hình của nó |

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

- 2026-12-27: sáu cảnh của một trùm, Kẻ Nuốt hù dọa, Bầy Mút sợ nọc và đâm vào vách đá, con cá nhìn từ trên (D-097, D-099, D-100). Bản 5.2.12.
- 2026-12-25: Kẻ Nuốt nằm chắn cửa, Bầy Mút ngủ và choáng, Hạt Trôi mọc chậm hơn trong chuyến nuôi. Bản 5.2.
- 2026-12-24: Hạt Trôi và Bầy Mút chạy trong game.
- 2026-12-24: thêm loài nào theo vết gì, con số của quái hai vùng đầu, nối với phái, lưới thức ăn và cơ quan.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
