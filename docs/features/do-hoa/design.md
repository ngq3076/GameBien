# Mức đồ họa

**Status:** implemented · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

Người thiết kế dặn: máy đời cũ cũng phải chơi được mà không lỗi hình, máy mạnh thì được đẹp hơn, và **map nào làm sau này cũng phải thiết kế đủ mọi mức** (D-079).

## Luật cho mọi map và mọi hiệu ứng mới

1. **Mức nào cũng chơi được như nhau.** Ở mức Rất nhẹ vẫn phải nhìn ra: loại đất, viền ô tới được, hướng nước chảy, chiều xoáy, máu, mồi, quái, sóng dự báo. Mức thấp chỉ bớt phần đẹp, không bớt thứ để tính đường.
2. **Vẽ mức Cao trước, rồi mức thấp, rồi Rất cao.** Đưa duyệt (D-062) thì chụp đủ Rất cao, Cao, Nhẹ, Rất nhẹ ở cùng một chỗ. Thiếu một mức là map chưa xong.
3. **Cùng một tông.** Độ sáng trung bình của mọi mức lệch mức Cao nhiều nhất một phần năm. Tông gốc là vũng nhỏ giữa đáy sâu (D-078). Xem cả màn mở đầu, chỗ đó đứng sát cát nên dễ chói nhất. `kiem_sau.py` mở từng mức trong trình duyệt và báo khi lệch quá một phần tư.
4. **Hiệu ứng mới phải khai nó thuộc mức nào** trong bảng dưới. Hiệu ứng phủ kín màn hình thì mức Nhẹ trở xuống không được có, trừ khi nó là luật chơi.
5. **Mỗi shader nhiều nhất bảy ảnh** (L-029), tính cả phần nó `#include`. Ảnh không cạnh nào quá 4096.
6. **Phần nền không động đậy thì vẽ sẵn** vào một ảnh cho mức Nhẹ và Rất nhẹ. Nền của vùng mới viết trong `sea_floor.gdshaderinc` thì tự có bản vẽ sẵn, viết riêng thì phải tự làm.
7. **Đo bằng số, không đoán.** Lấy mức Cao làm 100. Mức Nhẹ tốn nhiều nhất 45, Rất nhẹ nhiều nhất 32, Rất cao nhiều nhất 220 (người thiết kế muốn mức này đẹp hơn hẳn, 2026-12-26).

## Năm mức

| Mức | Trong code | Nét | Đáy biển | Nắng, bụi | Quầng sáng | Dành cho |
|---|---|---|---|---|---|---|
| Rất cao | `ULTRA` | 125%, tới 1440 dòng | Sống, đá nhô khối khi lia, bóng đổ theo mặt trời và theo đèn sinh vật, tảo lay, vân nắng tách màu | Thêm sương trôi, tia nắng nhiều lớp, phù du phát sáng quanh sinh vật | Lan rộng, rìa khung nhòe, nước lay nhẹ | Card rời đời mới |
| Cao | `HIGH` | 100%, tới 1080 dòng | Sống: vân nước, đèn soi khối, xoáy và máng chảy | Có | Có | Máy thường, là bản đã duyệt |
| Vừa | `MIDDLE` | 75% | Như Cao | Có | Có | Phần lớn laptop |
| Nhẹ | `LIGHT` | 60% | Vẽ sẵn, còn đèn, xoáy, viền ô | Có | Không | Máy đời cũ |
| Rất nhẹ | `TINY` | 45% | Vẽ sẵn, còn đèn, xoáy, viền ô | Không | Không | Máy rất yếu, không có card |

Chữ, nút và mọi thứ ghi trên màn hình lúc nào cũng nét như nhau.

Cảnh hù dọa của Kẻ Nuốt có ở mọi mức: 90 vệt nước, mức Rất nhẹ còn 36. Con cá, cú đâm vào vách đá và cảnh bầy chạy nọc thì mức nào cũng như nhau, vì là chuyện của luật chơi.

Đo ngày 2026-12-26 trên máy không có card, 1280 × 720, tính bằng phần nghìn giây mỗi hình. Card thật nhanh hơn nhiều, chỉ dùng để so các mức với nhau:

| Chỗ | Rất cao | Cao | Vừa | Nhẹ | Rất nhẹ |
|---|---|---|---|---|---|
| Chuyến nuôi, nhìn cả vùng | 143 | 72 | 56 | 24 | 20 |
| Trận Kẻ Nuốt (đo trước khi làm giàu mức Rất cao) | 131 | 77 | 69 | 34 | 26 |

## Theo máy

- Mặc định. Bắt đầu ở nấc đoán từ tên card, đo 40 hình một lần, chậm hơn 52 hình mỗi giây thì xuống một nấc, mượt 20 giây thì thử lên. Lên mà chậm lại thì thôi hẳn nấc đó.
- Năm nấc: Cao 100%, Cao 85%, Vừa, Nhẹ, Rất nhẹ. Không tự lên Rất cao, mức đó người chơi tự chọn.
- Xuống hết cỡ mà không nhanh hơn thì chỗ chậm không nằm ở phần vẽ, trả lại hình cũ.
- Nấc đứng ổn được 8 giây thì nhớ lại cho lần mở sau, đúng card đó.

## Tự chọn

Tạm dừng, chọn **Đồ họa**. Chỉnh được độ nét, đáy biển, nắng và bụi, quầng sáng, và giữ ở 30 hình mỗi giây cho máy nóng. Bảng đứng nép bên trái để thấy biển đổi ngay.

## Tình huống xấu

| Khi | Thì |
|---|---|
| Card ngắt giữa chừng vì hết bộ nhớ | Trang nói rõ, có nút mở lại ở mức Nhẹ, ngắt lần nữa thì Rất nhẹ |
| Trình duyệt tắt tăng tốc đồ họa, hoặc card bị chặn | Trang chỉ chỗ bật, không nói oan là trình duyệt cũ |
| Card chỉ có giới hạn thấp nhất của WebGL 2 | Hai bộ kiểm ép đúng giới hạn đó và mở từng mức |
| Đổi mức lúc đang tạm dừng | Biển vẽ lại đúng một hình |
| Lưu lựa chọn từ bản 5.2.8 trở về trước | Số cũ giữ nguyên nghĩa |

## Chỗ sửa

`game/ui/looks.gd` là bảng mức. `pace.gd` canh máy, `lens.gd` lớp kính, `sea_view.gd` đáy biển, `graphics_sheet.gd` bảng chọn. Trang chứa game nằm trong `tools/dong_goi.py`. Thêm `#dohoa=4` vào cuối địa chỉ là ép một mức để thử.

## History

- 2026-12-27: khai mức cho cảnh hù dọa. Bản 5.2.12.
- 2026-12-26: người thiết kế duyệt hình, mức Rất cao làm lại cho đẹp hơn hẳn. Bản 5.2.9.
- 2026-12-26: viết trang này, vẽ thử năm mức.
