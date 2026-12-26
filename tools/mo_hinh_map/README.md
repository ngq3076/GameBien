# Mô hình map tối giản

Một map là một **phiếu chữ**, mỗi ô một dòng, đủ luật y như map thật mà không có đồ họa. Map nào cũng làm phiếu trước, đi thử trước, rồi mới dựng thành map thật (D-070). Trang bấm được: https://claude.ai/artifact/QYPoJjQdFU8roex5JrSHVm

## Đọc một phiếu

```
# Chuyến 1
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
| Đất | `cát` `hang` cho Trườn, `rạn` `rêu` cho Vòm, `mở` `xoáy` cho Lướt. `.` là lối qua, `khóa` là chưa vào được |
| `quái C3 3/3` | Bầy Mút ở C3, thức 3 mùa, ngủ 3 mùa |
| `tổ` `từ` `cần` `mọc` | Tổ ở đâu, xuất phát ở đâu với mấy con, về cần mấy con, mồi mọc lại sau mấy mùa |
| `kiểu` | `đầu`, `nuôi <thân>`, hoặc `thế <số mùa> <dạng>` |
| `cá`, `giáp` | Cá bị thương trôi qua, và điểm Giáp mang theo |

Gõ không dấu vẫn đọc được. Người thiết kế dán phiếu vào chat thì đó là map muốn dựng.

## Làm map mới từ một phiếu

1. Đọc phiếu, bấm Tìm đường ngắn nhất. Không về được tổ mà không bị cắn thì báo lại, chưa dựng.
2. `node so.js game phieu.txt` đổi phiếu thành file dữ liệu của game.
3. Đủ các câu trong [công thức thêm vùng](../../docs/features/ban-do/design.md#công-thức-để-thêm-một-vùng) rồi mới vẽ thử hình để duyệt.

Map cần địa hình, quái hay luật mới thì thêm vào `luat.js` trước, chạy phép so, rồi mới vào game.

## Các file

| File | Việc |
|---|---|
| `luat.js` | Luật một mùa, đọc phiếu, tìm đường ngắn nhất |
| `khung.html`, `dong.py` | Trang bấm được. `python dong.py ra.html` gộp thành một file |
| `mau.py`, `mau.json`, `ten.json` | Phiếu mẫu xuất từ dữ liệu game |
| `so.js`, `so.gd`, `chay.sh` | Cho mô hình và game đi cùng đường rồi so từng mùa |

Đổi luật map trong `game/systems/` thì sửa `luat.js` và chạy lại phép so, phải ra lệch 0:

`GODOT_BIN=<file godot> GAME=<thư mục game> sh chay.sh <hạt> <lượt mỗi phiếu> <số map ngẫu nhiên>`

**Luật và phiếu mẫu ở đây theo bản map 5.2.6**, đang nằm ở nhánh `thu/luat-ban-do`. Trong lúc 5.2.6 chưa vào `main` thì trỏ `GAME` vào nhánh đó. Lần so lớn nhất: 5.430 lượt, 111.821 thế, 1.150 map ngẫu nhiên, không lệch.
