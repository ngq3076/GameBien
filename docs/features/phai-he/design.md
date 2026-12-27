# Phái hệ

**Status:** in progress · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

Đây là lõi của game. Một con thuộc **phái** nào là do thân và cách sống của nó. Nó mang **hệ** nào là do nó sống sót qua kỷ nào. Không phái nào mạnh ở mọi nơi, mọi lúc, nên thắng thua nằm ở việc đưa đúng phái tới đúng chỗ, đúng thời.

Một con = phái (9) + giác quan (3) + Đỉnh (2) + hệ (6) + cơ quan (24). Người chơi nuôi cùng lúc 2, 4 rồi 6 loài theo [linh trí](../thu-linh/design.md), nên không ván nào có đủ chín phái.

![Chín phái, vai của từng phái và hai vòng khắc](chin-phai.png)

## Bản đầu: năm phái, năm chiêu

Mỗi phái có một chiêu mà phái khác không làm thay được. Chiêu nào cũng được xem trước như mọi nước đi, dùng xong nghỉ 2 mùa.

| Phái | Chiêu trên bàn cờ | Bản |
| --- | --- | --- |
| Mũi Lao | **Đột kích:** đi hai ô trong một mùa | 2 |
| Rễ Xương | **Rút xương:** ô đang đứng sạch vết | 2 |
| Hàm Cát | **Giăng bẫy:** nằm lại một mùa, bầy săn đói nào bơi vào ô đó thì bị ghìm lại 2 mùa | 5.1 |
| Mai Đá | **Khép tổ:** bịt ô đang đứng 1 mùa, nước và kẻ săn không qua được | 4 |
| Hoa Nọc | **Gieo nọc:** thả 3 vết Độc ngay chỗ đứng. Nọc trôi theo dòng như máu, bầy săn không vào được ô có nọc | 5.1 |

### Chọn ngả, rồi làm việc của ngả đó

Nhóm phải mọc [thân](../nuoi-dan/design.md) trước. Vừa có thân thì hai thẻ ngả hiện ra, nói rõ chiêu, cách đỡ đòn trong trận và việc phải làm. **Chọn thẻ mới chỉ là chọn đường, làm đủ việc mới lên phái**, và ở lại phái đó tới hết vòng:

| Thân | Phái | Việc | Vì sao |
| --- | --- | --- | --- |
| Trườn | Rễ Xương | 2 mùa đứng giữa máu, kể cả máu do mình ăn | Ai hay ăn tại chỗ thì học cách giấu mùi |
| Trườn | Hàm Cát | Nằm yên 2 mùa liền ở đồng cát hoặc hang, vừa nằm vừa ăn cũng được | Ai nằm im đợi mồi tới tận miệng thì biết rình |
| Vòm | Mai Đá | Nằm yên 3 mùa liền ở rạn hoặc rừng tảo, vừa nằm vừa ăn cũng được | Ai không chịu đi thì phải đủ cứng để ở lại |
| Vòm | Hoa Nọc | 2 mùa ở ô kề Bầy Mút, nó đang ngủ cũng tính | Ai sống sát kẻ săn mà không chạy thì học cách làm nó sợ |
| Lướt | Mũi Lao | Bơi liền 3 mùa, không dừng | Ai hay chạy thì chạy giỏi hơn |

- Việc đã xong thì không mất nữa. Game đếm sẵn cho cả hai ngả, nên đổi ý trước lúc lên phái thì không mất công đã làm.
- Không cần đủ 3 con. Nhưng phải còn đầu đàn, đầu đàn chết thì đợi con kế thừa rồi mới lên.
- **Lên phái là lột xác:** 3 vết Máu loang ra tại chỗ, và Bầy Mút đang ngủ thì tỉnh dậy đi tìm. Nhờ vậy chiêu mới có việc để làm ngay mùa sau.
- Lướt mới có một ngả nên chỉ hiện một thẻ. Vây Lụa và Anh Vũ còn trong [Kho](../../kho.md).

Năm chiêu:

- **Đột kích:** bấm thẳng vào ô cách hai ô. Từ 5.2 vọt qua được cả đầu bầy săn còn đói, bản 5.1 thì không. Có lối vắng thì tự đi lối vắng. Từ 5.2.12 không lao qua [khúc cua gấp](#khúc-cua-của-mũi-lao).
- **Rút xương:** nút riêng hoặc phím Q. Nhóm ở lại, ăn xong thì rút sạch, nên bầy săn không ngửi thấy gì trong mùa đó.
- **Khép tổ:** nút riêng hoặc phím Q. Nhóm ở lại, ăn được nếu có mồi. Mùa đó máu không trôi ra khỏi ô, máu ngoài không trôi vào, Bầy Mút không vào được mà cũng không đi ngang qua được. Từ 5.2, bầy nào đâm vào thì choáng 2 mùa, không cắn ai và bơi ngang qua nó được.
- **Giăng bẫy:** nút riêng hoặc phím Q. Nhóm ở lại, ăn được nếu có mồi. Bầy đói bơi vào thì không cắn được ai mà mắc kẹt tại chỗ. Trong 2 mùa sau, ô nó bỏ trống và cả ô có bẫy đều đi qua được. Hết 2 mùa thì nó vùng ra, ai còn đứng chung ô là bị cắn.
- **Gieo nọc:** nút riêng hoặc phím Q. Nhóm ở lại, ăn trước rồi thả nọc. Cuối mùa nọc trôi xuôi một ô và nhạt 1, nên nó chắn ba ô liền nhau trong ba mùa. Nọc trôi trúng ô của bầy nào thì bầy đó [chạy hai ô](#nọc-gặp-bầy-mút) ngay trong mùa (5.2.12). Đổi lại, ô có nọc thì không ai ăn được, kể cả đàn mình.
- Phải còn đầu đàn mới dùng được chiêu. Số ở `game/data/kins.json`, luật ở `game/systems/kins.gd`.

### Nọc gặp Bầy Mút

Luật từ 5.2.12 (D-097). Nọc đứng trên cả giấc ngủ lẫn mùi máu.

| Bầy đang | Nọc ở ô bên | Nọc vào đúng ô của nó |
| --- | --- | --- |
| Ngủ | Không biết gì | Bật dậy, run lên, chạy hai ô |
| Lần theo máu | Không bơi vào ô có nọc | Bỏ mùi máu, chạy hai ô |
| Canh, tìm, hay đang về | Không bơi vào ô có nọc | Chạy hai ô |
| Choáng hay mắc bẫy | Nằm yên | Không cựa được, nằm lại tới hết hạn |

- **Chạy đi đâu:** không về phía nọc vừa tới. Ưu tiên đủ hai ô, rồi chỗ nọc sắp tới không trôi vào, rồi chỗ xa nguồn nọc hơn. Chỉ có một ô trống thì chạy một ô.
- **Không vào được:** tổ, ô khóa, ô có nọc, ô đang khép, ô có bầy khác, ô có nhóm mình.
- **Hết đường:** co rúm tại chỗ, không cắn ai, tới hết mùa sau mới duỗi ra.
- **Chạy xong** thì vẫn thức, lùng quanh hai mùa rồi bơi về chỗ cũ.

### Khúc cua của Mũi Lao

Luật từ 5.2.12 (D-098). Góc cua tính từ vị trí thật của ba ô: ô đang đứng, ô vọt qua, ô tới. **Từ 85 độ trở lên là gấp**, không lao được. Con số ở `SHARP` trong `game/systems/turn.gd`.

Vùng 1 có 17 cặp ô lao được. Bốn cặp không lao được: Sườn Nghiêng với Bậc Nắng, với Khe Hẹp, với Máng Sâu, và Máng Sâu với Khe Thứ Hai. Cua gấp nhất mà vẫn lao được là 77 độ, nên không cặp nào nằm sát mức.

Mỗi ô cách hai chặng ghi rõ một trong ba câu: "lao tới được", "cua gấp, không lao được", "2 mùa nữa mới lao được". Map mới thì nên tránh góc từ 77 tới 89 độ, để mắt nhìn cũng đoán được.

### Tờ mô tả chiêu

Mỗi chiêu có đúng một tờ, dùng y như nhau ở mọi chỗ để người chơi chỉ phải học một lần:

1. **Cảnh mẫu** là ba khung cạnh nhau như truyện tranh, dựng bằng chính sinh vật trong game. Mỗi khung là một bước, có câu ngay bên dưới. Khung nào cũng thấy mình và Bầy Mút, khung đầu ghi tên cả hai. Cả ba luôn hiện, không diễn lại, không có ô trống (D-066).
2. **Làm gì**, **Dùng lúc nào**, **Nhớ là** (chỗ dễ sai). Ở thẻ ngả thì thêm **Trong trận**.

Nó hiện ở bốn chỗ: hai thẻ ngả, thẻ mừng lúc vừa có chiêu, cạnh nút chiêu, và màn [Ba thế cờ](../cau-do/design.md). Thêm chiêu mới thì viết đủ các câu `<phái>_does`, `_when`, `_mind`, `_battle`, `_1` tới `_3`, `_short` trong mục `skill_card`, và dựng cảnh trong `game/ui/skill_film.gd`.

### Vì sao hai chiêu này không thừa

Bốn chiêu tại chỗ trả lời cùng một câu hỏi, "bầy săn đang ở đó thì sao", theo bốn cách:

| Chiêu | Máu | Bầy săn | Dùng khi |
| --- | --- | --- | --- |
| Rút xương | Mất hẳn | Không biết mình ở đâu | Muốn ăn mà không ai hay |
| Khép tổ | Dồn lại trong ô | Dừng ở ngoài cửa, đâm vào thì choáng 2 mùa (5.2) | Nó sắp tới mà mình chưa đi được |
| Giăng bẫy | Trôi như thường, để làm mồi nhử | Bị ghìm lại 2 mùa | Muốn nó bỏ khe và đừng về vội |
| Gieo nọc | Trôi như thường | Đang ngủ cũng bật dậy, chạy hai ô, ở dưới dòng (5.2.12) | Nó nằm lì trong khe, không có máu để dụ |

### Hai chiêu mới: tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

| Người chơi làm | Game làm |
|---|---|
| Giăng bẫy mà không bầy nào tới | Mất một mùa và vẫn phải nghỉ 2 mùa. Xem trước đã cho thấy không ai tới |
| Để nhóm nằm chung ô với bầy mắc bẫy tới lúc nó vùng ra | Bị cắn như thường, và xem trước báo trước một mùa |
| Bầy vừa mắc bẫy thì nọc trôi tới | Nó đang kẹt nên không chạy được, nằm lại tới hết hạn |
| Nọc trôi tới mà quanh đó không còn ô trống | Bầy săn co rúm tại chỗ, tới hết mùa sau không cắn được ai |
| Hai bầy cùng dính nọc, chỉ còn một đường | Bầy ghi trước chạy trước, bầy kia co rúm |
| Mũi Lao bấm vào ô sau khúc cua gấp | Bị từ chối, lời dẫn nói vì sao. Ô đó ghi sẵn từ trước |
| Nọc trôi vào ô nhóm khác đang ăn | Nhóm đó không ăn được mùa sau, và xem trước cho thấy vết nọc |
| Gieo nọc ở nước đứng | Nọc tan cuối mùa, chỉ che được đúng mùa đó |
| Gieo nọc sát ô có nhóm Mai Đá đang khép | Ô khép chặn cả nọc lẫn máu, nọc dồn lại chỗ cũ |
| Đổi ngả qua lại trước lúc lên phái (5.2) | Được. Hai việc đếm riêng nên không mất gì. Đổi sang ngả đã làm đủ việc thì cuối mùa đó lên luôn, và xem trước nói trước điều đó |
| Đổi ngả lúc đang ở trong tổ mà việc của ngả kia đã đủ (5.2) | Lên phái ngay trong tổ. Máu có loang ra thì Bầy Mút vẫn không vào tổ được |
| Mở lại ván lưu của bản 4.7 | Việc mới đếm từ 0, phái cũ giữ nguyên |
| Thua Kẻ Nuốt rồi về nuôi tiếp | Giữ phái, sạch nọc, sạch bẫy |

Hai chiêu đầu đã được người thiết kế chốt (D-044). Hai chiêu sau và hai việc để vào phái của chúng là Claude đặt (D-055). Việc để vào phái và số mùa nghỉ là Claude đặt, chưa chơi thử với người. Khắc nhau trong trận, hợp mùa và hợp kỷ giữ nguyên như bên dưới. Các phái còn lại, sáu hệ và ngón riêng bản đầy đủ nằm trong [Kho](../../kho.md).

## Chín phái

|  | Nanh, săn mồi | Rêu, cộng sinh | Càng, xây và giữ |
| --- | --- | --- | --- |
| **Trườn**, nhà là cát và hang | Hàm Cát | Rễ Xương | Thợ Hang |
| **Vòm**, nhà là rạn | Hoa Nọc | San Hô | Mai Đá |
| **Lướt**, nhà là nước mở và dòng chảy | Mũi Lao | Vây Lụa | Anh Vũ |

| Phái | Vai trong trận | Vai ngoài trận | Ngoài đời giống |
| --- | --- | --- | --- |
| Hàm Cát | Đứng giữa, mở trận thật mạnh | Phục kích, săn mồi lớn | Giun Bobbit nằm dưới cát |
| Rễ Xương | Đứng trước hoặc giữa, càng đánh lâu càng khỏe | Dọn xác, rửa vết | Giun ăn xương, giun ống |
| Thợ Hang | Đứng trước, đỡ cho cả đội nhịp đầu | Đào khoáng, mở đường hầm | Chân đều biển sâu |
| Hoa Nọc | Đứng sau, bào Máu dần | Giữ cửa, rải độc | Hải quỳ |
| San Hô | Đứng trước hoặc sau, tự liền thân | Ấp, dựng rạn, nuôi bãi ăn | San hô |
| Mai Đá | Đứng trước, chịu đòn thay | Gác tổ, giữ đất | Cua móng ngựa |
| Mũi Lao | Đứng giữa, đánh vào sườn | Săn nhanh, trinh sát, cướp | Cá kiếm, mực |
| Vây Lụa | Đứng sau, giữ khí thế và chữa | Đi sứ, chữa bệnh, ấp | Cá dọn vệ sinh ở rạn |
| Anh Vũ | Đứng trước hoặc sau, chặn vòng sườn | Lặn sâu, chở quân, thám hiểm | Ốc anh vũ |

Phái có từ 8 con trở lên mới dùng được ngón riêng và có tiếng nói trong [vòng có tên](../vong-co-ten/design.md). Ít hơn thì vẫn đánh và làm việc bình thường.

## Chỉ số ở bậc 2

| Phái | Máu | Công | Giáp | Tốc | Lý trí | Biến ảo | Cơ duyên | Sinh sản |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Hàm Cát | 27 | **9** | 2 | 3 | 12 | 14 | 10 | 6 |
| Rễ Xương | **34** | 7 | 3 | 3 | 10 | 14 | 10 | 11 |
| Thợ Hang | 25 | 8 | **8** | 2 | 12 | 12 | 10 | 8 |
| Hoa Nọc | 25 | 7 | 4 | 2 | 14 | 8 | **12** | 8 |
| San Hô | **38** | 6 | 5 | 2 | 14 | 8 | 10 | 14 |
| Mai Đá | 28 | 6 | **12** | 1 | 14 | 6 | 10 | 9 |
| Mũi Lao | 24 | **10** | 2 | **6** | 12 | 12 | 10 | 10 |
| Vây Lụa | 26 | 7 | 3 | 5 | 12 | **18** | 10 | **15** |
| Anh Vũ | 24 | 8 | 5 | 4 | 14 | 12 | 10 | 8 |

Lên bậc 3 thì Máu, Công, Giáp nhân 1,4. Lên bậc 4 nhân tiếp 1,35. Các chỉ số còn lại không đổi theo bậc.

## Bản năng trong trận

Mỗi phái có đúng một bản năng, có sẵn từ bậc 2, không phải mua.

| Phái | Bản năng | Luật |
| --- | --- | --- |
| Hàm Cát | Chộp | Nhịp 1 lôi thẳng hàng giữa của địch xuống, không có hàng giữa thì chộp hàng trước, sát thương × 1,6. Không lôi được thân Vòm. Từ nhịp 4 thì hụt hơi, sát thương −20% |
| Rễ Xương | Hút xác | Con nào ngã, của mình hay của địch, cũng hồi cho hàng này 25% Máu của xác. Mỗi nhịp hồi tối đa 10% Máu của hàng |
| Thợ Hang | Đào hào | Nhịp 1 cả đội nhận ít hơn 30% |
| Hoa Nọc | Nọc ngấm | Hàng nó đánh mất thêm 4% Máu còn lại mỗi nhịp, cộng dồn 3 tầng. Đứng hàng sau vẫn đánh đủ |
| San Hô | Liền thân | Mỗi nhịp tự hồi 5% Máu |
| Mai Đá | Khép vỏ | Khí thế cả đội dưới 50 thì nó nhận ít hơn 30% |
| Mũi Lao | Xuyên hàng | Vòng sườn +45% thay vì +30%, chỉ nghỉ 1 nhịp thay vì 2 |
| Vây Lụa | Dỗ nước | Nhận ít hơn 8%. Khí thế cả đội tụt chậm hơn 20% |
| Anh Vũ | Xoay vỏ | Nhận ít hơn 10%. Đội có nó thì địch không vòng sườn được, rút lui không bị đuổi |

Nọc ngấm và phần Khí thế của Dỗ nước mạnh dần theo số con, đủ mức khi phái đó chiếm hai phần ba đội. Nhánh Rêu còn giữ khả năng chung: đứng sau thì mỗi nhịp hồi cho hàng trước bằng 6% Máu của mình.

## Ai khắc ai

Có hai vòng khắc. Khắc cả hai vòng thì nhân cả hai số:

- **Cách sống:** Càng khắc Nanh, Nanh khắc Rêu, Rêu khắc Càng. Khắc thì sát thương +15%.
- **Thân:** Trườn khắc Lướt, Lướt khắc Vòm, Vòm khắc Trườn. Khắc thì sát thương +10%.

| Phái | Ăn được | Sợ | Gần ngang |
| --- | --- | --- | --- |
| Hàm Cát | Rễ Xương 75, Vây Lụa 72, Mũi Lao 63 | Mai Đá 26 | Thợ Hang 46, Hoa Nọc 48, San Hô 52, Anh Vũ 52 |
| Rễ Xương | Thợ Hang 67, Anh Vũ 64, Mai Đá 62 | Hàm Cát 23, Hoa Nọc 34, Mũi Lao 38 | San Hô 50, Vây Lụa 52 |
| Thợ Hang | Mũi Lao 76, Anh Vũ 67, Hoa Nọc 59 | San Hô 32, Rễ Xương 33 | Vây Lụa 51, Hàm Cát 52, Mai Đá 56 |
| Hoa Nọc | San Hô 82, Rễ Xương 65, Mai Đá 65 | Anh Vũ 26, Mũi Lao 28, Thợ Hang 42 | Vây Lụa 49, Hàm Cát 52 |
| San Hô | Mai Đá 83, Thợ Hang 69 | Hoa Nọc 21, Mũi Lao 25, Vây Lụa 41 | Hàm Cát 48, Rễ Xương 50, Anh Vũ 51 |
| Mai Đá | Hàm Cát 75 | San Hô 17, Vây Lụa 30, Hoa Nọc 33, Rễ Xương 37, Anh Vũ 39 | Thợ Hang 46, Mũi Lao 51 |
| Mũi Lao | Vây Lụa 78, San Hô 75, Hoa Nọc 70, Rễ Xương 62 | Thợ Hang 23, Anh Vũ 26, Hàm Cát 34 | Mai Đá 49 |
| Vây Lụa | Mai Đá 70, Anh Vũ 64, San Hô 59 | Mũi Lao 25, Hàm Cát 28 | Rễ Xương 45, Hoa Nọc 50, Thợ Hang 51 |
| Anh Vũ | Mũi Lao 75, Hoa Nọc 74, Mai Đá 58 | Vây Lụa 35, Thợ Hang 36, Rễ Xương 37 | Hàm Cát 47, San Hô 51 |

Con số là phần trăm thắng ở bậc 3, 40 con mỗi bên. Mai Đá đi một mình thì kém nhất, nhưng cùng Thợ Hang là hai phái đứng trước tốt nhất cho đội khác.

## Hợp và kỵ

Một luật dùng cho cả game: **hợp thì +10%, kỵ thì −10%** vào Máu, Công và mức làm việc. Nhà, mùa và kỷ mỗi thứ tính một lần, rồi cộng lại. Trên màn hình chỉ có ba mũi tên nhỏ, lên hoặc xuống.

| Phái | Nhà | Mùa hợp | Mùa kỵ | Kỷ hợp | Kỷ kỵ |
| --- | --- | --- | --- | --- | --- |
| Hàm Cát | Cát, hang | Ấm | Dòng | Đêm Dài, Xác Khổng Lồ | Dung Nham, Tiếng Gọi |
| Rễ Xương | Cát, hang | Lạnh | Nở | Dung Nham, Xác Khổng Lồ | Lôi, Tiếng Gọi |
| Thợ Hang | Cát, hang | Lạnh | Ấm | Lôi, Dung Nham | Nước Chết, Xác Khổng Lồ |
| Hoa Nọc | Rạn | Ấm | Lạnh | Đêm Dài, Tiếng Gọi | Dung Nham, Nước Chết |
| San Hô | Rạn | Nở | Lạnh | Tiếng Gọi, Xác Khổng Lồ | Đêm Dài, Dung Nham |
| Mai Đá | Rạn | Lạnh | Nở | Lôi, Nước Chết | Đêm Dài, Xác Khổng Lồ |
| Mũi Lao | Nước mở, dòng chảy | Dòng | Lạnh | Lôi, Dung Nham | Đêm Dài, Nước Chết |
| Vây Lụa | Nước mở, dòng chảy | Nở | Dòng | Nước Chết, Tiếng Gọi | Lôi, Xác Khổng Lồ |
| Anh Vũ | Nước mở, dòng chảy | Dòng | Ấm | Đêm Dài, Nước Chết | Lôi, Tiếng Gọi |

![Phái nào hợp, phái nào kỵ theo nhà, mùa và kỷ](thoi-ky.png)

Đứng ở nhà của thân khác thì tính là kỵ. Rừng tảo không là nhà của ai. Kỷ nào cũng có ba phái hợp và ba phái kỵ, phái nào cũng có hai kỷ hợp và hai kỷ kỵ.

| Kỷ | Vì sao hợp | Vì sao kỵ |
| --- | --- | --- |
| Lôi | Thợ Hang nấp trong hang, Mai Đá có vỏ cách điện, Mũi Lao đủ nhanh để né sét | Rễ Xương dẫn điện theo rễ, Vây Lụa quá mỏng, Anh Vũ có nhiều buồng khí |
| Đêm Dài | Hàm Cát và Hoa Nọc săn không cần thấy, Anh Vũ quen tối | San Hô và Mai Đá nuôi tảo trên mình nên cần sáng, Mũi Lao săn bằng mắt |
| Dung Nham | Rễ Xương vốn sống quanh miệng phun, Thợ Hang có đá mềm để đào, Mũi Lao chạy theo lối mới mở | Hàm Cát bị cát nóng đuổi lên, Hoa Nọc co tua, San Hô bạc màu |
| Nước Chết | Mai Đá khép vỏ chờ nước sạch, Vây Lụa là kẻ ai cũng cần, Anh Vũ mang sẵn khí trong vỏ | Thợ Hang ngộp trong hang, Hoa Nọc hết mồi trôi qua, Mũi Lao thiếu khí để bơi |
| Tiếng Gọi | Hoa Nọc đón những kẻ lao theo tiếng, San Hô đẻ cùng một đêm, Vây Lụa dỗ được đàn | Hàm Cát không nằm yên nổi, Rễ Xương muốn đi mà rễ giữ lại, Anh Vũ nghe tiếng vang trong vỏ |
| Xác Khổng Lồ | Hàm Cát rình kẻ tới ăn, Rễ Xương có xác để ở, San Hô có tuyết biển dày | Thợ Hang mất cửa hang vào tay kẻ ăn xác, Mai Đá chậm nên tới sau cùng, Vây Lụa gặp toàn kẻ hung hăng |

| Hợp hơn địch | Trận ngang quân thành |
| --- | --- |
| 1 bậc | 70% thắng |
| 2 bậc | 85% thắng |
| 3 bậc | 94% thắng |

Vì vậy "chờ mùa rồi hãy đánh" là một nước đi thật. Tộc đối địch cũng theo đúng luật này, nên họ có mùa yếu để mình chọn.

## Thời của từng phái

Giáp nhân dồn theo bậc, nên phái ít Giáp mạnh sớm rồi đuối dần, phái nhiều Giáp chín muộn. Bảng dưới là phần trăm thắng trung bình khi gặp tám phái kia.

| Phái | Bậc 2 | Bậc 3 | Bậc 4 | Thời |
| --- | --- | --- | --- | --- |
| Hàm Cát | 59 | 54 | 50 | Sớm |
| Mũi Lao | 56 | 52 | 50 | Sớm |
| Vây Lụa | 51 | 49 | 47 | Sớm |
| Rễ Xương | 51 | 49 | 47 | Sớm |
| San Hô | 48 | 49 | 50 | Đều |
| Anh Vũ | 52 | 52 | 53 | Đều |
| Thợ Hang | 51 | 53 | 55 | Muộn |
| Hoa Nọc | 49 | 51 | 54 | Muộn |
| Mai Đá | 35 | 41 | 48 | Muộn |

| Hồi | Nơi chơi | Phái đang được thời | Nên bắt đầu nuôi |
| --- | --- | --- | --- |
| 2 | Vùng 1 và 2, bậc 2, Kỷ Lôi | Mũi Lao, Hàm Cát | Mai Đá hoặc Thợ Hang để đứng trước |
| 3 | Vùng 3 toàn rạn, Vùng 4 toàn cát | Hoa Nọc và San Hô, rồi Rễ Xương và Hàm Cát | Thợ Hang |
| 4 | Vùng 5 nhiều hang và cửa sắt | Thợ Hang, Rễ Xương | Anh Vũ để xuống sâu |
| 5 | Vùng 6 tối và sâu | Anh Vũ, Thợ Hang, Hoa Nọc bậc 4 |  |

## Mức làm việc

100% là mức chung ghi ở [Kiếm ăn](../kiem-an/design.md).

| Phái | Kiếm ăn | Đào | Ấp | Gác | Theo quân |
| --- | --- | --- | --- | --- | --- |
| Hàm Cát | 70% | 100% | 80% | 100% | **140%** |
| Rễ Xương | 100%, ở ô có xác 150% | 100% | 120% | 70% | 90% |
| Thợ Hang | 70% | **140%** | 90% | 110% | 100% |
| Hoa Nọc | 90% | 70% | 90% | **140%** | 100%, chỉ đi 1 ô mỗi mùa |
| San Hô | 120% | 80% | **140%** | 110% | 60% |
| Mai Đá | 70% | 120% | 100% | **140%** | 90% |
| Mũi Lao | **130%** | 70% | 70% | 90% | 130% |
| Vây Lụa | 110% | 70% | **130%** | 90% | 90% |
| Anh Vũ | 90% | 110% | 70% | 100% | 100%, thám hiểm mở thêm 2 ô |

Mức theo quân là số Gene mang về khi săn, không phải sức đánh.

## Ngón riêng

Việc chỉ phái đó làm được. Mỗi lần dùng tốn 1 điểm lệnh. Mở bằng nhiệm vụ nấc Luyện trong [Nhiệm vụ](../nhiem-vu/design.md).

| Phái | Ngón | Luật |
| --- | --- | --- |
| Hàm Cát | Giăng bẫy | 8 con nằm im ở cát, hang hoặc rừng tảo, tối đa 3 mùa. Kẻ nào vào ô đó thì nhịp 1 không đánh trả được. Hạ kẻ săn đơn độc bằng bẫy được gấp rưỡi Gene |
| Rễ Xương | Rút xương | Ăn sạch một ô có xác: mỗi con 4 Dưỡng và 0,5 Khoáng. Vết Máu và Độc ở ô đó về 0 |
| Thợ Hang | Mở hầm | 10 con đào 3 mùa thì nối được hai ô bị vách ngăn. Đường hầm ở lại tới hết ván, đi qua không để vết |
| Hoa Nọc | Gieo nọc | Đặt vết Độc 4 vào ô đang đứng hoặc ô kề |
| San Hô | Dựng rạn | 12 con ở yên 6 mùa thì ô đó thành rạn nhỏ: +10 chỗ ở, trữ lượng +50%. Mỗi vùng tối đa 2 |
| Mai Đá | Khép tổ | 10 con khép một nơi cư trú trong 1 mùa: không ai đánh vào được, nơi đó cũng ngừng làm việc. Nghỉ 4 mùa mới khép lại |
| Mũi Lao | Đột kích | Đánh một ô cách tới 3 ô rồi về ngay trong mùa. Thắng thì cướp 10% kho ở đó |
| Vây Lụa | Trạm dọn | 8 con giữ một ô làm trạm: thú dữ ghé mà không đánh, mỗi mùa +3 quan hệ với mọi tộc trong vùng, bệnh lây chậm một nửa |
| Anh Vũ | Lặn thẳng | Chở tối đa 20 con phái khác đi 3 ô hoặc xuống một vùng sâu hơn, không ai mất quân dọc đường |

## Từng phái một

**Hàm Cát. Nằm chờ, rồi kết liễu trong hai nhịp.** Đi săn mồi lớn và phá đội có hàng giữa mỏng. Trận nào kéo quá ba nhịp là thua dần. Mùa Dòng cuốn cát đi, không còn chỗ nấp. Họ tin đất là mẹ, nước chỉ là khách qua đường.

**Rễ Xương. Không bỏ phí cái chết nào.** Càng nhiều xác càng khỏe, nên hợp trận lâu và hợp mùa Lạnh. Rễ cắm chặt nên gặp Tiếng Gọi thì phát cuồng mà không đi được, gặp sét thì điện chạy theo rễ. Họ tin kẻ chết chưa đi đâu cả, chỉ đổi chỗ ở.

**Thợ Hang. Đi trước để người sau có đường.** Đội nào có họ thì nhịp đầu đỡ đau. Ra nước mở là mồi ngon, hang bí khí trong Kỷ Nước Chết cũng giết họ. Họ tin biển có một cái đáy thật, và mình sẽ đào tới.

**Hoa Nọc. Không đuổi ai, chỉ đợi kẻ dại.** Đứng sau bào Máu, càng lâu càng đau. Gần như không rời ô, nên thắng khi địch phải tới tìm mình. Lạnh hay nóng quá thì tua co lại. Họ tin cái gì trôi tới là của mình.

**San Hô. Chậm, đông, và ở lại.** Đẻ khỏe, nuôi được bãi ăn và chỗ ở mới. Đánh yếu, rất sợ Hoa Nọc và Mũi Lao. Mất ánh sáng hay nước nóng lên là bạc màu. Họ tin một mình thì không phải là sống.

**Mai Đá. Đứng đó cho kẻ khác sống.** Đỡ đòn tốt nhất, đánh dở nhất. Mùa Nở là mùa lột vỏ, Giáp mềm nên phải có ai che. Bậc 4 mới thật sự lì. Họ tin nợ nào cũng trả bằng thân mình.

**Mũi Lao. Tới trước, về trước.** Mở đường, cướp kho, giết hàng sau. Mùa Lạnh đốt sức nhiều mà mồi thì ít, vùng tối thì mù. Gặp Thợ Hang và Anh Vũ là hỏng việc. Họ tin dừng lại là chết.

**Vây Lụa. Ai cũng cần, không ai muốn mất.** Giữ khí thế, chữa bệnh, nói chuyện được với tộc lạ. Không có đòn nào ra hồn, sét đánh là đi trước tiên. Họ tin mọi con vật đều có chỗ ngứa.

**Anh Vũ. Mang nhà theo mình xuống chỗ không ai xuống được.** Chặn vòng sườn, chở quân, chịu áp. Đẻ chậm nên mất con nào đau con đó. Vỏ rỗng làm Tiếng Gọi vang bên trong. Họ tin phía dưới cùng có kẻ đang gọi tên mình.

## Sáu hệ

Hệ là dấu của kỷ mà dòng đó từng sống sót, truyền cho con non. Cách có dấu nằm ở [Kỷ và cơ duyên](../ky-va-bien-co/design.md). Mỗi hệ được một thứ trong trận, một thứ ngoài trận và phải trả một giá.

| Hệ | Từ kỷ | Trong trận | Ngoài trận | Cái giá |
| --- | --- | --- | --- | --- |
| **Lôi** | Lôi | Công +30%, 25% sát thương lan sang hàng sau | Khởi động được máy cổ | Mùa nào cũng để lại 1 vết Sáng, kẻ săn thấy từ xa |
| **Kim** | Nước Chết | Mỗi nhịp bào 5 Giáp của hàng nó đánh | Vào vùng chết, đổi phế liệu lấy Khoáng, phá cửa sắt | Tổ có thêm 1 vết Độc mỗi mùa |
| **Nham** | Dung Nham | Giáp +8 | Vào vùng nhiệt, qua cửa nung | Kỵ mùa Lạnh |
| **Dạ** | Đêm Dài | Lý trí +10, cả đội nhìn được trong vùng tối | Thấy chữ khắc ẩn | Kỵ mùa Ấm |
| **Thanh** | Tiếng Gọi | Biến ảo +14 | Nghe được Hệ Thống, biết trước 1 mùa tộc khác định làm gì | Oán tăng nhanh hơn 10% |
| **Cự** | Xác Khổng Lồ | Máu +60%, Tốc −1 | Dời được vật nặng, hé lộ Giai đoạn 2 | Ăn gấp đôi |

Hệ cũng khắc nhau một vòng, sát thương +20%:

**Lôi → Kim → Nham → Dạ → Thanh → Cự → Lôi**

- Lôi khắc Kim vì kim loại dẫn điện. Thắng 78%.
- Kim khắc Nham vì ăn mòn vỏ khoáng. Thắng 59%.
- Nham khắc Dạ vì đá nung đỏ làm lộ kẻ nấp trong tối. Thắng 76%.
- Dạ khắc Thanh vì ánh sáng giả lừa được kẻ chỉ biết nghe. Thắng 71%.
- Thanh khắc Cự vì nghe được từng nhịp tim của thân khổng lồ. Thắng 54%.
- Cự khắc Lôi vì thân quá lớn, điện tan trước khi tới tim. Thắng 73%.

Hệ Cự đánh khỏe nhất nhưng ăn gấp đôi. Hệ Kim đánh yếu nhất nhưng mở được nhiều cửa nhất.

## Ba đội hình mẫu khắc nhau

| Đội | Trước | Giữa | Sau | Khắc | Sợ |
| --- | --- | --- | --- | --- | --- |
| Tường và lao | Mai Đá | Mũi Lao | Vây Lụa | Kẻ chờ 70% | Dòng lụa |
| Kẻ chờ | Thợ Hang | Hàm Cát | Anh Vũ | Dòng lụa 71% | Tường và lao |
| Dòng lụa | Vây Lụa | Mũi Lao | Vây Lụa | Tường và lao 74% | Kẻ chờ |

Đội chỉ có một phái thắng trung bình 45% khi gặp đội ngẫu nhiên, đội trộn thắng 50%. Đội mạnh nhất tìm được cũng chỉ thắng khoảng 80%, và đội mạnh nào cũng có một đội khác thắng nó khoảng hai trận trong ba trận trở lên.

## Kẻ địch cũng có phái

Gặp một tộc là học được cách một phái sống.

| Tộc | Phái chính |
| --- | --- |
| Bầy Vỏ Vàng | Mai Đá còn non |
| Tộc Kìm Vây | Anh Vũ và Mũi Lao |
| Tộc Tóc Rong | San Hô và Vây Lụa |
| Tộc Ăn Xương | Rễ Xương và Hàm Cát |
| Quần xã đã thả | Đúng phái người chơi từng nuôi |
| Máy canh, dị loại | Không thuộc phái nào |

## Phái ở các giai đoạn sau

Phái đi cùng dòng dõi tới hết game. Thân quyết định hình cự thể, cách sống quyết định vai của nó.

|  | Trườn | Vòm | Lướt |
| --- | --- | --- | --- |
| Cự thể đường Tự Do | Giao Long | Quy Giáp | Kình Ngư |
| Cự thể đường Quân Chủ | Tôm Binh | Cua Tướng | Mực Pháo |
| Cự thể đường Cực Đoan | Thú Dung Nham | Thú Băng | Thú Áp Vực |

Cự thể ghép từ phái Nanh thì đánh, từ phái Rêu thì nuôi đàn trên lưng, từ phái Càng thì đỡ. Ba cự thể cần để ra khỏi Bức Màn nên là mỗi loại một con.

Ở Giai đoạn 4, phái đông nhất lúc hóa thần để lại một thần lực, nên mười thần thoại có chín mươi dạng:

| Phái | Thần lực |
| --- | --- |
| Hàm Cát | Nuốt Chửng: đòn đầu tiên không ai đỡ được |
| Rễ Xương | Uống Cái Chết: mỗi kẻ ngã xuống trả lại một phần Máu |
| Thợ Hang | Rẽ Đáy: mở một lối đi xuyên mọi vùng |
| Hoa Nọc | Biển Đắng: nước quanh nó thành nọc |
| San Hô | Mọc Lại: chết một lần thì mọc lại từ rạn |
| Mai Đá | Đội Trời: chịu thay cả đàn một đòn kiếp nạn |
| Mũi Lao | Xuyên Sóng: ra tay hai lần trước khi địch động |
| Vây Lụa | Ru Biển: một kẻ thù thôi muốn đánh |
| Anh Vũ | Vòng Xoáy: kéo trận đánh về nơi mình chọn |

## Vì sao chỉ có chín

Hệ Thống nạp sẵn chín **khuôn** vào mẻ 7, lấy từ những gì sáu mẻ trước để lại. Nhiệm vụ tiến hóa thật ra là cách nó dắt đàn vào khuôn. Dị loại là kẻ rơi ra ngoài khuôn. Đường Tự Do đi xa hơn chín khuôn bằng loài lai. Người chơi hiểu điều này ở Hồi 4, tại Xưởng Ấp.

## Số đã thử

- Bảng khắc và bảng thời: mỗi cặp 2.000 trận, trung bình trên nước mở, rạn, rừng tảo, cát và hang, có tính sân nhà. Chạy lại bằng `python tools/tran_dau.py phai`.
- Ở nhà mình, một phái thắng trung bình 68–79%. Ở nhà kẻ khác chỉ 28–45%, riêng Hoa Nọc trong hang vẫn được 64% vì chỗ hẹp hợp với nọc.
- Mọi số ở đây là để bắt đầu. Đổi số nào thì chạy lại lệnh trên, phái nào lệch khỏi khoảng 42–58% ở bậc 3 thì chỉnh, trừ Mai Đá.

## History

- 2026-12-27: nọc chạm tới là bầy chạy hai ô ngay, Mũi Lao không lao qua cua gấp (D-097, D-098). Bản 5.2.12.
- 2026-12-26: cảnh mẫu từ một cảnh diễn đi diễn lại thành ba khung đứng yên. Bản 5.2.5.
- 2026-12-26: mỗi chiêu một tờ mô tả có cảnh mẫu, dùng chung ở mọi chỗ. Bản 5.2.4.
- 2026-12-25: chọn ngả bằng hai thẻ rồi mới làm việc, lên phái là lột xác, bớt điều kiện để khỏi kẹt. Bản 5.2.
- 2026-12-25: Hàm Cát và Hoa Nọc vào game ở Bản 5.1. Trườn và Vòm có hai ngả. Gieo nọc thả tại chỗ rồi trôi, thay cho thả ở ô kề, để đọc được y như đọc máu và khỏi thêm một bước bấm.
- 2026-12-24: Mai Đá vào game sớm, từ Bản 5 lên Bản 4. Lên phái phải qua thân trước.
- 2026-12-24: trang mới. Chỉ số của ba nhánh bậc 2 chuyển từ [Tiến hóa](../tien-hoa/design.md) về đây và cân lại, chưa có code.
