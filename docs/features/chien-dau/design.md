# Chiến đấu

**Status:** in progress · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

Quân tự đánh theo từng nhịp. Người chơi xếp đội hình trước trận, rồi ra một lệnh mỗi nhịp. Trận ngang sức thường chỉ dài khoảng 3 nhịp, nên mỗi lệnh đều nặng. Phái nào đánh kiểu gì, khắc ai, hợp lúc nào thì xem [Phái hệ](../phai-he/design.md).

## Bản đầu

- Trận ở màn riêng. Hiện chỉ có một trận: Kẻ Nuốt.
- Kẻ địch **báo đòn bằng dáng**. Trận thật nó không đứng chờ: thấy dáng là phải chọn lệnh ngay (D-051).
- Thắng nhờ ba thứ: đọc đòn kịp, chọn đội hình hợp đối thủ, và nuôi đủ quân. Đông hơn chỉ giúp được một phần.

### Ai ra trận

- Đúng ba nhóm vừa về tổ ở [Nuôi đàn](../nuoi-dan/design.md): giữ tên, phái và số con. Không bù con nào.
- **Từ 5.2 mỗi lệnh thuộc về một nhóm.** Nút ghi luôn tên nhóm sẽ làm: "Dồn, nhóm Dạt", "Giữ, nhóm Trôi", "Vòng sườn, nhóm Khách". Bấm nút nào thì nhóm đó xông lên trước.

| Lệnh | Nhóm nào làm | Đỡ đòn gì |
| --- | --- | --- |
| Dồn | Trườn (Rễ Xương hoặc Hàm Cát) | Nuốt |
| Giữ | Vòm (Mai Đá hoặc Hoa Nọc) | Quét đuôi |
| Vòng sườn | Lướt (Mũi Lao) | Lao |

- Cửa Vực hẹp, mỗi nhóm nhiều nhất **5 con** vào được sân. Con dư ở nhà, không bị mất.
- Mới vào thì Mai Đá đứng mũi, Mũi Lao thứ hai, Rễ Xương thứ ba. Bấm hai nhóm là đổi chỗ.

### Năm đội hình

Người thiết kế muốn đội hình có nhiều hình dạng tùy đối thủ, không chỉ ba hàng (D-053). Đội hình nói ba điều: ai đứng mũi, ai đứng cuối, và cả đàn chịu từng kiểu đòn nặng hay nhẹ. Số nhân vào đòn, nhỏ là đỡ tốt:

| Đội hình | Trông thế nào | Đòn cắn | Đòn quét | Đòn lao | Bị nuốt | Sức đánh | Hợp để |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Ba hàng | Ba nhóm nối đuôi | 0,95 | 0,95 | 0,95 | 3 con | 1, 1, 0,6 | Chưa biết đối thủ là ai |
| Mũi nhọn | Một nhóm trước, hai nhóm xòe sau | 1,5 | 1,1 | 1,1 | 3 con | **1,15**, 1, 1 | Đánh nhanh kẻ yếu |
| Vành trăng | Hai nhóm dang hai bên, một nhóm giữ đáy | **0,4** | 1,2 | 1,2 | **1 con** | 1, 1, 0,85 | Kẻ hay cắn, hay nuốt |
| Vòng tròn | Ba nhóm quây lại, không ai ở cuối | 1,4 | 1 | **0,45** | 4 con | 0,95 cả ba | Kẻ hay lao |
| Tản rộng | Ba nhóm đứng thật xa nhau | 1,3 | **0,35** | 1,2 | 3 con | 0,95, 0,9, 0,8 | Kẻ hay quét |

- Đòn vào nhóm đứng đầu mà hai nhóm cùng đứng đầu thì chia đôi. Đòn quét thì ai cũng trúng trọn.
- Màn chọn đội hình nói sẵn đối thủ hay ra đòn gì, từng đội hình đỡ gì giỏi, đỡ gì dở, và đội hình nào hợp. Từ 5.2 thì đội hình hợp nhất được chọn sẵn, với Kẻ Nuốt là Vành trăng. Người mới bấm một cái là vào trận, ai muốn thử thì đổi.
- Trùm mới chỉ cần ghi mỗi đòn thuộc kiểu cắn, quét hay lao. Đội hình nào hợp thì máy tự tính ra.

Số ở `game/data/formations.json`, luật ở `game/systems/formations.gd`.

### Đứng chỗ nào hứng đòn đó

> Đã duyệt (D-073), chưa vào game. Làm ở mốc 5.2.7. Ở bản 5.2.5 thì đáp đúng là thắng, xếp kiểu nào cũng vậy.

- **Mũi** hứng cú nuốt, hợp với Trườn. **Giữa** che cú quét, hợp với Vòm. **Đuôi** hứng cú lao, hợp với Lướt.
- **Đứng sai chỗ** thì nhóm đỡ đòn phải bơi tới, nên chỉ chặn được một phần. Phần đó tính bằng Tốc độ của nhóm và quãng bơi của đội hình.
- **Thiếu hẳn một nhóm** thì nhóm khác gượng đỡ, kém hơn nhiều: Lướt đỡ cú nuốt, Trườn đỡ cú quét, Vòm đỡ cú lao.
- Đội hình đổi quãng bơi và đổi ai hứng đòn nào: Vành trăng có hai sừng chia nhau cú nuốt, Vòng tròn thì ai cũng tới kịp nhưng ai cũng dính.
- Màn xếp quân ghi sẵn từng đòn ai đỡ, chặn được bao nhiêu phần trăm, và chỉ số của ba nhóm cạnh chỉ số Kẻ Nuốt.
- Có bài học xếp quân ba bước trước trận đầu: xem ba đòn, đổi chỗ, đọc lại phần trăm.

### Chờ chốt: chọn quân ra trận

> Người thiết kế chỉ ra lỗ hổng: không đánh Kẻ Nuốt mà nuôi lại cho đủ năm dạng thì sao. Đây là cách giải đang chờ chốt, chưa vào game.

- Tổ giữ tới **năm nhóm, mỗi dạng một nhóm**. Đủ ba nhóm rồi thì bảng đội cho nuôi thêm dạng còn lại của Trườn và của Vòm.
- Ra trận **nhiều nhất 3 nhóm, mỗi nhóm 4 tới 5 con**, tức nhiều nhất 15 con. Cửa Vực hẹp nên nuôi thêm không làm đội đông hơn, chỉ có thêm lựa chọn và quân thay.
- Góc trái màn xếp quân ghi "3/3 nhóm, 13/15 con" và từng dạng: ra trận mấy con, giữ tổ mấy con. Nhóm dưới 4 con thì mờ đi, ghi còn thiếu mấy.
- Bấm nhóm ở tổ rồi bấm nhóm ngoài sân là đổi. Được mang hai nhóm cùng thân, và phần trăm của ba đòn cho thấy ngay là đang thiếu gì.
- Chỉ con ra trận mới bị cắn. Kẻ ở tổ còn nguyên, trận sau ra thay được. Con dư của chính nhóm đó bù vào chỗ đã mất.
- Còn đủ ba nhóm 4 con thì đánh lại ngay, không bắt nuôi lại đúng nhóm vừa mất.

### Kẻ Nuốt

| Đòn | Kiểu | Dáng báo trước | Trúng ai | Lệnh khắc | Đáp sai thì |
| --- | --- | --- | --- | --- | --- |
| Nuốt, hay ra gấp đôi | Cắn | Há miệng, nước bị hút vào | Nhóm đứng đầu | Dồn | Mất thêm con vào bụng nó |
| Quét đuôi | Quét | Đuôi vung lên trên | Cả đàn | Giữ | Ai cũng đau |
| Lao | Lao | Thu mình, nhìn về nhóm cuối | Nhóm đứng cuối | Vòng sườn | Nhóm cuối chịu trọn |

- Cứ bốn nhịp thì hai lần nuốt, một lần quét, một lần lao, thứ tự xáo lên. Không đòn nào ra hai nhịp liền.
- **Đáp đúng:** đòn chỉ còn 20% sức, đàn đánh mạnh thêm 25%.
- **Đáp sai:** chịu trọn đòn, và đàn đánh hụt, chỉ còn 20% sức.
- **Không kịp ra lệnh:** chịu trọn đòn và không đánh được gì.
- **Mất nhóm nào thì mất lệnh của nhóm đó** (từ 5.2). Gặp đúng đòn ấy thì không còn lệnh nào đúng: bấm nút khác vẫn đánh trả được một chút, nhưng chịu trọn đòn. Bản 5.1 thì chỉ Vòng sườn cần còn Mũi Lao, mất thì Giữ thay.
- **Dốc sức** mỗi trận một lần, chỉ bấm được ngay sau khi vừa đáp đúng. Đòn đúng kế tiếp mạnh gấp rưỡi, đáp sai thì phí mất.
- Trận dài nhất 16 nhịp. Hạ được nó thì những con bị nuốt thoát ra.

### Nhịp trận thật

| Lúc | Bao lâu |
| --- | --- |
| Vào dáng, chưa bấm được | 0,75 giây |
| Được chọn lệnh | 3,2 giây. Khi nó còn dưới nửa Máu thì 2,2 giây |
| Diễn xong một nhịp, nghỉ | 1 giây |

- Trận thật không có nút Gợi ý và không chỉ nút. Chỉ gọi tên cái dáng đang thấy.
- Vạch xanh cạn dần, gần hết thì đỏ. Rời cửa sổ, hay mở lại ván đang dở, thì trận dừng cho tới khi người chơi bấm.
- Ai cần chậm hơn thì bật **Trận đánh thong thả** ở phần tạm dừng: thời gian chọn dài gấp 1,8.

### Buổi tập

Mở từ màn đầu bất cứ lúc nào, không cần hạ trùm hay nuôi đàn trước. Đội mượn mỗi nhóm 4 con. Kẻ Nuốt đứng chờ, lời dẫn chỉ rõ nên bấm gì, có Gợi ý. Sau mỗi nhịp hai bên đầy lại nên không ai thắng thua. Đáp đúng mỗi đòn 2 lần là xong. Không để lại gì cho ván thật.

**Buổi tập ngắn sau mỗi chuyến nuôi (từ 5.2).** Nhóm nào vừa về tổ thì được thử ngay với đúng đòn nó đỡ:

| Sau chuyến | Nó ra đòn theo thứ tự | Người chơi dùng |
| --- | --- | --- |
| 1, có nhóm Trườn | Nuốt, nuốt | Dồn |
| 2, thêm nhóm Vòm | Quét, nuốt, quét | Giữ, Dồn |
| 3, thêm nhóm Lướt | Lao, quét, lao, nuốt | Cả ba |

- Ra sân là đúng những nhóm đã nuôi. Nhóm chưa nuôi thì chỗ đó để trống, nút của nó chưa hiện.
- Đòn mới ra hai lần. Lần đầu nó đứng chờ và lời dẫn chỉ đúng nút. Lần hai có vạch thời gian như trận thật, bấm sai hay hết giờ thì nó làm lại đòn đó.
- Chừng nửa phút, bỏ qua được, và từ bảng đội thì tập lại lúc nào cũng được. Không cho gì, không lấy gì.
- Nhờ vậy tới trận thật thì đòn nào cũng đã gặp, nút nào cũng đã bấm. Thứ mới duy nhất là đội hình.
- Lúc viết code: luật "không đòn nào ra hai nhịp liền" phải chừa buổi tập sau chuyến 1, vì ở đó chỉ có cú nuốt.

### Dễ hay khó

Mỗi ô là phần trăm thắng trong 300 trận, cả ba phái, mỗi nhóm 4 con. Số trong ngoặc là khi mỗi nhóm 5 con:

| Đội hình | Đáp đúng hết | Đúng 8 trên 10 | Đúng 7 trên 10 | Bấm bừa | Chỉ bấm Dồn |
| --- | --- | --- | --- | --- | --- |
| Vành trăng | 100 (100) | 84 (98) | 61 (86) | 4 (15) | 1 (19) |
| Mũi nhọn | 100 (100) | 68 (93) | 39 (69) | 0 (8) | 1 (20) |
| Tản rộng | 100 (100) | 64 (87) | 38 (62) | 2 (5) | 3 (37) |
| Ba hàng | 100 (100) | 63 (86) | 35 (63) | 1 (4) | 1 (26) |
| Vòng tròn | 100 (100) | 52 (77) | 29 (52) | 2 (3) | 3 (40) |

Đánh giỏi thì xong sau 7 tới 10 nhịp, khoảng một phút. Không bấm gì thì thua sau 4 tới 10 nhịp.

Từ Bản 5.1 có bốn đội khác nhau có thể ra trận. Cùng đội hình Vành trăng, mỗi nhóm 4 con, 150 trận mỗi ô. Cột "7 trên 10" dễ hơn bảng trên, vì ba lần còn lại là bấm bừa nên vẫn có lúc trúng:

| Đội, ngoài Mũi Lao | Đáp đúng hết | Đúng 7 trên 10 | Bấm bừa | Bấm mãi một lệnh |
| --- | --- | --- | --- | --- |
| Rễ Xương, Mai Đá | 100 | 79 | 3 | 0 |
| Rễ Xương, Hoa Nọc | 100 | 92 | 9 | 1 |
| Hàm Cát, Mai Đá | 100 | 80 | 6 | 0 |
| Hàm Cát, Hoa Nọc | 100 | 83 | 7 | 0 |

**Luật mất nhóm mất lệnh (5.2) có làm trận khó hẳn lên không:** không. Đánh thử 300 trận mỗi ô, đúng 7 trên 10 lần, mỗi nhóm 4 con:

| Đội, ngoài Mũi Lao | Vành trăng, luật cũ | Vành trăng, luật mới | Ba hàng, luật cũ | Ba hàng, luật mới |
| --- | --- | --- | --- | --- |
| Rễ Xương, Mai Đá | 82 | 82 | 68 | 68 |
| Rễ Xương, Hoa Nọc | 91 | 94 | 71 | 72 |
| Hàm Cát, Mai Đá | 80 | 78 | 60 | 54 |
| Hàm Cát, Hoa Nọc | 85 | 83 | 63 | 56 |

Đáp đúng hết thì đội nào cũng vẫn thắng cả 300 trận. Chỉ 1 tới 4% số nhịp là gặp đòn mà nhóm đỡ nó đã hết con. Luật mới làm câu "mỗi đòn cần một nhóm" thành thật, chứ không làm trận khó thêm.

Rễ Xương đi với Hoa Nọc dễ hơn một chút, vì một bên hồi Máu còn một bên rút Máu nó dần. `test_all_four_teams_are_fair` giữ cho bốn đội không lệch nhau quá 25 điểm.

Hai phái mới trong trận này:

- **Hàm Cát** đánh mạnh gấp 1,35 ở nhịp cả đàn đáp đúng. Đáp sai thì như thường.
- **Hoa Nọc** để lại nọc ngấm dần, nhưng chỉ bằng 0,35 sức nọc của trận thường, và chỉ ngấm đủ khi đáp đúng. Để nguyên thì đội có Hoa Nọc đứng Giữ mãi cũng thắng.

Lúc xếp đội, dưới tên mỗi nhóm có một dòng nói phái đó giỏi gì.

Số nằm ở `game/data/boss.json`. Trong trận này Kẻ Nuốt có 800 Máu và đàn hoảng chậm hơn trận thường (200 thay vì 290), khác với bảng quái, vì bảng đó tính cho máy tự đánh.

## Trước trận: đội hình ba hàng

Luật gốc cho trận thường giữa hai đàn, dùng từ Bản 5. Trận trùm dùng năm đội hình ở trên.

- **Hàng trước** nhận hết đòn cho tới khi vỡ.
- **Hàng giữa** đánh đủ sát thương.
- **Hàng sau** chỉ đánh được 60%, trừ loài có giác quan Âm và phái Hoa Nọc. Rêu đứng đây để hồi Máu.

Cùng ba phái đó, xếp đúng hay sai chỗ là hai trận khác hẳn nhau. Mỗi dòng là 40 con bậc 3 gặp 250 đội ngẫu nhiên:

| Trước | Giữa | Sau | Tỉ lệ thắng |
| --- | --- | --- | --- |
| Mai Đá | Mũi Lao | Vây Lụa | 80% |
| Mũi Lao | Mai Đá | Vây Lụa | 36% |
| Mũi Lao | Vây Lụa | Mai Đá | 31% |
| San Hô | Mũi Lao | Hoa Nọc | 66% |
| Hoa Nọc | Mũi Lao | San Hô | 39% |

Thủ lĩnh theo quân thì cả đội được hào quang, nhưng nếu thua trận có 10% khả năng thủ lĩnh chết tại chỗ.

## Trong trận: đọc dòng nước

Đầu mỗi nhịp, bụi và rong trôi cho thấy dòng nước sắp thuận, đứng hay ngược. Nước thuận tăng 18% sát thương của mình và giảm chừng đó của địch, nước ngược thì ngược lại.

| Lệnh | Nước thuận | Nước đứng | Nước ngược |
| --- | --- | --- | --- |
| Dồn | Gây +25% | Gây +12%, nhận +12% | Nhận +30% |
| Giữ | Gây −30%, nhận −10% | Gây −20%, nhận −20% | Gây −15%, nhận −40% |

- **Vòng sườn:** đánh thẳng hàng cuối của địch, sát thương +30%. Cần Tốc cao hơn địch, dùng xong nghỉ 2 nhịp. Đội có Anh Vũ thì không bị vòng sườn.
- **Kỹ năng thủ lĩnh:** một lần mỗi trận, nhịp đó sát thương +50%.
- **Rút:** bỏ trận để giữ quân. Chậm hơn địch thì bị truy đuổi, mất thêm 12%. Đội có Anh Vũ thì không bị đuổi.

Mỗi nhịp chỉ ra một lệnh. Người chơi tự chỉ huy thì quân chỉ vòng sườn khi được bảo. Bảng dưới là khi quân vẫn tự vòng sườn mỗi lúc đủ nhanh.

| Cách chỉ huy trong trận ngang sức | Tỉ lệ thắng |
| --- | --- |
| Đọc đúng dòng nước | 72% |
| Dùng đúng kỹ năng thủ lĩnh một lần | 64% |
| Không ra lệnh gì | 50% |
| Đọc sai dòng nước | 30% |

Chỉ huy giỏi bù được khoảng 10% quân số: 36 con đọc đúng dòng nước đánh ngang 40 con. Không bù được khi địch đông gấp đôi, vì người chơi phải thắng từ khâu nuôi đàn trước.

## Khí thế

Mỗi bên có 100 Khí thế. Mất quân thì Khí thế tụt, tụt chậm hơn nếu Lý trí cao hoặc đang giữ đất nhà. Về 0 là tháo chạy, nên bên thua trung bình vẫn còn hơn 40% quân.

## Quân số quyết định tới đâu

| Quân mình so với địch cùng phái | Thắng | Mình mất | Địch mất |
| --- | --- | --- | --- |
| 50% | 0% | 68% | 12% |
| 80% | 12% | 55% | 29% |
| 100% | 50% | 44% | 44% |
| 125% | 88% | 29% | 56% |
| 150% | 98% | 20% | 61% |
| 200% | 100% | 15% | 63% |

Mỗi dòng là trung bình của chín phái ở bậc 2, máy tự đánh, không ra lệnh.

## Thứ tự tính trong một nhịp

1. Tung dòng nước, nhận lệnh của hai bên.
2. Chọn hàng bị đánh: hàng trước, hoặc hàng cuối nếu vòng sườn.
3. Tính sát thương của cả hai bên cùng lúc. Hàm Cát ở nhịp 1 thì tính riêng vào hàng giữa.
4. Cộng nọc, phản đòn, bào Giáp.
5. Trừ Máu. Hàng vỡ thì phần dư dồn sang hàng kế.
6. Rêu đứng sau hồi cho hàng trước. Rễ Xương hút xác, San Hô liền thân, Tim Phụ dựng quân dậy.
7. Trừ Khí thế. Về 0 thì hết trận.

Luật chạy trong game nằm ở `game/systems/battle.gd`, số ở `game/data/battle.json`, `lineages.json` và `beasts.json`. `tools/tran_dau.py` là bản tính mẫu để thử số mới. Game đánh lại 1.000 trận của bản mẫu và phải ra đúng từng trận.

## Sau trận

- **Thu phục:** 22% số địch theo về nếu còn chỗ ở. Chúng giữ nguyên loài, nên đây là cách nhanh nhất để có loài lạ.
- **Gene** = số địch × (1 + bậc của chúng).
- **Khoáng** = số địch × 1,2.
- **Thua khi đang giữ nhà** thì mất nơi cư trú, số kén và một nửa kho ở đó.

## Tự động

Trận xanh tự giải và chỉ báo kết quả. Trận vàng có nút tự đánh, máy sẽ chơi như người không ra lệnh.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn `battle.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn một lệnh | Lệnh đầu được tính, tới nhịp sau mới nhận lệnh mới |
| Bấm lệnh lúc Kẻ Nuốt còn đang vào dáng | Không tính, vì chưa thấy hết dấu hiệu |
| Bấm lệnh của nhóm đã hết con (5.2) | Không tính, nút ghi "Mất nhóm Dạt rồi". Vạch thời gian vẫn chạy, vẫn bấm được nút khác |
| Bỏ ngang buổi tập ngắn (5.2) | Về bảng đội. Nhóm vừa nuôi vẫn được tính là xong |
| Đóng game giữa buổi tập ngắn (5.2) | Mở lại ở đầu buổi tập đó, bỏ qua được |
| Rời cửa sổ giữa trận | Tự tạm dừng, đồng hồ đứng lại |
| Đổi cỡ cửa sổ hoặc bật Chữ to khi đang dừng | Tên nhóm và lời báo vẫn đủ |
| Đóng game giữa trận | Mở lại đúng nhịp đang dở và đợi người chơi bấm mới chạy tiếp |
| Bấm Chơi lại từ đầu | Về màn đầu, từ đó chơi tiếp được trận đang dở |

## History

- 2026-12-26: chỗ đứng quyết định đỡ được bao nhiêu (D-073), đã duyệt, chưa vào game. Chọn quân ra trận và Kẻ Nuốt mạnh hơn chờ chốt.
- 2026-12-25: mỗi lệnh thuộc về một nhóm, đội hình hợp nhất chọn sẵn, buổi tập ngắn sau mỗi chuyến nuôi. Bản 5.2.
- 2026-12-25: Hàm Cát và Hoa Nọc ra trận, bốn đội được cân lại, Bản 5.1.
- 2026-12-24: năm đội hình, trận thật không chờ, buổi tập riêng, ra trận bằng đúng những con đã nuôi. Bỏ chuyện tổ đẻ bù và đổi phái trước trận. Máu 430 lên 800 vì đánh giỏi từng thắng sau 5 nhịp.
- 2026-12-24: đội hình lấy từ ba nhóm của lượt hai.
- 2026-12-24: người thiết kế muốn miệng Kẻ Nuốt chi tiết và rùng rợn hơn. Vẽ lại: bốn vòng răng móc lùi vào họng, môi thịt, râu cảm, nhớt, dưới đáy còn le lói đèn của những kẻ đã bị nuốt. Ngậm miệng răng vẫn chìa ra.
- 2026-12-24: luật vào game, khớp bản tính mẫu. Kẻ Nuốt có ba đòn báo trước, đánh được trên màn riêng.
- 2026-12-24: chạy lại mọi con số với chín phái, thêm thứ tự tính trong một nhịp.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
