# Vùng 2: Rừng Tảo Trôi, map và đường qua màn

**Status:** designed · **Updated:** 2026-12-26 · [Bản đồ](design.md) · [GDD](../../GDD.md)

Mới có phiếu tối giản và luật, chưa có hình, chưa vào game. Người thiết kế giao toàn quyền chọn map và đường qua màn (D-076), riêng hình thì vẫn phải duyệt trước khi dựng (D-062).

Đi thử: mở [trang map tối giản](https://claude.ai/artifact/QYPoJjQdFU8roex5JrSHVm), chọn các mục "Rừng Tảo Trôi". Qua một tầng thì bấm "Xuống tầng dưới" để mang đúng số con còn lại đi tiếp. Phiếu nằm ở `tools/mo_hinh_map/map-2/`, do máy dựng và được chứng minh là đi được, cách tính ở [Tính map bằng toán](toan-map.md). Soát lại: `node tools/mo_hinh_map/kiem.js map-2`.

> **Đang dựng lại thành bản bốn** theo luật mới của [Cả đàn qua tầng](../ca-dan/design.md) (D-082 tới D-087): cả đàn đi chung, map tối phải trinh sát, ba tầng dài chừng 30, 40, 50 mùa, có chỗ nấp cạnh Lưỡi Hái. Chỗ nào ở trang này nói "từng nhóm một", "mất hết thì nuôi lại từ đầu tầng" hay "mười bước" là luật cũ của bản ba.

**Đây là bản ba.** Bản đầu 16 ô, quá đơn giản. Bản hai 25 ô, nhiều lối chồng chéo mà bốn mùa đã tới nơi: thêm lối thì chỉ thêm đường tắt. Người thiết kế muốn phải đi nhiều màn, nhiều mùa, mỗi đàn một đường riêng, bắt buộc dùng chiêu, và có nhiều cách giải. Bản ba là ba tầng rừng, 86 ô, mỗi nhóm đi 71 tới 80 mùa mới xuống tới đáy (D-080).

## Vì sao phải rời Tổ cũ

Ở Vùng 1, nước chảy từ Tổ xuống Khe Thứ Hai, Hốc Cụt rồi dừng ở Cửa Vực. Kẻ Nuốt nằm chắn đúng chỗ đó. Nó chết thì cửa mở, và nước mang mùi Tổ chảy thẳng ra rừng. Bên kia có Lưỡi Hái, kẻ lần theo mùi tổ.

Tổ cũ không còn gì che. Tổ mới là **Gốc Rỗng**, nằm dưới đáy rừng, sau ba tầng lá. Quanh Gốc Rỗng có đủ ba loại cửa, mỗi loại chỉ một thân giữ được: gai cho Vòm, xiết cho Lướt, kẽ cho Trườn. Vì vậy phải đưa đủ ba nhóm xuống thì mới giữ được. Lưỡi Hái tới tận cửa tổ.

## Mười bước

Mỗi nhóm lặn qua ba tầng nối nhau, rồi tới nhóm sau. Xong ba nhóm thì đánh Lưỡi Hái.

| Bước | Nhóm | Tầng | Vào với, cửa xuống đòi | Đường êm ngắn nhất | Phải dùng chiêu qua cửa | Cách giải |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Vòm | 1. Mái Tán | 3 con, 4 con | 17 mùa | 4 lần | 6 |
| 2 | Vòm | 2. Lưng Rừng | 4 con, 6 con | 24 mùa | 3 lần | 4 |
| 3 | Vòm | 3. Lòng Rễ, lên bậc 4 | 6 con, 8 con | 30 tới 32 mùa | 5 lần | 5 tới 6 |
| 4 | Lướt | 1. Mái Tán | 3 con, 4 con | 18 mùa | 3 lần | 7 |
| 5 | Lướt | 2. Lưng Rừng | 4 con, 6 con | 29 mùa | 4 lần | 8 |
| 6 | Lướt | 3. Lòng Rễ, lên bậc 4 | 6 con, 8 con | 33 mùa | 5 lần | 8 |
| 7 | Trườn | 1. Mái Tán | 3 con, 4 con | 15 tới 16 mùa | 3 lần | 5 |
| 8 | Trườn | 2. Lưng Rừng | 4 con, 6 con | 29 tới 32 mùa | 4 lần | 4 |
| 9 | Trườn | 3. Lòng Rễ, lên bậc 4 | 6 con, 8 con | 30 mùa | 4 lần | 7 |
| 10 | Cả ba | Trận Lưỡi Hái ở cửa tổ |  | [Số nháp](toan-map.md#trận-trùm) |  |  |

Hai số trong một ô là hai dạng của thân đó. "Cách giải" đếm những đường êm dùng khác nhau ít nhất một cửa và không dài hơn đường ngắn nhất quá 7 mùa. Đường liều và đường vòng xa hơn không đếm, nên thật ra còn nhiều hơn.

**Qua một tầng khi** đã ăn ở cả hai vùng sống của mình, đủ con, rồi tới cửa xuống. Mang theo đúng số con còn lại, không phải số cửa đòi. Con mang dư đỡ được những lần bị cắn ở tầng sau.

**Mất hết thì** nuôi lại từ đầu tầng đó, không về lại tầng trên.

- Vẫn từng nhóm một. Nhóm sau đi lại đúng ba tầng ấy, nhưng qua cửa khác, tới vùng sống khác. Chỗ quái ngủ và hướng nước đã biết từ chuyến trước vẫn dùng được.
- Không có đồng hồ đếm. Mùi đậm theo số nhóm đã lớn: nhóm thứ nhất lớn thì lá ngoài cửa tổ rung, nhóm thứ hai lớn thì nó ló ra, nhóm thứ ba lớn thì nó tới.
- Thua trận thì theo đúng luật Vùng 1: mỗi nhóm giữ ít nhất một con, nuôi lại cho đủ (D-052).

## Khu, vách và cửa riêng

Mỗi tầng chia thành nhiều **khu**, giữa hai khu là vách. Trong khu thì ô nào sát cạnh là bơi sang được. Muốn sang khu khác chỉ có **cửa riêng**, và phải dùng chiêu:

| Cửa | Của ai | Qua bằng cách nào |
| --- | --- | --- |
| Kẽ | Trườn | Khe hẹp, chỉ thân dài dẹp mới lách lọt |
| Gai | Vòm | Bụi gai và nọc, chỉ mai cứng mới đè qua |
| Xiết | Lướt | Dòng siết, chỉ kẻ lao nhanh mới xuyên thủng |

- Thân khác không qua được. **Quái cũng không qua được**, nên cửa còn là chỗ thoát thân.
- Qua cửa xong thì chiêu nghỉ hai mùa. Vừa dùng chiêu để thoát quái thì phải chờ mới qua cửa được, và ngược lại. Đây là chỗ phải tính.
- Cửa mở cả hai chiều, chỗ nào vào được thì ra được, không có ngõ kẹt.

Nhờ vách, bỏ chiêu ra là không ai rời nổi khu đầu. Điều này máy chứng minh cho cả năm dạng ở cả ba tầng.

## Ba tầng

| Tầng | Ô | Khu | Cửa | Quái | Học được |
| --- | --- | --- | --- | --- | --- |
| 1. Mái Tán | 22 | 4 | 15 | 1 Bầy Mút, 1 Dây Thắt | Cửa riêng. Quãng xa, rừng rậm mỗi thứ một chỗ |
| 2. Lưng Rừng | 30 | 5 | 16 | 2 Bầy Mút, 2 Dây Thắt | Để dành chiêu. Chọn vùng sống nào tới trước |
| 3. Lòng Rễ | 34 | 6 | 21 | 3 Bầy Mút, 2 Dây Thắt | Ghép hết. Nhiều vùng sống, phải bỏ bớt nơi không đáng tới |

| Tầng | Khu | Các ô | Có gì |
| --- | --- | --- | --- |
| 1 | Bờ Rách, chỗ vào | A1 B1 B2 C1 D1 D2 | Rêu. Quãng xa ở D2 |
| 1 | Nếp Lá | A2 A3 A4 B4 C4 | Cát, rạn |
| 1 | Lòng Tán | B3 C2 C3 D3 E2 E3 | Nước mở, nước xoáy. Bầy Mút và Dây Thắt cùng ở đây |
| 1 | Miệng Sụt, cửa xuống F2 | E1 F1 F2 F3 F4 | Hang có vỏ. Rừng rậm ở E1 |
| 2 | Vai Dây, chỗ vào | A1 A2 B2 B3 B4 | Dây Thắt nấp ngay ở B2 |
| 2 | Hõm Nát | A3 A4 A5 B5 | Cát, nước mở, Dây Thắt |
| 2 | Sống Lưng | B1 C1 C2 C3 D1 E1 F1 F2 | Nước xoáy có vỏ, rạn. Bầy Mút, hai chỗ rậm, một quãng xa |
| 2 | Cột Nhớt | C5 D2 D3 D4 D5 | Nước mở, rêu. Không có quái, chỗ để nghỉ |
| 2 | Đáy Treo, cửa xuống G5 | E5 F3 F4 F5 G1 G2 G3 G5 | Hang có vỏ, cát, rạn, Bầy Mút |
| 3 | Cổ Rễ, chỗ vào | A1 B1 B2 C1 C2 | Bầy Mút và Dây Thắt, không có mồi. Vào là phải đi ngay |
| 3 | Ruộng Rêu | A2 A3 A4 B3 C3 C4 C5 | Nước mở có vỏ, rêu |
| 3 | Khe Dọc | D1 D2 D3 D4 E1 | Hang, rạn, Bầy Mút |
| 3 | Bọng Nước | E3 E4 F3 F4 G3 | Nước xoáy, hai chỗ rậm, một quãng xa, Bầy Mút |
| 3 | Nền Chìm | D5 E5 F5 G4 G5 H5 | Đủ cả ba loại vùng sống, không có quái |
| 3 | Gốc Rỗng, tổ mới ở H1 | E2 F1 F2 G2 H1 H2 | Cát, Dây Thắt canh ở F1 |

**Mỗi thân một đường.** Không hai thân nào qua chung một cửa. Số ô đi chung nhiều nhất là 55, 65 và 59 phần trăm ở ba tầng. Ví dụ ở Lòng Rễ: Vòm qua Khe Dọc và Bọng Nước, Trườn luồn xuống Nền Chìm, Lướt ăn ở Ruộng Rêu rồi vọt thẳng qua Khe Dọc.

**Người biết tính đi nhanh hơn hẳn.** Cho hai người chơi máy đi mỗi dạng một trăm ván:

| | Tầng 1 | Tầng 2 | Tầng 3 |
| --- | --- | --- | --- |
| Đường êm ngắn nhất | 15 tới 18 mùa | 24 tới 32 | 30 tới 33 |
| Người thấy mồi gần thì tới, không tính trước quái | qua 81 tới 100 ván, mất 18 tới 74 mùa | qua 97 tới 100 ván, 30 tới 67 mùa | qua cả 100 ván, 48 tới 87 mùa |
| Người bấm bừa, cho 110 mùa | qua 4 tới 17 ván | 0 tới 2 ván | 0 ván |

Đi vụng vẫn xuống được, nhưng thường mất con giữa đường. Khoảng cách giữa hai dòng đầu là phần để người chơi tự tìm cách tốt nhất.

**Vì sao ăn đủ hai nơi thì lên bậc 4:** mồi trong rừng không giống mồi lòng chảo. Mỗi vùng sống bồi cho thân một nửa, thiếu nửa nào cũng không lớn thêm được.

## Ba luật mới, một phép tính

Mọi việc đều dùng phép tính của trận trùm: **phần của mình = số mình ÷ (số mình + số nó)**. Mỗi mùa cộng thêm một phần, được nửa là xong. Màn hình luôn ghi trước là mấy mùa.

| Gặp gì | Số của mình | Ví dụ |
| --- | --- | --- |
| Quãng xa 4 | Tốc độ | Mũi Lao 5 ÷ 9, qua ngay. Tốc độ 2 thì 2 mùa. Mai Đá 1 ÷ 5, mất 3 mùa |
| Rậm 4 | Lý trí | Vòm 4 ÷ 8, qua ngay. Trườn 2 mùa. Mũi Lao 3 mùa |
| Vỏ 3 | Công | Hàm Cát 3 ÷ 6, ăn ngay. Rễ Xương mất 2 mùa mới ăn được một mồi |

Ba chỉ số còn lại:

- **Sinh sản** đọ với 3. Rễ Xương, Hàm Cát, Hoa Nọc: một bữa ở vùng sống là thêm một con. Mai Đá, Mũi Lao phải hai bữa. Ăn ở đất lạ thì tính nửa bữa.
- **Thủ:** bị cắn thì mất Công của nó ÷ (Công của nó + Thủ của mình) số con, làm tròn xuống, ít nhất 1.
- **Né** bằng hoặc hơn Lý trí của nó thì nó đớp hụt. Mũi Lao thoát mọi cú đớp của Bầy Mút, không thoát được Dây Thắt.

| Mất mấy con khi đang có 5 | Rễ Xương | Hàm Cát | Mai Đá | Hoa Nọc | Mũi Lao |
| --- | --- | --- | --- | --- | --- |
| Bầy Mút, Công 2, Lý trí 4 | 2 | 2 | 1 | 2 | 0 |
| Dây Thắt, Công 5, Lý trí 5 | 3 | 3 | 2 | 3 | 4 |

**Kẹt** là đang ở giữa quãng xa hay giữa rừng rậm, chưa bơi ra được. Vẫn dùng chiêu được, vẫn bị ngửi thấy máu. Kẹt không dựa vào may rủi: người thiết kế muốn "theo tỉ lệ", và game này luôn cho thấy trước mùa sau, nên tỉ lệ được cộng dồn thay vì tung xúc xắc.

**Dây Thắt** nấp một chỗ, không bao giờ đuổi. Nó quấn chậm: bơi ngang thì không sao, ai còn ở cạnh nó sang mùa thứ hai thì bị siết. Siết xong nó nghỉ 3 mùa. Nọc của Hoa Nọc làm nó tê, Mai Đá khép tổ thì nó không siết được. Con này được chọn vì nó phạt đúng kẻ bị kẹt, nên chỉ số nào yếu là thấy ngay.

## Bảng phải điền của map mới (D-067)

| Câu phải trả lời | Trả lời |
| --- | --- |
| Mỗi chỉ số có việc gì | Tốc độ: quãng xa. Lý trí: rừng rậm. Công: vỏ. Sinh sản: tách con. Thủ và Né: lúc bị cắn |
| Thân nào giỏi, kém chặng nào | Vòm giỏi rậm, kém xa. Lướt giỏi xa, kém rậm và đẻ chậm. Trườn đẻ nhanh, xa và rậm đều phải kẹt thêm một mùa |
| Chặng xa ở đâu | Tầng 1 ô D2. Tầng 2 ô B1, G1. Tầng 3 ô D3, E4, G2. Cùng số 4 |
| Kẹt thì sao | Chờ đủ số mùa đã ghi trước là ra. Không bao giờ kẹt mãi |
| Nhóm yếu nhất còn đường về không | Còn. Cả năm dạng, vào với đúng số con đã ghi hoặc nhiều hơn, đều có đường êm ở cả ba tầng. Lỡ còn quá ít con giữa đường thì đi lại tầng đó |
| Màn hướng dẫn nói gì | Bước 1 dạy cửa riêng, quãng xa, rừng rậm. Bước 2 dạy vỏ. Thẻ đầu tầng đặt số của nhóm cạnh số của ô |
| Phép thử nào giữ | `tools/mo_hinh_map/kiem.js`, chạy trong `tools/kiem_tra.py` |

Đổi từng chỉ số rồi tính lại đường êm, viết theo tầng 1, 2, 3:

| Đổi | Trước | Sau |
| --- | --- | --- |
| Lý trí của Rễ Xương từ 3 lên 5 | 16, 32, 30 | 16, 23, 30 |
| Lý trí của Mũi Lao từ 1 lên 5 | 18, 29, 33 | 16, 17, 26 |
| Lý trí của Mai Đá từ 4 xuống 1 | 17, 24, 32 | 17, 24, 38 |
| Tốc độ của Mai Đá từ 1 lên 5 | 17, 24, 32 | 17, 24, 24 |
| Sinh sản của Mũi Lao từ 1 lên 5 | 18, 29, 33 | 18, 29, 28 |
| Công của Hàm Cát từ 3 xuống 1 | 15, 29, 30 | 16, 32, 30 |

Lý trí và Tốc độ đổi đường nhiều nhất. Thủ và Né không đổi đường êm, vì đường êm là đường không bị cắn. Hai số đó cứu người đi liều. Hai dạng của một thân đi khá giống nhau, khác ở chỗ cạy vỏ, chỗ kẹt và chiêu tự vệ.

## Bậc 4, bản nháp

Mỗi dạng thêm 5 điểm, tổng 20 (D-074). Điểm dồn vào thứ nó đã giỏi, và vá một chỗ kém để người chơi thấy khác ngay. Số này đo lại khi làm trận Lưỡi Hái.

| Dạng | Công | Thủ | Né | Tốc độ | Lý trí | Sinh sản |
| --- | --- | --- | --- | --- | --- | --- |
| Rễ Xương | 3 | 3 | 3 | 3 | 3 | 5 |
| Hàm Cát | 5 | 3 | 3 | 3 | 3 | 3 |
| Mai Đá | 3 | 7 | 1 | 2 | 5 | 2 |
| Hoa Nọc | 3 | 4 | 2 | 3 | 5 | 3 |
| Mũi Lao | 4 | 2 | 5 | 7 | 1 | 1 |

## Trận Lưỡi Hái, khung để đo

- Đánh ngay cửa Gốc Rỗng, sau khi nhóm thứ ba lên bậc 4.
- Vẫn ba chỗ đứng, ba kiểu đòn, mỗi kiểu có một thân đỡ. Người chơi không phải học lại từ đầu.
- Khác ở chỗ nó **nấp**: dấu hiệu tới muộn hơn Kẻ Nuốt, và Lý trí của nhóm đứng đúng chỗ kéo dấu hiệu đó dài ra. Nhờ vậy Lý trí có việc rõ ràng.
- Đích đo giống Kẻ Nuốt: đáp đúng hết thì thắng, bấm bừa hay bấm mãi một nút thì thua, với cả 4 và 5 con mỗi nhóm.

## Khuôn cho mọi vùng sau

Đọc trước [mười luật map](design.md#luật-cho-mọi-map-từ-vùng-2).

1. **Vì sao phải đi:** chuyện vừa xảy ra ở vùng trước khiến chỗ cũ không ở được.
2. **Đi qua nhiều màn:** ít nhất ba tầng nối nhau, tầng sau dài và nhiều khu hơn tầng trước. Tầng đầu dạy luật mới.
3. **Mỗi thân một đường:** cửa riêng bắt phải dùng chiêu, hai vùng sống bắt buộc, ít nhất bốn cách giải. Máy tính đường trước, dựng map sau.
4. **Trùm:** ba thân đỡ ba đòn, thêm một điều mới. Hạ nó thì cửa mở, và cửa mở sinh ra lý do của vùng kế.

| Vùng | Luật mới | Trùm thêm điều gì |
| --- | --- | --- |
| 1. Lòng Chảo Ấm | Máu, dòng nước, thân và dạng | Ba đòn, ba chỗ đứng |
| 2. Rừng Tảo Trôi | Cửa riêng, sáu chỉ số trên đường, Dây Thắt, cả đàn đi chung, trinh sát, mẫu gen | Nấp, dấu hiệu muộn |
| 3. Rạn Nghìn Màu | Sáng và Tối, tầng thiếu một loại đất | Nghìn con như một, đánh lan |
| 4. Đồng Xác | Sâu | Giải di tích thay cho trùm |
| 5. Thành Phố Câm | Khí, máy | Lặp một lệnh là bị phản đòn |
| 6. Rãnh Tối | Ghép mọi luật | Mọi thứ đã học |

Vùng 3 trở đi mới là nháp, lấy từ [Kho](../../kho.md), chốt khi tới lượt.

## Còn phải làm trước khi dựng

1. Người thiết kế đi thử phiếu và nói chỗ nào chưa hợp lý.
2. Vẽ thử hình cả vùng và hình bậc 4 của năm dạng, đủ [mọi mức đồ họa](../do-hoa/design.md) (D-079), đưa duyệt.
3. Đưa luật vào game, cho mô hình và game đi cùng đường rồi so từng mùa.
4. File html đang 24,7 MB, trần là 25. Hình Vùng 2 cần chừng 3 MB, nên phải nén bớt hoặc tách file trước.
