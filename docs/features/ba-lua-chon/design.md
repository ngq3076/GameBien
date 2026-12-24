# Ba lựa chọn và vòng lặp

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

## Bản đầu: ba kết cục và một vùng biển nhớ

Cả ba kết cục đều khép lại vòng đang chơi. Vòng sau mở ra trên chính vùng biển đó, với ba thứ còn lại từ vòng trước: vết hằn, xương của đầu đàn đã chết, và tên của chúng. Bảng được mất bên dưới dành cho bản lớn, bản đầu lấy hai dòng đầu.

## Ba lựa chọn

Cả ba lựa chọn đều mở nhánh tiến hóa mạnh hơn, nhưng dẫn tới ba lối chơi khác hẳn nhau.

|  | 1. Tự Do, thả chúng đi | 2. Quân Chủ, xóa trí tuệ | 3. Cực Đoan, diệt sạch |
| --- | --- | --- | --- |
| Quần xã cũ | Thành quần xã NPC, gặp lại ở vòng sau | Bị xóa trí tuệ, thành đội quân không cảm xúc | Biến mất |
| Chơi tiếp | Làm lại từ Hồi 2, có tài nguyên đầu vào | Đi thẳng sang Giai đoạn 2 | Làm lại từ Hồi 2, không có tài nguyên |
| Được | Điểm khởi đầu chia vào chỉ số và Cơ duyên, giá tiến hóa −10% | Đàn không bao giờ tháo chạy, tiến hóa theo lô −30% giá, +1 điểm lệnh | Sinh sản +60%, giá tiến hóa −35%, Máu, Công, Giáp +10% |
| Mất | Còn yếu khi Đại sự kiện tới | Cơ duyên và Biến ảo −50%, chỉ nuôi được 4 loài | Lý trí −6 và Cơ duyên −5, nên đánh trượt nhiều hơn |
| Mở ra | Nhánh đặc biệt, loài lai, cơ duyên hiếm | Binh chủng và đội hình lớn | Địa hình cực đoan, loài cực đoan, danh hiệu |
| Ký ức của đàn | Trả lại cho từng con | Dồn hết về thủ lĩnh | Đốt bỏ |
| Tách bầy | Thỉnh thoảng | Rất hiếm | Thường xuyên |

Diệt nhiều lần thì cả phần được lẫn phần mất đều cộng dồn, mỗi lần sau bằng 55% lần trước. Giá tiến hóa rẻ tối đa 60%.

## Điểm khởi đầu của đường Tự Do

![Điểm khởi đầu của từng lần thả: 10 rồi giảm dần còn 65% mỗi lần](diem-khoi-dau.png)

Mỗi điểm đổi được 1% Máu, Công, Giáp hoặc 1 Cơ duyên. Dù thả bao nhiêu lần, tổng cũng không vượt 28,6 điểm.

## Kết quả mô phỏng

| Lần chơi | Số mùa để xong Giai đoạn 1 | Mùa đạt 100 con | Trận thua | Số lần tách bầy |
| --- | --- | --- | --- | --- |
| Lần đầu | 96 | 42 | 1,3 | 0,2 |
| Sau khi thả 1 lần | 76 | 28 | 0,6 | 0,1 |
| Sau khi thả 3 lần | 72 | 25 | 0,4 | 0,1 |
| Sau khi thả 6 lần | 71 | 25 | 0,3 | 0,1 |
| Sau khi diệt 1 lần | 62 | 20 | 0,8 | 0,9 |
| Sau khi diệt 3 lần | 63 | 22 | 0,3 | 0,9 |

Mỗi dòng lấy từ 20.000 ván do máy tự chơi, theo kiểu người biết chăm đàn. Cực Đoan nhanh nhất ngay từ lần đầu nhưng hay tách bầy, và diệt thêm thì không nhanh hơn nữa. Tự Do chắc dần sau mỗi lần thả, và càng về sau thì mỗi lần nhanh thêm càng ít.

Mô phỏng đã tính tuổi thọ, kỷ, Oán và dị loại. Chưa tính sân nhà, Đỉnh, văn hóa và sức mạnh của dấu cơ duyên, nên con số sẽ còn đổi khi có người chơi thật.

## Gặp lại quần xã đã thả

- Game lưu đúng loài, số con, thủ lĩnh và Di huấn của chúng lúc được thả.
- Chúng xuất hiện ở Hồi 3 của vòng sau, mạnh cỡ 80 con bậc 3, và mạnh hơn nữa ở những vòng tiếp theo.
- Từng che chở chúng thì chúng chịu nói chuyện. Từng bỏ mặc hoặc hy sinh chúng nhiều thì chúng chủ động tấn công.
- Tối đa 3 quần xã được thả cùng tồn tại. Quần xã cũ nhất rút về vùng sâu và thành trùm ẩn.

## Đại sự kiện

Cứ 40 mùa có một Đại sự kiện, tính theo tổng số mùa đã chơi và không về 0 khi làm lại. Vì vậy người vừa làm lại sẽ gặp sự kiện lúc đàn còn yếu.

- **Triều Cự Thú:** đua số quái hạ được.
- **Mưa Gene:** đua số ô giữ được.
- **Thiên Kiếp:** đua số con sống sót qua ba đợt sét.

Đối thủ là ba nhóm, đều do máy điều khiển:

- **Các tộc trong vùng** đua để giành phần thưởng.
- **Quần xã đã thả** nhớ cách từng bị đối xử, nên có khi bắt tay, có khi chặn đường người chơi.
- **Bầy Dị Loại** không đua. Nó nhắm vào đàn cũ của mình, đúng lúc đàn đang bận.

Người theo Cực Đoan gặp Bầy Dị Loại nhiều nhất, người theo Quân Chủ gặp ít nhất.

## Khi nào sang Giai đoạn 2

Quân Chủ đi thẳng. Với Tự Do và Cực Đoan, nút Đi tiếp mở từ vòng thứ hai. Luật này dùng chung cho mọi giai đoạn, xem [Đổi đường](../doi-duong/design.md).

## Khi cả quần xã bị diệt

Người chơi bắt đầu dòng dõi mới, giữ 1 Di huấn, 25% Khoáng và mọi nhiệm vụ tiến hóa đã biết. Không có điểm khởi đầu, nên cố tình thua không bao giờ lợi hơn thả tự do. Riêng ở Hồi 1 thì chưa tính là thua, xem [Hồi 1: phân đôi](../sinh-soi/design.md).

## History

- 2026-12-24: Hồi 1 mất con cuối cùng thì chưa tính là thua.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
