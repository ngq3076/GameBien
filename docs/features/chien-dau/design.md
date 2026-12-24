# Chiến đấu

**Status:** in progress · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Quân tự đánh theo từng nhịp. Người chơi xếp đội hình trước trận, rồi ra một lệnh mỗi nhịp. Trận ngang sức thường chỉ dài khoảng 3 nhịp, nên mỗi lệnh đều nặng. Phái nào đánh kiểu gì, khắc ai, hợp lúc nào thì xem [Phái hệ](../phai-he/design.md).

## Bản đầu

- Trận ở màn riêng, xếp ba hàng như bên dưới. Trong Bản 3 chỉ có một trận: Kẻ Nuốt.
- Kẻ địch **báo đòn trước một nhịp** bằng dáng, bằng tiếng và bằng hàng sắp trúng. Đổi lệnh đúng nhịp thì đòn trượt hoặc nhẹ hẳn.
- Thắng nhờ hai thứ: đọc đòn rồi đổi lệnh đúng lúc, và mang đúng phái, xếp đúng hàng. Đông hơn chỉ giúp được một phần.

### Đội hình lấy từ đâu

- Về tổ ở lượt hai thì Kẻ Nuốt ngoi lên, ba nhóm thành ba hàng: nhóm 1 đứng trước, nhóm 3 đứng sau. Tên đầu đàn và phái đi theo nhóm.
- Nhóm nào thiếu thì tổ đẻ bù cho đủ 4 con, nhóm nào đông thì giữ được tới 5. Như vậy về ít quân vẫn đánh được, về đông thì đỡ hơn.
- Trước trận vẫn đổi phái được, để không ai kẹt với đội quá chậm.
- Đánh thử từ màn đầu thì dùng đội mẫu.

### Kẻ Nuốt

Mỗi hàng bốn con, vì Cửa Vực hẹp, đông hơn cũng không chen vào được. Trước mỗi nhịp nó vào dáng của đòn sắp ra và giữ nguyên dáng cho tới khi người chơi ra lệnh. Mỗi đòn có đúng một lệnh khắc:

| Đòn | Dáng báo trước | Trúng hàng | Lệnh khắc | Đáp sai thì |
| --- | --- | --- | --- | --- |
| Nuốt | Há miệng, nước bị hút vào | Trước | Dồn | Mất thêm 3 con vào bụng nó |
| Quét đuôi | Đuôi vung lên trên | Cả ba | Giữ | Cả ba hàng cùng đau |
| Lao | Thu mình, nhìn về hàng sau | Sau | Vòng sườn | Hàng sau chịu trọn |

- Đáp đúng thì đòn chỉ còn 20% sức và đàn mình đánh mạnh thêm 25% trong nhịp đó.
- Ba đòn xáo lên rồi ra lần lượt, không đòn nào ra hai nhịp liền. Đánh tối đa 12 nhịp.
- Đội không có Mũi Lao thì chậm quá, không vòng sườn được, gặp cú lao chỉ còn cách Giữ.
- Hạ được nó thì những con bị nuốt thoát ra. Lúc thua, màn kết nói đòn nào lấy nhiều quân nhất và lúc đó nên bấm gì.

| Cách đánh, 300 trận | Rễ Xương, Mũi Lao, Rễ Xương | Ba hàng Rễ Xương |
| --- | --- | --- |
| Đọc đòn rồi đáp đúng | 100% | 81% |
| Đáp đúng 8 trên 10 nhịp | 91% | 51% |
| Bấm bừa | 12% | 7% |
| Chỉ bấm Dồn | 23% | 19% |

Số nằm ở `game/data/boss.json`. Trong trận này Kẻ Nuốt có 430 Máu, khác với con ở bảng quái, vì bảng đó tính cho máy tự đánh.

## Trước trận: đội hình ba hàng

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

## History

- 2026-12-24: đội hình lấy từ ba nhóm của lượt hai.
- 2026-12-24: người thiết kế muốn miệng Kẻ Nuốt chi tiết và rùng rợn hơn. Vẽ lại: bốn vòng răng móc lùi vào họng, môi thịt, râu cảm, nhớt, dưới đáy còn le lói đèn của những kẻ đã bị nuốt. Ngậm miệng răng vẫn chìa ra.
- 2026-12-24: luật vào game, khớp bản tính mẫu. Kẻ Nuốt có ba đòn báo trước, đánh được trên màn riêng.
- 2026-12-24: chạy lại mọi con số với chín phái, thêm thứ tự tính trong một nhịp.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
