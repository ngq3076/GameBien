# Bàn giao: đọc trang này trước, khỏi quét lại dự án

Đang ở mốc nào thì xem [Lộ trình](lo-trinh.md). Trang này ghi việc đang dở, lý do và chỗ dễ vấp.

**Cập nhật ngày 25/12/2026.** Người thiết kế bảo làm tiếp theo lộ trình, commit sau mỗi mốc lớn, ý mới thì bàn rồi rẽ nhánh phụ.

**Không thấy `docs/lo-trinh.md` ở máy mình?** Đó còn là bản cũ. Bản mới nằm ở https://github.com/ngq3076/GameBien, hoặc trong `GameBien.zip` cạnh thư mục. Mở PowerShell ở thư mục dự án, chạy hai lệnh dưới, xong thì `git status` phải sạch:

```
Expand-Archive ..\GameBien.zip .. -Force
python tools\don_dep.py
```

## Đang dở: mốc 5.2, đang sửa game

Người thiết kế chơi 5.1 mà không biết mình đang làm gì. Luồng mới đã viết vào sổ và được duyệt ngày 25/12/2026, giờ sửa game theo đúng sổ.

- Luồng mới: [Nuôi đàn](features/nuoi-dan/design.md), [Từng màn](features/nuoi-dan/man-hinh.md), D-056 tới D-060. Việc chia thành 70 tới 77 trong `backlog/`, mỗi việc có tiêu chí riêng.
- Tất cả nằm trên nhánh `phu/ba-chuyen-nuoi`. `main` vẫn là 5.1 và là bản người thiết kế đang có.
- **Chưa xong việc 77 thì nhánh này chưa giao được.** Trong lúc làm dở, `kiem_tra.py` có thể báo hỏng phần Godot. Phần sổ, bảng việc và file dữ liệu thì lúc nào cũng phải sạch.

**Dừng ở đây ngày 25/12/2026, sau commit `e97cd00`.** Nhánh chưa chơi được: các màn cũ `second_run.gd`, `run_panel.gd`, `run_guide.gd`, `battle_screen.gd`, `first_minutes.gd` còn gọi luật cũ nên không biên dịch.

Đã xong phần code, có phép thử: luật ba chuyến (70), đội và cách lưu (71), Gợi ý (72). Trên bảng việc ba việc này chưa được đổi trạng thái. Đã có `trip_guide.gd` (lời dẫn), `voices.gd` (mỗi lúc một giọng), `trip_panel.gd` (bốn việc), và chữ nhóm `trip`, `fork`, `cheer`, `board`, `points`, `blow`.

Đã viết nhưng **chưa nối vào màn nào, chưa có phép thử riêng**, mới xem bằng ảnh: `portrait.gd`, `fork_cards.gd`, `cheer_card.gd`.

Làm tiếp theo thứ tự này:

1. `stage.gd`: khung đứng yên lấy từ `"frame": [x, y, độ phóng]` trong `trip_*.json`. Ở 1280×720 là chuyến 1 (2785, 1160, 0.55), chuyến 2 (2600, 690, 0.55), chuyến 3 (2155, 950, 0.43). Máu trôi phải diễn đúng chỗ của nó trong báo cáo, vì lên phái đổ thêm máu sau lúc trôi. Thêm tín hiệu báo từng chuyện vừa diễn để bảng bốn việc đầy dần, tên hai dòng, và Kẻ Nuốt nằm ở Cửa Vực.
2. `trip_screen.gd` và `trip.tscn` thay hẳn `second_run`: chứa bảng đội, mang theo gì, ba chuyến và cả thế cờ. Ai hiện thẻ thì đặt `_hud.voices.hushed = true`, cất thẻ thì trả lại.
3. `roster_screen.gd` (bảng đội) và viết lại `points_screen.gd` theo nhóm chữ mới.
4. `first_minutes.gd`: màn đầu có biển sống, cảnh Kẻ Nuốt chắn cửa, rồi sang màn chuyến nuôi. Gọi `tip.best()` và `tip.played(ô)`.
5. `battle_screen.gd`: lấy quân từ `trips.crew()`, tập ngắn một đòn, nút lệnh có tên nhóm, thua thì `trips.after_battle()` rồi về bảng đội.
6. Chữ cũ còn lại, sáu trang Hướng dẫn chơi (1, 5, 6, 7, 9, 10), rồi robot và `kiem_tra.py`: thay `film_second`, thêm một robot chỉ làm theo lời mời trên màn hình. Xong thì làm việc 77.

Những chỗ đã biết là sẽ vấp:

- `turn.start()` trong bản nháp chưa đọc `groups` của file thế cờ, nên thế cờ đứng sai chỗ.
- Đổi ngả trong tổ khi việc của ngả kia đã đủ thì đổ máu ngay trong tổ. Phải có phép thử cho thấy Bầy Mút không vào tổ, vì giờ chỉ `_flee` trong `hunters.gd` xét tới tổ.
- `_threaten` trong `boss_battle.gd` cấm ra một đòn hai nhịp liền. Buổi tập sau chuyến 1 chỉ có cú nuốt nên phải chừa ra.
- `fit()` trong bản nháp chưa đòi nhóm phải đang có đầu đàn. Sổ thì đòi, nếu không nút lệnh trong trận sẽ không có tên.
- Chú thích đầu `kins.gd` còn ghi Hàm Cát cần nước sạch.
- Con đi đầu mỗi chuyến lấy tên trong nhóm `wave` của `names.json`. Bỏ tên "Sóng Đánh" ở đó, vì giờ không còn con sóng nào đánh tan đàn.
- File lưu lên `VERSION` 3, luật chuyển ván cũ ở bảng Tình huống xấu của trang Nuôi đàn.
- File html đang 24,2 MB, quá 25 là không chép sang máy người thiết kế được. Màn mới thì dùng lại hình đã có.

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
- Quay thử: `film_second.gd onward=yes`, `film_battle.gd crew=5,4,5 door=yes`.

## Mốc 4.2: lưu game

- `SaveGame` (state/save_game.gd) tự ghi sau mỗi mùa ở hai lượt và mỗi nhịp đánh Kẻ Nuốt. Thế cờ và trận đánh thử thì không lưu.
- Hai file ở `user://`: `luu.json` và `luu-truoc.json`. Có mã kiểm; bản mới nhất hỏng thì dùng bản trước, và màn đầu nói rõ.
- Trên trình duyệt, file được chép xuống máy sau đó một chút. Máy mây không có card đồ họa thì chậm tới vài giây, nên thử tắt mở bằng Chrome ở đó phải đợi rồi mới tải lại trang.
- `RunState` thêm mục mới thì ván cũ vẫn đọc được, mục thiếu lấy giá trị mặc định. Đổi nghĩa một mục đang có thì tăng `VERSION` và thêm bước trong `_upgrade()`.
- Trận chỉ lưu hạt giống và các lệnh, mở lại thì đánh lại từng lệnh. Vì vậy đổi số trong `boss.json` sẽ làm trận đang dở ra khác đi.
- Thử: `film_save.gd at=second:5`, `at=battle:3`, `at=battle:99`, `at=first:6`.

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

Cổng Bản 3, việc 60. Việc 61 còn hai tiêu chí phải người chơi mới đo được: dài bao lâu, không đoạn nào quá 3 phút mà không có chuyện mới.

## Mốc 4.4: nhạc từng phái

- Luật và lý do ở [Âm thanh](features/am-thanh/design.md). Nhạc cụ thu thật lấy từ kho mở, câu nhạc soạn bằng `art/sound/build_music.py`.
- Bài học: bản thu đầu cho thấy ván nào cũng căng suốt, vì lấy bầy săn gần bất kỳ nhóm nào. Giờ tính theo nhóm đang chọn, nhóm khác chỉ nghe thoáng qua.
- Nghe thử không cần loa: chạy `film_second.gd` với `--write-movie x.avi` thì Godot ghi cả tiếng, rồi soi phổ bằng ffmpeg.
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

- Clone https://github.com/ngq3076/GameBien, hoặc giải nén `GameBien.zip`, rồi làm. Đẩy lên thì chỉ đẩy nhánh, nhãn bị chặn. Gặp lỗi 403 thì thử thêm `-c push.negotiate=false`. Cần Godot 4.8 và bộ mẫu xuất Web, cả hai ở github.com/godotengine/godot-builds. `backlog` cài bằng `npm i backlog.md`.
- Không có màn hình thì chạy Godot qua `xvfb-run -a -s "-screen 0 1280x720x24"`, khoảng 4 tới 5 hình mỗi giây.
- Máy người thiết kế: `D:\Myfile\Project\GameBien`, có thể vẫn là commit `5821f5e`. Thư mục `source` ở đó là tiếng Freesound, khoảng 435 MB, đừng đưa vào git.
- Bản web: https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE
