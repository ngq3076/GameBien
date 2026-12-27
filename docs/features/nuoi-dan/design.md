# Nuôi đàn

**Status:** implemented · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

> Người thiết kế duyệt ngày 2026-12-25 (D-056 tới D-060). Luật cũ, ba nhóm cùng lúc, đọc ở [trang này của bản 5.1](https://github.com/ngq3076/GameBien/blob/68a3feef8ed494c831df161f3f65d0c8dce81664/docs/features/nuoi-dan/design.md).

Từ Vùng 2, nhiều nhóm đi cùng một lúc và nuôi lại bằng mẫu gen: xem [Cả đàn qua tầng](../ca-dan/design.md).

Trang này giữ **mạch luật từ con vi khuẩn đầu tiên tới Kẻ Nuốt**. Màn nào trông thế nào, nói câu gì thì xem [Từng màn](man-hinh.md).

## Vì sao viết lại

Người thiết kế chơi bản 5.1 mà vẫn không biết mình đang làm gì. Claude đóng vai người mới, chơi lại từ đầu và thấy đúng như vậy. Gốc là game chưa bao giờ nối trùm với việc làm mỗi mùa: không chỗ nào nói vì sao phải nuôi ba nhóm, vì sao phải khác dạng, nhóm nào dùng để làm gì. Chuyện này được góp ý từ bản 1. Bản 1.1 và 2.5 trả lời bằng thêm lời dẫn, bản 4.3 thì thêm luật, nên chưa lần nào trúng gốc (L-015 trong [Sổ lỗi](../../so-loi.md)).

Luồng mới theo ba ý:

1. **Khóa trước, chìa sau.** Thấy thứ chắn đường rồi mới đi nuôi thứ mở được nó.
2. **Mỗi lúc một nhóm, một việc, một điều mới.**
3. **Nuôi xong là dùng được ngay**, không đợi tới cuối.

## Cả mạch

| Bước | Người chơi làm gì | Biết thêm điều gì | Qua được khi |
| --- | --- | --- | --- |
| 1. [Năm phút đầu](../nam-phut-dau/design.md) | Ăn, lừa Bầy Mút bằng máu | Cách đi một mùa | Về Khe Đá với ít nhất **3 con** |
| 2. Thấy Kẻ Nuốt | Xem cảnh chừng 12 giây | Nó nằm chắn Cửa Vực, lối đi tiếp duy nhất | Đọc xong ba câu |
| 3. [Màn hướng dẫn bản đồ](../ban-do/design.md#nhìn-ra-địa-hình), rồi bảng Đội đánh Kẻ Nuốt | Đọc năm trang về sáu vùng sống và dòng nước, rồi xem ba đòn của nó | Sống ở đâu thì ra thân gì, vì sao. Mỗi đòn cần một nhóm đỡ, giờ chưa có nhóm nào | Bấm đi tiếp |
| 4. [Mang theo gì](../diem-thuoc-tinh/design.md) | Chia điểm, đã điền sẵn | Sắp có ba chuyến đi | Bấm Lên đường |
| 5. Chuyến 1: nhóm Vòm | Nuôi một nhóm, rồi tập đỡ **cú quét** | Mọc thân, chọn dạng, lột xác, dùng chiêu | Đủ 4 con, đã lột xác, về Khe Đá |
| 6. Chuyến 2: nhóm Lướt | Như trên, rồi tập đỡ **cú lao** | Vùng sống nằm ở hai đầu biển, bơi liền không dừng | Như trên |
| 7. Chuyến 3: nhóm Trườn | Như trên, rồi tập đỡ **cú nuốt** | Đi tới tận Vũng Ấm rồi về, qua cả hai khe có Bầy Mút | Như trên |
| 8. [Trận thật](../chien-dau/design.md) | Chọn đội hình, thấy dáng thì gọi đúng nhóm | Mọi thứ đã nuôi giờ dùng hết | Hạ được nó |
| 9. [Hóa hình](../tien-hoa/design.md) | Chọn một đầu đàn nhận đèn của nó | Bên kia Cửa Vực có gì | Hết bản chơi |

Xong chuyến nào cũng quay về bảng ở bước 3, và bảng sáng thêm một chỗ. Lúc nào người chơi cũng thấy mình còn thiếu gì.

Cả vòng khoảng 20 tới 29 phút theo người mới giả lập. Chưa đo người thật.

## Vì sao phải hạ Kẻ Nuốt, và vì sao cần đúng ba nhóm này

- Vùng nước này nhỏ, mồi chỉ đủ cho một đàn nhỏ. Muốn lớn nữa thì phải xuống biển sâu, và Cửa Vực là lối duy nhất.
- Máu của đàn trôi xuống vực đánh thức Kẻ Nuốt. Nó to quá, không chui lên được, nên nằm chắn ngay cửa mà đợi. Vì vậy nó không tới ăn đàn trong lúc nuôi.
- Nó có ba đòn. **Thân nào đỡ đòn nấy, còn dạng là cách nó đỡ.**

| Đòn của nó | Thấy dáng gì | Ai đỡ | Bằng lệnh | Vì sao là nhóm đó |
| --- | --- | --- | --- | --- |
| Cú nuốt | Há miệng | Trườn | Dồn | Bám được đáy nên không bị hút vào, dám xông thẳng vào họng cho nó sặc |
| Cú quét | Vung đuôi | Vòm | Giữ | Có mái che, cả đàn núp vào được |
| Cú lao | Thu mình | Lướt | Vòng sườn | Bơi nhanh, tạt sang bên cho nó lao hụt |

- **Vì sao phải mang 3 con về:** ba con cho ba chuyến, mỗi chuyến một con rời tổ. Những con còn lại giữ nhà.
- **Vì sao mỗi nhóm 4 con:** ít hơn 4 thì không ai che được [đầu đàn](../thu-linh/design.md), mà mất đầu đàn là mất chiêu. 5 con là đầy chỗ trong sân đấu, nên nuôi thêm một con thì trận dễ hơn.

Sáu dạng trước trùm vẫn giữ như người thiết kế đã chọn (D-050): ba thân rồi ba phái.

## Một chuyến nuôi

Một con rời Khe Đá, hoặc 2 con nếu có điểm Sinh sản cho chuyến đó. Lúc này nó chỉ là "Con đi đầu", tới khi mọc thân mới thành đầu đàn có tên riêng. Bấm một chỗ là bơi tới đó và qua một mùa, y như chặng một. Không còn đặt lệnh cho ba nhóm rồi mới bấm Qua mùa.

Bốn việc, hiện thành danh sách ở góc trái và tự đánh dấu:

1. **Mọc thân.** Sống một mùa ở mỗi vùng sống của thân đó, vùng nào trước cũng được.
2. **Lột xác.** Vừa có thân thì hiện hai thẻ dạng, chọn một, rồi làm đủ điều kiện của dạng đó.
3. **Đủ 4 con.**
4. **Về Khe Đá.**

### Mọc thân

| Thân | Hai vùng sống ở Vùng 1 |
| --- | --- |
| Vòm | Bậc Nắng (rạn) và Thềm Rêu (rừng tảo) |
| Lướt | Khoảng Trời (nước mở) và Hố Xoáy (nước xoáy) |
| Trườn | Vũng Ấm (cát) và Hốc Cụt (hang) |

Vì sao mỗi nơi nắn ra thân đó thì xem [Chỗ ở và lối qua](../ban-do/design.md#chỗ-ở-và-lối-qua).

- Mỗi chuyến chỉ mọc được đúng thân của chuyến đó. Ở vùng sống của thân khác thì ăn được mà không đếm.
- Có thân rồi thì ở vùng sống của mình một con mồi bằng **hai**, tức là cứ một con mồi là thêm một con.
- Lối qua không có mồi và không đếm cho thân nào.

### Đặt tên đầu đàn

Vừa mọc thân thì con dẫn đầu thành đầu đàn, và người chơi đặt tên cho nó trên một thẻ giữa màn: gõ tên, hoặc bấm một trong ba tên có sẵn. Rồi mới tới hai thẻ dạng.

- **Mỗi nhóm chỉ hỏi một lần.** Lùi mùa, đi lại chuyến, tắt rồi mở lại đều giữ tên đã đặt, và đi nuôi lại sau khi thua cũng không hỏi.
- Con lên thay tự có tên theo [chuyện của nó](../thu-linh/design.md), game không hỏi nữa.
- Đang không có đầu đàn mà mọc thân thì đợi con lên thay rồi mới hỏi.
- Tên dài nhất 12 chữ cái. Hai nhóm không được trùng tên, vì trong trận mỗi lệnh gọi nhóm bằng tên đầu đàn.

### Chọn dạng

Vừa mọc thân thì hai thẻ hiện ra, mỗi thẻ là một dạng: tên dạng, [tờ mô tả chiêu](../phai-he/design.md), trong trận nó làm gì, và **việc phải làm** để lên. Chọn thẻ chưa phải là đã lột xác. Dạng nào, chiêu gì xem [Phái hệ](../phai-he/design.md).

| Thân | Dạng | Việc phải làm |
| --- | --- | --- |
| Trườn | Rễ Xương | Đứng giữa máu 2 mùa, máu do mình ăn cũng tính |
| Trườn | Hàm Cát | Nằm yên 2 mùa liền ở vùng sống, vừa nằm vừa ăn cũng được |
| Vòm | Mai Đá | Nằm yên 3 mùa liền ở vùng sống, vừa nằm vừa ăn cũng được |
| Vòm | Hoa Nọc | Ở ô kề Bầy Mút 2 mùa, nó đang ngủ cũng tính |
| Lướt | Mũi Lao | Bơi 3 mùa liền, không dừng |

- Lướt mới có một dạng nên chỉ hiện một thẻ.
- Đổi dạng được tới lúc lột xác. Game đếm sẵn việc của cả hai dạng nên đổi thì không mất công đã làm.
- Việc nào cần làm liền mà đứt quãng thì đếm lại, nhưng đã đủ rồi thì không mất nữa.
- Không cần đủ 3 con như trước. Ăn cho đông rồi mới lột xác, hay lột xác trước rồi dùng chiêu mà ăn, là do người chơi chọn.
- Đầu đàn chết thì đợi con kế thừa rồi mới lột xác được.

### Lột xác

Đây là lúc căng nhất của mỗi chuyến, và là lúc chiêu mới có việc để làm:

1. Con vừa lột xác lột xác, **3 vết Máu** loang ra ngay chỗ đứng.
2. Bầy Mút đang ngủ **tỉnh dậy** và tìm tới.
3. Lời dẫn mời dùng chiêu mới ngay mùa sau.

Năm dạng đều theo một nhịp đó: lột xác, mùa sau dùng chiêu, rồi về tổ. Máy tìm đường ngắn nhất cho cả năm thì đường nào cũng ra đúng nhịp này.

### Bầy Mút trong chuyến nuôi

- Mỗi chuyến có hai bầy, 4 con ở Khe Hẹp và 6 con ở Khe Thứ Hai. Chúng no nê, **ngủ say** từ đầu chuyến và chỉ tỉnh khi có con lột xác. Máu do ăn mồi không đánh thức được nó. Lời dẫn nói rõ điều này ngay đầu chuyến.
- Bơi qua hay đứng cạnh bầy đang ngủ thì không sao.
- Tỉnh rồi mà 3 mùa không ngửi thấy gì thì nó ngủ lại 3 mùa. Vì vậy trốn trong tổ mà đợi luôn là một cách.
- Tên nó trên màn hình luôn ghi tình trạng và còn mấy mùa: đang ngủ, còn thức, choáng, mắc bẫy, no.

### Ăn, và về tổ

**Chỉ áp cho Vùng 1**, map tân thủ, trước khi hạ Kẻ Nuốt (D-094). Từ Vùng 2 thì theo [Vùng 2](../ban-do/vung-2.md).

- Hai phần ăn đẻ một con. Mỗi nhóm nhiều nhất **5 con**, đúng bằng số con một hàng ra trận được (D-090). Lý do trong truyện ở [Năm phút đầu](../nam-phut-dau/design.md#đủ-5-con-mà-mồi-vẫn-còn) (D-095).
- Mỗi mùa biển đếm: nhóm còn thiếu mấy phần ăn, ngoài kia còn mấy con mồi. **Còn đủ để lớn thì không sinh thêm.** Thiếu thì mỗi mùa mọc một con.
- Mồi mọc ở một ô **ngẫu nhiên** trong các ô đủ điều kiện: là vùng sống của một thân nào đó, chưa đầy (nhiều nhất 2 con), đàn không đứng ở đó, không có Bầy Mút, không có nọc. Đầu chuyến cũng rải ngẫu nhiên, dư 2 con để có đường mà chọn.
- Hai điều giữ cho chuyến nào cũng đi được: đầu chuyến mỗi loại đất nhà của thân đang nuôi có ít nhất 1 con, và nhà mà hết mồi thì con kế tiếp mọc ở nhà. Chưa lột xác thì biển luôn chừa 2 con, vì Rễ Xương cần máu.
- Ngẫu nhiên nhưng **báo trước được**: cùng một ván, cùng một mùa thì ra cùng một ô, nên xem trước nói sao thì xảy ra vậy, lùi một mùa cũng không đổi.
- Chặng một giữ nguyên chỗ mồi để lời dẫn không lệch, chỉ thêm mức dừng ở 5 con.
- Tổ là nhà. Vào lúc nào cũng được, ở bao lâu cũng được, không ai vào cắn. Nhưng mùa nằm trong tổ không tính vào việc nào.
- Đứng trong tổ mà đủ 4 con, đã lột xác và đang có đầu đàn thì chuyến đi xong.

### Mất cả nhóm giữa chuyến

Người chơi chọn: lùi một mùa nếu còn [Lý trí](../diem-thuoc-tinh/design.md), hoặc đi lại chuyến này từ lúc rời tổ. Đi lại thì Giáp và Lý trí trở về như lúc lên đường. Những nhóm đã về tổ không bị gì. Không còn chuyện nhóm này tách con sang gây lại nhóm khác.

## Ba chuyến

Thứ tự cố định là **Vòm, Lướt, Trườn** (D-074), từ gần tới xa, mỗi chuyến thêm đúng một điều mới. Mồi và Bầy Mút thì ba chuyến như nhau: mồi chỉ ở sáu vùng sống, hai bầy ngủ ở hai khe.

| | Chuyến 1. Vòm | Chuyến 2. Lướt | Chuyến 3. Trườn |
| --- | --- | --- | --- |
| Để đỡ | Cú quét | Cú lao | Cú nuốt |
| Phải tới | Bậc Nắng, Thềm Rêu | Khoảng Trời, Hố Xoáy | Vũng Ấm, Hốc Cụt |
| Điều mới | Mọc thân, chọn dạng, dùng chiêu. Đi một khe | Đi cả hai khe, bơi liền, lao được qua đầu Bầy Mút | Chuyến xa nhất, tới tận chỗ đã nở ra rồi về, chiêu phải để dành cho đường về |
| Đường ngắn nhất, đi 1 con | Mai Đá 14 tới 15 mùa, Hoa Nọc 13 tới 14 mùa | Mũi Lao 14 mùa | Rễ Xương 20 tới 21 mùa, Hàm Cát 21 mùa |
| Đi 2 con | Mai Đá 13 tới 14, Hoa Nọc 12 tới 13 mùa | 13 tới 14 mùa | 20 tới 21 mùa |

Số đo ở 5.2.12, mỗi dạng thử năm cách rải mồi khác nhau. Những đường mẫu dưới đây đi trên một cách rải cố định của phần thử.

Vì sao Vòm đi trước dù Kẻ Nuốt hay nuốt nhất: hai vùng sống của Vòm gần tổ nhất và chỉ phải qua một khe. Trườn thành chuyến khó nhất nên để sau cùng.

### Đường mẫu

![Màn hướng dẫn bản đồ, trang của Vòm](chuyen-1.jpg)

![Trang của Lướt](chuyen-2.jpg)

![Trang của Trườn](chuyen-3.jpg)

Năm đường dưới đây nằm trong `ROADS` của `game/tests/test_trip.gd`, đi từ một con, không lần nào bị cắn. Máy thử đi lại mỗi lần kiểm.

- **Mai Đá, 15 mùa.** Qua Khe Thứ Hai đang ngủ, lên Bậc Nắng ăn, sang Khoảng Trời ăn thêm, xuống Thềm Rêu mọc thân. Nằm yên ở đó tới lúc lột xác, **Khép tổ**, rồi về khi hai bầy còn choáng hoặc chưa tới.
- **Hoa Nọc, 16 mùa.** Mọc thân y như trên, rồi về nằm sát bầy ở Khe Thứ Hai cho tới lúc lột xác. **Gieo nọc** ở Hốc Cụt, nọc trôi tới thì bầy bỏ chạy, khe trống.
- **Mũi Lao, 14 mùa.** Ăn ở Bậc Nắng và Khoảng Trời, xuống Khe Hẹp, tới Hố Xoáy mọc thân, rồi bơi liền không dừng về lại. Bầy tỉnh thì **Đột kích** từ Cửa Đá vào thẳng tổ.
- **Rễ Xương, 20 mùa.** Xuống Hốc Cụt trước, rồi đi suốt biển tới Vũng Ấm mọc thân và ăn cho đủ. Lột xác xong thì **Rút xương** ở Khoảng Trời, về mà không để lại mùi.
- **Hàm Cát, 23 mùa.** Đường như Rễ Xương, nằm yên ở Vũng Ấm tới lúc lột xác, rồi **Giăng bẫy** hai lần trên đường về.

## Buổi tập ngắn sau mỗi chuyến

Về tới tổ là được thử ngay nhóm vừa nuôi với đúng đòn nó đỡ. Bỏ qua được. Không cho gì, không lấy gì. Luật nằm ở [Chiến đấu](../chien-dau/design.md#buổi-tập).

## Thua trận thì sao

- Con nào chạy thoát thì về. Nhóm nào cũng còn **ít nhất 1 con** (D-052).
- Giữ nguyên dạng, đầu đàn, Giáp và Lý trí còn lại.
- Bảng đội hiện mỗi nhóm còn mấy con. Nhóm nào dưới 4 con thì đi nuôi lại, từng nhóm một, vẫn ở vùng nước cũ. Đã lột xác rồi nên chỉ cần ăn cho đủ rồi về, 4 tới 10 mùa.
- Trong chuyến nuôi lại, Bầy Mút chỉ ngủ một giấc 3 mùa rồi tỉnh. Chiêu dùng được từ đầu.
- Ở tổ còn đủ ba nhóm thì đánh lại ngay, không cần đúng ba nhóm vừa ra trận. Kẻ ở tổ không bị cắn.

## Nuôi thêm dạng thứ tư, thứ năm

Từ 5.2.7 (D-074). Đủ ba nhóm ra trận rồi thì dưới cột Vòm và cột Trườn trên bảng đội có nút **Nuôi thêm** cho dạng còn thiếu.

- Mỗi dạng một nhóm, tổ giữ nhiều nhất năm nhóm. Nhóm cũ nằm chờ, giữ tên, dạng và số con.
- Chuyến nuôi thêm đi đúng đường của thân đó, chỉ có một dạng để lột xác nên không phải chọn, và đầu đàn mới được đặt tên riêng.
- Đang đi mà đổi ý thì bấm **Thôi, ở lại tổ** ở bảng đội, hoặc **Bỏ chuyến này** ở phần tạm dừng. Không mất gì của nhóm cũ.
- Nhóm thiếu con cũng nuôi lại được bằng nút đó, dù chưa cần tới nó.
- Trong ván lưu: `Roster.slots` là nhóm đang đứng tên của thân, `spare` là nhóm nằm chờ, `want` là dạng đang đi nuôi. Luật ở `Trips.seek`, `give_up`, `stock`, `crew`.

## Không để lại dấu

- Buổi tập nào cũng không cho gì và không lấy gì.
- Chơi lại từ đầu là sạch: không còn đầu đàn hóa hình hay điểm của ván trước.

## Có kẹt không

Thử bằng máy trên map 5.2.6, đúng luật và số ở trên. Chưa phải người thật:

| Thử gì | Kết quả |
| --- | --- |
| Tìm đường ngắn nhất cho mọi dạng, đi 1 con và 2 con | Cả mười lần đều về được mà không bị cắn |
| Cứ làm theo Gợi ý, mọi dạng, đi 1, 2, 3 con | Luôn về được, dài hơn đường ngắn nhất nhiều nhất 2 mùa |
| Nuôi lại nhóm thiếu con sau khi thua | 4 tới 10 mùa |
| Người mới giả lập, làm theo lời dẫn và đôi lúc bấm sai | Từ đầu tới hạ Kẻ Nuốt 20 tới 29 phút, không phải đoán lần nào |
| Ba thế cờ, cả năm dạng | Vẫn giải được, và không có chiêu thì không qua được |

## Đổi gì so với bản 5.1

**Khác điều người thiết kế từng chốt hoặc từng có, đã duyệt ngày 2026-12-25:**

| Trước | Giờ | Vì sao |
| --- | --- | --- |
| Kẻ Nuốt đánh đàn tan làm ba | Nó nằm chắn Cửa Vực. Đàn vẫn nguyên | Về tới nhà an toàn rồi bị xóa sạch thì mọi việc ở chặng một thành vô nghĩa |
| Điều khiển ba nhóm cùng lúc | Từng nhóm một, ba chuyến ngắn | Ba nhóm, hai ngả, năm chiêu dồn vào cùng một phút thì không ai học kịp. Cách chơi ba nhóm để dành cho Vùng 3 (D-076), code vẫn giữ |
| Làm việc nào xong trước thì theo phái đó (D-047) | Chọn ngả bằng hai thẻ, rồi vẫn phải làm việc của ngả đó | Trước đây phái đến từ con số đếm ngầm, người chơi không biết mình đang chọn |
| Mất nhóm nào cũng còn dùng được Dồn và Giữ | Mất nhóm nào thì mất lệnh của nhóm đó | Để câu "mỗi đòn cần một nhóm" là thật trong trận, không chỉ là lời kể |
| Bản 5.2 là Rừng Tảo Trôi | Bản 5.2 là luồng này, Rừng Tảo Trôi thành 5.3 | Chưa rõ mình làm gì thì thêm vùng mới chỉ rối thêm |

**Số do Claude từng đặt, giờ đổi:** mọc thân 3 xuống 2 mùa. Bỏ điều kiện 3 con để lên phái. Mồi mọc lại 2 lên 3 mùa. Hàm Cát không còn cần nước sạch máu. Hoa Nọc nằm cạnh bầy đang ngủ cũng được. Mũi Lao lao được qua đầu bầy săn còn đói. Bầy Mút đâm vào chỗ Khép tổ thì choáng 2 mùa.

**Giữ nguyên:** 3 con mới vào được Khe Đá. Điểm theo số con, nhiều nhất 5. Ba thân rồi ba phái trước trùm. Mỗi nhóm ít nhất 4 con. Năm phái và chiêu của chúng. Tập đánh mở sẵn từ màn đầu. Trận thật không chờ. Thua thì về nuôi tiếp. Năm đội hình. Góc nhìn là của người chơi.

## Đã cân nhắc và bỏ

| Cách | Vì sao bỏ |
| --- | --- |
| Giữ luật 5.1, thêm lời dẫn và mũi tên | Đã làm hai lần (bản 1.1 và 2.5). Người thiết kế vẫn mông lung |
| Giữ ba nhóm cùng lúc, khóa bớt rồi mở dần | Vẫn phải nhớ ba việc khác nhau mỗi mùa, và vẫn không trả lời được nuôi để làm gì |
| Cho chọn thứ tự ba chuyến | Người mới chưa biết gì để mà chọn, và mỗi chuyến dạy một điều dựa trên chuyến trước. Để dành cho vòng chơi sau |

## Xong khi

- Hỏi người mới ở bất kỳ mùa nào "bạn đang làm gì, để làm gì" thì họ trả lời được.
- Trước trận thật, họ nói được nhóm nào đỡ đòn nào.
- Cứ làm theo Gợi ý thì luôn xong, và không mùa nào đứng yên mà không rõ vì sao.
- Không lúc nào có hai giọng cùng nói.
- Ba tới năm người lạ chơi thử, người thiết kế ngồi xem và không nhắc.

**Không làm trong bản này:** phái mới, vùng mới, quái mới, hay luật nào ngoài những gì ghi ở đây.

## Chưa biết

- Một vòng mất bao nhiêu phút thật.
- Có dễ quá không. Máy chỉ nhìn trước một mùa mà lần nào cũng về được.
- Mọi con số ở trang này do Claude đặt, trừ những chỗ ghi người thiết kế chọn.

## Số nằm ở đâu

`game/data/trip_crawler.json`, `trip_dome.json` và `trip_glider.json` cho từng chuyến, `kins.json` cho thân và phái, `creatures.json` cho Bầy Mút. Luật ở `game/systems/turn.gd`, `kins.gd` và `hunters.gd`.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn `trip.tscn`: bảng đội, màn mang theo và ba chuyến nuôi.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn vào một chỗ | Một mùa. Mùa đang diễn thì cú bấm chỉ làm nó nhanh lên |
| Bấm dồn lúc hai thẻ dạng vừa hiện | 0,6 giây đầu chưa nhận bấm. Lỡ chọn nhầm thì đổi được tới lúc lột xác |
| Bấm dồn lúc bảng đội hay thẻ mừng hiện ra | Như trên, và mỗi nút chỉ nhận một lần |
| Bấm đúp Lùi một mùa | Lùi một mùa, vì lượt lùi có hạn |
| Lùi về trước lúc chọn dạng | Hai thẻ hiện lại |
| Lùi về trước lúc đặt tên, hay đi lại cả chuyến | Tên vẫn còn, không hỏi lại |
| Tắt game lúc đang đặt tên | Mở lại ở đầu mùa đó. Chưa đặt thì hỏi, đặt rồi thì thôi |
| Để trống, gõ toàn dấu cách, gõ hình mặt cười | Nút Đặt tên không bấm được |
| Gõ `{`, `%`, `[` | Bỏ những dấu đó, vì câu chữ trong game dùng chúng để ghép tên |
| Đặt trùng tên nhóm khác | Báo ngay dưới ô, nút tắt tới khi đổi tên |
| Gõ a, s, d, w vào ô tên | Là chữ, bản đồ không trôi theo |
| Bấm dồn lúc thẻ đặt tên vừa hiện | 0,6 giây đầu chưa nhận bấm |
| Mở ván lưu của bản 5.2.3 giữa chuyến, đã mọc thân mà chưa lột xác | Hỏi tên một lần. Nhóm đã nuôi xong thì giữ tên cũ |
| Chui vào tổ khi chưa đủ | Được, và lời dẫn nói còn thiếu gì |
| Nằm mãi trong tổ | Không mất gì. Ngoài kia mồi mọc tới vừa đủ thì thôi, bầy săn ngủ lại |
| Ở lại biển ăn mãi | Dừng ở 5 con, ăn thêm cũng không đẻ nữa (D-090) |
| Bị cắn mất con sau khi đã đủ | Biển sinh mồi lại cho tới khi đủ |
| Mở ván lưu cũ có nhóm hơn 5 con | Không mất con nào. Năm con ra trận, số dư hiện rõ ở kho đội hình và thay kẻ đã chết |
| Bơi ra ngoài vùng của chuyến | Được. Ở đó không có mồi, lời dẫn nhắc đường về |
| Bấm vào chỗ sắp bị cắn | Xem trước đã báo đỏ. Vẫn bấm thì vẫn đi |
| Đầu đàn chết trước khi lột xác | Việc đã làm vẫn còn, đợi 3 mùa có con kế thừa thì lên |
| Về tới tổ với đủ con, đã lột xác mà đầu đàn vừa mất | Chưa xong. Nằm trong tổ đợi con kế thừa, lời dẫn nói còn mấy mùa. Nhờ vậy lúc vào trận nút lệnh nào cũng có tên để gọi |
| Đóng game giữa chuyến | Mở lại ở đầu mùa đó, đúng dạng đã chọn |
| Đóng game ở bảng đội, màn mang theo, thẻ dạng hay buổi tập | Mở lại đúng chỗ đó |
| Chơi lại từ đầu | Về chặng một. Ván cũ chỉ bị thay khi ván mới vào mùa đầu |
| Mở ván lưu của bản 5.1 đang nuôi ba nhóm | Nhóm nào đủ 4 con và đã lột xác thì vào chỗ trên bảng. Nhóm đã lột xác mà thiếu con thì đi nuôi lại. Nhóm còn lại thì đi chuyến của thân đó. Giáp và Lý trí giữ nguyên, và có một câu nói vì sao màn hình khác lúc tắt |
| Mở ván lưu của bản 5.1 đang đánh dở | Về ngay trước trận, đủ quân như lúc vào |

## History

- 2026-12-26: mỗi nhóm nhiều nhất 5 con, mồi sinh theo số còn thiếu và ở ô ngẫu nhiên (D-090). Duyệt cả hai lần, vào game ở 5.2.10.
- 2026-12-26: tổ giữ được năm dạng, nuôi thêm từ bảng đội, thua mà còn đủ ba nhóm thì đánh lại ngay (D-074). Bản 5.2.7.
- 2026-12-26: map mới vào game ở bản 5.2.6, nuôi theo thứ tự Vòm, Lướt, Trườn (D-074). Đổi chữ: phái và ngả thành dạng, lên phái thành lột xác, nhà của thân thành vùng sống.
- 2026-12-26: người chơi tự đặt tên đầu đàn lúc mọc thân, một lần. Bản 5.2.4.
- 2026-12-25: viết lại cả mạch cho bản 5.2, người thiết kế duyệt. Khóa trước chìa sau, ba chuyến nuôi thay cho ba nhóm cùng lúc.
- 2026-12-25: Trườn và Vòm có hai ngả lột xác (Bản 5.1). Việc đã xong thì không mất.
- 2026-12-24: trang mới, thay cho "lượt hai" của Bản 2.
