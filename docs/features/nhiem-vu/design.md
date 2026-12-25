# Nhiệm vụ

**Status:** designed · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

Nhiệm vụ là thứ dắt đàn đi lên. Tiến hóa thì chặt: muốn lên bậc đúng cách phải sống đúng kiểu của phái đó. Còn lại thì thả: trong một hồi, làm việc nào trước cũng được.

Lúc chơi, nhiệm vụ hiện ra như một cơn thèm hay một nỗi sợ của cả đàn. Tới Hồi 4 người chơi mới đọc được rằng cái nào cũng có mã do Hệ Thống phát.

## Đang chạy trong game

Ba mục tiêu nối nhau, luôn nằm ở mép trên màn hình và tự đếm: đưa 3 con về Khe Đá, nuôi đủ 12 con và 3 phái, hạ Kẻ Nuốt. Luật nằm ở [Nuôi đàn](../nuoi-dan/design.md). Phần dưới là bản đầy đủ để dành.

**5.2, chờ người thiết kế duyệt:** mục tiêu giữa tách thành ba chuyến, và câu nào cũng nói luôn để làm gì. "Chuyến 1 trên 3: nuôi nhóm Trườn để đỡ cú nuốt" thay cho "Nuôi đàn đánh Kẻ Nuốt: 4/12 con, 1/3 phái". Luật 7 ở dưới đã đòi trả lời "làm xong được gì" từ đầu, bản đang chơi thì chưa làm được.

## Năm loại

| Loại | Ai giao | Để làm gì | Có bắt buộc không |
| --- | --- | --- | --- |
| **Trục** | Câu chuyện | Đưa đàn qua từng hồi, mỗi việc mở một cơ chế | Có, nhưng tự chọn thứ tự trong hồi |
| **Thôi thúc** | Thân thể của phái | Mở bậc, mở phái, mở ngón riêng | Muốn tiến hóa đúng thì phải làm. Ép thì trả giá |
| **Khao khát** | Một con có tên | Chữa vết lòng, được Di huấn hiếm | Không |
| **Lời nước** | Dấu vết trên map | Câu đố, bí mật, vết cũ | Không. Cửa nào chặn đường thì luôn có lối vòng |
| **Mệnh lệnh** | Hệ Thống, từ Hồi 4 | Thưởng lớn, giá là đàn | Không, từ chối được |

Khao khát nằm ở [Vòng có tên](../vong-co-ten/design.md), Lời nước nằm ở [Câu đố](../cau-do/design.md).

## Bảy luật cho chặt

1. Mỗi nhiệm vụ mở đúng một thứ, và thứ đó dùng được ngay mùa sau.
2. Cùng lúc chỉ ghim tối đa 3 việc: một Trục và hai Thôi thúc. Các việc khác đếm ngầm.
3. Đếm từ đầu ván. Việc đã làm trước khi thấy nhiệm vụ vẫn được tính.
4. Việc nào cũng có ít nhất hai cách làm xong, trong đó một cách không cần may mắn.
5. Không nhiệm vụ nào hỏng hẳn. Điều kiện "liền nhau" mà đứt thì chỉ đếm lại phần đó.
6. Không giao việc vặt. Con số nào cũng đi kèm một cách chơi cần học.
7. Lúc nào cũng trả lời được ba câu: vì sao đàn muốn làm, làm xong được gì, đang tới đâu.

Đứng yên 8 mùa ở một việc Trục thì con già nhất đàn nói thêm một câu, rõ hơn câu trước.

## Trục chính

### Hồi 1: học bằng cách sống

Sáu việc, cộng lại đúng 20 linh trí của Hồi 1.

| Mã | Việc | Xong khi | Linh trí | Mở ra |
| --- | --- | --- | --- | --- |
| T1-1 | Ăn | Nuốt 3 Hạt Trôi | 3 | Ba màu xanh, vàng, đỏ |
| T1-2 | Né | Qua 2 mùa có kẻ đỏ ở ô kề mà không mất con nào | 3 | Rút lui |
| T1-3 | Tách | Có 4 con | 3 | Phân việc |
| T1-4 | Nếm nước | Đi theo một vết Máu tới tận chỗ nó bắt đầu | 3 | Lớp phủ [Vết](../vet-nuoc/design.md) trên map |
| T1-5 | Bám | Chiếm Khe Đá | 4 | Nơi cư trú, ấp |
| T1-6 | Thành thân | Sống 3 mùa đúng một kiểu: sát đáy, bám rạn hoặc trôi nước mở | 4 | Bậc 1. Tuổi già bắt đầu |

### Hồi 2: từ một bầy thành một đàn

Từ đây Trục không cho linh trí riêng. Linh trí vẫn đến từ các nguồn ở [Chỉ số và thủ lĩnh](../thu-linh/design.md).

| Mã | Việc | Xong khi | Mở ra |
| --- | --- | --- | --- |
| T2-1 | Kẻ đầu tiên có tên | Chọn một con làm thủ lĩnh | Thủ lĩnh, hào quang |
| T2-2 | Phái đầu tiên | Một phái có đủ 8 con | Trang Phái, nấc Luyện của phái đó |
| T2-3 | Nếm để nhớ | Học được cơ quan đầu tiên | [Ghép cơ quan](../co-quan/design.md) |
| T2-4 | Bẻ dòng nước | Dùng một vết để kéo một kẻ săn đi chỗ khác | Hai việc nhỏ: Dắt và Đánh dấu |
| T2-5 | Kẻ Nuốt | Hạ nó, hoặc lừa nó rời cửa | Vùng 2 |
| T2-6 | Hai phái một tổ | Hai phái cùng có từ 8 con | Oán của từng loài, đội hình nhiều phái |
| T2-7 | Sống qua một kỷ | Còn con sống sót sau Kỷ Lôi | Hệ, bốn tư thế đón kỷ |
| T2-8 | Đổi ngôi | Truyền ngôi lần đầu | Di huấn |
| T2-9 | Lưỡi Hái | Hạ nó, hoặc cắt đường nó về tổ | Vùng 3, sang Hồi 3 khi linh trí đủ 50 |

T2-1 luôn tới đầu tiên, T2-9 luôn tới cuối. Bảy việc ở giữa làm theo thứ tự nào cũng được. T2-7 và T2-8 tới theo thời gian, người chơi chỉ chuẩn bị chứ không gọi được.

### Hồi 3 tới 5

| Mã | Việc | Mở ra |
| --- | --- | --- |
| T3-1 | Nói được một câu với tộc lạ | Ngoại giao |
| T3-2 | Có chỗ ở Rạn Mẹ, bằng cách chiếm hoặc được chia | Công trình |
| T3-3 | Một tục của đàn thành hình | [Luật và tục](../luat-va-tuc/design.md) |
| T3-4 | Qua một lần chia phe | Dị loại |
| T3-5 | Qua Bão Mù Rạn | Vùng 4 |
| T3-6 | Đọc được 12 chữ đầu ở Thành Xương | Sổ chữ, sang Hồi 4 khi linh trí đủ 80 |
| T4-1 | Giải Trạm Nghe | Vùng 5, mã thật của mọi nhiệm vụ, Mệnh lệnh |
| T4-2 | Giải Kho Mẫu | Chuyện sáu mẻ trước |
| T4-3 | Giải Xưởng Ấp | Biết chín phái là chín khuôn |
| T4-4 | Qua Linh Canh | Vùng 6 |
| T5-1 | Qua Mẹ Vực | Phòng Điều Khiển |
| T5-2 | Xếp xong bức khắc cuối | Cảnh phản kháng |
| T5-3 | Chọn một trong ba nút | Vòng sau hoặc giai đoạn sau |

## Thôi thúc: con đường của từng phái

Phái nào cũng đi qua bốn nấc, cộng một nấc ẩn.

| Nấc | Được gì | Điều kiện nằm ở |
| --- | --- | --- |
| **Khai** | Lên bậc 2, thành phái | Điều kiện chung của nhánh ở [Tiến hóa](../tien-hoa/design.md), cộng một việc riêng ở bảng dưới |
| **Luyện** | Ngón riêng | Bảng dưới |
| **Ngộ** | Lên bậc 3, chọn giác quan | [Tiến hóa](../tien-hoa/design.md) |
| **Đỉnh** | Lên bậc 4, chọn Đỉnh | [Tiến hóa](../tien-hoa/design.md) |
| **Bí truyền** | Cơ quan gốc, không tốn ô thân | Ẩn, không báo trước |

| Phái | Khai: việc riêng | Luyện: việc riêng | Mở ngón |
| --- | --- | --- | --- |
| Hàm Cát | Một trong ba trận thắng là nằm chờ ở cát, hang hoặc rừng tảo | Phục kích thắng 3 lần ở cùng một ô | Giăng bẫy |
| Rễ Xương | Bốn mùa đó ở ô có xác hoặc kề ô có xác | Rửa sạch vết Máu ở 5 ô | Rút xương |
| Thợ Hang | 40 Khoáng đó đào trong hang hoặc dưới cát | Đào đủ 120 Khoáng trong cùng một hang | Mở hầm |
| Hoa Nọc | Một trong ba trận thắng là địch tự tìm tới | Giữ một ô có vết Độc trong 3 mùa liền | Gieo nọc |
| San Hô | Bốn mùa đó không dời tổ | Giữ một bãi ăn luôn trên nửa trữ lượng trong 8 mùa | Dựng rạn |
| Mai Đá | Lần giữ tổ đó mất không quá 10% quân | Giữ một nơi cư trú 12 mùa không để mất | Khép tổ |
| Mũi Lao | Một trong ba trận thắng gọn trong 2 nhịp | Thắng ở 3 ô khác nhau trong một năm | Đột kích |
| Vây Lụa | Loài sống cạnh đó mạnh hơn mình, màu vàng hoặc đỏ | Đưa quan hệ với một tộc lên 50 | Trạm dọn |
| Anh Vũ | 40 Khoáng đó mang về từ ô cách tổ từ 2 ô | Thám hiểm 8 ô, có 1 ô thuộc vùng sâu hơn | Lặn thẳng |

Việc riêng của phái cũng chính là cách chơi phái đó. Làm xong nấc Luyện thì người chơi đã biết dùng phái.

**Bí truyền** mở khi từ 10 con của phái sống sót ngay tại nơi bị một kỷ hợp với nó đánh trúng.

| Phái | Kỷ | Cơ quan gốc |
| --- | --- | --- |
| Hàm Cát | Đêm Dài | Hàm Kép: chộp được cả thân Vòm |
| Rễ Xương | Xác Khổng Lồ | Rễ Nhớ: ăn xác loài nào thì mượn một cơ quan của loài đó trong 4 mùa |
| Thợ Hang | Dung Nham | Mũi Nung: đường hầm xuyên được hai ô |
| Hoa Nọc | Tiếng Gọi | Nhụy Vọng: mỗi mùa kéo một bầy mồi tới ô mình đứng |
| San Hô | Xác Khổng Lồ | Mầm Trăm Năm: rạn đã dựng tự lan sang một ô kề sau 12 mùa |
| Mai Đá | Lôi | Mai Sấm: lúc khép vỏ thì phản 15% sát thương |
| Mũi Lao | Lôi | Vây Chớp: đột kích được hai lần một mùa |
| Vây Lụa | Nước Chết | Màng Lọc: trạm dọn rửa sạch vết Độc và bệnh của cả vùng |
| Anh Vũ | Đêm Dài | Buồng Rỗng: lặn thẳng mang theo được một ổ ấp |

## Khi không muốn đợi

Chưa xong việc riêng mà vẫn muốn lên bậc thì **ép**: trả gấp rưỡi Gene và loài đó +15 Oán, theo luật ở [Tiến hóa](../tien-hoa/design.md). Con bị ép vẫn thành phái, vẫn có bản năng, nhưng nấc Luyện khóa tới khi làm bù. Nhờ vậy ép là một món nợ, không phải đường tắt miễn phí.

## Mệnh lệnh

Giải xong Trạm Nghe thì Hệ Thống bắt đầu nói thẳng. Nó trả rất hậu, và lần nào cũng đòi một thứ thuộc về đàn. Nhận hay không là quyền của người chơi. Thủ lĩnh sẽ đọc lại từng lệnh đã nhận trong cảnh phản kháng.

| Mã | Nội dung | Trả | Đàn mất |
| --- | --- | --- | --- |
| C-07 | Thu hồi 10 cá thể già | 3 Mảnh cổ | 10 con già, Oán mọi loài +15 |
| C-11 | Giao nộp 3 cá thể trội | Thêm 1 điểm lệnh trong 8 mùa | 3 con mạnh nhất, có thể là con có tên |
| C-15 | Cắt liên lạc với một tộc | 60 Gene | Quan hệ với tộc đó −60 |
| C-23 | Ngừng ghi biên niên sử 4 mùa | Một cơ quan gốc | Không còn dòng nào về 4 mùa đó. Thủ lĩnh sẽ hỏi |
| C-30 | Giữ đàn tránh xa Vùng 6 trong 12 mùa | Kho đầy | Linh trí đứng yên suốt thời gian đó |

## Một nhiệm vụ gồm những gì

Mỗi nhiệm vụ là một dòng dữ liệu, thêm việc mới không phải viết code:

- mã, loại, hồi
- hiện ra khi nào, xong khi nào: đếm cái gì, tới bao nhiêu
- câu thôi thúc, viết theo ba [giác quan](../giong-ke/design.md)
- mở ra thứ gì
- câu gợi ý sau 8 mùa đứng yên
- tên thật trong hồ sơ Hệ Thống, hiện từ Hồi 4
- dòng ghi vào biên niên sử

Ví dụ:

| Phần | Nội dung |
| --- | --- |
| Lúc chơi | "Hàm mỏi. Cát ấm. Nằm xuống, rồi đợi." Khai phái Hàm Cát, 1/3 trận thắng |
| Từ Hồi 4 | M7-21. Dẫn dụ cá thể thân Trườn vào khuôn săn mồi. Hoàn thành |

## Bản đầu lấy gì

Nấc Khai và nấc Luyện của năm phái: Mũi Lao và Rễ Xương ở Bản 2, Hàm Cát, Mai Đá, Hoa Nọc ở Bản 5. Trục truyện rút gọn theo năm hồi, viết ở Bản 4 và Bản 6. Bốn phái còn lại, Ngộ, Bí truyền và Mệnh lệnh nằm trong [Kho](../../kho.md).

## Lấy ý từ đâu

- Người thiết kế muốn nhiệm vụ chặt cho tiến hóa, tự do cho phần còn lại.
- Ancestors: học bằng cách làm đi làm lại đúng việc đó.
- Portal 2: mỗi bài chỉ dạy một ý, rồi mới ghép.

## History

- 2026-12-25: mục tiêu của chặng nuôi đàn tách thành ba chuyến, câu nào cũng kèm lý do. Bản 5.2, chờ duyệt.
- 2026-12-24: trang mới, chưa có code.
