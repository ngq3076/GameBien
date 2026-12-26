# Nuôi đàn

**Status:** implemented · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

> Người thiết kế duyệt ngày 2026-12-25 (D-056 tới D-060). Luật cũ, ba nhóm cùng lúc, đọc ở [trang này của bản 5.1](https://github.com/ngq3076/GameBien/blob/68a3feef8ed494c831df161f3f65d0c8dce81664/docs/features/nuoi-dan/design.md).

Trang này giữ **mạch luật từ con vi khuẩn đầu tiên tới Kẻ Nuốt**. Màn nào trông thế nào, nói câu gì thì xem [Từng màn](man-hinh.md).

## Vì sao viết lại

Người thiết kế chơi bản 5.1 mà vẫn không biết mình đang làm gì. Claude đóng vai người mới, chơi lại từ đầu và thấy đúng như vậy. Gốc là game chưa bao giờ nối trùm với việc làm mỗi mùa: không chỗ nào nói vì sao phải nuôi ba nhóm, vì sao phải khác phái, nhóm nào dùng để làm gì. Chuyện này được góp ý từ bản 1. Bản 1.1 và 2.5 trả lời bằng thêm lời dẫn, bản 4.3 thì thêm luật, nên chưa lần nào trúng gốc (L-015 trong [Sổ lỗi](../../so-loi.md)).

Luồng mới theo ba ý:

1. **Khóa trước, chìa sau.** Thấy thứ chắn đường rồi mới đi nuôi thứ mở được nó.
2. **Mỗi lúc một nhóm, một việc, một điều mới.**
3. **Nuôi xong là dùng được ngay**, không đợi tới cuối.

## Cả mạch

| Bước | Người chơi làm gì | Biết thêm điều gì | Qua được khi |
| --- | --- | --- | --- |
| 1. [Năm phút đầu](../nam-phut-dau/design.md) | Ăn, lừa Bầy Mút bằng máu | Cách đi một mùa | Về Khe Đá với ít nhất **3 con** |
| 2. Thấy Kẻ Nuốt | Xem cảnh chừng 12 giây | Nó nằm chắn Cửa Vực, lối đi tiếp duy nhất | Đọc xong ba câu |
| 3. Bảng Đội đánh Kẻ Nuốt | Xem ba đòn của nó | Mỗi đòn cần một nhóm đỡ, giờ chưa có nhóm nào | Bấm đi tiếp |
| 4. [Mang theo gì](../diem-thuoc-tinh/design.md) | Chia điểm, đã điền sẵn | Sắp có ba chuyến đi | Bấm Lên đường |
| 5. Chuyến 1: nhóm Trườn | Nuôi một nhóm, rồi tập đỡ **cú nuốt** | Mọc thân, chọn ngả, lên phái, dùng chiêu | Đủ 4 con, đã lên phái, về Khe Đá |
| 6. Chuyến 2: nhóm Vòm | Như trên, rồi tập đỡ **cú quét** | Bầy Mút ngủ ngay cửa nhà | Như trên |
| 7. Chuyến 3: nhóm Lướt | Như trên, rồi tập đỡ **cú lao** | Bơi liền không dừng, lao qua đầu Bầy Mút | Như trên |
| 8. [Trận thật](../chien-dau/design.md) | Chọn đội hình, thấy dáng thì gọi đúng nhóm | Mọi thứ đã nuôi giờ dùng hết | Hạ được nó |
| 9. [Hóa hình](../tien-hoa/design.md) | Chọn một đầu đàn nhận đèn của nó | Bên kia Cửa Vực có gì | Hết bản chơi |

Xong chuyến nào cũng quay về bảng ở bước 3, và bảng sáng thêm một chỗ. Lúc nào người chơi cũng thấy mình còn thiếu gì.

Cả vòng khoảng 15 tới 18 phút. Đây là ước lượng, chưa ai đo.

## Vì sao phải hạ Kẻ Nuốt, và vì sao cần đúng ba nhóm này

- Vùng nước này nhỏ, mồi chỉ đủ cho một đàn nhỏ. Muốn lớn nữa thì phải xuống biển sâu, và Cửa Vực là lối duy nhất.
- Máu của đàn trôi xuống vực đánh thức Kẻ Nuốt. Nó to quá, không chui lên được, nên nằm chắn ngay cửa mà đợi. Vì vậy nó không tới ăn đàn trong lúc nuôi.
- Nó có ba đòn. **Thân nào đỡ đòn nấy, còn phái là cách nó đỡ.**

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

1. **Mọc thân.** Sống 2 mùa ở nhà của thân đó, không cần liền nhau.
2. **Lên phái.** Vừa có thân thì hiện hai thẻ ngả, chọn một, rồi làm việc của ngả đó.
3. **Đủ 4 con.**
4. **Về Khe Đá.**

### Mọc thân

| Thân | Nhà | Ô ở Vùng 1 |
| --- | --- | --- |
| Trườn | Đồng cát, hang | Vũng Ấm, Bãi Sạn, Khe Hẹp, Khe Thứ Hai, Hốc Cụt |
| Vòm | Rạn, rừng tảo | Trước Khe, Bậc Nắng, Cửa Đá, Sườn Nghiêng, Thềm Rêu |
| Lướt | Nước mở, dòng chảy | Máng Dưới, Hố Xoáy, Khoảng Trời, Máng Sâu |

- Mỗi chuyến chỉ mọc được đúng thân của chuyến đó. Ở nhà của thân khác thì không đếm.
- Có thân rồi thì ở nhà mình một con mồi bằng **hai**, tức là cứ một con mồi là thêm một con.
- Khe Đá là tổ nên không tính là nhà của Vòm.

### Đặt tên đầu đàn

Vừa mọc thân thì con dẫn đầu thành đầu đàn, và người chơi đặt tên cho nó trên một thẻ giữa màn: gõ tên, hoặc bấm một trong ba tên có sẵn. Rồi mới tới hai thẻ ngả.

- **Mỗi nhóm chỉ hỏi một lần.** Lùi mùa, đi lại chuyến, tắt rồi mở lại đều giữ tên đã đặt, và đi nuôi lại sau khi thua cũng không hỏi.
- Con lên thay tự có tên theo [chuyện của nó](../thu-linh/design.md), game không hỏi nữa.
- Đang không có đầu đàn mà mọc thân thì đợi con lên thay rồi mới hỏi.
- Tên dài nhất 12 chữ cái. Hai nhóm không được trùng tên, vì trong trận mỗi lệnh gọi nhóm bằng tên đầu đàn.

### Lên phái

Vừa mọc thân thì hai thẻ hiện ra, mỗi thẻ là một ngả: tên phái, [tờ mô tả chiêu](../phai-he/design.md), trong trận nó làm gì, và **việc phải làm** để lên. Chọn thẻ chưa phải là có phái. Phái nào, chiêu gì xem [Phái hệ](../phai-he/design.md).

| Thân | Ngả | Việc phải làm |
| --- | --- | --- |
| Trườn | Rễ Xương | Đứng giữa máu 2 mùa, máu do mình ăn cũng tính |
| Trườn | Hàm Cát | Nằm yên 2 mùa liền ở cát hoặc hang, vừa nằm vừa ăn cũng được |
| Vòm | Mai Đá | Nằm yên 3 mùa liền ở rạn hoặc rừng tảo, vừa nằm vừa ăn cũng được |
| Vòm | Hoa Nọc | Ở ô kề Bầy Mút 2 mùa, nó đang ngủ cũng tính |
| Lướt | Mũi Lao | Bơi 3 mùa liền, không dừng |

- Lướt mới có một ngả nên chỉ hiện một thẻ.
- Đổi ngả được tới lúc lên phái. Game đếm sẵn việc của cả hai ngả nên đổi thì không mất công đã làm.
- Việc nào cần làm liền mà đứt quãng thì đếm lại, nhưng đã đủ rồi thì không mất nữa.
- Không cần đủ 3 con như trước. Ăn cho đông rồi mới lên phái, hay lên phái trước rồi dùng chiêu mà ăn, là do người chơi chọn.
- Đầu đàn chết thì đợi con kế thừa rồi mới lên phái được.

### Lên phái là lột xác

Đây là lúc căng nhất của mỗi chuyến, và là lúc chiêu mới có việc để làm:

1. Con vừa lên phái lột xác, **3 vết Máu** loang ra ngay chỗ đứng.
2. Bầy Mút đang ngủ **tỉnh dậy** và tìm tới.
3. Lời dẫn mời dùng chiêu mới ngay mùa sau.

Năm ngả đều theo một nhịp đó: lên phái, mùa sau dùng chiêu, rồi về nhà. Máy tìm đường ngắn nhất cho cả năm thì đường nào cũng ra đúng nhịp này.

### Bầy Mút trong chuyến nuôi

- Mỗi chuyến có đúng một bầy 6 con. Nó no nê, **ngủ say** từ đầu chuyến và chỉ tỉnh khi có con lột xác. Máu do ăn mồi không đánh thức được nó. Lời dẫn nói rõ điều này ngay đầu chuyến.
- Bơi qua hay đứng cạnh bầy đang ngủ thì không sao.
- Tỉnh rồi mà 3 mùa không ngửi thấy gì thì nó ngủ lại 3 mùa. Vì vậy trốn trong tổ mà đợi luôn là một cách.
- Tên nó trên màn hình luôn ghi tình trạng và còn mấy mùa: đang ngủ, còn thức, choáng, mắc bẫy, no.

### Ăn, và về tổ

- Hai phần ăn đẻ một con, mỗi nhóm nhiều nhất 12 con. Mồi mọc lại sau **3 mùa**.
- Tổ là nhà. Vào lúc nào cũng được, ở bao lâu cũng được, không ai vào cắn. Nhưng mùa nằm trong tổ không tính vào việc nào.
- Đứng trong tổ mà đủ 4 con, đã lên phái và đang có đầu đàn thì chuyến đi xong.

### Mất cả nhóm giữa chuyến

Người chơi chọn: lùi một mùa nếu còn [Lý trí](../diem-thuoc-tinh/design.md), hoặc đi lại chuyến này từ lúc rời tổ. Đi lại thì Giáp và Lý trí trở về như lúc lên đường. Những nhóm đã về tổ không bị gì. Không còn chuyện nhóm này tách con sang gây lại nhóm khác.

## Ba chuyến

> Map mới (D-068) đã duyệt, làm ở mốc 5.2.6: mỗi thân phải sống ở đúng [hai chỗ ở](../ban-do/design.md#chỗ-ở-và-lối-qua), chuyến nuôi dài hơn. Bảng dưới là bản đang chơi. Thứ tự theo map mới còn chờ chốt: Vòm, Lướt, Trườn, vì Trườn thành chuyến khó nhất.

Thứ tự cố định, mỗi chuyến thêm đúng một điều mới:

| | Chuyến 1. Trườn | Chuyến 2. Vòm | Chuyến 3. Lướt |
| --- | --- | --- | --- |
| Để đỡ | Cú nuốt | Cú quét | Cú lao |
| Mồi | Hốc Cụt 4 | Cửa Đá 2, Sườn Nghiêng 2, Bậc Nắng 1 | Máng Sâu 3, Khoảng Trời 2, Thềm Rêu 1, Sườn Nghiêng 1 |
| Bầy Mút ngủ ở | Máng Sâu | Khe Thứ Hai, ngay cửa nhà | Khe Thứ Hai |
| Điều mới | Mọc thân, chọn ngả, dùng chiêu | Kẻ săn nằm giữa mình và nhà | Phải bơi liền, và lao được qua đầu nó |
| Đường ngắn nhất, đi 1 con | Rễ Xương 7 mùa, Hàm Cát 7 mùa | Mai Đá 10 mùa, Hoa Nọc 9 mùa | Mũi Lao 9 mùa |
| Đi 2 con | 6 và 6 mùa | 9 và 8 mùa | 8 mùa |
| Không dùng chiêu, đi 1 con | 12 và 7 mùa | 13 và 11 mùa | 11 mùa |

### Đường mẫu

Máy tìm ra năm đường này bằng đúng luật ở trên, đi từ một con. Không đường nào bị cắn. Ba hình dưới đây là hình phác, số trong vòng tròn là mùa thứ mấy.

![Đường mẫu chuyến 1, ngả Rễ Xương](chuyen-1.jpg)

**Chuyến 1, Rễ Xương, 7 mùa.** Mùa 1 qua Khe Thứ Hai. Mùa 2 xuống Hốc Cụt ăn, mọc thân. Mùa 3 và 4 ăn tiếp, được 3 con, lên phái. Bầy ở Máng Sâu, sát bên, tỉnh dậy. Mùa 5 **Rút xương**: ăn thêm thành 4 con mà nước sạch trơn, bầy nằm im vì không ngửi thấy gì. Mùa 6 và 7 về nhà.

**Chuyến 1, Hàm Cát, 7 mùa.** Bốn mùa đầu y như trên. Mùa 5 **Giăng bẫy**: ăn thêm thành 4 con, bầy lao vào và mắc kẹt 2 mùa ngay trước mặt. Mùa 6 và 7 về nhà.

![Đường mẫu chuyến 2, ngả Mai Đá](chuyen-2.jpg)

**Chuyến 2, Mai Đá, 10 mùa.** Mùa 1 lẻn qua bầy đang ngủ ở Khe Thứ Hai. Mùa 2 tới 4 ăn ở Cửa Đá, Bậc Nắng rồi Cửa Đá, mọc thân, được 3 con. Mùa 5 tới 7 nằm yên, lên phái, bầy tỉnh ngay ở cửa nhà. Mùa 8 **Khép tổ** và ăn con thứ tư, bầy đâm vào rồi choáng 2 mùa. Mùa 9 bơi ngang qua nó, mùa 10 về nhà.

**Chuyến 2, Hoa Nọc, 9 mùa.** Mùa 1 lẻn qua bầy đang ngủ. Mùa 2 tới 5 ăn ở Cửa Đá, Sườn Nghiêng rồi Cửa Đá, mọc thân, đủ 4 con. Mùa 6 nằm sát bầy, lên phái, nó tỉnh. Mùa 7 **Gieo nọc**: nó không dám lên chỗ có nọc, phải xuống Hốc Cụt, rồi nọc trôi vào Khe Thứ Hai chặn nó quay lại. Mùa 8 qua khe trống, mùa 9 về nhà.

![Đường mẫu chuyến 3, Mũi Lao](chuyen-3.jpg)

**Chuyến 3, Mũi Lao, 9 mùa.** Mùa 1 lẻn qua bầy đang ngủ. Mùa 2 tới 5 xuống Máng Sâu ăn, mọc thân, được 3 con. Mùa 6 tới 8 bơi liền qua Thềm Rêu, Sườn Nghiêng, Cửa Đá, vừa bơi vừa ăn, đủ 4 con và lên phái. Bầy tỉnh dậy, đứng giữa mình và nhà. Mùa 9 nó lao tới thì mình **Đột kích**, vọt qua đầu nó vào thẳng Khe Đá.

## Buổi tập ngắn sau mỗi chuyến

Về tới tổ là được thử ngay nhóm vừa nuôi với đúng đòn nó đỡ. Bỏ qua được. Không cho gì, không lấy gì. Luật nằm ở [Chiến đấu](../chien-dau/design.md#buổi-tập).

## Thua trận thì sao

> Chờ chốt ở mốc 5.2.7: tổ giữ được năm nhóm, mỗi dạng một nhóm, và nuôi thêm được dạng thứ tư, thứ năm. Xem [chọn quân ra trận](../chien-dau/design.md#chờ-chốt-chọn-quân-ra-trận). Dưới đây là luật đang chơi.

- Con nào chạy thoát thì về. Nhóm nào cũng còn **ít nhất 1 con** (D-052).
- Giữ nguyên phái, đầu đàn, Giáp và Lý trí còn lại.
- Bảng đội hiện mỗi nhóm còn mấy con. Nhóm nào dưới 4 con thì đi nuôi lại, từng nhóm một, vẫn ở vùng nước cũ. Đã có phái rồi nên chỉ cần ăn cho đủ rồi về, 4 tới 9 mùa.
- Trong chuyến nuôi lại, Bầy Mút chỉ ngủ một giấc 3 mùa rồi tỉnh. Chiêu dùng được từ đầu.
- Đủ cả ba là đánh lại ngay.

## Không để lại dấu

- Buổi tập nào cũng không cho gì và không lấy gì.
- Chơi lại từ đầu là sạch: không còn đầu đàn hóa hình hay điểm của ván trước.

## Có kẹt không

Thử bằng máy, đúng luật và số ở trên. Chưa phải người thật:

| Thử gì | Kết quả |
| --- | --- |
| Đi bừa một lúc rồi tìm đường về, 60 lần cho mỗi ngả | Lần nào cũng còn đường, xa nhất còn 11 mùa. Mất cả nhóm 1 lần trong 300 |
| Chỉ nhìn trước đúng một mùa rồi đi | Lần nào cũng về được: 7, 7, 10, 13 và 11 mùa |
| Không dùng chiêu bao giờ | Vẫn về được, chậm hơn 2 tới 5 mùa. Riêng Hàm Cát thì bằng nhau, vì bẫy là để cho yên chứ không để cho nhanh |
| Ba thế cờ với luật mới | Đáp án cũ vẫn đúng, và không có chiêu thì vẫn không qua được |

## Đổi gì so với bản 5.1

**Khác điều người thiết kế từng chốt hoặc từng có, đã duyệt ngày 2026-12-25:**

| Trước | Giờ | Vì sao |
| --- | --- | --- |
| Kẻ Nuốt đánh đàn tan làm ba | Nó nằm chắn Cửa Vực. Đàn vẫn nguyên | Về tới nhà an toàn rồi bị xóa sạch thì mọi việc ở chặng một thành vô nghĩa |
| Điều khiển ba nhóm cùng lúc | Từng nhóm một, ba chuyến ngắn | Ba nhóm, hai ngả, năm chiêu dồn vào cùng một phút thì không ai học kịp. Cách chơi ba nhóm để dành cho Vùng 2, code vẫn giữ |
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
| Bấm dồn lúc hai thẻ ngả vừa hiện | 0,6 giây đầu chưa nhận bấm. Lỡ chọn nhầm thì đổi được tới lúc lên phái |
| Bấm dồn lúc bảng đội hay thẻ mừng hiện ra | Như trên, và mỗi nút chỉ nhận một lần |
| Bấm đúp Lùi một mùa | Lùi một mùa, vì lượt lùi có hạn |
| Lùi về trước lúc chọn ngả | Hai thẻ hiện lại |
| Lùi về trước lúc đặt tên, hay đi lại cả chuyến | Tên vẫn còn, không hỏi lại |
| Tắt game lúc đang đặt tên | Mở lại ở đầu mùa đó. Chưa đặt thì hỏi, đặt rồi thì thôi |
| Để trống, gõ toàn dấu cách, gõ hình mặt cười | Nút Đặt tên không bấm được |
| Gõ `{`, `%`, `[` | Bỏ những dấu đó, vì câu chữ trong game dùng chúng để ghép tên |
| Đặt trùng tên nhóm khác | Báo ngay dưới ô, nút tắt tới khi đổi tên |
| Gõ a, s, d, w vào ô tên | Là chữ, bản đồ không trôi theo |
| Bấm dồn lúc thẻ đặt tên vừa hiện | 0,6 giây đầu chưa nhận bấm |
| Mở ván lưu của bản 5.2.3 giữa chuyến, đã mọc thân mà chưa lên phái | Hỏi tên một lần. Nhóm đã nuôi xong thì giữ tên cũ |
| Chui vào tổ khi chưa đủ | Được, và lời dẫn nói còn thiếu gì |
| Nằm mãi trong tổ | Không mất gì. Ngoài kia mồi mọc lại, bầy săn ngủ lại |
| Bơi ra ngoài vùng của chuyến | Được. Ở đó không có mồi, lời dẫn nhắc đường về |
| Bấm vào chỗ sắp bị cắn | Xem trước đã báo đỏ. Vẫn bấm thì vẫn đi |
| Đầu đàn chết trước khi lên phái | Việc đã làm vẫn còn, đợi 3 mùa có con kế thừa thì lên |
| Về tới tổ với đủ con, đủ phái mà đầu đàn vừa mất | Chưa xong. Nằm trong tổ đợi con kế thừa, lời dẫn nói còn mấy mùa. Nhờ vậy lúc vào trận nút lệnh nào cũng có tên để gọi |
| Đóng game giữa chuyến | Mở lại ở đầu mùa đó, đúng ngả đã chọn |
| Đóng game ở bảng đội, màn mang theo, thẻ ngả hay buổi tập | Mở lại đúng chỗ đó |
| Chơi lại từ đầu | Về chặng một. Ván cũ chỉ bị thay khi ván mới vào mùa đầu |
| Mở ván lưu của bản 5.1 đang nuôi ba nhóm | Nhóm nào đủ 4 con và đã có phái thì vào chỗ trên bảng. Nhóm có phái mà thiếu con thì đi nuôi lại. Nhóm còn lại thì đi chuyến của thân đó. Giáp và Lý trí giữ nguyên, và có một câu nói vì sao màn hình khác lúc tắt |
| Mở ván lưu của bản 5.1 đang đánh dở | Về ngay trước trận, đủ quân như lúc vào |

## History

- 2026-12-26: map mới đã duyệt, nuôi thêm dạng thứ tư và thứ năm chờ chốt. Chưa vào game.
- 2026-12-26: người chơi tự đặt tên đầu đàn lúc mọc thân, một lần. Bản 5.2.4.
- 2026-12-25: viết lại cả mạch cho bản 5.2, người thiết kế duyệt. Khóa trước chìa sau, ba chuyến nuôi thay cho ba nhóm cùng lúc.
- 2026-12-25: Trườn và Vòm có hai ngả lên phái (Bản 5.1). Việc đã xong thì không mất.
- 2026-12-24: trang mới, thay cho "lượt hai" của Bản 2.
