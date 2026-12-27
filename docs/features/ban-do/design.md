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

## Chỗ ở và lối qua

Mỗi ô là một trong hai loại, và người chơi nhìn là phân biệt được:

- **Chỗ ở:** có đất riêng, có mồi, và nắn được thân. Mỗi thân có **đúng hai** chỗ ở, hai loại đất khác nhau, nằm xa nhau. Phải sống ở cả hai thì mới mọc thân.
- **Lối qua:** chỉ để đi. Không mồi, không nắn được gì.

| Thân | Chỗ ở thứ nhất | Chỗ ở thứ hai | Vì sao ra thân đó |
| --- | --- | --- | --- |
| Trườn | Vũng Ấm, cát | Hốc Cụt, hang | Ở cát, nước lặng nên mồi chìm xuống đáy, phải lần dọc đáy và mọc chân. Trong hang, nước hút về phía Kẻ Nuốt, chỉ thứ có móc găm vào đá mới nằm lại |
| Vòm | Bậc Nắng, rạn | Thềm Rêu, rừng tảo | Trên rạn, nắng rọi mà không có chỗ nấp, lưng dày lên rồi xòe thành mũ. Giữa tảo, lá quật không ngừng, phải có tua quấn vào gốc |
| Lướt | Khoảng Trời, nước mở | Hố Xoáy, nước xoáy | Nước mở không vách không đáy, phải bơi mãi nên hai bên thân thành vây. Trong xoáy, chỉ kẻ liệng theo vòng mới thoát, thân dẹp như lưỡi dao |

- Hai Bầy Mút luôn nằm ở hai khe hẹp, nên đi xa là phải tính chuyện qua mặt nó.
- Tên và đất phải khớp nhau. Khoảng Trời rộng và sáng thì phải được gọi là vùng sáng.
- Đo bằng máy, đường ngắn nhất đi 1 con: Vòm 14 mùa, Lướt 14, Trườn 20. Bản 5.2.5 là 9, 9, 7.
- **Vùng sau cũng theo khuôn này:** mỗi thân đúng hai chỗ ở, mọi chỗ ở phải có người cần tới, và lý do ra thân nào phải đứng vững khi đọc lên.

## Nhìn ra địa hình

- Cát vàng trắng, ấm mà tối, thấy gợn cát. Rạn sáng hơn, lấp lánh nhiều màu. Xoáy thấy được hướng nước quay. Cả map vẫn tối, không chỗ nào sáng tới mức phá bố cục.
- **Vũng nhỏ giữa đáy sâu** (D-078). Vũng và lối đi giữ ánh sáng, vách đá quanh đó chìm vào nước xanh đen. Map mới cũng theo tông này. Độ chìm là `deep` trong `game/ui/shaders/sea_floor.gdshader`, chỗ nào sáng thì `tools/nen_bien/dung.py` tính từ các ô và lối nối.
- Dưới tên khu vực có tên loại đất, chữ mờ hơn tên.
- Sau bài về Tổ có màn hướng dẫn bản đồ, chỉ từng loại đất, chỗ ở, lối qua, nước chảy và Bầy Mút. Mỗi map mới có màn này của riêng nó.
- Thẻ ghi **Điều kiện tiến hóa**, và nói rõ vì sao đủ điều kiện đó thì ra dạng đó.

## Mười sáu ô của Vùng 1

![Vùng 1 nhìn từ trên, mũi tên là hướng nước chảy](vung-1.jpg)

| Ô | Trong code | Đất | Nước chảy tới | Mồi chặng một | Mồi chuyến nuôi | Có gì |
| --- | --- | --- | --- | --- | --- | --- |
| Vũng Ấm | `warm_pool` | Cát | Nước đứng | 2 | 3 | Chỗ bắt đầu |
| Bãi Sạn | `gravel_flat` | Lối qua | Trước Khe |  |  |  |
| Trước Khe | `before_gap` | Lối qua | Máng Dưới |  |  |  |
| Khe Hẹp | `narrow_gap` | Lối qua, khe hẹp | Máng Dưới |  |  | Bầy Mút 4 con ngủ |
| Máng Dưới | `lower_run` | Lối qua | Hố Xoáy |  |  |  |
| Hố Xoáy | `whirl_pit` | Nước xoáy | Nước đứng |  | 3 | Con cá bị thương trôi tới đây |
| Khoảng Trời | `open_sky` | Nước mở | Khe Hẹp | 2 | 2 | Nước rộng và sáng, đàn cá nhỏ |
| Bậc Nắng | `sun_step` | Rạn | Cửa Đá | 1 | 2 | Nắng rọi. Ở chặng một thì là bẫy: ăn ở đây bầy tìm tới |
| Cửa Đá | `stone_door` | Lối qua | Khe Thứ Hai |  |  |  |
| Khe Thứ Hai | `second_gap` | Lối qua, khe hẹp | Hốc Cụt |  |  | Bầy Mút 6 con ngủ |
| Hốc Cụt | `blind_hollow` | Hang | Cửa Vực |  | 2 | Máu từ Thềm Rêu đọng về |
| Khe Đá | `rock_cleft` | Tổ | Khe Thứ Hai |  |  | Đích của Năm phút đầu, sau đó là Tổ |
| Sườn Nghiêng | `slant` | Lối qua | Cửa Đá |  |  |  |
| Thềm Rêu | `moss_shelf` | Rừng tảo | Máng Sâu | 2 | 2 | Ăn ở đây thì máu trôi tới bầy ở Khe Thứ Hai |
| Máng Sâu | `deep_run` | Lối qua | Hốc Cụt |  |  |  |
| Cửa Vực | `abyss_door` | Vực tối | Nước đứng |  |  | Kẻ Nuốt nằm chắn, khóa tới trận trùm |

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

## Vùng 2

Map, luật mới và đường qua màn của Rừng Tảo Trôi nằm ở trang riêng: [Vùng 2](vung-2.md). Cách biết một map có đi được không mà khỏi chơi thử: [Tính map bằng toán](toan-map.md).

## Luật cho mọi map từ Vùng 2

Người thiết kế duyệt ngày 26/12/2026 (D-087). **Cả mười đều phải đạt.** Luật 5 tới 10 máy kiểm trên phiếu: `node tools/mo_hinh_map/dan_kiem.js map-2-dan`. Riêng luật 9 máy chỉ in số mùa của từng lối, người phải đọc và phán. Luật 1 tới 4 thì mắt người canh lúc duyệt hình.

Hai luật kéo ngược nhau thì sửa map cho tới khi đạt cả hai. Trong lúc sửa, lo theo thứ tự này:

1. **Không bao giờ kẹt:** luật 7, rồi luật 6.
2. **Luôn còn đường an toàn:** luật 8.
3. **Có chỗ nấp cạnh trùm:** luật 10.
4. **Trinh sát xong có nhiều lối đáng chọn:** luật 9. Người thiết kế dặn phần này phải được ưu tiên khi thiết kế map, nên không được bỏ để lấy map đẹp hơn hay ngắn hơn.
5. **Có đất để nuôi lại:** luật 5.
6. **Bố cục tự nhiên:** luật 1 tới 4. Làm sau cùng vì nó không được đổi ô nào nối ô nào.

**Bố cục map thật.** Phiếu thì ngay ngắn cho dễ tính. Map thật thì **không được thẳng đuột theo hàng**: phải hỗn loạn tự nhiên, gợi huyền bí, mà vẫn giữ đúng ô nào nối ô nào, cửa, nước, mồi, quái.

1. Ô to nhất rộng ít nhất 2,5 lần ô nhỏ nhất. Lối dài nhất ít nhất 3 lần lối ngắn nhất.
2. Lối uốn cong, không cắt qua nhau.
3. Vách giữa các khu là thứ có thật: đá, rễ, màn lá.
4. Ba ô thẳng hàng thì được, khi cần. Đây không phải điều cấm, chỉ đừng để cả map thành hàng.

**Đường đi**, xem [Cả đàn qua tầng](../ca-dan/design.md):

5. Map có đất để nuôi lại ít nhất hai thân. Không cần đủ sáu loại đất, nhưng hai map liền nhau gộp lại thì phải đủ.
6. Từ cửa xuống đi ngược được tới mọi nơi sống rồi quay lại, chỉ với một thân bất kỳ. Nhờ vậy đội lùi về nuôi lại không bao giờ kẹt.
7. Chỉ một thân bất kỳ cũng tới được mọi ô.
8. Đường an toàn vẫn còn cho cả năm dạng ở mốc Mùi nước cao nhất.
9. Đội trinh sát mở xong thì ít nhất hai trong ba lối đáng chọn: quay về, nằm chờ, đi song song. Muốn vậy phải có chỗ nấp gần đường đàn đi, và cửa giữ sẵn từ bên kia thì đàn lợi hẳn. Lối nào luôn thắng thì sửa map.
10. Có trùm chắn lối thì phải có [chỗ nấp cạnh trùm](../ca-dan/design.md#chỗ-nấp-cạnh-trùm): hốc trong vực trùm, ô trú cạnh vực, hoặc cả hai. Khu của trùm làm to hơn các khu khác. Máy bốc kiểu nào, đừng map nào cũng một kiểu.

## Thứ tự làm một map

Áp cho mọi map và mọi tầng từ Vùng 2. Xong bước trên mới sang bước dưới. Hai chỗ có chữ **duyệt** thì dừng lại đợi: phiếu và hình là hai thứ khác nhau, mỗi thứ duyệt đúng một lần (D-096). Vẽ map tốn công nhất, nên phiếu phải chốt trước khi vẽ.

1. **Đọc luật** [Cả đàn qua tầng](../ca-dan/design.md) và mười luật ở trên.
2. **Dựng phiếu tối giản** (D-070): ngay ngắn, tách [chỗ ở và lối qua](#chỗ-ở-và-lối-qua) (D-068), chia khu, cửa riêng, có trùm thì bốc kiểu chỗ nấp. Máy tính đường trước, không vẽ gì ở bước này.
3. **Máy soát phiếu:** luật 5 tới 10, đường êm cho mọi đội hình dạng, ít nhất bốn cách qua khác nhau, mốc Mùi nước.
4. **Điền bảng [sáu chỉ số](../thu-linh/design.md#làm-map-mới-thì-điền-bảng-này)** (D-067): chỉ số nào cũng có việc, thân nào cũng có chặng giỏi và chặng kém.
5. **Trang đi thử, đợi duyệt phiếu.**
6. **Vẽ thử map thật, đợi duyệt hình** bằng ảnh tĩnh (D-062): hỗn loạn tự nhiên theo luật 1 tới 4, tông tối (D-078), nhìn ra địa hình (D-069), đủ mọi mức đồ họa (D-079).
7. **Đưa vào game**, không xin duyệt thêm. Cho mô hình và game đi cùng đường, lệch 0 mới xong.
8. **Viết lời và màn hướng dẫn đầu map** theo [giọng kể](../giong-ke/design.md) (D-071): chỉ số ảnh hưởng đường đi ra sao, chọn đội trinh sát thế nào.
9. **Kiểm đủ sáu cửa** ở [Kiểm thử](../../kiem-thu.md) rồi mới giao.

Vùng 2 đã xong bước 5, đang dừng trước bước 6.

## Công thức để thêm một vùng

Muốn mở rộng game thì thêm vùng mới nối vào một cửa có sẵn, không phải sửa luật.

Từng map trong vùng làm theo [thứ tự làm một map](#thứ-tự-làm-một-map).

**Bước đầu tiên là phiếu tối giản (D-070).** Viết phiếu, đi thử, để máy tìm đường ngắn nhất. Phiếu chưa đi được từ đầu tới tổ thì chưa vẽ gì. Cách viết ở [Mô hình map tối giản](../../../tools/mo_hinh_map/README.md). Người thiết kế gửi phiếu thì dựng đúng theo phiếu, thấy lỗ hổng thì báo lại trước khi dựng.

Mỗi vùng cần đúng chừng này:

- 1 bảng màu và bộ nền riêng, vẽ đủ [mọi mức đồ họa](../do-hoa/design.md#luật-cho-mọi-map-và-mọi-hiệu-ứng-mới), đưa duyệt mọi mức cạnh nhau (D-079)
- 1 phiếu tối giản đã đi thử
- Đủ [mười luật map](#luật-cho-mọi-map-từ-vùng-2), từ Vùng 2 trở đi
- Ít nhất ba tầng, tầng sau lớn hơn tầng trước, đủ đất cho ít nhất hai thân (luật 5), mỗi ô một hướng nước, chia rõ [chỗ ở và lối qua](#chỗ-ở-và-lối-qua)
- 2–3 nơi cư trú hoặc di tích
- 3 loài quái nhỏ, 1 trùm, 1 quần xã đối thủ
- 1 đoạn truyện và 1 hiện trường cũ
- 4 bài "hiểu luật thì qua", dạy một luật mới, xem [Câu đố](../cau-do/design.md)
- 1 bảng [sáu chỉ số](../thu-linh/design.md#làm-map-mới-thì-điền-bảng-này) điền đủ, và 1 màn hướng dẫn đầu map nói chỉ số ảnh hưởng đường đi ra sao (D-067)

## History

- 2026-12-26: xếp thứ tự ưu tiên cho mười luật và thứ tự chín bước làm một map (D-089). Phiếu bản bốn của Vùng 2 đã duyệt (D-088).
- 2026-12-26: mười luật map từ Vùng 2 (D-087), thay dòng 16 ô trong công thức.
- 2026-12-26: Vùng 2 thành ba tầng, chia khu, có cửa riêng cho từng thân (D-080). Mới là phiếu.
- 2026-12-26: phiếu và đường qua màn của Vùng 2 (D-076), chưa vào game.
- 2026-12-26: tách chỗ ở và lối qua (D-068), địa hình nhìn ra được và màn hướng dẫn bản đồ (D-069), map nào cũng bắt đầu bằng phiếu tối giản (D-070). Bản 5.2.6.
- 2026-12-26: tông tối, vũng nhỏ giữa đáy sâu (D-078). Bản 5.2.8.
- 2026-12-26: công thức thêm vùng có thêm bảng sáu chỉ số (D-067).
- 2026-12-25: ba chuyến nuôi có ba file riêng, Khe Đá hiện là Tổ. Bản 5.2.
- 2026-12-24: Vùng 1 có đủ 16 ô, có hình thật và chơi được.
- 2026-12-24: mỗi ô có hướng nước chảy, công thức thêm vùng có thêm câu đố, thêm luật đi lại.
- 2026-12-23: chép từ bản thiết kế, chưa có code.
