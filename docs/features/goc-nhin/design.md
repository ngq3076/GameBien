# Góc nhìn

**Status:** changed — code pending · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

> **Chỗ nào ghi 5.2 là đang chờ người thiết kế duyệt, chưa có code.** Cách lia và luật "góc nhìn là của người chơi" không đổi.

Người thiết kế góp ý khi chơi bản 4.6: góc nhìn cứ giật và đi không theo ý, muốn lia được như bản đồ của Liên Minh Huyền Thoại.

## Luật

**Góc nhìn là của người chơi.** Không ai dời máy thì máy đứng yên hẳn. Game chỉ được mượn máy trong ba lúc, mượn xong trả về đúng khung cũ:

1. **Cảnh truyện:** mở đầu, đàn về tổ, Kẻ Nuốt lướt qua. Từ 5.2 nó không lướt qua nữa, chỉ có một cảnh nó nằm chắn Cửa Vực.
2. **Chuyện lớn xảy ra với một nhóm mà người chơi không thấy:** bị cắn, mọc thân, lên phái, gây lại nhóm. Đã thấy thì máy đứng yên.
3. **Chặng một**, khi cả đàn chỉ là một nhóm: máy đi theo nhóm đó. Người chơi tự lia thì thôi theo tới mùa sau.

Người chơi chạm vào góc nhìn lúc game đang mượn (trừ cảnh truyện) thì game buông ngay và không đòi lại trong mùa đó.

## Khung của một chuyến nuôi (5.2)

- Mở chuyến thì máy đặt **một khung vừa đủ thấy Tổ, mọi ô có mồi và chỗ Bầy Mút ngủ**, rồi đứng yên tới hết chuyến. Nhìn một cái là thấy hết chuyện của chuyến đó, không phải lia đi tìm.
- Người chơi lia và phóng đi đâu cũng được, máy không giật lại. Bấm F là về khung này.
- Khung ghi trong file của từng chuyến. Đã dựng thử bằng hình của bản 5.1 trên màn 1280 × 720, đặt cả bảng việc, khung lời dẫn và nút lên, thì ba khung này thấy đủ mọi thứ cần thấy và không con mồi nào bị che:

| Chuyến | Giữa khung | Độ phóng |
| --- | --- | --- |
| 1 | 2785, 1160 | 0,55 |
| 2 | 2600, 690 | 0,55 |
| 3 | 2155, 950 | 0,43 |

- Màn hình to nhỏ khác nhau thì tính lại theo ba điểm đó, miễn là vẫn thấy đủ.
- Phao luôn chỉ về Kẻ Nuốt ở Cửa Vực, để lúc nào cũng nhớ mình nuôi để làm gì.
- Phím 1 2 3, bấm tên nhóm và mục Tự lia tới nhóm kế tiếp chỉ hiện khi có từ hai nhóm trên bàn, tức là từ Vùng 2.

## Cách lia

| Làm | Thì |
|---|---|
| Đẩy chuột ra mép màn hình | Lia về phía đó. Càng sát mép càng nhanh, nhanh nhất 1.250 điểm màn hình mỗi giây |
| Phím mũi tên hoặc W A S D | Lia, cùng tốc độ |
| Giữ chuột rồi kéo, nút nào cũng được. Chạm thì kéo một ngón | Kéo cả bản đồ, chỗ đang giữ nằm yên dưới ngón tay. Thả lúc đang kéo nhanh thì trôi thêm một chút |
| Lăn chuột, hoặc chụm hai ngón | Phóng to, thu nhỏ quanh con trỏ |
| Bấm hoặc rê trên bản đồ nhỏ | Tới chỗ đó |
| Bấm vào phao ở mép màn hình | Tới nhóm, tổ hoặc chỗ đang được chỉ |
| Phím 1 2 3, hoặc bấm tên nhóm | Chọn nhóm. Nhóm nằm ngoài màn hình, hoặc bấm thêm lần nữa, thì máy tới |
| F | Về nhóm đang chọn. Trong chuyến nuôi (5.2) thì về khung của chuyến |
| Tab, nút Toàn cảnh | Lùi ra hết cỡ, bấm lại thì về khung cũ |

Liên Minh dùng phím cách để về tướng. Ở đây phím cách đã dùng để qua một mùa nên dùng F.

Trong phần tạm dừng có hai lựa chọn: **Đẩy mép để lia** (mặc định bật) và **Tự lia tới nhóm kế tiếp** (mặc định tắt, dành cho ai thích máy đi theo như bản cũ).

## Mượt là sao

- Lia có gia tốc: lên hết tốc độ trong chừng 0,2 giây, dừng trong chừng 0,15 giây. Không lúc nào vận tốc nhảy bậc.
- Kéo thì không có độ trễ. Chỗ đang giữ phải dính vào con trỏ.
- Máy tự đi (tới nhóm, trả khung) thì vào chậm, ra chậm. Bản cũ bật đi ngay ở tốc độ cao nhất, mắt thấy như bị giật.
- Biển, chữ trên biển và phao dùng cùng một vị trí máy trong cùng một hình. Bản cũ chữ đi sau biển một hình.
- Đang lia thì không tính lại phần xem trước ở ô nằm dưới chuột, để dành sức cho hình.
- Tua nhanh mùa thì chỉ cảnh diễn nhanh lên, tay lia vẫn như thường.

## Khỏi lạc

- **Bản đồ nhỏ** ở góc dưới bên trái: các ô, đàn của mình, Bầy Mút, tổ, Kẻ Nuốt (5.2), và khung đang nhìn.
- **Phao** ở mép màn hình cho mỗi thứ quan trọng nằm ngoài khung: nhóm của mình, tổ, chỗ lời dẫn đang nói tới.
- Lùi ra xa hoặc lia khỏi nhóm đang chọn thì mọi ô đều hiện tên.
- Không lia ra ngoài bản đồ được, kể cả màn hình siêu rộng.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md). Dùng ở `main.tscn` và `second_run.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Chuột rời cửa sổ lúc đang đẩy mép | Dừng lia, không trôi mãi |
| Vào màn mà chưa nhúc nhích chuột | Đứng yên. Chưa biết chuột ở đâu thì không coi là đang đẩy mép |
| Rê tới nút nằm sát mép | Trên nút thì không lia |
| Tay run, chuột nhích vài điểm lúc bấm | Dưới 9 điểm vẫn là bấm |
| Kéo bản đồ rồi thả đúng trên một ô | Không tính là bấm, không đặt nhầm lệnh |
| Mở menu hoặc chuyển cửa sổ lúc đang kéo | Buông tay, quay lại không bị dính |
| Lia trong lúc mùa đang diễn | Được, mùa vẫn diễn tiếp, máy không bị giật về |
| Máy khựng một hình thật lâu | Hình đó chỉ được đi như 0,05 giây, không nhảy xa |
| Đổi cỡ cửa sổ, màn siêu rộng | Khung nhìn tự co lại cho vừa bản đồ |
| Lăn chuột liên tục bằng bàn rê | Mỗi nhịp ngắn chỉ tính một phần, không vọt tới hết cỡ |
| Chơi bằng cách chạm | Kéo một ngón để lia, chụm hai ngón để phóng, chạm một lần vẫn là xem trước |

## Kiểm bằng gì

- `game/tests/test_helm.gd`: từng cách lia, gia tốc, giới hạn, tay run.
- `game/tests/watch.gd` soi ở mọi chỗ, kể cả lúc bấm bừa: máy tự đi khi không ai đụng, máy ra ngoài bản đồ, và vận tốc nhảy bậc.

## Chưa biết

- Tốc độ 1.250 có hợp tay người thiết kế không.
- Khung của chuyến 3 có rộng quá không (5.2).
- Trên điện thoại thật.

## History

- 2026-12-25: mỗi chuyến nuôi có một khung đứng yên. Bản 5.2, chờ duyệt.
- 2026-12-25: trang mới (Bản 4.7).
