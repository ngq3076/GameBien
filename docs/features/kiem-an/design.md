# Kiếm ăn và săn bắt

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Có 4 tài nguyên. Muốn tiến hóa thì phải đi săn, vì Gene không kiếm được bằng cách nào khác.

| Tài nguyên | Kiếm từ | Dùng để |
| --- | --- | --- |
| Dưỡng | Kiếm ăn, xác kẻ thua | Nuôi đàn, sinh con |
| Khoáng | Đào đá, miệng phun | Tiến hóa từ bậc 2, nâng nơi cư trú, xây |
| Gene | Săn và đánh trận | Tiến hóa |
| Mảnh cổ | Di tích, trùm | Tiến hóa bậc 4, công trình cổ |

Mỗi hồi thiếu một thứ khác nhau. Trong mô phỏng, Hồi 2 thiếu Gene nên phải đi săn, Hồi 3 thiếu đều cả hai, còn Hồi 4 hay thiếu Khoáng hơn nên phải giữ đất.

## Phân việc

| Việc | Mỗi con làm được trong một mùa | Ở bậc 1, làm tốt hơn 20% |
| --- | --- | --- |
| Kiếm ăn | 3 Dưỡng | Lướt |
| Đào khoáng | 1,5 Khoáng | Trườn |
| Ấp | 0,65 con non |  |
| Gác | Giữ nơi cư trú, phát hiện kẻ rình | Vòm |
| Theo quân | Đi săn và đánh trận |  |

Từ bậc 2, mỗi phái có mức làm việc riêng, từ 60% tới 150%, xem [Phái hệ](../phai-he/design.md).

Mỗi con ăn 0,5 Dưỡng một mùa ở bậc 0, rồi 1, 1,3, 1,6 và 2,1 ở bậc 1 tới 4. Thiếu ăn thì tối đa 12% đàn chết mỗi mùa. Kho chứa tối đa 5 Dưỡng cho mỗi chỗ ở.

## Bãi thức ăn

Con đi kiếm ăn làm ở ô có tổ và các ô kề. Máy tự chia chúng theo sức của từng bãi, người chơi chỉ chọn bao nhiêu con.

| Địa hình | Trữ lượng mỗi ô | Số con kiếm ăn mà bãi vẫn đầy lại |
| --- | --- | --- |
| Rừng tảo | 40 Dưỡng | 6 |
| Rạn | 30 | 5 |
| Nước mở | 24 | 4 |
| Đồng cát | 16 | 2 |
| Dòng chảy | 12 | 2 |
| Hang, vùng nhiệt, vùng tối | 8 | 1 |
| Vùng chết | 0 | 0 |

- Ăn dưới một nửa thì mùa sau đầy lại. Vét cạn thì 8 mùa mới hồi.
- Trữ lượng và sức kiếm ăn cùng nhân với hệ số thức ăn của [mùa](../thoi-gian/design.md), nên cột cuối đúng cho cả bốn mùa. Cột này tính với con làm ở mức 100%.
- Kéo thanh kiếm ăn quá sức của bãi thì vạch chuyển đỏ, trước khi bấm qua mùa.

Máy thử 4.000 bản đồ: đàn 90 con ở đủ bốn tổ đầu tiên dùng khoảng 62% phần bãi tự hồi được. Tới mùa Lạnh thì vừa khít, nên phải tích kho. Nâng tổ lên hai cấp thì hết dư, nên đàn đông phải mở rộng hoặc luân phiên bãi. Săn quá tay thì cả vùng đói theo, xem [Lưới thức ăn](../luoi-thuc-an/design.md).

Bảng này dùng cho Vùng 1 và 2. Vùng sau đông hơn nên bãi cũng dày hơn, hệ số từng vùng chốt khi làm tới.

## Xác

Trận nào có từ 10 con chết thì ô đó thành **ô có xác** trong 4 mùa. Trùm hoặc kẻ săn đơn độc chết cũng vậy. Đồng cát có sẵn vài ô xác chìm đã khô, nằm đó tới khi bị dọn và không thối.

- **Mùa đầu xác còn tươi:** kiếm ăn ở ô đó được thêm 50%.
- **Từ mùa thứ hai xác thối:** mỗi mùa thêm 1 [vết](../vet-nuoc/design.md) Độc. Chỉ Rễ Xương và loài mang Dạ Dày Đá còn ăn được.
- **Dọn:** ngón Rút xương của Rễ Xương dọn sạch một ô ngay trong mùa.

## Săn bắt

| Màu | Sức đàn so với con mồi | Nên làm gì |
| --- | --- | --- |
| Xanh | Từ 1,5 lần | Ăn được, gần như chắc thắng |
| Vàng | 0,9 tới 1,5 lần | Ngang sức, cần đội hình và lệnh đúng |
| Đỏ | Dưới 0,9 lần | Né, hoặc kéo thêm đồng minh |

- **Săn thường:** chỉ nhắm mồi yếu hơn từ 10 lần, tự động, mất khoảng 1% số con đi săn. Mỗi con lấy 1 mồi, mang về 0,35 Dưỡng và 0,2 Gene, cộng 0,17 Gene cho mỗi bậc. Ô đó thêm 1 vết Máu, nên [săn ở đâu](../vet-nuoc/design.md) quan trọng không kém săn cái gì.
- **Săn lớn:** vào trận chỉ huy với quái hoặc trùm, được nhiều Gene, Mảnh cổ và linh trí. Con số từng loài nằm ở [Quái và quần xã đối thủ](../quai-va-doi-thu/design.md).
- **Phục kích:** nằm chờ ở rừng tảo hoặc hang, nhịp đầu địch không đánh trả.
- **Cướp mồi:** chờ hai bên khác đánh nhau rồi đánh kẻ thắng đang yếu.

Ở Hồi 1 chưa có đàn, con vi khuẩn chọn ăn, né hay bám theo mồi dựa trên đúng ba màu này.

## History

- 2026-12-24: mức làm việc từ bậc 2 lấy theo phái, nối với vết và lưới thức ăn. Thêm trữ lượng từng địa hình và luật về xác.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
