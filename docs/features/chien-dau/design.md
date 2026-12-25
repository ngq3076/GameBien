# Chiến đấu

**Status:** in progress · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

Quân tự đánh theo từng nhịp. Người chơi xếp đội hình trước trận, rồi ra một lệnh mỗi nhịp. Trận ngang sức thường chỉ dài khoảng 3 nhịp, nên mỗi lệnh đều nặng. Phái nào đánh kiểu gì, khắc ai, hợp lúc nào thì xem [Phái hệ](../phai-he/design.md).

## Bản đầu

- Trận ở màn riêng. Hiện chỉ có một trận: Kẻ Nuốt.
- Kẻ địch **báo đòn bằng dáng**. Trận thật nó không đứng chờ: thấy dáng là phải chọn lệnh ngay (D-051).
- Thắng nhờ ba thứ: đọc đòn kịp, chọn đội hình hợp đối thủ, và nuôi đủ quân. Đông hơn chỉ giúp được một phần.

### Ai ra trận

- Đúng ba nhóm vừa về tổ ở [Nuôi đàn](../nuoi-dan/design.md): giữ tên, phái và số con. Không bù con nào.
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
- Màn chọn đội hình nói sẵn đối thủ hay ra đòn gì, từng đội hình đỡ gì giỏi, đỡ gì dở, và đội hình nào hợp.
- Trùm mới chỉ cần ghi mỗi đòn thuộc kiểu cắn, quét hay lao. Đội hình nào hợp thì máy tự tính ra.

Số ở `game/data/formations.json`, luật ở `game/systems/formations.gd`.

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
- Vòng sườn cần còn ít nhất một nhóm Mũi Lao. Mất hết thì gặp cú lao chỉ còn cách Giữ.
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
| Rời cửa sổ giữa trận | Tự tạm dừng, đồng hồ đứng lại |
| Đổi cỡ cửa sổ hoặc bật Chữ to khi đang dừng | Tên nhóm và lời báo vẫn đủ |
| Đóng game giữa trận | Mở lại đúng nhịp đang dở và đợi người chơi bấm mới chạy tiếp |
| Bấm Chơi lại từ đầu | Về màn đầu, từ đó chơi tiếp được trận đang dở |

## History

- 2026-12-25: Hàm Cát và Hoa Nọc ra trận, bốn đội được cân lại, Bản 5.1.
- 2026-12-24: năm đội hình, trận thật không chờ, buổi tập riêng, ra trận bằng đúng những con đã nuôi. Bỏ chuyện tổ đẻ bù và đổi phái trước trận. Máu 430 lên 800 vì đánh giỏi từng thắng sau 5 nhịp.
- 2026-12-24: đội hình lấy từ ba nhóm của lượt hai.
- 2026-12-24: người thiết kế muốn miệng Kẻ Nuốt chi tiết và rùng rợn hơn. Vẽ lại: bốn vòng răng móc lùi vào họng, môi thịt, râu cảm, nhớt, dưới đáy còn le lói đèn của những kẻ đã bị nuốt. Ngậm miệng răng vẫn chìa ra.
- 2026-12-24: luật vào game, khớp bản tính mẫu. Kẻ Nuốt có ba đòn báo trước, đánh được trên màn riêng.
- 2026-12-24: chạy lại mọi con số với chín phái, thêm thứ tự tính trong một nhịp.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
