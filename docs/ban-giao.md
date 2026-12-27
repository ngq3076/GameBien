# Bàn giao: đọc trang này trước, khỏi quét lại dự án

Đang ở mốc nào thì xem [Lộ trình](lo-trinh.md). Trang này ghi việc đang dở, lý do và chỗ dễ vấp.

**Cập nhật ngày 27/12/2026, ở bản 5.2.13.** Chỉ cần kho GitHub này là làm tiếp được, không cần máy nào khác.

Vừa đổi sang tài khoản Claude khác thì đọc [Tài khoản mới](tai-khoan-moi.md) trước, trong đó có câu mở đầu, kết nối cần nối lại và toàn bộ file. Trước khi đề xuất gì thì đọc [Người thiết kế](nguoi-thiet-ke.md).

## Tình trạng trong một phút

| | |
|---|---|
| Game | **The Abyss**, chiến thuật theo lượt dưới đáy biển, tiếng Việt và tiếng Anh |
| Bản mới nhất | **5.2.13**. Chơi ngay ở https://gamebien.vercel.app |
| Chơi được gì | Trọn Vùng 1: năm phút đầu, ba chuyến nuôi, năm dạng, trận Kẻ Nuốt. Thêm ba thế cờ và buổi tập đánh |
| Kế tiếp | **5.3.1, hình Vùng 2. Đang dừng**, chỉ làm khi người thiết kế bảo đi tiếp |
| Đang chờ | Người thiết kế chơi và góp ý từ 5.2.6 tới 5.2.13. Cổng Bản 3 và cổng Bản 4 cần người thật. Câu hỏi ở [Chờ người thiết kế quyết](lo-trinh.md#chờ-người-thiết-kế-quyết) |
| Số kế tiếp | Quyết định D-104, lỗi L-035, việc 91 |

## Bắt đầu từ GitHub trên một máy mới

1. `git clone https://github.com/ngq3076/GameBien.git`. Bản 5.2.13 nằm ở nhánh `claude/project-thread-94qyou` (PR 2) cho tới khi được nhập vào `main`. PR đó gộp sẵn PR 1. Trước khi làm thì xem PR đã nhập chưa, rồi rẽ nhánh từ `main` mới nhất.
2. Đọc theo thứ tự: [CLAUDE.md](../CLAUDE.md), [Lộ trình](lo-trinh.md), trang này, [Kiểm thử](kiem-thu.md). Việc đụng tính năng nào thì đọc `design.md` của nó. Không cần quét cả dự án.
3. Cài Godot 4.8 bản thường và bộ mẫu xuất Web, cả hai ở github.com/godotengine/godot-builds. Đặt `GODOT_BIN` trỏ tới file chạy Godot. Cần thêm Python 3 với Pillow và numpy, Node với Playwright, và `npm i backlog.md`.
4. Mở dự án một lần cho Godot dựng hình: `$GODOT_BIN --headless --path game --import`.
5. Chạy ba lệnh dưới. Đúng thì cả hai bộ kiểm báo 0 hỏng, và file chơi nặng chừng 24,7 MB.

```
python3 tools/kiem_tra.py                                  # chừng 5 phút, chạy trước mỗi commit
CHROMIUM=<file chạy Chromium> python3 tools/kiem_sau.py 2  # chừng 10 phút, chạy trước mỗi lần giao
python3 tools/dong_goi.py                                  # ra build/NamPhutDau.html
```

Trên Windows thì gõ khác, xem [Trên laptop cũ](tai-khoan-moi.md#trên-laptop-cũ). Đừng chạy hai bộ kiểm cùng lúc. Làm việc bằng Claude Code thì mở thư mục rồi gõ **làm tiếp**.

## Thứ không nằm trên GitHub

Thiếu những thứ này vẫn chơi, sửa và đóng gói được game.

| Thứ | Đang ở đâu | Lấy lại bằng cách nào |
|---|---|---|
| File chơi `build/NamPhutDau.html` | Bản mới nhất ở nhánh `web`, tên `index.html` | Chạy `tools/dong_goi.py`. Bản cũ thì chuyển tới mã trong [bảng dấu mốc](lo-trinh.md#mỗi-khi-xong-một-mốc) rồi đóng lại |
| Nhãn git (`ban-1` tới `ban-5.2.12`) | Chỉ trong `GameBien.zip` và gói `1-ma-nguon-du-nhan.zip` ở kho file dự án | Dùng bảng dấu mốc, mốc nào cũng có mã |
| 46 gói tài nguyên mở, chừng 500 MB | Kho file dự án trên Claude cũ. 44 gói đã đóng vào zip mang theo | [Cách lấy ra](tai-nguyen.md#cách-lấy-ra). Trang đó ghi nguồn, giấy phép và mã của từng gói |
| Tiếng tải từ Freesound, chừng 435 MB | Trên laptop của người thiết kế, thư mục `source` của dự án cũ | [Mười hai file Freesound](tai-nguyen.md#mười-hai-file-freesound). Game chưa dùng tới. Đừng đưa vào git |
| Ảnh render trung gian của Vùng 1 | Không giữ | Chạy lại các script trong `art/zone_1/`, cần Blender. Hình đã xong thì có đủ trong `game/art/zone_1/` |
| Ảnh vẽ thử lúc duyệt | Kho file dự án trên Claude, các thư mục `ban-*-nhap/` | Không cần để làm tiếp. Bản được duyệt đã vào game hoặc vào `docs/` |
| Bản thảo thiết kế đầu tiên (Word) | Kho file dự án trên Claude | Không cần, đã tách vào `docs/features/` và [Kho](kho.md) |

Gói mang theo đã đóng sẵn, xem [Toàn bộ file](tai-khoan-moi.md#toàn-bộ-file). `GameBien.zip` cũ trong kho file dự án còn dừng ở 5.2.12. **Khác nhau thì theo GitHub.**

## Quy trình duyệt mới, từ 27/12/2026

Mỗi việc duyệt **một lần** rồi làm tới lúc giao. Không quay phim, không dựng trang duyệt riêng (D-096). Chi tiết ở [Bậc 1](../CLAUDE.md#bậc-1-tự-tìm-cách-nêu-duyệt-một-lần-rồi-làm-tới-lúc-giao).

## Đang dừng: xong 5.3.0b, chưa bắt đầu 5.3.1

Người thiết kế duyệt lần hai ngày 26/12/2026 và dặn: **chưa sửa, cũng chưa phác thảo gì thêm**. Vì vậy chưa vẽ Vùng 2. Đợi người thiết kế bảo đi tiếp rồi mới mở 5.3.1.

- Đọc trước: [Thứ tự ưu tiên](../CLAUDE.md#thứ-tự-ưu-tiên), [Cả đàn qua tầng](features/ca-dan/design.md), [Thứ tự làm một map](features/ban-do/design.md#thứ-tự-làm-một-map), [Vùng 2](features/ban-do/vung-2.md).
- Vùng 1 giữ nguyên, người thiết kế nói đã ổn.
- Mô hình ở `tools/mo_hinh_map/`: `dan.js` là luật, `dan_toan.js` tính đường, `dan_kiem.js` soát, phiếu ở `map-2-dan/`. Chạy ba tầng cùng lúc cho nhanh.
- Ba chỗ [còn hở](features/ca-dan/design.md#còn-hở-phải-giải-trước-khi-vào-game): lối quay về của đội trinh sát hơi yếu, mô hình chưa có trận trùm, chưa có bước lên bậc 4. Thêm một chỗ của truyện: Lưỡi Hái nằm sẵn ở I1 chứ không lần tới cửa tổ nữa.
- Chín phiếu bản ba ở `map-2/` chỉ còn để thử phép tính, `kiem_tra.py` vẫn chạy chúng.
- Đã từng phác bố cục tự nhiên từ phiếu để nói luật D-087, xem [hai ảnh phác](features/ban-do/vung-2.md#ảnh-phác-bố-cục). Script ở `tools/mo_hinh_map/bo_cuc/`. Đó là phác bố cục, **không phải hình đã duyệt**, và dùng phiếu cũ 22, 30, 34 ô.
- Khi ô đã có vị trí thật thì thêm dòng `gấp A B C` vào phiếu (D-098) rồi chạy lại `dan_kiem.js`.
- Mồi có vỏ làm Rễ Xương và Hàm Cát đi khác nhau. Bỏ vỏ thì hai dạng đi y hệt.

## 5.2.13, The Abyss, hai thứ tiếng

Nguyên văn: "tên game là The Abyss", "màn hình giao diện game lúc vừa tải xong, sẽ có màn hình trống và 1 nút Khởi động", "phần tiếng anh dịch sao cho hay sát với concept game". Người thiết kế miễn duyệt riêng lần này. D-102, D-103.

- `systems/tongue.gd` giữ tiếng đang dùng. Chữ đọc qua `Words`, tên riêng thì `DataFiles.read` đắp `names_en.json` lên trên dữ liệu gốc. **Đừng so tên trong code**, so mã.
- Câu có chỗ điền thì dùng `Words.fill`, đừng dùng `.format`: chỉ `fill` mới biết số ít số nhiều và chữ "the" giữa câu.
- Bảng tên trong `names_en.json` phải dài bằng bản tiếng Việt, để cùng seed ra cùng một ván.
- Đổi tên game mà vẫn đọc được ván cũ là nhờ `config/custom_user_dir_name` trong `project.godot` trỏ về thư mục tên cũ. **Đừng xóa dòng đó.**
- Thử tiếng Anh trên máy: thêm `lang=en` sau `--`. Trên bản Godot thường, không chọn gì thì luôn là tiếng Việt.
- Hình hướng dẫn tiếng Anh ở `art/how_to/page_N_en.webp`. Trang 6 không có chữ nên dùng chung. Đổi giao diện thì chụp lại cả hai tiếng.
- File chơi còn chừng 24,7 MB trên mức 25. Vùng 2 phải nén bớt trước.

## 5.2.12, nọc, lao, hù dọa

Nguyên văn: "t cần độ ưu tiên của nọc lên trên", "chỗ góc cua khúc khuỷu không thể lướt liên tiếp 2 ô", "mỗi con boss có mỗi kiểu hù dọa khác nhau", "bản con cá ban đầu ở góc từ trên xuống và khi bị cắn lật ngang". Duyệt một lần ngày 27/12/2026. D-097 tới D-100, L-033, L-034.

- Nọc: luật ở `systems/hunters.gd` (`poisoned`, `scare`), gọi từ hai chỗ trong `systems/turn.gd`: ngay sau khi nọc trôi, và đầu lượt của bầy khi nọc được thả ngay trên đầu nó. `luat.js` làm y như vậy, sửa một bên thì sửa cả hai.
- Lao: `SHARP` trong `turn.gd`, góc ở `board.bend`. Phiếu map ghi khúc gấp bằng dòng `gấp A B C`, không ghi thì coi như không khúc nào gấp. Phiếu Vùng 2 chưa có dòng này vì chưa có vị trí thật của ô: dựng map thật xong thì xuất ra rồi chạy lại `dan_kiem.js`.
- Con cá: `ui/fish_view.gd`, biến `roll` từ 0 (nhìn từ trên) tới 1 (nằm nghiêng). Kênh lam của màu đỉnh là số hiệu để `strand.gdshader` biết đang vẽ vây hay mắt, nên **đừng nhân màu** cho nó, chỉ đổi độ trong.
- Kẻ Nuốt hù dọa: `menace` ở `ui/stuck_boss_view.gd`, máy quay ở `_show_menace` trong `ui/stage.gd`. Cảnh chạy lúc người chơi đã bấm được, nên chỗ nào trả máy quay về phải xem `boss.scaring`.
- Hoa Nọc đổi đáp án ở thế cờ 2 và 3, đáp án nằm trong `tests/test_puzzles.gd`.

## 5.2.11, vì sao đàn dừng ở 5 con

Nguyên văn: "thuật toán sinh chỗ này k cần sửa mà cần 1 lời dẫn tại sao vùng nước này chỉ sinh ra tối đa 5 con". Duyệt cả hai lần ngày 27/12/2026. D-095.

- Lời ở `guide.full`, `guide.full_eat`, `machine.full`. Luật nói ở `ui/guide.gd`, hàm `_why_full`, câu nào nói rồi thì nhớ trong `told` và lưu theo ván.
- Đừng viết "vùng nước này chỉ nuôi được 5 con": về tổ xong, ba nhóm cùng lớn ngay trong Vùng 1. Lý do đúng là cùng một thân thì tranh cùng một thứ mồi.
- "M7" trong dòng máy ghi là tên cố định, không phải số mùa.

## 5.2.10, bốn chỗ sau khi chơi thử 5.2.9

Nguyên văn: "tiến hóa mai đá lên 6 con nhưng khi ra trận chỉ còn 5", "tôi xếp quân k được, k biết xếp bằng cách nào", "Chỉ điều chỉnh và tối ưu những phần này thôi, k động các phần khác". Duyệt cả hai lần ngày 26/12/2026. D-090 tới D-093, L-030 tới L-032.

- Mồi: `systems/food.gd`. Xúc xắc chỉ hỏi ván, mùa, con thứ mấy, nên xem trước và lùi mùa vẫn đúng. `tools/mo_hinh_map/luat.js` tung y như vậy, sửa một bên thì sửa cả hai.
- Xếp quân: `systems/line_up.gd` giữ hết luật bấm, màn hình chỉ vẽ lại. Bài học chỉ gợi ý, đừng khóa cú bấm nào nữa.
- Tốc độ: `ui/tempo.gd`. Chỉ nó và `passage.gd` được đổi `Engine.time_scale`, `kiem_tra.py` canh chỗ này.
- Kẻ Nuốt mắc kẹt: `ui/stuck_boss_view.gd` là thân, `ui/rim_view.gd` là miệng hố và đá vỡ. Rung khung hình đi qua `camera.offset`.
- Mức 5 con và biển ngừng sinh mồi **chỉ áp cho Vùng 1** (D-094). Mô hình Vùng 2 giữ như phiếu đã duyệt. `food.gd` đang chạy cho mọi chuyến nuôi, nên khi đưa Vùng 2 vào game thì đừng dùng lại nó.

## 5.2.9, năm mức đồ họa

Nguyên văn: "tôi cần tối ưu đến các đời máy cũ hơn nữa", "Rất cao cần đẹp hơn nữa", "cập nhật quy tắc thiết kế đồ họa cho map để ở các bản sau sẽ thiết kế đầy đủ các mức đồ họa". D-079, trang [Mức đồ họa](features/do-hoa/design.md).

- Bảng mức ở `ui/looks.gd`. Mức Nhẹ và Rất nhẹ vẽ nền một lần vào ảnh rồi đọc lại (`sea_view.gd`, hàm `_bake`), nên đổi nền thì phải vẽ lại ảnh đó.
- Mọi shader đáy biển dùng chung `sea_floor.gdshaderinc`. Phần riêng của Rất cao nằm trong `#ifdef RICH`, sửa ở đó thì mức khác không đổi.
- Đá nhô khối dựa vào bề cao đã làm mượt ở kênh lam, hàng cuối của `ground.png`. Dùng bề cao chưa làm mượt thì đá bị xé thành vệt.
- `#dohoa=4` ở cuối địa chỉ ép một mức. `thu_trinh_duyet.js muc=1,5,2,3,4` mở từng mức, đo độ sáng so với mức Cao, thử cả lúc card sập.
- Đo trên máy không card thì Rất cao nặng gấp đôi Cao. Chưa ai thử trên card đời cũ thật.

## 5.2.8, hết màng xanh và tông tối

Nguyên văn: "sao cái map của tôi trông như bị lóe xanh vậy", "tôi cần nó có cảm giác là một vùng nước nhỏ sâu dưới biển hơn". D-078, L-029.

- Shader nào cũng chỉ được dùng nhiều nhất bảy ảnh. Card thật thường có 16 chỗ, Godot giữ riêng mấy chỗ, thừa thì ảnh vẽ sai mà không báo gì.
- Ảnh nhỏ của đáy biển gộp trong `art/water/ground.png` và `art/water/dust.png`. Nguồn và cách gộp ở `tools/nen_bien/dung.py`. Đổi ô hay lối trong `zone_1.json` thì chạy lại nó.
- Thử trình duyệt luôn ép về 16 chỗ và đo độ sáng.

## 5.2.7, xếp quân và sáu chỉ số

Nguyên văn: "mỗi dạng tiến hóa sẽ có cách đối phó khác nhau với Kẻ Nuốt, nhưng khi đánh thật phải xếp đầy đủ quân, sẽ có lỗ hỏng logic". D-072 tới D-075.

- Phần chặn đòn chỉ tính ở `systems/cover.gd`. Màn xếp quân và trận thật cùng hỏi nó, nên số trên màn hình luôn là số trận sẽ dùng. Bảng sáu chỉ số ở `stats.json`.
- `boss_battle.gd` viết đè gần hết `battle.gd` ở phần tính một nhịp. `battle.gd` vẫn là trận thường, khớp với `tools/tran_dau.py`, đừng sửa nó vì trận trùm.
- Từ đây chỗ đứng (`places`, `Roster.picked`) ghi bằng **tên dạng**, không bằng tên thân. Ván lưu lên bản 5.
- Tổ năm nhóm: `slots`, `spare`, `want` của `Roster`, luật ở `Trips`. Đọc nhóm nào đang có thì dùng `Trips.stock`, đừng đọc thẳng `slots`.
- Chuyến nuôi thêm: `Kins.only` làm mọi chỗ chọn dạng chỉ còn một dạng.
- `Roster.drilled` nhớ đã qua bài học xếp quân. Phim: `film_battle.gd` có `learn=yes`, `nest=yes`, `film_trip.gd` có `extra=`.
- Đổi số trận thì đo lại bốn đội, năm đội hình, 4 và 5 con, cả lúc bấm mãi một nút. Chỉ đo 4 con thì không thấy lỗ hổng của 5 con (L-027).

## 5.2.6, map mới, địa hình, giọng lời

- Đất của từng ô nằm ở `zone_1.json`. Thân nào sống ở đất nào nằm ở `kins.json`. Mồi chuyến nuôi nằm ở ba file `trip_*.json` và **ba file phải giống nhau**, chỉ khác thân và khung nhìn.
- Thứ tự nuôi chỉ có một chỗ quyết định: `Trips.ORDER`. Buổi tập trong `boss.json` mục `lessons` chỉ được dùng đòn của nhóm đã nuôi, đổi thứ tự thì đổi theo.
- `ui/map_tour.gd` là năm trang hướng dẫn bản đồ và cả bảng nhỏ lúc Toàn cảnh. `Roster.shown_map` nhớ đã xem chưa. Bảng nhỏ phải để chuột đi xuyên qua.
- `Hud.kept` là những chỗ đang chờ bấm, phao ở mép né ra (L-025).
- Ván lưu của 5.2.5 đang đi dở một chuyến thì về bảng đội (`moved: "map"`), nhóm đã nuôi giữ nguyên.
- Đổi luật map thì chạy `tools/mo_hinh_map/chay.sh`, phải ra lệch 0. Đổi hình vùng 1 thì chụp lại `mini.webp` và hình trang 2, 3, 4, 5, 10 của sách hướng dẫn.

## 5.2.5, cảnh mẫu của chiêu thành ba khung

Nguyên văn: "cái ô ở giữa là j, lâu lâu nó thấp thoáng nhấp nhá. phải để rõ ràng chứ". Vẽ thử trước, duyệt rồi mới làm (D-066).

- `ui/skill_film.gd`: mỗi khung là một bước, `_lay` nói ai ở đâu và nước có gì, `_draw_over` vẽ mũi tên. Cả ba luôn hiện, sinh vật chỉ bơi tại chỗ, không diễn lại từ đầu.
- Câu dưới khung chỉ được hai dòng. Dài hơn thì thẻ mừng tràn khỏi màn hình: thẻ cao nhất đang là 667 trên 720. `test_skill_film` canh.

## 5.2.4, đặt tên, thế cờ đủ dạng, tờ mô tả chiêu

Nguyên văn: "Cần thêm 1 giao diện đặt tên khi nó tiến hóa thành con đầu đàn, chỉ đặt tên 1 lần là đủ. ở màn 3 thế cờ cần có đủ các dạng người chơi đã thực sự tiến hóa ra. cơ chế và mô tả chiêu thức cần rõ ràng hơn". Vẽ thử trước, duyệt rồi mới làm (D-063 tới D-065).

- Tên đã đặt nằm ở `Roster.given`, theo thân. `Trips.asks_name` quyết định có hỏi không, `christen` ghi tên, `recognise` trả tên về sau khi lùi mùa. Trước đó con dẫn đầu tên là `Leaders.nobody()`, không để rỗng, vì rỗng nghĩa là đang không có đầu đàn và mất chiêu.
- Thẻ hiện giữa lúc diễn mùa (`TripScreen._cheer`), và `_settle` hỏi bù nếu lúc mọc thân đang không có đầu đàn.
- Đừng sửa chữ trong ô lúc đang gõ: bộ gõ tiếng Việt còn đang ghép dấu. Chỉ dọn tên lúc bấm Đặt tên (`Leaders.tidy`).
- Bàn phím của điện thoại chỉ bật khi `experimentalVK: true` trong `tools/dong_goi.py`. Đã thử bằng Chromium giả làm máy cảm ứng, chưa thử trên điện thoại thật.
- Dạng nào chơi được ở thế cờ: `Forms.raised()`, gộp sổ tiến độ và ván đang lưu. Đổi luật hay chỗ bắt đầu thì chạy `test_puzzles`, nó giải lại cả ba thế với cả năm dạng.
- Ở đâu tạo `PreviewView` riêng thì phải gắn cả `captions` của nó vào, không thì mỗi lần đóng để lại một node.

## 5.2.1 tới 5.2.3, thấy dòng nước

Nguyên văn lần một: "k có hướng dòng chảy của nước nên cảm giác không biết tính toán như nào. thay vì đến tận nơi rồi rê chuột thì bây giờ có vài đường mờ mờ để biểu thị dòng chảy của nước thì tốt".

Nguyên văn lần hai, sau 5.2.1: "nhìn luồng nước quá sáng giống như con j bơi vậy, và nó quá đều quá dày đặc, chỉ cần vài đường mỏng mờ mờ xuất hiện rồi biến mất là được rồi".

Lần ba, sau 5.2.2: "đường nước j có 1 đường, k giống, cần cài đường thành cụm". Vẽ thử ba kiểu, chọn B, nới ra, duyệt B2.

- `ui/current_view.gd` dựng sẵn bảy đường cho mỗi ô, `strands` tách mỗi đường thành chùm theo bảng `STRANDS`. Mỗi lúc chỉ cho một chùm hiện. `_live` lo hiện, nghỉ, đổi đường. `current.gdshader` chỉ vẽ đường đang được chọn. Hướng lấy từ `board.flows_to`, không có bản chép nào khác.
- Đậm nhạt: `CALM`, `BRIGHT`, `MARKED`. Thưa hay dày: `LIFE` và `REST`. `PER_AREA` phải bằng số trong shader.
- Đừng vẽ lại thứ có đầu có đuôi mà chạy: trông như con vật.
- **Từ đây, đổi hình thì đưa ảnh cho người thiết kế duyệt trước (D-062, đầu `CLAUDE.md`).** Mốc 5.3 có vùng mới nên bắt đầu bằng ảnh vẽ thử, chưa viết code.
- Màu đỏ, tím hỏi `BloodView.lying()`, tức là vết đang thấy trên màn hình chứ không phải sổ, vì lúc diễn sổ đã đi trước (L-012).

## Vừa xong: mốc 5.2, luồng chơi cho rõ

Người thiết kế chơi 5.1 mà không biết mình đang làm gì (L-015). Bản này thấy khóa trước rồi mới đi tìm chìa: Kẻ Nuốt nằm chắn Cửa Vực, có ba đòn, mỗi chuyến nuôi một nhóm để đỡ một đòn.

- Luật: [Nuôi đàn](features/nuoi-dan/design.md). Từng màn và câu mẫu: [Từng màn](features/nuoi-dan/man-hinh.md). Quyết định D-056 tới D-060.
- **Các mốc 2.1 tới 5.1 ghi ở dưới là chuyện cũ.** Màn ba nhóm (`second_run`, `run_panel`, `run_guide`, `film_second`) đã bỏ. Khác nhau thì theo mục này.
- Màn nuôi là `trip.tscn` và `ui/trip_screen.gd`, chứa cả bảng đội, mang theo gì, ba chuyến và thế cờ. Luật chuyến ở `systems/trips.gd`, sổ đội ở `state/roster.gd`, mỗi chuyến một file `data/trip_*.json`.
- Ai nói thì qua `voices.gd`, mỗi lúc một giọng. Hiện thẻ thì đặt `_hud.voices.hushed = true`, cất thẻ thì trả lại. Mỗi màn chỉ một nút chính, tạo bằng `Buttons.make_main`, `watch.gd` canh.
- Luật vẫn chơi được nhiều nhóm một lúc, để dành cho Vùng 2. Vùng 1 không dùng nữa.
- Người mới (`tests/newcomer.gd`) đọc hết chữ rồi chỉ làm điều màn hình mời, từ màn đầu tới lúc hạ Kẻ Nuốt mất chừng 13 phút, thua một trận thì chừng 20 phút. Chỗ nào không có lời mời thì nó in "PHẢI ĐOÁN". Đó là máy: nó biết chỗ nào thiếu lời mời, không biết người chơi có hiểu và có thấy vui không. Câu đó phải nhờ người lạ.
- Máy chạy không màn hình mở cửa sổ vuông 64 điểm, nên phép thử nào bấm theo tọa độ thì gọi `Hand.real_window` trước.
- Đổi hình con trỏ thì Godot tự gửi thêm một sự kiện chuột ở chỗ cũ. Phép thử dời chuột đúng hình đó thì cú dời bị đè mất.
- File html 24,2 MB, quá 25 là không chép sang máy người thiết kế được. Màn mới thì dùng lại hình đã có.

## Vừa xong: Bản 1

Nguyên văn: "t cần một dự án thực sự chứ plan cao xa quá mà ra dự án không xứng, lệch, nhỏ và thô hẳn so với plan thì không được. Giờ bạn là kỹ sư trưởng rồi, tôi chỉ là trợ lý góp ý thôi."

- `soi_hinh.py` đạt cho cả ván. Trước đó đàn chìm ở đoạn kết vì đèn vàng của tổ nằm trên vàng của đàn. Nay đèn của đàn nhường cho tổ, và máy quay chừa chỗ cho đàn.
- Mép máu sáng hơn, để người mù màu đỏ còn thấy đám máu ở Cửa Vực.
- Chạm màn hình đã được máy thử trọn ván, nằm luôn trong `kiem_tra.py`. Chưa thử bằng ngón tay thật trên điện thoại.
- `film.gd` chỉ vẽ quanh lúc chụp nên soi cả ván còn hơn một phút khi chia bốn đoạn bằng `skip` và `until`.

- Người dẫn đường (`game/ui/guide.gd`): thêm sau góp ý đầu tiên của người thiết kế. Có phép thử: chỉ làm theo lời dẫn thì tới được Khe Đá mà không bị cắn.

## Mốc 2.1: ba nhóm và điểm thuộc tính

- Luật nằm chung một chỗ với lượt đầu: `turn.gd` nhận lệnh của mọi nhóm, lượt đầu là trường hợp có một nhóm. Sửa luật thì cả hai lượt cùng đổi.
- Lượt hai là `game/second_run.tscn`, vào từ màn kết của lượt đầu, hoặc nút ở màn mở đầu khi đã có điểm. Dùng chung `Stage` và `Hud`. `Stage.many()` là chỗ tách cách diễn.
- `film_second.gd` tự chơi lượt hai, có lời giải mẫu, bấm bừa và chạm. `kiem_tra.py` chạy cả ba.
- Điểm lưu ở `user://tien-do.cfg`. Phần tự kiểm dùng file khác.
- Chọn: bấm ô có nhóm khác đang đứng thì vẫn đặt lệnh rồi chuyển sang nhóm kia. Từng thử coi đó là chọn nhóm, nhưng hai nhóm không đổi chỗ được cho nhau và lời giải của máy không bấm ra nổi.

## Mốc 2.2: đầu đàn có tên

- Luật ở `game/systems/leaders.gd`, số ở `leaders.json`, tên ở `names.json`. Dáng nằm trong `cell.gdshader`, tham số `form`.
- Lượt đầu không có đầu đàn: nhóm có `leader` rỗng và `heir` bằng 0.
- `groups[i].leader` rỗng thì nhóm không dùng được chiêu.
- Tên trên màn hình lấy từ `flock.title`, không lấy thẳng từ luật, vì luật tính xong cả mùa trước khi diễn.

## Mốc 2.3: hai phái đầu

- Mũi Lao không cần nút: `turn.reach()` trả thêm những ô cách hai ô, bấm vào là lao. Rễ Xương dùng lệnh `Turn.CLEAN` thay cho tên ô.
- Chỗ nào cần biết nhóm sẽ đứng ở đâu thì hỏi `turn.targets()`, đừng đọc thẳng `orders`, vì lệnh có thể là `CLEAN`.

## Mốc 2.4: ba thế cờ

- Một thế là một file `game/data/puzzle_N.json`: chỗ đứng, bầy săn, `need` con, `limit` mùa. Dùng chung `second_run.gd` với lượt hai, chỗ khác nhau hỏi `board.is_puzzle()`.
- Lượt đầu nhận ra bằng `board.is_first_run()`, không còn bằng số nhóm, vì thế cờ cũng chỉ có một nhóm.
- Đáp án nằm trong `test_puzzles.gd`. `Solver.puzzle()` thử hết mọi nước, nên đổi luật hay đổi số mà một thế hỏng thì `kiem_tra.py` báo ngay.
- Thêm thế mới: viết file số, thêm chữ ở nhóm `puzzle` trong `text_vi.json`, thêm tên vào `PuzzleScreen.LEVELS` và đáp án vào phép thử.

## Mốc 2.5: dẫn chơi cho rõ

Nguyên văn: "phần giải thích của game vẫn chưa đủ thuyết phục. người dùng bị mông lung k biết làm j ở màn. cần chi tiết hơn và văn phong tự nhiên hơn. có thêm mục hướng dẫn chơi. TIếp tục phần tiếp theo đi"

- Từng chỉ thêm lời dẫn, vẫn mông lung. Lý do thật: mục tiêu nói một lần rồi mất, tên các chỗ không hiện, câu dặn gọi tên một nơi mà mũi tên chỉ nơi khác, lượt hai chỉ nói bóng gió.
- `planner.gd` tính nước đi, `tip.gd` giữ gợi ý và lý do. Đi theo gợi ý thì về tới tổ mà không bị cắn, `test_tip.gd` canh điều đó.
- Câu trong nhóm `task` có `{place}` thì tên chỗ luôn lấy đúng ô mũi tên đang chỉ.
- Hình của mục Hướng dẫn chơi ở `game/art/how_to/` cắt từ ảnh chụp game. Đổi giao diện nhiều thì chụp lại.

## Mốc 3.1: luật trận ba hàng

- `state/battle_state.gd` giữ trạng thái, `systems/battle.gd` là luật, `systems/fighters.gd` dựng chỉ số. Mỗi lần gọi `battle.play(state, lệnh)` là một nhịp, trả về chuyện đã xảy ra để diễn lại. `state.water` có trước khi ra lệnh, để người chơi đọc dòng nước.
- Phép thử không so tỉ lệ mà đánh lại đúng 1.000 trận: Python ghi mọi lần tung vào `tests/battles.json`, game dùng lại các lần tung đó. Đổi luật ở `tran_dau.py` thì chạy `python tools/tran_dau.py mau`, `kiem_tra.py` sẽ nhắc nếu quên.
- Người chơi cầm lệnh thì đặt `state.auto_flank[0] = false`, không thì quân tự vòng sườn dù đang bảo Giữ.
- Giác quan và hệ đã có chỗ trong luật trận nhưng `fighters.gd` chưa dựng chỉ số cho chúng, vì tới Bản 5 mới dùng.

## Mốc 3.2 và 3.3: Kẻ Nuốt

- `systems/boss_battle.gd` nối thêm vào `battle.gd`: `state.move` là đòn sắp ra, `answer()` là lệnh khắc, `threatened()` là hàng sắp trúng. Số ở `boss.json`.
- `ui/battle_screen.gd` giữ nhịp trận, `arena_view.gd` diễn, `battle_panel.gd` là nút và thanh, `battle_coach.gd` là lời dẫn và Gợi ý. Con trùm là `boss_view.gd`: mỗi dáng là bảy điểm từ đầu tới đuôi trong `POSES`, muốn dáng mới thì thêm một dòng.
- `film_battle.gd` tự đánh bằng nút trên màn hình, `kiem_tra.py` chạy ba trận.
- Tiếng của ba đòn đang mượn tiếng có sẵn, đổi cao độ. Chưa ai nghe bằng tai.

## Mốc 3.4: đầu đàn hóa hình

- `Progress.risen()` giữ {dáng: tên}. Dáng 1, 2, 3 cũng là hàng trước, giữa, sau trong trận và nhóm 1, 2, 3 ở lượt hai.
- Dáng mới vẽ bằng `crest.gdshader`, một tấm riêng sau lưng đầu đàn, do `CellGroupView.risen` điều khiển. Cảnh hóa hình ở `arena_view.rise()`.
- `flock.title` vẫn là tên trần để so với luật. Danh hiệu chỉ ghép vào lúc hiện chữ.

## Miệng Kẻ Nuốt (3.4.1)

- Một shader riêng, `maw.gdshader`, mọi thứ theo `gape` từ 0 tới 1. Dưới 0,42 thì lộ hàng răng cài chéo của lúc ngậm.
- Nó che đầu, nên miệng há to nhất chỉ dùng cho đòn Nuốt. Cú lao há nửa vời để không lẫn hai đòn.

## Mốc 4.1: một mạch từ đầu tới cuối

- `Journey` (state/journey.gd) giữ đội hình và giờ bắt đầu, chỉ trong lúc mở game. Lưu xuống máy là việc của 4.2.
- `BossBattle.muster()` đổi ba nhóm thành ba hàng. `Journey.crew` rỗng thì là đánh thử.
- Cảnh sau Cửa Vực: `door_view.gd`, `husk.gdshader`, do `arena_view.enter_door()` và `battle_screen._through_door()` điều khiển.
- Quay thử: `film_trip.gd`, `film_battle.gd crew=5,4,5 door=yes`.

## Mốc 4.2: lưu game

- `SaveGame` (state/save_game.gd) tự ghi sau mỗi mùa ở hai lượt và mỗi nhịp đánh Kẻ Nuốt. Thế cờ và trận đánh thử thì không lưu.
- Hai file ở `user://`: `luu.json` và `luu-truoc.json`. Có mã kiểm; bản mới nhất hỏng thì dùng bản trước, và màn đầu nói rõ.
- Trên trình duyệt, file được chép xuống máy sau đó một chút. Máy mây không có card đồ họa thì chậm tới vài giây, nên thử tắt mở bằng Chrome ở đó phải đợi rồi mới tải lại trang.
- `RunState` thêm mục mới thì ván cũ vẫn đọc được, mục thiếu lấy giá trị mặc định. Đổi nghĩa một mục đang có thì tăng `VERSION` và thêm bước trong `_upgrade()`.
- Trận chỉ lưu hạt giống và các lệnh, mở lại thì đánh lại từng lệnh. Vì vậy đổi số trong `boss.json` sẽ làm trận đang dở ra khác đi.
- Thử: `film_save.gd at=trip2:5`, `at=battle:3`, `at=battle:99`, `at=first:6`.

## Mốc 4.3: mạch nuôi đàn và đội hình

Nguyên văn: "cần tiến hóa nhiều dạng hơn để đánh và phải đáp ứng đủ số lượng. Phải đảm bảo logic từ đầu đến cuối", và "xếp quân có thể xếp đội hình với nhiều hình dạng đội hình tùy đối thủ nữa chứ k hẳn chỉ là 3 hàng".

- Mốc này thay nhiều chỗ của 2.x tới 4.1 ghi ở trên. Khác nhau thì theo mục này và [Nuôi đàn](features/nuoi-dan/design.md).
- Chặng hai nhận ra bằng `board.is_growing()`. `kins.watch()` đếm trong mùa, `kins.settle()` cho mọc thân và lên phái ở cuối mùa. `turn.fit(group)` là đủ sức vào tổ chưa.
- Khép tổ là lệnh `Turn.SEAL`. Lệnh tại chỗ nào cũng phải nằm trong `Turn.SKILLS`.
- `Journey` giữ `flock` (số con của chặng một), `crew` (ai ra trận) và `base` (đàn lúc vừa về tổ). Thua thì `turn.regroup(base, số con còn)` dựng lại chặng hai.
- `Progress.risen` đã bỏ. Không có gì mang từ ván này sang ván khác, trừ thế cờ đã giải và tên những con đã mất.
- Đội hình: `formations.gd` và `formations.json`. Đòn của trùm chỉ ghi `kind` là bite, sweep hay charge, `best_for()` tự tính hình nào hợp.
- Trận thật: `battle_screen._left` đếm giây, hết thì `give(Battle.NONE)`. Buổi tập là `BattleScreen.drill`, luật nằm ở `battle.practice`.
- `planner.gd` lúc nuôi đàn chỉ nhìn trước 6 mùa rồi chấm điểm bằng `_unripe()`. Không ra đường yên thì tìm lại lần hai, rộng hơn và chịu bị cắn.
- File lưu lên `VERSION` 2. Ván cũ ở chặng hai trở đi báo là của bản khác.
- Hai con cá bị thương phải có chu kỳ khác nhau, xem chuyện 9 và 10 mùa ở trang Nuôi đàn.
- Chạy một phần phép thử: thêm `-- only=test_boss`, hoặc `-- part=2/4`.

## Còn lại

Không có việc nào đang dở. Việc kế là 5.3.1, đang dừng, xem [Đang dừng](#đang-dừng-xong-530b-chưa-bắt-đầu-531).

Cần người thật: cổng Bản 3 (việc 60), hai tiêu chí của việc 61 (chơi hết bao lâu, không đoạn nào quá 3 phút mà không có chuyện mới), cổng Bản 4 với năm người lạ (việc 64). Chưa ai nghe tiếng bằng tai, chưa thử trên điện thoại thật và card đồ họa đời cũ.

## Mốc 4.4: nhạc từng phái

- Luật và lý do ở [Âm thanh](features/am-thanh/design.md). Nhạc cụ thu thật lấy từ kho mở, câu nhạc soạn bằng `art/sound/build_music.py`.
- Bài học: bản thu đầu cho thấy ván nào cũng căng suốt, vì lấy bầy săn gần bất kỳ nhóm nào. Giờ tính theo nhóm đang chọn, nhóm khác chỉ nghe thoáng qua.
- Nghe thử không cần loa: chạy `film_trip.gd` với `--write-movie x.avi` thì Godot ghi cả tiếng, rồi soi phổ bằng ffmpeg.
- File chơi phải dưới 25 MB thì mới chép được từ máy mây sang máy người thiết kế. Bản 4.4 lên 27 MB, nên 4.4.1 đổi cách nhét dữ liệu (7 bit một chữ thay cho base64), còn 23,8 MB. Bản 5 thêm một vùng nữa thì phải tính tiếp: bớt hình nền hoặc hạ chất lượng nhạc.
- Kế tiếp là cổng Bản 4, việc 64: năm người lạ chơi thử. Việc này cần người thật.

## Mốc 4.5: tối ưu

- Cả biển vẽ vào một khung hình riêng rồi `Lens` mới chiếu lên màn hình. Máy yếu thì `Pace` hạ độ nét của khung đó từng nấc, chữ và nút vẫn sắc. Chữ tên chỗ do `PreviewView.captions` vẽ, đứng trước tấm kính.
- Hạ độ nét mà không nhanh hơn thì `Pace` trả lại như cũ, vì khi đó chỗ chậm không nằm ở phần vẽ.
- Trước đây tốn nhất là quầng sáng: mỗi hình phải chép lại cả màn hình rồi thu nhỏ. Giờ lấy từ ba khung nhỏ có sẵn.
- `draw_circle` và `draw_line` thì mỗi nét một lượt vẽ. Vẽ nhiều chấm hay nét ngắn thì dùng `Soft`.
- Thứ ở ngoài khung hình thì không vẽ, và shader nào phủ rộng thì bỏ ngay phần trống bằng `discard`. Làm sinh vật mới cũng theo hai điều này.
- Bấm F3 trong game để thấy số hình mỗi giây và độ nét đang dùng. Máy mây không có card đồ họa, nên con số trên máy thật phải nhờ người chơi đọc.
- Phim soi hình đặt `Lens.pace.filming = true` để luôn nét nhất, nếu không thì máy mây chậm làm hình mờ.
- Font chữ đã rút về một độ đậm. Muốn chữ đậm thì phải lấy lại bản gốc.

## Mốc 4.6: quy trình kiểm thử

- Cách làm ở [Kiểm thử](kiem-thu.md), lỗi đã gặp ở [Sổ lỗi](so-loi.md). Trước khi giao bản nào cũng chạy `tools/kiem_sau.py`.
- Đổi màn thì gọi `Passage`, đừng gọi thẳng Godot. Lựa chọn vừa hiện giữa màn thì gọi `Buttons.shield`.
- Node tạo sẵn trong biến mà gắn vào màn sau thì màn đó phải gọi `Tidy.sweep` lúc rời đi.
- Đổi số bản ở `config/version` trong `project.godot`, màn đầu và báo lỗi F8 lấy số từ đó.

## Mốc 4.7: góc nhìn

- Luật ở [Góc nhìn](features/goc-nhin/design.md): góc nhìn là của người chơi. Game chỉ mượn cho cảnh truyện và chuyện lớn ngoài khung, xong thì trả đúng khung cũ.
- Tay lái là `game/ui/helm.gd`, máy quay là `sea_view.gd`, bản đồ nhỏ là `mini_map.gd`. File khác mà ghi vào `sea.look` hay `sea.zoom` thì `kiem_tra.py` báo hỏng.
- `sea.stiff` là tay người đang cầm, máy đi đúng theo tay. Buông ra thì lò xo `glide` lo phần còn lại.
- Đặt mới lớp nào đọc vị trí biển ngay trong hình thì phải chạy sau `SeaView` (thứ tự -10), nếu không chữ đi sau biển một hình.
- `mini.webp` chụp từ game. Dựng lại nền vùng 1 thì chụp lại.
- Kiểm lúc được lúc không thì đừng chạy lại cho qua. Lần này dấu vết chỉ ra engine sập ở luồng tiếng (L-010).

## Mốc 5.1: Hàm Cát và Hoa Nọc

- Luật ở [Phái hệ](features/phai-he/design.md): Trườn và Vòm mỗi thân hai ngả, việc nào xong trước thì theo phái đó. `Kins.next_kin` là chỗ duy nhất quyết định, bảng góc trái chỉ hỏi nó.
- Chiêu mới là `Turn.TRAP` và `Turn.VENOM`. Thêm chiêu thì ghi vào `Turn.SKILLS`, máy gợi ý tự biết thử.
- Nọc là vết thứ hai, đi chung luật trôi với máu trong `traces.gd`. Ô có nọc thì bầy săn không vào và không ai ăn được.
- `traces.gd` sửa thẳng lên sổ. Phần vẽ nào muốn giữ máu hay nọc của mùa trước thì phải `duplicate()` (L-012).
- Lời giải mẫu thứ hai nằm ở `OTHERS` trong `film_second.gd`, 26 mùa, ra Hàm Cát và Hoa Nọc.
- Phao ở mép màn hình dò chỗ trống dọc mép. Thêm bảng mới thì chỉ cần cho vào `Hud.crowded`.
- Cổng Bản 4 cần năm người lạ nên vẫn mở. Bản 5.1 làm trước vì không cần vẽ vùng mới (D-055).

## Đã định trước đây, nay đổi

| Từng định | Nay | Vì sao |
|---|---|---|
| Mười chặng, 46 việc, map xám trước | Bảy bản, bản nào cũng mở lên chơi được. Việc cũ ở `backlog/archive` | Có 43.000 chữ thiết kế mà mới 62 dòng code |
| Bản đầu có Vết và Cơ quan | Bản 1 chỉ có Vết, Cơ quan sang Bản 5 | Lõi phải vui trước rồi mới thêm |
| Ván đầu từ 8 giờ, chín phái | 60 tới 90 phút một vòng, 5 phái, 2 vùng. Phần còn lại ở [Kho](kho.md) | Mỗi tuần có 8 giờ, chỉ làm đẹp được chừng đó |

## Đã chọn gì, vì sao không chọn khác

| Đã chọn | Thay vì | Lý do |
|---|---|---|
| Lõi là bàn cờ nước, cho thấy trước mùa sau | Quản lý bầy hàng trăm con | Máu trôi và kẻ săn theo máu là ý riêng nhất của game, một phút là hiểu |
| Cả vết xuôi một ô rồi phai 1 | Chia đôi vết như sổ cũ | Nhìn đám máu là đoán được mùa sau nó ở đâu |
| Xem trước gọi chung hàm với chơi thật | Tính riêng cho phần xem trước | Game nói trước điều gì thì điều đó phải xảy ra |
| Sinh vật vẽ bằng shader | Mô hình AI 3D | Phát sáng, uốn lượn được, nhẹ. Tripo để dành cho tượng, xác, di tích |
| Nền render sẵn bằng Blender | Vẽ tay, ghép ô | Gần như phim tài liệu, dời một ô là dựng lại được |
| Đỏ sáng hơn, có mép hồng | Đỏ thẫm | Người mù màu đỏ nhìn đỏ thẫm thành đen |
| Đóng thành một file html | File exe | Máy người thiết kế có App Control, có thể chặn exe lạ |
| Giữ Godot, trận đánh ở màn riêng | Web bằng Three.js, đánh ngay trên bản đồ | Claude từng đề xuất, người thiết kế không chọn. Đừng đề xuất lại |

## Chỗ dễ vấp

- Render nền cả ảnh 4K thì hết RAM. `build_sea_floor.py` đã chia 2 × 2 mảnh, mất khoảng 25 phút.
- Ba file `game/art/zone_1/*.import` để nén mất dữ liệu ở 0,92. Để mặc định thì file html nặng gấp đôi.
- Tiếng vòng chỉ bật sau cú bấm đầu, vì trình duyệt cấm bật trước.
- Sửa phần diễn thì chạy `film.gd` với `steps=random:60:7`: nó so màn hình với luật sau mỗi mùa.

## Riêng cho Claude chạy trên mây

- Cài đặt theo [Bắt đầu từ GitHub](#bắt-đầu-từ-github-trên-một-máy-mới). Đẩy lên thì chỉ đẩy nhánh, nhãn bị chặn. Gặp lỗi 403 thì thử thêm `-c push.negotiate=false`.
- Không có màn hình thì chạy Godot qua `xvfb-run -a -s "-screen 0 1280x720x24"`, khoảng 4 tới 5 hình mỗi giây.
- **Chỉ khi chạy trên mây:** người thiết kế có laptop bên cạnh thì chép đè đúng một file chơi `build/NamPhutDau.html` vào thư mục dự án ở đó, dưới 25 MB, không đụng file khác. Mã nguồn trên laptop có thể là bản cũ.
- Bản chơi trên web chỉ cập nhật khi được bảo, cách làm ở [Bản chơi trên web](lo-trinh.md#bản-chơi-trên-web). Máy mây không mở được vercel.app.
- Trang thiết kế để đọc: https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE
