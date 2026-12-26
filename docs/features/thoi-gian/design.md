# Mùa và điểm lệnh

**Status:** in progress · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

Game chạy theo lượt, mỗi lượt là một mùa. Khi tắt game, quần xã vẫn kiếm ăn chậm ở nhà.

## Bản đầu

- Một vòng khoảng 30 mùa, 60 tới 90 phút. Mỗi mùa 2 tới 3 phút, tính cả lúc ngồi nghĩ.
- Mỗi mùa mỗi nhóm đi **một nước**, rồi biển đi một nước. Không có bảng phân việc, không có điểm lệnh: số nhóm chính là số nước đi.
- Game luôn cho thấy trước mùa sau: máu trôi tới đâu, kẻ săn đi tới đâu, ai bị cắn.
- Trong Bản 1 mỗi cú bấm là một mùa, vì mới có một nhóm. Từ 5.2 thì cả Vùng 1 đều vậy.

## Ba nhóm trên một bàn cờ

> **Từ 5.2** Vùng 1 [nuôi từng nhóm một](../nuoi-dan/design.md), bấm một chỗ là đi và qua một mùa. Từ Vùng 2 thì cả đàn đi theo đoàn, nhiều nhất hai đoàn, xem [Cả đàn qua tầng](../ca-dan/design.md) (D-082). Cách ra lệnh riêng cho từng nhóm ở mục này để dành, chưa định dùng ở vùng nào. Luật vẫn tính được nhiều nhóm, còn màn đặt lệnh thì nằm ở [bản 5.1](https://github.com/ngq3076/GameBien/tree/68a3feef8ed494c831df161f3f65d0c8dce81664).

- Đặt nước đi cho từng nhóm trước, đổi bao nhiêu lần cũng được, bấm **Qua mùa** thì cả ba bơi cùng lúc. Nhóm không có lệnh thì ở yên.
- Chọn nhóm bằng cách bấm vào nhóm, bấm dòng của nó ở góc trên, hoặc phím 1, 2, 3. Nhóm đang chọn có vòng vàng, nhóm đã có lệnh thì dòng của nó dịu đi.
- Mỗi ô chỉ chứa một nhóm, trừ tổ. Hai nhóm đổi chỗ cho nhau thì được. Định vào ô nhóm khác đang đứng thì nhóm đó được chọn ngay để đi chỗ khác.
- Rê chuột vào ô nào thì thấy kết quả của cả ba nước, không chỉ nước đó. Dòng của nhóm nào sắp bị cắn thì đỏ lên.
- Nhóm hết con thì mất hẳn. Mất cả ba thì thua, chơi lại, hoặc dùng [Lý trí](../diem-thuoc-tinh/design.md) để lùi một mùa.
- Màn đầu có ba nhóm hai con ở Vũng Ấm, Khoảng Trời và Thềm Rêu. Máy đã tìm được cách về đủ sau 14 mùa mà không bị cắn. Nhóm nào còn lại một mình cũng vẫn có đường về, vì lâu lâu có cá bị thương trôi qua kéo bầy săn đi. Nhóm ở Vũng Ấm mà đi một mình thì mất 16 mùa.

Phần dưới là nhịp của bản lớn, nằm trong [Kho](../../kho.md) trừ bảng bốn mùa.

## Bốn mùa

| Mùa | Thức ăn | Sinh sản | Điểm riêng |
| --- | --- | --- | --- |
| Nở | 100% | 160% | Nhiều con non, quái hay rình ổ |
| Ấm | 130% | 100% | Mùa tích trữ |
| Dòng | 100% | 80% | Đoàn quân đi thêm 1 ô |
| Lạnh | 60% | 40% | Thiếu ăn, quần xã khác hay cướp kho |

Bốn mùa là một năm. Khoảng 22 mùa là một kỷ, xấp xỉ một đời của con bậc 2, nên mỗi thế hệ thường chỉ thấy một kỷ.

## Một lượt chơi là một mùa

Mỗi mùa nhắm khoảng 5 phút chơi. Con số này là mục tiêu của bản lớn, chưa đo.

| Bước | Người chơi làm gì | Chừng |
| --- | --- | --- |
| 1. Đọc nước | Xem báo cáo, [vết](../vet-nuoc/design.md) đang trôi về đâu, điềm, nhiệm vụ, vùng nào đang đói | 1 phút |
| 2. Nghe chuyện | Mùa nào có [chuyện](../chuyen-trong-dan/design.md) thì nghe vài con góp ý rồi chọn. Giao việc cho con có tên | 1 phút |
| 3. Phân việc | Kéo thanh số lượng: kiếm ăn, đào khoáng, ấp, gác, theo quân | 1 phút |
| 4. Ra lệnh | Dùng điểm lệnh và một việc nhỏ với vết | 1 phút |
| 5. Qua mùa | Nhìn vết trôi và kẻ săn đi. Đàn ăn, sinh, lớn lên. Có trận thì vào chỉ huy, có câu đố thì giải | 1–2 phút |

## Điểm lệnh

Mỗi mùa có 2 điểm lệnh, lên 3 khi linh trí đạt 50 và 4 khi đạt 80. Mỗi việc lớn tốn 1 điểm: đi săn, tiến hóa một nhóm, đánh chiếm, thám hiểm, xây, thương lượng, quy tụ đàn, đổi nếp sinh sản, dùng ngón riêng của phái, đổi mẫu thân, ban luật. Phân việc, giao việc cho con có tên và chỉ định người kế vị không tốn điểm.

Mỗi mùa còn có **1 việc nhỏ** dành cho vết: dắt, đánh dấu, dọa, gõ, hoặc đổ sang nhà khác. Từ việc thứ hai trong mùa thì tốn 1 điểm lệnh.

## Khi tắt game

- Cứ 30 phút ngoài đời là một mùa ngủ, tối đa 16 mùa ngủ mỗi lần.
- Mùa ngủ cho 50% Dưỡng và Khoáng, đàn sinh sản tới khi đầy chỗ ở.
- Không có Gene, vì Gene chỉ kiếm được khi tự tay đi săn. Nhờ vậy treo máy không thay được việc chơi.
- Không ai tấn công lúc ngủ, không con nào già đi, điềm báo chờ người chơi quay lại.

## Độ dài của bản lớn

- Một đời thủ lĩnh: khoảng 12 mùa ở bậc 1, hơn 25 mùa ở bậc 4.
- Giai đoạn 1 lần đầu: khoảng 100 mùa, 5 đời thủ lĩnh, từ 8 giờ trở lên với 5 phút mỗi mùa.
- Mỗi lần làm lại: 60–75 mùa. Từ vòng thứ hai, người chơi giao tổ cho con có tên coi và gộp được các mùa yên, nên nhắm 3 phút mỗi mùa, chừng 3 tới 4 giờ.
- Một lần ngồi chơi 30 phút là 6 mùa. Game tự lưu cuối mỗi mùa nên dừng lúc nào cũng được.

**Mùa yên** là mùa không có chuyện, không có điềm, không ai đánh ai. Từ vòng thứ hai có nút Để nước trôi, gộp tối đa 3 mùa yên liền nhau và dừng ngay khi có chuyện.

## Nhịp của một ván

![Số con và số chỗ ở qua một ván lần đầu, 96 mùa](mot-van-mau.png)

Đoạn phẳng ở cuối Hồi 2 thì ván nào cũng gặp, thường dài khoảng 10 mùa. Lúc đó đàn hết chỗ ở mà chưa đủ sức chiếm Rạn Mẹ, nên phải lên bậc thay vì đông thêm. Khi chơi thử cần xem đoạn này có chán không.

Hai dải dưới cùng là các hồi và năm đời thủ lĩnh.

Mùa nào hợp phái nào thì xem [Phái hệ](../phai-he/design.md).

## History

- 2026-12-25: Vùng 1 nuôi từng nhóm một, ba nhóm cùng lúc dời sang Vùng 2. Bản 5.2.
- 2026-12-24: ba nhóm trên một bàn cờ chạy được (`game/ui/second_run.gd`).
- 2026-12-24: bản đầu rút còn 60 tới 90 phút một vòng, mỗi nhóm một nước mỗi mùa (D-029, D-030).
- 2026-12-24: mỗi mùa từ 1,5 phút thành khoảng 5 phút, thêm việc nhỏ dành cho vết và mùa yên.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
