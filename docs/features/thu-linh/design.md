# Chỉ số và thủ lĩnh

**Status:** in progress · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

## Bản đầu: mỗi nhóm một đầu đàn có tên

- Đàn có 3 tới 5 nhóm. Mỗi nhóm một phái, một đầu đàn có tên và dáng riêng.
- Đầu đàn chết thì nhóm còn đó nhưng **mất chiêu**. Ba mùa sau con kế thừa lên thay, mang tên mới.
- Tên đến từ chuyện vừa xảy ra với nó: bị sóng đánh dạt (từ 5.2 là rời tổ đi xa), là con cuối cùng còn lại, lớn lên giữa đám máu, hay chỉ là lớn nhanh. Một vòng không lặp tên. Bảng tên ở `game/data/names.json`, theo cách của [Vòng có tên](../vong-co-ten/design.md).
- Nhóm từ **4 con** trở lên che được đầu đàn: bị cắn thì mất con khác. Ít hơn thì đầu đàn chết trước. Game nói trước tên con sẽ chết, trước khi bấm qua mùa.
- **Từ 5.2** đầu đàn là con rời tổ đi trước trong mỗi [chuyến nuôi](../nuoi-dan/design.md), gọi tạm là "Con đi đầu".
- **Từ 5.2.4** lúc mọc thân thì người chơi tự [đặt tên cho nó](../nuoi-dan/design.md), mỗi nhóm một lần. Tên đó đi suốt với người chơi: thẻ ngả, bảng đội, thế cờ, nút lệnh trong trận đều gọi nó. Tên tự sinh ở trên chỉ còn dùng cho con lên thay và làm tên gợi ý.
- Ba dáng, tô đen vẫn nhận ra: nhóm 1 là con thoi có hai đuôi và nhân dài, nhóm 2 là ba thùy với ba nhân, nhóm 3 là sao gai với nhân hình vòng. Từ 5.2 thì ba dáng đó theo chuyến 1, 2, 3. Con kế thừa giữ dáng của nhóm.
- Đầu đàn chết được ghi lại tên, ô và mùa. Hết chặng thì hiện ở màn kết và cất vào file tiến độ, để dành cho lúc biển nhớ ở Bản 6.
- Con đứng đầu nhóm của người chơi là thủ lĩnh. Di huấn, hào quang và linh trí tính theo điểm nằm trong [Kho](../../kho.md).

## Sáu chỉ số của mỗi nhóm

Người thiết kế đặt luật này ngày 26/12/2026 (D-067). Cách ghi, cách tính và bảng số đã chốt (D-072, D-074). Phần trong trận vào game ở bản 5.2.7, phần trên đường làm từ map thứ hai.

- Nhóm nào cũng có đủ sáu chỉ số: **Công, Thủ, Né, Tốc độ, Lý trí, Sinh sản**. Giỏi thứ này thì phải kém thứ kia.
- Chỉ số có việc ở hai nơi: trong trận với trùm (làm trước), và trên đường làm nhiệm vụ rồi trở về ở bản đồ (làm từ map thứ hai).
- Trên đường, chỉ số quyết định theo **tỉ lệ**, không cấm hẳn. Ví dụ Mai Đá Thủ cao nhưng Tốc độ kém: chặng xa thì có khả năng không tới nơi và kẹt lại giữa đường. Nhóm khác cũng có một điểm kém kiểu đó.
- Tỉ lệ phải hiện ra trước khi bấm đi. Người chơi không bao giờ bị kẹt vì một con số giấu kín.
- Map tân thủ (Vùng 1) không bật phần đường đi.
- Vừa sang map mới thì có màn hướng dẫn riêng nói phần này, trước mùa đầu tiên.

### Cách ghi và cách tính

- Ghi bằng **số nhỏ, mỗi chỉ số vài điểm**. Không vẽ thanh. Dạng mạnh hơn thì số lớn hơn, không có mức trần.
- Quái và trùm cũng có số, đặt cạnh số của mình để so được ngay.
- Mọi chỗ dùng một phép tính: **phần được = số mình ÷ (số mình + số nó)**. Hai số bằng nhau thì được một nửa. Số lớn mấy cũng không tới 100%, nên thêm dạng mới chỉ cần đặt số, không phải viết lại luật.

Bảng đã chốt, cân bằng máy, nằm ở `game/data/stats.json`. Mỗi dạng 15 điểm, mỗi bậc tiến hóa sau thêm 5 điểm:

| | Công | Thủ | Né | Tốc độ | Lý trí | Sinh sản |
| --- | --- | --- | --- | --- | --- | --- |
| Rễ Xương | 2 | 2 | 2 | 2 | 3 | 4 |
| Hàm Cát | 3 | 2 | 2 | 2 | 3 | 3 |
| Mai Đá | 2 | 5 | 1 | 1 | 4 | 2 |
| Hoa Nọc | 2 | 3 | 1 | 2 | 4 | 3 |
| Mũi Lao | 3 | 1 | 4 | 5 | 1 | 1 |
| Kẻ Nuốt | 6 | 3 | 0 | 8 | 8 | 0 |

Dưới nửa máu thì Kẻ Nuốt nổi điên: Công 7, Tốc độ 9.

Trong trận, mỗi số có đúng một việc:

| Số của mình | Đọ với số của nó | Được gì |
| --- | --- | --- |
| Công | Thủ | Đánh trả mạnh hơn |
| Thủ | Công | Trúng đòn thì mất ít Máu hơn |
| Né | Lý trí | Mất ít Máu hơn, và trượt khỏi cú nuốt |
| Tốc độ | Tốc độ | Đứng sai chỗ vẫn chặn được nhiều hơn |
| Lý trí | Lý trí | Mất đồng loại mà Khí thế tụt ít hơn |
| Sinh sản | Số cố định 18 | Giữa trận nở bù con đã mất |

### Làm map mới thì điền bảng này

| Câu phải trả lời | Vì sao |
| --- | --- |
| Mỗi chỉ số trong sáu cái có việc gì ở map này | Chỉ số không có việc thì chỉ là chữ trên thẻ |
| Mỗi thân có ít nhất một chặng nó giỏi và một chặng nó kém không | Không thì thân nào cũng như nhau |
| Chặng nào là chặng xa, tỉ lệ của từng nhóm là bao nhiêu | Người chơi phải tính được |
| Kẹt giữa đường thì chuyện gì xảy ra, thoát ra bằng cách nào | Kẹt mà hết đường là lỗi, không phải thử thách |
| Nhóm yếu nhất còn đường nào về được tổ không | Cấm ngõ cụt |
| Màn hướng dẫn đầu map nói những gì | Người thiết kế dặn phải nói rõ khi đổi map |
| Phép thử nào giữ những điều trên | Để map sau không quên |

## Tám chỉ số

Mỗi loài và mỗi thủ lĩnh có 8 chỉ số. Bốn chỉ số thân thể quyết định đánh khỏe tới đâu, bốn chỉ số tinh thần quyết định đánh trúng và biến hóa tới đâu.

| Chỉ số | Tác dụng |
| --- | --- |
| Máu | Lượng đòn chịu được |
| Công | Sát thương mỗi nhịp |
| Giáp | Giảm sát thương nhận, Giáp 20 giảm một nửa |
| Tốc | Số ô đi mỗi mùa, vòng sườn, rút lui an toàn |
| Lý trí | Đánh trúng, giữ khí thế khi đồng đội chết |
| Biến ảo | Né đòn, dễ sinh biến dị |
| Cơ duyên | Chí mạng, Vận trong trận, dấu cơ duyên đậm hơn |
| Sinh sản | Số con non mỗi mùa |

## Công thức

- **Đánh trúng** = 75% + Lý trí của mình − Biến ảo của địch, luôn nằm trong 35–97%.
- **Chí mạng** = 5% + 0,3% × Cơ duyên, tối đa 35%, sát thương × 1,75.
- **Sát thương mỗi con** = Công × đánh trúng × 20 ÷ (20 + Giáp địch).
- **Vận** đổi mỗi nhịp, nhân sát thương từ 0,62 tới 1,38. Cơ duyên càng cao thì Vận càng hay ra mức tốt.
- **Sức** = số con × √(Công × Máu), đã tính đánh trúng, chí mạng và Giáp. Đây là con số hiện trên bản đồ để so hai bên.

Lý trí ảnh hưởng rất mạnh: hai đàn bằng nhau, một bên kém 8 Lý trí thì chỉ còn thắng 32% thay vì 50%. Vì vậy đường Cực Đoan lớn nhanh nhưng đánh trận tốn quân hơn.

## Cách cộng dồn

Nhiều thứ cùng tác động lên một con thì tính theo đúng thứ tự này:

1. Lấy chỉ số gốc của phái, nhân theo bậc.
2. Cộng trừ các số cứng, như Giáp +8 của hệ Nham hay Tốc −1 của Vỏ Dày.
3. Cộng các điểm hợp và kỵ lại với nhau, rồi nhân một lần.
4. Mọi phần trăm còn lại nhân lần lượt, không cộng dồn với nhau.

Ba chỗ có chặn:

- **Giảm sát thương nhận** cũng nhân lần lượt, nhưng một đòn luôn còn ít nhất 25%.
- **Con non sống qua mùa đầu** thì cộng thẳng các điểm phần trăm, nhiều nhất 98%.
- **Tỉ lệ thu phục** lấy số cao nhất đang có, không cộng.

## Thủ lĩnh

Thủ lĩnh là kẻ duy nhất mang trọn ký ức của đàn, nên không bao giờ tách bầy.

- Có tên riêng, mạnh gấp 5 lần một con cùng loài.
- Hào quang tăng Máu, Công, Giáp cho cả đàn: 4% + 1,2% mỗi cấp, tối đa 25%. Hào quang 10% đưa trận ngang sức từ 50% lên 69% thắng.
- Mỗi thủ lĩnh có một Tính:

| Tính | Hào quang riêng |
| --- | --- |
| Hung | Công +10% |
| Vững | Giáp +15% |
| Lanh | Tốc +1, Biến ảo +6 |
| Sáng | Lý trí +6, linh trí tăng nhanh hơn 10% |
| Lành | Sinh sản +15%, dễ thu phục kẻ khác hơn |

## Truyền ngôi

1. Khi thủ lĩnh bước vào tuổi già, người chơi chọn người nối ngôi trong 3 ứng viên nổi trội nhất đàn. Khi đã có [vòng có tên](../vong-co-ten/design.md) thì ứng viên lấy từ đó.
2. Thủ lĩnh chết già thì người nối ngôi nhận toàn bộ linh trí và một phần cấp.
3. Thủ lĩnh cũ để lại một Di huấn, chọn 1 trong 3. Dòng dõi giữ tối đa 5 Di huấn cùng lúc.
4. Thủ lĩnh chết khi chưa có người nối ngôi thì xảy ra Loạn ngôi: 10% đàn bỏ đi, mọi loài +30 Oán, người thay là ngẫu nhiên và không có Di huấn.

| Ứng viên | Được | Đổi lại |
| --- | --- | --- |
| Con trẻ | Trị vì lâu nhất | Chỉ giữ 40% cấp |
| Con sung sức | Giữ 60% cấp | Trị vì ngắn hơn |
| Con của loài đang oán | Loài đó −25 Oán | Giữ 50% cấp, lên ngôi ở tuổi nào là do may rủi |

Loài có ứng viên bị bỏ qua thì +10 Oán. Kẻ bị bỏ qua có thể thành kẻ cầm đầu khi tách bầy.

| Di huấn | Tác dụng |
| --- | --- |
| Kho Chung | Dưỡng +5% |
| Thân Làm Khiên | Giáp +4% |
| Nhớ Mùi Kẻ Thù | Sức +5% trước loài từng đánh |
| Lệ Săn Đêm | Không bị phạt trong vùng tối |
| Không Bỏ Con Non | Con non sống sót qua biến cố |
| Đường Nước Cũ | Đi trong lãnh thổ nhanh gấp đôi |
| Lời Thề Hang Đá | Giữ nơi cư trú, giảm thêm 5% sát thương nhận |
| Nghe Sấm | Đọc điềm rõ hơn 1 bậc |

## Linh trí

Linh trí là thanh tiến độ chung của quần xã, từ 0 tới 100, không mất khi truyền ngôi. Nó khác với chỉ số Lý trí của từng loài.

| Nguồn | Điểm |
| --- | --- |
| Các việc đầu đời ở Hồi 1 | 20 tổng cộng |
| Chiếm [nơi cư trú](../noi-cu-tru/design.md), qua [trùm](../quai-va-doi-thu/design.md), giải [di tích](../van-minh/design.md) | 3–8 mỗi lần, số riêng ghi ở từng trang |
| Có loài mới | 1 mỗi loài, tối đa 10 |
| Truyền ngôi, sống sót qua một kỷ hoặc biến cố | 1 mỗi lần |

| Linh trí | Mở ra |
| --- | --- |
| 20 | Thủ lĩnh, thu phục, tiến hóa bậc 2, nuôi 2 loài từ bậc 2 trở lên |
| 40 | Tiến hóa bậc 3 |
| 50 | Điểm lệnh thứ 3, công trình, nuôi 4 loài |
| 75 | Tiến hóa bậc 4 |
| 80 | Điểm lệnh thứ 4, đọc trọn chữ cổ, nuôi 6 loài |
| 100 | Phản kháng. Linh trí dừng ở 99 cho tới khi giải xong di tích cuối |

## History

- 2026-12-26: chỉ số ghi bằng số nhỏ, không trần, chung một phép tính (D-072), bảng số chốt ở D-074. Vào trận ở bản 5.2.7.
- 2026-12-26: mỗi nhóm có đủ sáu chỉ số, có việc cả trong trận lẫn trên đường, map mới phải điền bảng (D-067). Con số chờ duyệt.
- 2026-12-25: đầu đàn là con rời tổ đi trước, tên của nó có mặt ở mọi màn. Bản 5.2.
- 2026-12-24: nhóm mất trắng được nhóm đông nhất gây lại, xem [Nuôi đàn](../nuoi-dan/design.md).
- 2026-12-24: đầu đàn có tên, có dáng, chết và có kế thừa đã chạy trong lượt hai. Chiêu nằm ở mốc 2.3. Con số 4 là do Claude đặt, chưa chơi thử với người.
- 2026-12-24: nối với vòng có tên, thêm cách cộng dồn.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
