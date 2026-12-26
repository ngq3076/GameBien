# Bản đồ

**Status:** in progress · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

Hành tinh không có đất liền, nên bản đồ là một mặt cắt dọc đại dương. Người chơi đi từ vùng nước ấm gần mặt biển xuống tới đáy rãnh.

![Sáu vùng của Giai đoạn 1 theo độ sâu](ban-do.png)

Đọc bằng chữ:

- **Độ sâu:** Vùng 1 và Vùng 2 từ 0 tới 50 m, Vùng 3 tới 200 m, Vùng 4 tới 800 m, Vùng 5 tới 2.000 m, Vùng 6 tới 6.000 m.
- **Ba vùng cực đoan** mở dần trên đường Cực Đoan. Lò Dung Nham nối Vùng 1, mở sau lần diệt thứ 1. Vực Băng nối Vùng 5, sau lần thứ 2. Hố Áp nối Vùng 6, sau lần thứ 3.
- **Bức Màn** bao quanh cả vùng thí nghiệm. Ra khỏi nó là sang Giai đoạn 2.

| Vùng | Hồi | Địa hình chính | Cảm giác | Cửa sang vùng sau |
| --- | --- | --- | --- | --- |
| 1. Lòng Chảo Ấm | 1–2 | Rạn, nước mở, đồng cát, một miệng phun | Sáng, yên, nhỏ | Qua Kẻ Nuốt |
| 2. Rừng Tảo Trôi | 2 | Rừng tảo, dòng chảy | Xanh, rậm, luôn có kẻ rình | Qua Lưỡi Hái |
| 3. Rạn Nghìn Màu | 3 | Rạn, hang | Rực rỡ, đông đúc, tranh chấp | Qua Bão Mù Rạn |
| 4. Đồng Xác | 3–4 | Đồng cát, nước mở, vùng nhiệt | Rộng, vắng, xương khổng lồ | Giải di tích thứ nhất |
| 5. Thành Phố Câm | 4 | Hang, vùng chết, đường ống cũ | Thẳng hàng, lạnh, không giống tự nhiên | Qua Linh Canh |
| 6. Rãnh Tối | 4–5 | Vùng tối, hang | Đen đặc, chỉ còn ánh sáng của đàn | Qua Mẹ Vực, giải di tích cuối |

**Qua** một trùm là hạ nó, hoặc làm nó rời cửa bằng cách khác. Hai cách khác của Kẻ Nuốt và Lưỡi Hái nằm ở [Câu đố](../cau-do/design.md), ba trùm sau nằm trong [Kho](../../kho.md).

## Mười sáu ô của Vùng 1

![Vùng 1 nhìn từ trên, mũi tên là hướng nước chảy](vung-1.jpg)

| Ô | Trong code | Địa hình | Nước chảy tới | Hạt Trôi | Có gì |
| --- | --- | --- | --- | --- | --- |
| Vũng Ấm | `warm_pool` | Đồng cát | Nước đứng | 2 | Chỗ bắt đầu |
| Bãi Sạn | `gravel_flat` | Đồng cát | Trước Khe |  |  |
| Trước Khe | `before_gap` | Rạn | Máng Dưới |  |  |
| Khe Hẹp | `narrow_gap` | Hang | Máng Dưới |  | Bầy Mút 4 con canh |
| Máng Dưới | `lower_run` | Dòng chảy | Hố Xoáy |  |  |
| Hố Xoáy | `whirl_pit` | Nước mở | Nước đứng |  | Con cá bị thương trôi tới đây |
| Khoảng Trời | `open_sky` | Nước mở | Khe Hẹp | 2 | Nắng rọi, đàn cá nhỏ |
| Bậc Nắng | `sun_step` | Rạn | Cửa Đá | 1 | Bẫy: ăn ở đây thì bầy tìm tới |
| Cửa Đá | `stone_door` | Rạn | Khe Thứ Hai |  |  |
| Khe Thứ Hai | `second_gap` | Hang | Hốc Cụt |  | Bầy Mút 6 con canh |
| Hốc Cụt | `blind_hollow` | Hang | Cửa Vực |  | Nơi máu từ Thềm Rêu đọng về |
| Khe Đá | `rock_cleft` | Rạn | Khe Thứ Hai |  | Đích của Năm phút đầu |
| Sườn Nghiêng | `slant` | Rạn | Cửa Đá |  |  |
| Thềm Rêu | `moss_shelf` | Rừng tảo | Máng Sâu | 2 | Ăn ở đây thì máu trôi tới bầy ở Khe Thứ Hai |
| Máng Sâu | `deep_run` | Dòng chảy | Hốc Cụt |  |  |
| Cửa Vực | `abyss_door` | Vùng tối | Nước đứng |  | Khóa. Chỗ ở của Kẻ Nuốt |

Vị trí, bán kính và lối đi giữa các ô nằm trong `game/data/zone_1.json`. Đáy biển được dựng từ chính file đó, nên dời một ô thì chạy lại `art/zone_1/build_sea_floor.py` là hình khớp theo.

Chặng [Nuôi đàn](../nuoi-dan/design.md) dùng lại Vùng 1. Chỗ khác nằm ở ba file, mỗi chuyến nuôi một file: `trip_crawler.json`, `trip_dome.json`, `trip_glider.json`. Mỗi file ghi ô nào có mồi, Bầy Mút ngủ ở đâu và khung nhìn. Chuyến nào cũng bắt đầu từ Khe Đá, và từ lúc đàn có nhà thì Khe Đá hiện trên màn hình là **Tổ**, vì Vùng 1 có tới sáu tên na ná nhau: Trước Khe, Khe Hẹp, Khe Thứ Hai, Khe Đá, Cửa Đá, Cửa Vực. Tên trong code giữ nguyên.

## Ô và tầm nhìn

- Mỗi vùng là một bức tranh liền, chia thành khoảng 16 ô có hình dạng tự do. Viền ô chỉ hiện khi trỏ vào.
- Cả Giai đoạn 1 có gần 100 ô. Mỗi ô có địa hình, trữ lượng thức ăn, sinh vật đang ở và có thể có một bí mật.
- Mỗi ô có một **hướng nước chảy**, chỉ sang đúng một ô kề hoặc chảy ra ngoài vùng. Vết trôi theo hướng đó, xem [Vết trong nước](../vet-nuoc/design.md). Khi vẽ map, hướng nước quan trọng ngang với lối đi: tổ nằm cuối dòng thì kín, nằm giữa dòng thì dễ bị lộ.
- Từ Vùng 3, mỗi ô có thêm mức sáng, nấc sâu và khí, xem [Nước và bệnh](../nuoc-va-benh/design.md).
- Mỗi lần thám hiểm mở khoảng 3 ô. Năm lần là thấy hết lối đi chính của một vùng.
- Ô chưa tới thì mù. Ô đã tới thì nhớ địa hình nhưng không thấy ai đang ở đó. Ô có quân gác thì thấy thật.

## Đi lại

- **Tốc** là số ô đoàn quân đi được mỗi mùa. Đoàn có nhiều loài thì đi theo con chậm nhất.
- Mùa Dòng thêm 1 ô. Qua ô Dòng chảy thì xuôi dòng thêm 2 ô, ngược dòng thì mỗi ô tính bằng hai.
- Đoàn dừng ở ô đầu tiên có kẻ khác. Lúc đó người chơi chọn đánh, đi vòng, hoặc lùi về ô vừa rời.

## Mỗi vòng một khác

- Vị trí sáu vùng, mười nơi cư trú và bốn di tích giữ nguyên để người chơi thấy mình giỏi lên.
- Bãi thức ăn, đàn quái nhỏ, lối tắt và biến cố được xáo lại.
- Bản đồ nhớ chuyện cũ: chỗ sét từng đánh thành Ổ Sét, chỗ quần xã cũ chết còn lại xương, và mọi vết hằn của vòng trước vẫn ở đó.

## Công thức để thêm một vùng

Muốn mở rộng game thì thêm vùng mới nối vào một cửa có sẵn, không phải sửa luật. Mỗi vùng cần đúng chừng này:

- 1 bảng màu và bộ nền riêng
- 16 ô, dùng 2–4 địa hình trong chín loại, mỗi ô một hướng nước
- 2–3 nơi cư trú hoặc di tích
- 3 loài quái nhỏ, 1 trùm, 1 quần xã đối thủ
- 1 đoạn truyện và 1 hiện trường cũ
- 4 bài "hiểu luật thì qua", dạy một luật mới, xem [Câu đố](../cau-do/design.md)
- 1 bảng [sáu chỉ số](../thu-linh/design.md#làm-map-mới-thì-điền-bảng-này) điền đủ, và 1 màn hướng dẫn đầu map nói chỉ số ảnh hưởng đường đi ra sao (D-067)

## History

- 2026-12-26: công thức thêm vùng có thêm bảng sáu chỉ số (D-067).
- 2026-12-25: ba chuyến nuôi có ba file riêng, Khe Đá hiện là Tổ. Bản 5.2.
- 2026-12-24: Vùng 1 có đủ 16 ô, có hình thật và chơi được.
- 2026-12-24: mỗi ô có hướng nước chảy, công thức thêm vùng có thêm câu đố, thêm luật đi lại.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
