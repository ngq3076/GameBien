# Vùng 2: Rừng Tảo Trôi, map và đường qua màn

**Status:** designed · **Updated:** 2026-12-26 · [Bản đồ](design.md) · [GDD](../../GDD.md)

Đây là **bản bốn**, người thiết kế duyệt cả hai lần ngày 26/12/2026 (D-088). Mới có phiếu tối giản và luật. **Chưa vẽ hình, chưa vào game**, đang dừng ở bước 5 của [thứ tự làm một map](design.md#thứ-tự-làm-một-map).

Đi thử: [trang Cả đàn qua tầng](https://claude.ai/artifact/LcacUQiJPmPeWGRFECPyBs). Phiếu nằm ở `tools/mo_hinh_map/map-2-dan/`. Soát lại: `node tools/mo_hinh_map/dan_kiem.js map-2-dan`. Cách tính ở [Tính map bằng toán](toan-map.md).

Luật cả đàn đi chung, mẫu gen, nuôi lại, trinh sát, mùi nước, chỗ nấp nằm ở [Cả đàn qua tầng](../ca-dan/design.md). Trang này chỉ ghi map của Vùng 2.

## Vì sao phải rời Tổ cũ

Ở Vùng 1, nước chảy từ Tổ xuống Khe Thứ Hai, Hốc Cụt rồi dừng ở Cửa Vực. Kẻ Nuốt nằm chắn đúng chỗ đó. Nó chết thì cửa mở, và nước mang mùi Tổ chảy thẳng ra rừng. Bên kia có Lưỡi Hái, kẻ lần theo mùi tổ.

Tổ cũ không còn gì che. Tổ mới là **Gốc Rỗng**, nằm dưới đáy rừng, sau ba tầng lá. Quanh Gốc Rỗng có đủ ba loại cửa, mỗi loại chỉ một thân giữ được: gai cho Vòm, xiết cho Lướt, kẽ cho Trườn. Vì vậy phải đưa đủ ba nhóm xuống thì mới giữ được. Lưỡi Hái tới tận cửa tổ.

## Đường qua màn

Cả đàn đi chung qua ba tầng nối nhau, rồi đánh Lưỡi Hái. Tầng nào cũng bắt đầu bằng map tối và đội trinh sát.

| Bước | Tầng | Mỗi nhóm vào với | Cửa xuống đòi | Mở xong map thì cả đàn đi | Cách qua khác nhau |
| --- | --- | --- | --- | --- | --- |
| 1 | 1. Mái Tán | 4 con | 5 con | chừng 33 mùa, nhanh 26, lâu 47 | 10 |
| 2 | 2. Lưng Rừng | 5 con | 6 con | chừng 41 mùa, nhanh 37, lâu 52 | 6 |
| 3 | 3. Lòng Rễ, lên bậc 4 | 6 con | 8 con | chừng 52 mùa, nhanh 43, lâu 79 | 5 |
| 4 | Trận Lưỡi Hái | | đủ như [nút Vào trận](../ca-dan/design.md#chỗ-nấp-cạnh-trùm) | [Số nháp](toan-map.md#trận-trùm) | |

Số mùa là đường không bị cắn, máy tính cho đàn ba tới năm dạng, vào đường sớm hay muộn. Chưa kể mùa trinh sát: đội Mai Đá và hai Mũi Lao mở nhanh nhất, 17, 31 và 54 mùa.

- **Qua một tầng khi** nhóm nào cũng đã ăn ở đủ hai vùng sống của mình, đủ con, và cả đàn đã ở cửa xuống. Mang theo đúng số con còn lại, không phải số cửa đòi.
- **Không có mức 5 con** như Vùng 1, và biển không ngừng sinh mồi khi đủ con (D-094). Mồi mọc lại theo số "mọc" trong phiếu của tầng.
- **Cả đàn chết hết** thì đi lại tầng đó với số con và số mẫu gen lúc vào. Mất một dạng thì nuôi lại theo [ba đường](../ca-dan/design.md#nuôi-lại-một-dạng-đã-mất).
- **Thua trận** thì lùi về chỗ nấp, mỗi nhóm giữ ít nhất một con (D-052).

## Khu, vách và cửa riêng

Mỗi tầng chia thành nhiều **khu**, giữa hai khu là vách. Trong khu thì ô nào sát cạnh là bơi sang được. Muốn sang khu khác chỉ có **cửa riêng**, và phải dùng chiêu:

| Cửa | Của ai | Qua bằng cách nào |
| --- | --- | --- |
| Kẽ | Trườn | Khe hẹp, chỉ thân dài dẹp mới lách lọt |
| Gai | Vòm | Bụi gai và nọc, chỉ mai cứng mới đè qua |
| Xiết | Lướt | Dòng siết, chỉ kẻ lao nhanh mới xuyên thủng |

- Thân khác không qua được. **Quái cũng không qua được**, nên cửa còn là chỗ thoát thân.
- Đoàn đi chung thì chỉ cần **có** thân mở được cửa. Từ 5 con trở xuống qua trong một mùa, đông hơn thì hai mùa.
- Qua cửa xong thì chiêu nghỉ hai mùa. Vừa dùng chiêu để thoát quái thì phải chờ mới qua cửa được, và ngược lại. Đây là chỗ phải tính.
- Cửa mở cả hai chiều, chỗ nào vào được thì ra được, không có ngõ kẹt.

Nhờ vách, bỏ chiêu ra là không ai rời nổi khu đầu. Điều này máy chứng minh cho cả năm dạng ở cả ba tầng.

## Ba tầng

| Tầng | Ô | Khu | Cửa | Quái | Học được |
| --- | --- | --- | --- | --- | --- |
| 1. Mái Tán | 26 | 4 | 9, mỗi loại 3 | 2 Bầy Mút, 1 Dây Thắt | Trinh sát, cửa riêng, quãng xa, rừng rậm |
| 2. Lưng Rừng | 34 | 5 | 12, mỗi loại 4 | 2 Bầy Mút, 2 Dây Thắt | Mồi có vỏ, để dành chiêu, tách hai đoàn |
| 3. Lòng Rễ | 41 | 6 | 15, mỗi loại 5 | 3 Bầy Mút, 2 Dây Thắt | Ghép hết, và chỗ nấp cạnh trùm |

| Tầng | Khu gồm các ô | Có gì |
| --- | --- | --- |
| 1 | A5 B5 C5 D4 D5 E5, chỗ vào A5 | Hang ở E5. Quãng xa ở D4 |
| 1 | A3 B1 B3 B4 C1 C2 C3 D3 | Nước xoáy ở A3. Bầy Mút ở C3, Dây Thắt ở B4 |
| 1 | D1 E1 E2 F1 G1 G2 | Rêu ở F1, rạn ở G2. Rừng rậm ở E2. Bầy Mút ở D1 |
| 1 | E4 F2 F3 F4 F5 G3, cửa xuống G3 | Cát ở F3, nước mở ở F4 |
| 2 | A1 A2 B2 B3 C1 C2 C3, chỗ vào A1 | Rạn ở C1. Quãng xa ở C3. Bầy Mút ở B2, Dây Thắt ở C1 |
| 2 | A4 A5 B4 B5 C4 C5 D3 D4 | Hang ở A5, cát ở C4 và D3. C4 vừa rậm vừa có vỏ. Rậm ở B5 |
| 2 | D2 E1 E2 F2 F3 F4 G3 H3 | Nước mở ở E1 và E2, rạn ở F2. Quãng xa ở F4. Dây Thắt ở H3 |
| 2 | G1 G2 H1 H2 | Nước xoáy ở H1 |
| 2 | D5 E4 E5 F5 G4 G5 H5, cửa xuống H5 | Rêu ở E5. Bầy Mút ở G4 |
| 3 | A4 A5 A6 B5, chỗ vào A6 | Không có mồi. Quãng xa ở A4. Bầy Mút ở A5 |
| 3 | A1 A2 A3 B3 B4 C4 | Rêu ở A1. Rậm ở C4. Bầy Mút ở B3 |
| 3 | B1 B2 C1 C2 C3 D1 | Rạn ở C2, nước mở có vỏ ở D1. Rậm ở C1. Bầy Mút ở B1 |
| 3 | D2 D3 D4 D5 D6 E2 E6 F6 | Hang có vỏ ở D4, nước mở ở E2, nước xoáy ở E6. Rậm ở D2, quãng xa ở D3 và D6 |
| 3 | G5 G6 H3 H4 H5 I3 I5 I6 | Cát ở I3 và I5, rạn ở I6. **Ô trú G5.** Dây Thắt ở H3 và H4 |
| 3 | E4 F3 F4 F5 G2 G3 H1 H2 I1, vực trùm | Khu to nhất tầng, không có mồi. Lưỡi Hái ở I1, **hốc nấp H1** |

Máy đã soát và cả ba tầng đều đạt (số đo ngày 26/12/2026):

- Chỉ còn một thân bất kỳ thì vẫn tới được mọi ô, và ở mốc Mùi nước cao nhất vẫn có đường không bị cắn cho cả năm dạng.
- Bấm bừa 200 ván mỗi tầng thì không ván nào đủ điều kiện đi tiếp, và không gặp thế nào vô lý.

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

Đi chung thì quãng xa tính theo nhóm chậm nhất, rừng rậm tính theo nhóm khôn nhất, bị cắn thì tính theo nhóm đứng mũi, xem [Cả đàn di chuyển](../ca-dan/design.md#cả-đàn-di-chuyển).

**Kẹt** là đang ở giữa quãng xa hay giữa rừng rậm, chưa bơi ra được. Vẫn dùng chiêu được, vẫn bị ngửi thấy máu. Kẹt không dựa vào may rủi: người thiết kế muốn "theo tỉ lệ", và game này luôn cho thấy trước mùa sau, nên tỉ lệ được cộng dồn thay vì tung xúc xắc.

**Dây Thắt** nấp một chỗ, không bao giờ đuổi. Nó quấn chậm: bơi ngang thì không sao, ai còn ở cạnh nó sang mùa thứ hai thì bị siết. Siết xong nó nghỉ 3 mùa. Nọc của Hoa Nọc làm nó tê, Mai Đá khép tổ thì nó không siết được. Con này được chọn vì nó phạt đúng kẻ bị kẹt, nên chỉ số nào yếu là thấy ngay.

## Bảng phải điền của map mới (D-067)

| Câu phải trả lời | Trả lời |
| --- | --- |
| Mỗi chỉ số có việc gì | Tốc độ: quãng xa. Lý trí: rừng rậm. Công: vỏ. Sinh sản: tách con. Thủ và Né: lúc bị cắn |
| Thân nào giỏi, kém chặng nào | Vòm giỏi rậm, kém xa. Lướt giỏi xa, kém rậm và đẻ chậm. Trườn đẻ nhanh, xa và rậm đều phải kẹt thêm một mùa |
| Chặng xa ở đâu | Tầng 1 ô D4. Tầng 2 ô C3, F4. Tầng 3 ô A4, D3, D6. Cùng số 4 |
| Kẹt thì sao | Chờ đủ số mùa đã ghi trước là ra. Không bao giờ kẹt mãi |
| Nhóm yếu nhất còn đường về không | Còn. Dạng nào đi một mình ở mốc Mùi nước cao nhất cũng qua được: tầng 1 lâu nhất 48 mùa, tầng 2 là 30, tầng 3 là 55 |
| Màn hướng dẫn nói gì | Tầng 1 dạy chọn đội trinh sát, cửa riêng, quãng xa, rừng rậm. Tầng 2 dạy vỏ và tách đoàn. Tầng 3 dạy chỗ nấp cạnh trùm. Thẻ đầu tầng đặt số của nhóm cạnh số của ô |
| Phép thử nào giữ | `tools/mo_hinh_map/dan_kiem.js`. Đưa vào `tools/kiem_tra.py` ở mốc 5.3.2 |

Bảng dưới đo trên map bản ba, từng nhóm đi một mình. Giữ lại để thấy chỉ số nào nặng, còn số mùa thì đo lại trên bản bốn trước khi vào game. Đổi từng chỉ số rồi tính lại đường êm, viết theo tầng 1, 2, 3:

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

- Lưỡi Hái nằm ở I1 của Lòng Rễ, chắn Gốc Rỗng. Nó nằm im tới khi bấm Vào trận.
- Vẫn ba chỗ đứng, ba kiểu đòn, mỗi kiểu có một thân đỡ. Người chơi không phải học lại từ đầu.
- Khác ở chỗ nó **nấp**: dấu hiệu tới muộn hơn Kẻ Nuốt, và Lý trí của nhóm đứng đúng chỗ kéo dấu hiệu đó dài ra. Nhờ vậy Lý trí có việc rõ ràng.
- Đích đo giống Kẻ Nuốt: đáp đúng hết thì thắng, bấm bừa hay bấm mãi một nút thì thua, với cả 4 và 5 con mỗi nhóm.

## Khuôn cho mọi vùng sau

Từng map làm theo [thứ tự làm một map](design.md#thứ-tự-làm-một-map) và đủ [mười luật map](design.md#luật-cho-mọi-map-từ-vùng-2). Cả vùng thì cần:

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

Chưa bắt đầu việc nào dưới đây. Đợi người thiết kế bảo đi tiếp.

1. Nén bớt hoặc tách file html: đang 24,8 MB, trần là 25, mà hình Vùng 2 cần chừng 3 MB.
2. Vẽ thử hình cả vùng và hình bậc 4 của năm dạng, đủ [mọi mức đồ họa](../do-hoa/design.md) (D-079), đưa duyệt.
3. Giải [những chỗ còn hở](../ca-dan/design.md#còn-hở-phải-giải-trước-khi-vào-game): lối quay về của đội trinh sát, trận trùm và bậc 4 trong mô hình.
4. Nối lại truyện: mục Vì sao phải rời Tổ cũ kể Lưỡi Hái lần theo mùi tới cửa tổ, còn luật mới thì nó nằm sẵn ở I1. Nêu cách nối rồi đợi duyệt.
5. Đưa luật vào game, cho mô hình và game đi cùng đường rồi so từng mùa.

## Ảnh phác bố cục

Phác để nói luật "map thật hỗn loạn tự nhiên mà giữ đúng ô nối ô" (D-087). **Không phải hình đã duyệt**, và vẽ từ phiếu cũ 22, 30, 34 ô, trước bản bốn. Chỉ xem cách rải ô, uốn lối, đặt vách.

![Tầng 1, bản tinh gọn và map thật](vung-2-phac-1.jpg)

![Tầng 2 và tầng 3](vung-2-phac-2.jpg)

Làm lại: vào `tools/mo_hinh_map/bo_cuc/`, chạy `python3 bo.py <tầng> <hạt>` rồi `python3 ve.py <tầng> <hạt>`. Cần numpy, scipy, Pillow và font Inter Bold trong máy. `map.json` là phiếu đã đổi sang dạng máy đọc, phải xuất lại từ `map-2-dan/` trước khi vẽ thử thật.

## Các bản trước

- **Bản một,** 16 ô: quá đơn giản.
- **Bản hai,** 25 ô: nhiều lối chồng chéo mà bốn mùa đã tới nơi. Thêm lối chỉ thêm đường tắt, vách mới làm đường dài ra.
- **Bản ba** (D-080): ba tầng 86 ô, từng nhóm đi một, 71 tới 80 mùa mỗi nhóm. Bị thay vì hai nhóm kia không có việc gì, và cả đàn đi chung thì mỗi tầng chỉ còn 22 tới 25 mùa. Chín phiếu của nó còn ở `tools/mo_hinh_map/map-2/` để thử phép tính, không dùng để dựng map nữa.
