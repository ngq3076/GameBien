# Chiến đấu

**Status:** designed · **Updated:** 2026-12-23 · [GDD](../../GDD.md)

Quân tự đánh theo từng nhịp. Người chơi xếp đội hình trước trận, rồi ra một lệnh mỗi nhịp. Trận ngang sức thường chỉ dài 3–4 nhịp, nên mỗi lệnh đều nặng.

## Trước trận: đội hình ba hàng

- **Hàng trước** nhận hết đòn cho tới khi vỡ.
- **Hàng giữa** đánh đủ sát thương.
- **Hàng sau** chỉ đánh được 60%, trừ loài có giác quan Âm. Rêu đứng đây để hồi Máu.

| Đội hình 40 con, đấu 40 Nanh cùng bậc | Tỉ lệ thắng |
| --- | --- |
| Càng trước, Nanh sau | 78% |
| Càng trước, Nanh giữa, Rêu sau | 74% |
| Toàn Nanh | 50% |
| Rêu trước, Càng sau | 30% |

Thủ lĩnh theo quân thì cả đội được hào quang, nhưng nếu thua trận có 10% khả năng thủ lĩnh chết tại chỗ.

## Trong trận: đọc dòng nước

Đầu mỗi nhịp, bụi và rong trôi cho thấy dòng nước sắp thuận, đứng hay ngược. Nước thuận tăng 18% sát thương của mình và giảm chừng đó của địch, nước ngược thì ngược lại.

| Lệnh | Nước thuận | Nước đứng | Nước ngược |
| --- | --- | --- | --- |
| Dồn | Gây +25% | Gây +12%, nhận +12% | Nhận +30% |
| Giữ | Gây −30%, nhận −10% | Gây −20%, nhận −20% | Gây −15%, nhận −40% |

- **Vòng sườn:** đánh thẳng hàng cuối của địch, sát thương +30%. Cần Tốc cao hơn địch, dùng xong nghỉ 2 nhịp.
- **Kỹ năng thủ lĩnh:** một lần mỗi trận, nhịp đó sát thương +50%.
- **Rút:** bỏ trận để giữ quân. Chậm hơn địch thì bị truy đuổi, mất thêm 12%.

| Cách chỉ huy trong trận ngang sức | Tỉ lệ thắng |
| --- | --- |
| Đọc đúng dòng nước | 72% |
| Dùng đúng kỹ năng thủ lĩnh một lần | 64% |
| Không ra lệnh gì | 50% |
| Đọc sai dòng nước | 30% |

Chỉ huy giỏi bù được khoảng 10% quân số: 36 con đọc đúng dòng nước đánh ngang 40 con. Không bù được khi địch đông gấp đôi, vì người chơi phải thắng từ khâu nuôi đàn trước.

## Khí thế

Mỗi bên có 100 Khí thế. Mất quân thì Khí thế tụt, tụt chậm hơn nếu Lý trí cao hoặc đang giữ đất nhà. Về 0 là tháo chạy, nên bên thua trung bình vẫn còn khoảng 40% quân.

## Quân số quyết định tới đâu

| Quân mình so với địch cùng loài | Thắng | Mình mất | Địch mất |
| --- | --- | --- | --- |
| 50% | 0% | 72% | 13% |
| 80% | 11% | 58% | 30% |
| 100% | 48% | 48% | 48% |
| 125% | 89% | 32% | 60% |
| 150% | 99% | 22% | 65% |
| 200% | 100% | 14% | 71% |

Mỗi dòng là 1.500 trận máy tự đánh, không ra lệnh.

## Sau trận

- **Thu phục:** 22% số địch theo về nếu còn chỗ ở. Chúng giữ nguyên loài, nên đây là cách nhanh nhất để có loài lạ.
- **Gene** = số địch × (1 + bậc của chúng).
- **Khoáng** = số địch × 1,2.
- **Thua khi đang giữ nhà** thì mất nơi cư trú, số kén và một nửa kho ở đó.

## Tự động

Trận xanh tự giải và chỉ báo kết quả. Trận vàng có nút tự đánh, máy sẽ chơi như người không ra lệnh.

## History

- 2026-12-23: chép từ bản thiết kế, chưa có code.
