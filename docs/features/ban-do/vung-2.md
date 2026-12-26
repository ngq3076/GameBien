# Vùng 2: Rừng Tảo Trôi, map và đường qua màn

**Status:** designed · **Updated:** 2026-12-26 · [Bản đồ](design.md) · [GDD](../../GDD.md)

Mới có phiếu tối giản và luật, chưa có hình, chưa vào game. Người thiết kế giao toàn quyền chọn map và đường qua màn (D-076), riêng hình thì vẫn phải duyệt trước khi dựng (D-062).

Đi thử: mở [trang map tối giản](https://claude.ai/artifact/QYPoJjQdFU8roex5JrSHVm), chọn các mục "Rừng Tảo Trôi". Phiếu nằm ở `tools/mo_hinh_map/map-2/`. Map này do máy nối lối và được chứng minh là đi được, cách tính ở [Tính map bằng toán](toan-map.md). Soát lại: `node tools/mo_hinh_map/kiem.js map-2`.

Bản đầu chỉ có 16 ô và 3 vòng lối, người thiết kế thấy quá đơn giản. Bản này 25 ô, 38 lối, 14 vòng, 18 ngã rẽ.

## Vì sao phải rời Tổ cũ

Ở Vùng 1, nước chảy từ Tổ xuống Khe Thứ Hai, Hốc Cụt rồi dừng ở Cửa Vực. Kẻ Nuốt nằm chắn đúng chỗ đó. Nó chết thì cửa mở, và nước mang mùi Tổ chảy thẳng ra rừng. Bên kia có Lưỡi Hái, kẻ lần theo mùi tổ.

Tổ cũ không còn gì che. Tổ mới là **Gốc Rỗng**. Nó có đúng ba lối vào, mỗi lối hợp cho một thân giữ: Màn Lá rậm cho Vòm, Giếng Lá thoáng cho Lướt, Lối Rễ hẹp cho Trườn. Vì vậy phải đưa đủ ba nhóm sang thì mới giữ được. Trận với Lưỡi Hái diễn ra ở Lối Rễ.

## Bảy bước

| Bước | Làm gì | Bắt buộc vì | Học được | Máy đi ngắn nhất |
| --- | --- | --- | --- | --- |
| 1 | Đưa Vòm từ Miệng Cửa tới Gốc Rỗng | Phải có tổ mới | Xuyên giữa tán. Rừng rậm hỏi Lý trí. Dây Thắt siết kẻ nằm lại | 4 mùa |
| 2 | Đưa Lướt tới Gốc Rỗng | Đủ ba nhóm mới giữ được ba lối | Vòng phía bắc. Quãng xa hỏi Tốc độ | 4 mùa, đường êm 5 |
| 3 | Đưa Trườn tới Gốc Rỗng | Như trên | Vòng phía nam. Đi theo đường của Vòm thì kẹt đúng chỗ Dây Thắt | 10 mùa |
| 4 | Vòm lên bậc hai | Bậc một không đỡ nổi đòn của Lưỡi Hái | Hai vùng sống ở hai bên tổ | 12 mùa, đường êm 14 tới 16 |
| 5 | Lướt lên bậc hai | Như trên | Vòng bắc, hai lần qua quãng trống | 17 mùa, đường êm 19 |
| 6 | Trườn lên bậc hai | Như trên | Vòng nam, cạy vỏ, hai lần qua Đáy Trống | 13 tới 15 mùa |
| 7 | Trận Lưỡi Hái ở cửa tổ | Nó giữ đường sang Vùng 3 | Kẻ địch nấp, dấu hiệu tới muộn hơn | [Số nháp](toan-map.md#trận-trùm) |

- Vẫn từng nhóm một, thứ tự Vòm, Lướt, Trườn như Vùng 1. Vùng này đã có ba luật mới, thêm ba nhóm cùng lúc thì không ai học kịp. Đi nhiều nhóm một lúc dời sang Vùng 3.
- Hai nhóm không ra trận thì theo lối đã mở mà sang, không phải đi lại từng con.
- Không có đồng hồ đếm. Mùi đậm theo số nhóm đã lớn: nhóm thứ nhất lớn thì lá ở Cửa Hái rung, nhóm thứ hai lớn thì nó ló ra ở Ngã Ba Tối, nhóm thứ ba lớn thì nó tới.
- Thua trận thì theo đúng luật Vùng 1: mỗi nhóm giữ ít nhất một con, nuôi lại cho đủ (D-052).

## Các ô

| Ô | Tên | Đất | Nước chảy tới | Mồi | Có gì |
| --- | --- | --- | --- | --- | --- |
| A3 | Miệng Cửa | Lối qua | Khoảng Hở |  | Chỗ vào từ Vùng 1. Ba ngả rẽ ngay từ đây |
| A2 | Bụi Già | Rậm 6 | Khoảng Hở |  | Tán già nhất, ai vào cũng lạc |
| A4 | Rìa Tán | Lối qua | Bụi Đáy |  | Bầy Mút ngủ, từ bước 4 |
| B2 | Khoảng Hở | Nước mở | Đầu Luồng | 3 | Chỗ tán lá rách, sáng lọt xuống |
| C1 | Đầu Luồng | Quãng xa 4 | Luồng Trống |  |  |
| D1 | Luồng Trống | Quãng xa 4 | Gờ Bắc |  | Không gốc, không lá, không chỗ bám |
| D2 | Giếng Lá | Quãng xa 4 | Luồng Trống |  | Khoảng trống thẳng đứng trên nóc tổ |
| E1 | Gờ Bắc | Lối qua | Đá Trồi |  |  |
| F1 | Mỏm Bắc | Lối qua | Đá Trồi |  |  |
| F2 | Đá Trồi | Rạn | Ngã Ba Tối | 3 | Rạn trên khối đá nhô khỏi tán |
| B3 | Kẽ Lá | Lối qua | Tán Kép |  | Dây Thắt nấp, từ bước 4 |
| C2 | Tán Kép | Rậm 4 | Luồng Trống |  | Dây Thắt nấp |
| C3 | Màn Lá | Rậm 4 | Gốc Rỗng |  | Dây Thắt nấp |
| D3 | Gốc Rỗng | Tổ | Lối Rễ |  | Tổ mới, ba lối vào |
| E3 | Lối Rễ | Lối qua | Đá Trồi |  | Nơi đánh trận |
| F3 | Ngã Ba Tối | Rậm 4 | Cửa Hái |  |  |
| G3 | Cửa Hái | Khóa | Nước đứng |  | Lưỡi Hái |
| B4 | Tán Rủ | Rừng tảo | Ngã Ba Rễ | 3 |  |
| C4 | Ngã Ba Rễ | Lối qua | Màn Lá |  | Bầy Mút ngủ, từ bước 4 |
| B5 | Bụi Đáy | Rậm 4 | Ngã Ba Rễ |  |  |
| C5 | Bãi Rễ Chìm | Cát | Đáy Trống | 3, vỏ 3 |  |
| D5 | Đáy Trống | Quãng xa 4 | Rễ Chằng |  |  |
| E4 | Rễ Chằng | Rậm 4 | Lối Rễ |  |  |
| E5 | Hốc Gốc Già | Hang | Lòng Rễ | 3, vỏ 3 |  |
| F5 | Lòng Rễ | Lối qua | Xoáy Gốc |  |  |
| F4 | Xoáy Gốc | Nước xoáy | Ngã Ba Tối | 3 | Nước quẩn quanh gốc già |

**Ba con đường, ba thân.** Cùng đi từ Miệng Cửa tới tổ, tính theo số mùa:

| Đi đường nào | Vòm | Lướt | Trườn |
| --- | --- | --- | --- |
| Giữa tán: Khoảng Hở, Tán Kép, Màn Lá | **4** | 8 | 6, nhưng kẹt cạnh Dây Thắt |
| Phía bắc: Khoảng Hở, Đầu Luồng, Luồng Trống, Giếng Lá | 8 tới 11 | **5** | 8, cũng qua một chỗ kẹt cạnh Dây Thắt |
| Phía nam: Rìa Tán, Tán Rủ, Ngã Ba Rễ, Bãi Rễ Chìm, Đáy Trống, Rễ Chằng, Lối Rễ | 9 tới 10 | 10 | **10** |

Mỗi thân vẫn đúng hai vùng sống ở hai loại đất, theo [khuôn của Vùng 1](design.md#chỗ-ở-và-lối-qua). Hai vùng sống của một thân nằm ở hai phía của tổ: một ở phía tây, một ở phía đông. Riêng Trườn thì hai chỗ cách nhau một quãng xa ở đáy.

**Vì sao ăn đủ hai nơi thì lên bậc hai:** mồi trong rừng không giống mồi lòng chảo. Mỗi vùng sống bồi cho thân một nửa, thiếu nửa nào cũng không lớn thêm được.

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
| Chặng xa ở đâu | Đầu Luồng, Luồng Trống, Giếng Lá phía bắc, Đáy Trống phía nam, cùng số 4 |
| Kẹt thì sao | Chờ đủ số mùa đã ghi trước là ra. Không bao giờ kẹt mãi |
| Nhóm yếu nhất còn đường về không | Còn. Cả năm dạng, từ 1 tới 5 con, đều có đường êm, tức chắc chắn về được mà không bị cắn |
| Màn hướng dẫn nói gì | Bước 1 tới 3, mỗi bước một luật. Thẻ đầu map đặt số của nhóm cạnh số của ô |
| Phép thử nào giữ | `tools/mo_hinh_map/kiem.js`, chạy trong `tools/kiem_tra.py` |

Đổi từng chỉ số rồi tính lại đường êm: Lý trí của Mai Đá từ 4 xuống 1 thì bước 4 dài từ 16 lên 27 mùa. Tốc độ của Mũi Lao từ 5 xuống 1 thì bước 2 từ 5 lên 12, bước 5 từ 19 lên 37. Tốc độ của Rễ Xương từ 2 lên 5 thì bước 3 từ 10 xuống 5. Công của Rễ Xương từ 2 lên 5 thì bước 6 từ 15 xuống 13. Chỉ số nào cũng đổi được đường đi.

## Bậc hai, bản nháp

Mỗi dạng thêm 5 điểm, tổng 20 (D-074). Điểm dồn vào thứ nó đã giỏi, và vá một chỗ kém để người chơi thấy khác ngay. Số này đo lại khi làm trận Lưỡi Hái.

| Dạng | Công | Thủ | Né | Tốc độ | Lý trí | Sinh sản |
| --- | --- | --- | --- | --- | --- | --- |
| Rễ Xương | 3 | 3 | 3 | 3 | 3 | 5 |
| Hàm Cát | 5 | 3 | 3 | 3 | 3 | 3 |
| Mai Đá | 3 | 7 | 1 | 2 | 5 | 2 |
| Hoa Nọc | 3 | 4 | 2 | 3 | 5 | 3 |
| Mũi Lao | 4 | 2 | 5 | 7 | 1 | 1 |

## Trận Lưỡi Hái, khung để đo

- Vẫn ba chỗ đứng, ba kiểu đòn, mỗi kiểu có một thân đỡ. Người chơi không phải học lại từ đầu.
- Khác ở chỗ nó **nấp**: dấu hiệu tới muộn hơn Kẻ Nuốt, và Lý trí của nhóm đứng đúng chỗ kéo dấu hiệu đó dài ra. Nhờ vậy Lý trí có việc rõ ràng.
- Đích đo giống Kẻ Nuốt: đáp đúng hết thì thắng, bấm bừa hay bấm mãi một nút thì thua, với cả 4 và 5 con mỗi nhóm.

## Khuôn cho mọi vùng sau

1. **Vì sao phải đi:** chuyện vừa xảy ra ở vùng trước khiến chỗ cũ không ở được.
2. **Dời tổ:** ba chuyến ngắn, mỗi chuyến dạy đúng một luật mới.
3. **Lớn lên:** mỗi thân một chuyến, hai vùng sống bắt buộc, đường đi hợp với chỗ mạnh của nó.
4. **Trùm:** ba thân đỡ ba đòn, thêm một điều mới. Hạ nó thì cửa mở, và cửa mở sinh ra lý do của vùng kế.

| Vùng | Luật mới | Trùm thêm điều gì |
| --- | --- | --- |
| 1. Lòng Chảo Ấm | Máu, dòng nước, thân và dạng | Ba đòn, ba chỗ đứng |
| 2. Rừng Tảo Trôi | Sáu chỉ số trên đường, Dây Thắt | Nấp, dấu hiệu muộn |
| 3. Rạn Nghìn Màu | Sáng và Tối, đi nhiều nhóm một lúc | Nghìn con như một, đánh lan |
| 4. Đồng Xác | Sâu | Giải di tích thay cho trùm |
| 5. Thành Phố Câm | Khí, máy | Lặp một lệnh là bị phản đòn |
| 6. Rãnh Tối | Ghép mọi luật | Mọi thứ đã học |

Vùng 3 trở đi mới là nháp, lấy từ [Kho](../../kho.md), chốt khi tới lượt.

## Còn phải làm trước khi dựng

1. Người thiết kế đi thử phiếu và nói chỗ nào chưa hợp lý.
2. Vẽ thử hình cả vùng và hình bậc hai của năm dạng, đủ [mọi mức đồ họa](../do-hoa/design.md) (D-079), đưa duyệt.
3. Đưa luật vào game, cho mô hình và game đi cùng đường rồi so từng mùa.
4. File html đang 24,7 MB, trần là 25. Hình Vùng 2 cần chừng 3 MB, nên phải nén bớt hoặc tách file trước.
