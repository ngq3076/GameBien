# Địa hình và nơi cư trú

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Địa hình quyết định đánh kiểu nào, nơi cư trú quyết định nuôi được bao nhiêu và mạnh ở điểm nào. Nóng, tối, sâu và thiếu khí nằm ở [Nước và bệnh](../nuoc-va-benh/design.md). Đề xuất chia ngăn bên trong tổ nằm ở [Ngăn tổ](../ngan-to/design.md).

## Chín địa hình

| Địa hình | Số con đánh cùng lúc | Hợp với | Kiếm được | Lưu ý |
| --- | --- | --- | --- | --- |
| Nước mở | 120 | Lướt | Dưỡng vừa, mồi di cư | Không có chỗ nấp |
| Rạn | 60 | Vòm | Dưỡng và Khoáng đều | Đông quần xã tranh nhau |
| Hang | 20 | Trườn, bên giữ đất | Nhiều Khoáng | Đông quân cũng ít lợi |
| Rừng tảo | 60 | Bên phục kích | Nhiều Dưỡng | Cả hai bên −10 Lý trí |
| Dòng chảy | 120 | Lướt, đi xuôi được thêm 2 ô | Ít | Đánh ngược dòng −12% sát thương |
| Đồng cát | 120 | Trườn, nhìn xa 3 ô | Xác chìm, Mảnh cổ | Kẻ rình nấp dưới cát |
| Vùng nhiệt | 60 | Loài Chịu nóng | Khoáng gấp đôi | Loài khác −30% Máu và Công, mất 5% quân mỗi mùa |
| Vùng tối | 60 | Quang, Âm, Chịu tối | Nhiều Gene | Loài khác −12 Lý trí |
| Vùng chết | 60 | Loài Chịu độc | Mảnh cổ, di tích | Như vùng nhiệt |

Quân chưa thích nghi mà xông vào vùng nhiệt hay vùng chết thì chỉ thắng 3% trận ngang quân. Đó là cách bản đồ chặn đường mà không cần tường vô hình.

## Chiếm một nơi cư trú

1. **Do thám** để thấy Sức của kẻ canh, địa hình và buff.
2. **Đánh** thắng kẻ canh.
3. **Giữ 1 mùa** với ít nhất 5 con. Trong mùa này chưa có buff và dễ bị đánh lại.
4. **Nhận** chỗ ở, buff và linh trí.

Buff có tác dụng cho cả quần xã và mất ngay khi mất nơi đó.

## Mười nơi cư trú của Giai đoạn 1

| Nơi | Vùng | Ai đang canh | Chỗ ở | Buff | Linh trí |
| --- | --- | --- | --- | --- | --- |
| Khe Đá | 1 | 10 đơn bào | +10 | Giáp +5% | 4, tính trong T1-5 |
| Miệng Phun Cũ | 1 | 8 con bậc 1 | +16 | Đào khoáng +40% | 3 |
| Rừng Tảo Già | 2 | 20 con bậc 1 | +30 | Dưỡng +25% | 3 |
| Tổ Vỏ Vàng | 2 | 14 con bậc 2 | +22 | Sinh sản +15% | 4 |
| Rạn Mẹ | 3 | 42 con bậc 2 | +40 | Sinh sản +25% | 3 |
| Hang Kìm Vây | 3 | 44 con bậc 2 | +28 | Công +8% | 4 |
| Vườn Tóc Rong | 3 | 40 con bậc 3 | +30 | Cứu 15% số con chết sau mỗi trận | 4 |
| Bụng Khổng Lồ | 4 | 72 con bậc 3 | +24 | Dưỡng +80% trong 16 mùa rồi hết | 3 |
| Thành Xương | 4 | 90 con bậc 3 | +36 | Giáp +10% | 4 |
| Vòm Cổ | 5 | 120 con bậc 3 | +64 | Thêm 1 điểm lệnh mỗi mùa | 3 |

Miệng Phun Cũ đã nguội nên ở được như một ô rạn. Ô miệng phun còn nóng nằm kề nó mới là vùng nhiệt.

Di tích đánh chiếm được cũng là nơi cư trú đặc biệt: không thêm chỗ ở nhưng cho buff lạ, xem [Văn minh và di tích](../van-minh/design.md).

## Nâng cấp

| Cấp | Giá | Chỗ ở | Sát thương nhận khi giữ đất | 40 con giữ hang trước 80 con |
| --- | --- | --- | --- | --- |
| 0 |  | Ban đầu | Như thường | Thắng 2% |
| 1 | 90 Khoáng | +25% | −10% | Thắng 7% |
| 2 | 180 Khoáng | +50% | −20% | Thắng 23% |
| 3 | 360 Khoáng | +75% | −35% | Thắng 66% |

Lần đầu chơi chỉ đủ Khoáng cho chưa tới một nửa số lần nâng cấp, nên người chơi phải chọn nơi nào đáng giữ tới cùng.

## Khi bị đánh

- Có quân gác thì thấy địch trước 1 mùa, đủ để gọi quân về.
- Không có quân gác thì nơi đó bị chiếm mà không cần đánh.
- Mất nơi cư trú thì mất chỗ ở, kén và một nửa kho tại đó. Con thừa chỗ bỏ đi sau 2 mùa nếu không giành lại được.

## History

- 2026-12-24: chạy lại cột giữ hang theo chỉ số của chín phái, ghi linh trí của từng nơi.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
