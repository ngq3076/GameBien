# Tiến hóa

**Status:** in progress · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

Tiến hóa tính theo nhóm con, không phải cả đàn cùng đổi. Người chơi chọn loài, chọn nhánh, rồi kéo thanh để quyết định bao nhiêu con.

![Cây tiến hóa bốn bậc](cay-tien-hoa.png)

Nhánh nào mở ra tùy vào việc quần xã đã làm. Trang này giữ điều kiện chung của từng bậc. Việc riêng của từng phái nằm ở [Nhiệm vụ](../nhiem-vu/design.md), ưu nhược và chỉ số của từng phái nằm ở [Phái hệ](../phai-he/design.md).

## Bản đầu: đầu đàn hóa hình

- Hạ Kẻ Nuốt thì đèn trên mình nó rời ra. Người chơi chọn một đầu đàn còn sống để nhận lấy.
- Con được chọn to hơn 30%, mọc thêm những dải vây mang đèn: con thoi có bốn cánh, ba thùy có ba quạt, sao gai có bảy tia dài. Tô đen vẫn khác hẳn dáng cũ.
- Nó mang danh hiệu **Mang Đèn** cạnh tên và dẫn cả đàn qua Cửa Vực.
- Đây chỉ là phần nhìn thấy, chưa cộng chỉ số nào.
- Chỉ có trong ván đó. Chơi lại từ đầu thì mọi con lại là vi khuẩn.

## Bậc 1: nơi sống tạo ra thân

Bản đang chơi có đủ ba thân, mỗi thân một dáng riêng: Trườn có chân, Vòm có mũ và tua, Lướt có hai cánh vây. Luật mọc thân đang chạy nằm ở [Nuôi đàn](../nuoi-dan/design.md): sống 3 mùa ở nhà của thân nào thì mọc thân đó. Bản 5.2 đang chờ duyệt rút xuống 2 mùa, và mỗi chuyến nuôi chỉ mọc đúng một thân. Bảng dưới là bản đầy đủ để dành.

| Chỉ số | Đơn bào | Trườn | Vòm | Lướt |
| --- | --- | --- | --- | --- |
| Nhà | Không có | Đồng cát, hang | Rạn | Nước mở |
| Máu | 6 | 16 | 20 | 13 |
| Công | 2 | 5 | 4 | 5 |
| Giáp | 0 | 2 | 4 | 1 |
| Tốc | 2 | 3 | 2 | 5 |
| Lý trí | 6 | 12 | 14 | 12 |
| Biến ảo | 6 | 14 | 8 | 12 |
| Cơ duyên | 10 | 10 | 10 | 10 |
| Sinh sản | 14 | 8 | 10 | 12 |
| Mở khi | Có sẵn | Kiếm ăn sát đáy 3 mùa | Bám rạn đá 3 mùa | Trôi ngoài nước mở 3 mùa |

Đánh ở nhà mình thì hợp, đánh ở nhà của thân khác thì kỵ, theo luật Hợp và kỵ ở [Phái hệ](../phai-he/design.md). Thử 40 con mỗi bên ở bậc 2: Mũi Lao thắng Hoa Nọc 97% ngoài nước mở, nhưng chỉ 46% khi đánh trong rạn.

## Bậc 2: cách sống tạo ra phái

Thân gặp cách sống thì thành một trong chín phái. Chỉ số, bản năng và ngón riêng của từng phái nằm ở [Phái hệ](../phai-he/design.md).

| Nhánh | Điểm chung | Hợp việc | Điều kiện chung để mở |
| --- | --- | --- | --- |
| **Nanh**, săn mồi | Công cao, ít Giáp, sinh ít | Đi săn, đứng giữa | Thắng 3 trận với mồi vàng |
| **Rêu**, cộng sinh | Nhiều Máu, sinh nhiều, đứng sau thì mỗi nhịp hồi cho hàng trước bằng 6% Máu của mình | Ấp, đứng sau | Sống cạnh một loài khác 4 mùa mà không đánh |
| **Càng**, xây và giữ | Nhiều Giáp, chậm | Đào, xây, đứng trước | Đào 40 Khoáng và giữ nơi cư trú qua một lần bị tấn công |

Ba nhánh khắc nhau vòng tròn. Trung bình ở bậc 3 khi quân số bằng nhau: Càng thắng Nanh 60%, Nanh thắng Rêu 68%, Rêu thắng Càng 65%. Ba thân cũng khắc nhau: Trườn thắng Lướt 59%, Lướt thắng Vòm 62%, Vòm thắng Trườn 54%.

## Bậc 3: giác quan

| Nhánh | Thay đổi | Mở khi |
| --- | --- | --- |
| **Quang**, nhìn | Lý trí +12, nhìn rõ trong vùng tối | Thắng 5 trận trong rừng tảo rậm |
| **Âm**, nghe | Biến ảo +13, đứng hàng sau vẫn đánh đủ sát thương, thấy kẻ nấp | Cho ít nhất 5 con gác suốt 6 mùa |
| **Xúc**, cảm | Cơ duyên +10, Lý trí +4, đọc điềm rõ hơn 1 bậc | Khám phá 12 ô mới |

## Bậc 4: Đỉnh

| Đỉnh | Dành cho | Khả năng | Mở khi |
| --- | --- | --- | --- |
| Đồ Tể | Nanh | Con địch còn dưới 10% Máu chết ngay | Hạ 3 trùm |
| Rình Rập | Nanh | Nhịp đầu nhận ít hơn 30% | Thắng 4 trận phục kích |
| Y Sư | Rêu | Hồi 10% Máu mỗi nhịp thay vì 6% | Hai lần nuôi đàn từ dưới 60% lên đầy |
| Ký Chủ | Rêu | Thu phục 40% số con thua thay vì 22% | Thu phục tổng cộng 60 con |
| Thành Lũy | Càng | Cả đội nhận ít hơn 12% sát thương | Giữ được đất trước địch mạnh gấp rưỡi |
| Thợ Cả | Càng | Xây và nâng cấp rẻ hơn 30%, sửa được máy cổ | Xây 3 công trình |

Các Đỉnh thiên về đánh đều đưa một trận ngang sức từ 50% lên khoảng 60–65%, nên không Đỉnh nào trội hẳn.

Bậc 2 lấy chỉ số của phái. Lên bậc 3 và 4 thì Máu, Công, Giáp nhân thêm 1,4 và 1,35. Đàn hơn một bậc gần như chắc thắng đàn cùng số con.

## Giá và số lượng

| Lên bậc | Giá mỗi con | Linh trí cần có |
| --- | --- | --- |
| 1 | 3 Gene, 4 Dưỡng | 0 |
| 2 | 8 Gene, 6 Khoáng | 20 |
| 3 | 20 Gene, 8 Khoáng | 40 |
| 4 | 45 Gene, 16 Khoáng, thêm 1 Mảnh cổ cho mỗi 10 con | 75 |

- Từ bậc 2, mỗi lệnh tiến hóa ít nhất 5 con, nhiều nhất 8 con cộng 6% sức chứa.
- Con tiến hóa nằm trong kén 1 mùa, không làm việc và không đánh, rồi ra khỏi kén với một nửa số tuổi. Mất nơi cư trú là mất luôn số kén trong đó.
- Đã chọn nhánh thì không đổi lại. Muốn nhánh khác phải nuôi lứa mới.

**Lối mòn:** bậc nào quần xã đã có 20 con lên tới thì về sau lên bậc đó rẻ hơn 30% Gene và Khoáng.

Luật này cần có vì con già chết thì con non phải đi lại từ bậc 1. Khi thử bỏ nó ra, hơn 1 trong 10 ván đầu kẹt lại trước Vòm Cổ, do Gene kiếm được chỉ vừa đủ thay con già. Có nó thì dưới 1 trong 100 ván bị kẹt.

**Ví dụ:** đàn có 40 Vòm, 200 Gene, 150 Khoáng và sức chứa 100. Tài nguyên đủ cho 25 con lên bậc 2, nhưng mỗi lệnh chỉ được 14 con. Người chơi có thể cho 14 con thành Nanh mùa này, 11 con thành Rêu mùa sau, còn 15 con giữ bậc 1 cho đỡ tốn thức ăn.

## Tiến hóa đúng và ép tiến hóa

|  | Tiến hóa đúng | Ép tiến hóa |
| --- | --- | --- |
| Nhiệm vụ của nhánh | Đã làm xong | Chưa xong, trả gấp rưỡi Gene để vượt |
| Nơi sống | Đúng nhà của thân | Đâu cũng được |
| Nhịp độ | Mỗi loài nghỉ ít nhất 1 mùa giữa hai lần | Mùa nào cũng bắt hóa kén |
| Hậu quả | Oán tăng chậm hơn 25%, hiếm khi tách bầy | +15 Oán mỗi lần vượt nhiệm vụ, +8 rồi +16 nếu làm liên tiếp |

Ép không bị cấm, vì có lúc phải cần quân gấp. Nhưng đàn sẽ nhớ.

## Thích nghi với môi trường

Đóng quân đủ lâu ở nơi khắc nghiệt thì loài mang dấu của nơi đó và truyền lại cho con.

| Dấu | Có được khi | Tác dụng |
| --- | --- | --- |
| Chịu nóng | 8 mùa cạnh miệng phun | Vào vùng nhiệt không mất quân |
| Chịu tối | 8 mùa trong hang hoặc vùng tối | Không bị trừ Lý trí ở vùng tối |
| Chịu độc | 8 mùa cạnh vùng chết | Vào vùng chết không mất quân |
| Chịu đói | Qua 3 mùa Lạnh thiếu ăn | Mùa Lạnh ăn ít hơn 25% |

## Nhánh mở thêm theo ba lựa chọn

| Lần chọn | Tự Do mở | Cực Đoan mở |
| --- | --- | --- |
| 1 | Loài lai hai thân, có hai nhà, mang bản năng của hai phái, mỗi cái mạnh bằng 60% | Lò Dung Nham và thú dung nham |
| 2 | Con mang hai cách sống | Vực Băng và thú băng |
| 3 | Con mang hai giác quan | Hố Áp và thú áp vực |
| 4 | Con mang hai dấu cơ duyên | Danh hiệu, không còn môi trường mới |
| Từ lần 5 | Mỗi lần một cổ chủng của các mẻ thử trước | Danh hiệu |

Quân Chủ không mở loài lẻ mà mở binh chủng đánh theo đội hình lớn, xem [Giai đoạn 2 tới 4](../giai-doan-2-4/design.md).

## History

- 2026-12-25: mọc thân còn 2 mùa, mỗi chuyến nuôi một thân. Bản 5.2, chờ duyệt.
- 2026-12-24: ba thân vào game. Đầu đàn hóa hình không còn mang sang ván sau, vì bầy mới sinh mà có sẵn con tiến hóa là trái mạch.
- 2026-12-24: đầu đàn hóa hình sau khi hạ Kẻ Nuốt chạy trong game.
- 2026-12-24: con số của ba nhánh bậc 2 chuyển sang Phái hệ. Rình Rập từ một nửa còn 30% vì trận chỉ dài khoảng 3 nhịp. Loài lai mang bản năng của hai phái.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
