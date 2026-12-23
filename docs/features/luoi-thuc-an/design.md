# Lưới thức ăn

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Mỗi vùng có số con thật của từng loài hoang, và chúng ăn lẫn nhau. Đàn của người chơi chỉ là một mắt trong lưới đó. Ăn sạch mồi của kẻ khác thì kẻ đó đói, và kẻ đói sẽ tìm tới mình.

## Bốn tầng

| Tầng | Vùng 1 | Vùng 2 | Lúc bình thường mỗi vùng có |
| --- | --- | --- | --- |
| Tảo | Bãi thức ăn | Bãi thức ăn | Theo trữ lượng ô |
| Mồi | Hạt Trôi | Cá Lá | Khoảng 290 con |
| Bầy | Bầy Mút | Gai Tảo | Khoảng 53 con |
| Kẻ săn đơn độc | Kẻ Rình Cát | Dây Thắt | 6 con |

Vùng 3 đông gấp rưỡi. Vùng 4 bằng 1,2 lần. Vùng 6 bằng 0,9 lần. Vùng 5 gần như chỉ có máy, nên không có lưới, chỉ có Cặn Sáng trôi qua. Loài của từng vùng nằm ở [Quái và quần xã đối thủ](../quai-va-doi-thu/design.md).

## Mỗi mùa

1. Mồi sinh thêm theo trữ lượng tảo và theo mùa, dùng cùng hệ số mùa với [Mùa](../thoi-gian/design.md).
2. Bầy ăn mồi, kẻ săn đơn độc ăn bầy. Càng ít con mồi thì càng khó ăn no.
3. Đàn của mình đi săn: mỗi con lấy 1 mồi.
4. Kẻ nào ăn không đủ thì giảm số con và chuyển sang đói.

| Mồi còn so với bình thường | Kẻ săn | Chúng làm gì |
| --- | --- | --- |
| Từ 70% | No | Ở yên trong vùng quen |
| 45–70% | Đói | Mỗi mùa 25% khả năng đi theo [vết](../vet-nuoc/design.md) ra ngoài vùng quen |
| Dưới 45% | Đói lả | 60% khả năng, và dám đánh cả đàn mạnh hơn nó |

## Săn bao nhiêu là vừa

Kết quả sau khi giữ một mức săn trong 60 mùa:

| Mỗi mùa săn | Mồi còn | Bầy còn | Mỗi mùa được | Kẻ săn |
| --- | --- | --- | --- | --- |
| 5% số mồi | 86% | 94% | 12 con | No |
| 10% | 73% | 86% | 21 con | No |
| 15% | 61% | 76% | 26 con | Đói |
| 20% | 51% | 65% | 29 con | Đói |
| 25% | 42% | 53% | 30 con | Đói lả |
| 30% | 33% | 39% | 28 con | Đói lả |
| 40% | 14% | 31% | 16 con | Đói lả |

Săn quá một phần tư thì càng săn càng được ít. Mỗi vùng nuôi nổi khoảng 20 con đi săn mà vẫn yên. Muốn nuôi quân đông hơn thì phải mở vùng mới hoặc luân phiên, chứ không phải săn mạnh tay hơn.

## Khi mất một tầng

| Chuyện xảy ra | Sau đó |
| --- | --- |
| Diệt hết kẻ săn đơn độc | Sau 8 mùa bầy đông hơn 36%, mồi tụt còn 81%. Kẻ săn trở lại sau khoảng 48 mùa |
| Diệt rồi canh không cho trở lại | Bầy luôn đông hơn 35%, mồi chỉ còn 72% |
| Diệt nửa bầy | Mồi tăng 26% trong 8 mùa, rồi 24 mùa sau mọi thứ về như cũ |
| Vét 60% mồi trong 3 mùa | Bầy chết đói một nửa. Mồi hồi lại sau 12 mùa |
| Bãi tảo chỉ còn một nửa | Mồi còn khoảng 60%, không tự hồi cho tới khi bãi hồi |

Không loài nào biến mất hẳn, vì luôn có vài con lạc sang từ vùng bên.

## Người chơi thấy gì

- Mỗi vùng có ba biểu tượng: mồi, bầy, kẻ săn. Mỗi cái một màu: no, đói, đói lả.
- Báo cáo đầu mùa nói bằng lời: "Bầy Mút gầy đi. Chúng bơi gần tổ hơn mùa trước."
- Trước khi cho quân đi săn, thanh kéo hiện vạch "vùng này chịu được tới đây".

## Dùng nó làm vũ khí

- Vét mồi ở vùng của địch rồi rút, kẻ săn đói sẽ đánh tổ họ trước.
- Nuôi bầy đông lên để kẻ săn đơn độc no mãi, đổi lại ít mồi cho mình.
- San Hô dựng rạn thì mồi trong ô đó tăng, thành bãi săn riêng.

## Làm lúc nào

Bản chơi thử chưa có lưới: số loài hoang đứng yên, mỗi kẻ săn cứ ba mùa đói một mùa. Lưới thật vào ở Chặng 8. Lúc đó chỉ thay con số "đói hay no", không phải viết lại phần kẻ săn đi theo vết.

## Vì sao không để loài hoang tự tiến hóa

Thrive đi theo hướng đó và phần tự tiến hóa rất khó cân. Đếm số con thì rẻ hơn nhiều mà vẫn ra được chuyện: bầy đói, vùng cạn, kẻ săn quay lại. Nếu sau này muốn, có thể cho loài hoang đổi một cơ quan mỗi vòng chơi.

## Lấy ý từ đâu

- Rain World: hệ sinh thái chạy cả khi người chơi không nhìn.
- RimWorld: mô phỏng chỉ cần đủ phức tạp để người chơi nhìn ra được vì sao.

## History

- 2026-12-24: trang mới, chưa có code. Số chạy bằng mô hình ba tầng, 200 mùa cho ổn định rồi mới thử.
