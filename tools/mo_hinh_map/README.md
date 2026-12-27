# Mô hình map tối giản

Một map là một **phiếu chữ**, mỗi ô một dòng, đủ luật y như map thật mà không có đồ họa. Map nào cũng làm phiếu trước, đi thử trước, rồi mới dựng thành map thật (D-070). Trang bấm được: https://claude.ai/artifact/QYPoJjQdFU8roex5JrSHVm

## Đọc một phiếu

```
# Chuyến 3
kiểu nuôi Trườn
cần 4
mọc 4
tổ G2
từ G2
B5 cát 3 >C4 : A4 C4
quái C3 3/3
```

| Dòng | Nghĩa |
|---|---|
| `B5 cát 3 >C4 : A4 C4` | Ô cột B hàng 5, đất cát, 3 mồi, nước chảy sang C4, có lối tới A4 và C4 |
| `kiểu nuôi` | Không ghi mồi và `mọc`: biển tự đếm nhóm còn thiếu bao nhiêu rồi rải mồi ở ô ngẫu nhiên trong các vùng sống, nhiều nhất 5 con một nhóm (D-090) |
| Đất | `cát` `hang` cho Trườn, `rạn` `rêu` cho Vòm, `mở` `xoáy` cho Lướt. `.` là lối qua, `khóa` là chưa vào được |
| `quái C3 3/3` | Bầy Mút ở C3, thức 3 mùa, ngủ 3 mùa |
| `tổ` `từ` `cần` `mọc` | Tổ ở đâu, xuất phát ở đâu với mấy con, về cần mấy con, mồi mọc lại sau mấy mùa |
| `kiểu` | `đầu`, `nuôi <thân>`, `thế <số mùa> <dạng>`. Từ map thứ hai: `dời <thân>`, `tầng <thân>` là ăn đủ hai vùng sống rồi xuống tầng, `lớn <thân>` là tầng cuối, xong thì lên bậc 4 |
| `C5/kẽ` trong phần lối | Cửa riêng sang C5. `kẽ` của Trườn, `gai` của Vòm, `xiết` của Lướt. Qua cửa là tốn chiêu, thân khác và quái không qua được |
| `xa4` `rậm4` `vỏ3` sau tên đất | Từ map thứ hai: Tốc độ, Lý trí, Công của nhóm đọ với số đó. Xem [Vùng 2](../../docs/features/ban-do/vung-2.md) |
| `quái C3 dây` | Dây Thắt nấp ở C3 |
| `gấp D1 C2 D2` | Từ D1 qua C2 tới D2 là khúc cua gấp, Mũi Lao không lao được (D-098). Đi chiều nào cũng vậy. Không ghi thì khúc nào cũng lao được |
| `cá`, `giáp` | Cá bị thương trôi qua, và điểm Giáp mang theo |

Gõ không dấu vẫn đọc được. Người thiết kế dán phiếu vào chat thì đó là map muốn dựng.

## Làm map mới từ một phiếu

1. Đọc phiếu, xem mục Toán tính map này. Ra "chắc chắn được" cho mọi dạng là xong. "Chưa chắc" thì bấm Tìm đường ngắn nhất. Không có đường thì báo lại, chưa dựng.
2. `node so.js game phieu.txt` đổi phiếu thành file dữ liệu của game.
3. Đủ các câu trong [công thức thêm vùng](../../docs/features/ban-do/design.md#công-thức-để-thêm-một-vùng) rồi mới vẽ thử hình để duyệt.

Map cần địa hình, quái hay luật mới thì thêm vào `luat.js` trước, chạy phép so, rồi mới vào game.

## Các file

| File | Việc |
|---|---|
| `luat.js` | Luật một mùa, đọc phiếu, tìm đường ngắn nhất |
| `toan.js` | Tính map có đi được không, số mùa ít nhất, độ rối, số đường không chung ô. Giải thích ở [Tính map bằng toán](../../docs/features/ban-do/toan-map.md) |
| `trum.js` | Tính khả năng thắng một trận trùm từ chỉ số hai bên |
| `tang.js` | Tự dựng một tầng rừng từ yêu cầu bằng số, và đếm có mấy cách giải. `node tang.js <tầng> <hạt> <giây> <file.json>`, chạy lại với file cũ thì tìm tiếp |
| `nguoi.js` | Hai người chơi máy: người gặp gì ăn nấy, và người bấm bừa |
| `sinh.js` | Bộ sinh số có hạt, cùng hạt thì ra cùng map |
| `soat.js`, `soat_trum.js` | Đối chiếu hai phép tính với máy giải và với trận đo thật |
| `khung.html`, `dong.py` | Trang bấm được. `python dong.py ra.html` gộp thành một file |
| `mau.py`, `mau.json`, `ten.json` | Phiếu mẫu xuất từ dữ liệu game |
| `map-2/`, `kiem.js` | Chín phiếu của Vùng 2, ba tầng nhân ba thân, và phép soát cả bộ: dạng nào cũng qua được, không dùng chiêu thì không qua, nhiều cách giải, không ô thừa. `node kiem.js map-2` |
| `bo_cuc/` | Từ phiếu phác ra bố cục tự nhiên, xem [Ảnh phác bố cục](../../docs/features/ban-do/vung-2.md#ảnh-phác-bố-cục) |
| `so.js`, `so.gd`, `chay.sh` | Cho mô hình và game đi cùng đường rồi so từng mùa |

Đổi luật map trong `game/systems/` thì sửa `luat.js` và chạy lại phép so, phải ra lệch 0:

`GODOT_BIN=<file godot> GAME=<thư mục game> sh chay.sh <hạt> <lượt mỗi phiếu> <số map ngẫu nhiên>`

Luật và phiếu mẫu của Vùng 1 ở đây theo bản 5.2.12. Ba kiểu dời, tầng, lớn và cửa riêng chưa có trong game nên chưa so được, vào game rồi thì thêm vào `so.js`. Lần so lớn nhất: 5.430 lượt, 111.821 thế, 1.150 map ngẫu nhiên, không lệch. Lần so sau khi đổi luật nọc và cua gấp: 3.060 lượt, 70.220 thế, 750 map ngẫu nhiên, không lệch.

## Cả đàn qua tầng (bản bốn)

Người thiết kế đã duyệt cả hai lần (D-088), chưa vào game. Trang bấm được: https://claude.ai/artifact/LcacUQiJPmPeWGRFECPyBs

Luật ở [ca-dan/design.md](../../docs/features/ca-dan/design.md). Phiếu ở `map-2-dan/`: `t1` tới `t3` là ba tầng, `v1` là Vùng 1 đi ngược để lùi về nuôi lại.

| File | Việc |
| --- | --- |
| `dan.js` | Luật: đoàn, cửa, giúp, trinh sát, mẫu gen, nuôi lại, mùi nước, chỗ nấp |
| `dan_toan.js` | Đường êm cho cả đàn, ba tới năm dạng, rồi đi lại bằng `dan.js` để xác nhận |
| `dan_nguoi.js` | Đội trinh sát tự mò, và người bấm bừa |
| `dan_dung.js` | Dựng tầng: `node dan_dung.js <tầng> <hạt> <giây> <file.json>`, thêm chữ `in` thì in phiếu |
| `dan_kiem.js` | Soát: `node dan_kiem.js map-2-dan [tầng]`, chạy ba tầng cùng lúc cho nhanh |
| `khung_dan.html`, `dong_dan.py` | Trang đi thử: `python3 dong_dan.py <file ra>` |

Phiếu thêm các dòng: `kiểu đàn`, `mùi 45 65 85` (mốc mùi nước), `trùm I1`, `nấp H1 hốc`, `nấp G5 trú`.
