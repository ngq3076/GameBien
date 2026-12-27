# Tiếp tục dự án từ một tài khoản Claude khác

Tài khoản mới không thấy bộ nhớ, chat và kho file của tài khoản cũ. Mọi thứ cần để làm tiếp đã được chép vào kho GitHub này. Trang này chỉ đường. Tình trạng hiện tại thì luôn ở [Bàn giao](ban-giao.md).

## Câu mở đầu, dán vào phiên đầu tiên

Mở Claude Code trong thư mục vừa lấy mã về. Thay hai chỗ trong ngoặc nhọn bằng đường dẫn thật trên máy.

```
Tiếp nhận dự án game The Abyss ở thư mục này (https://github.com/ngq3076/GameBien) để làm tiếp.
Trong phiên này chỉ tiếp nhận, chưa sửa gì trong game.

1. Lấy nhánh main mới nhất. PR 2 chưa nhập thì dùng nhánh claude/project-thread-94qyou.
2. Đọc theo thứ tự: docs/tai-khoan-moi.md, CLAUDE.md, docs/lo-trinh.md, docs/ban-giao.md, docs/nguoi-thiet-ke.md, docs/kiem-thu.md. Không quét lại cả dự án.
3. Kho tài nguyên ở <thư mục đã giải nén gói 2>, tiếng Freesound ở <thư mục source của dự án cũ>. Hai nơi này chỉ đọc. Ghi hai đường dẫn vào CLAUDE.local.md, rồi đối chiếu đủ thiếu theo docs/tai-nguyen.md.
4. Máy thiếu công cụ nào thì nói rồi cài theo docs/ban-giao.md. Chạy tools/kiem_tra.py, báo kết quả thật.
5. Kể lại bằng tiếng Việt, ngắn: game đang ở mốc nào, việc kế tiếp là gì, đang dừng vì sao, luật nào phải theo trước khi sửa, còn thiếu gì.

Đang DỪNG trước mốc 5.3.1. Chỉ vẽ Vùng 2 khi tôi bảo đi tiếp.
Mỗi việc tự tìm cách, nêu, tôi duyệt một lần, rồi làm tới lúc giao. Bản web chỉ cập nhật khi tôi bảo.
```

Phiên đầu kể lại đúng thì từ phiên sau chỉ cần gõ **làm tiếp**.

## Lưu ý cho Claude Code tiếp nhận dự án

Phần này là lời của Claude ở tài khoản cũ để lại cho phiên mới.

**Trước khi đụng vào**

- Kho trên GitHub là bản chuẩn. Ghi nhớ, chat và trang claude.ai cũ mà nói khác thì theo kho.
- Kho này **công khai**. Không đưa vào đó tên, email, đường dẫn máy hay ảnh riêng của người thiết kế.
- `lam-tiep` sẽ thấy việc 55, 60, 61 đang mở. Đó là các cổng **cần người thật chơi**, không phải việc code. Đừng tự đánh dấu xong, cũng đừng bịa câu trả lời.
- Đừng "dọn" thứ trông thừa: `config/custom_user_dir_name`, chín phiếu `map-2/`, ba file `.import` của Vùng 1, việc cũ trong `backlog/archive`. Lý do từng cái ở [Bàn giao](ban-giao.md).

**Khi làm một việc**

- Đề xuất phải đủ để duyệt một lần: đổi gì, vì sao, câu chữ thật, con số thật, một tới ba ảnh cũ và mới, và nói nên chọn cách nào. Đề xuất chung chung thì sẽ mất thêm một vòng.
- Người thiết kế thường viết ngắn, gõ tắt, dồn nhiều ý vào một tin. Tách ra từng ý, trả lời đủ từng ý.
- Con số hay khoảng cách nào cũng thử bằng máy trước khi nêu. Mô hình map ở `tools/mo_hinh_map/`, trận đánh ở `tools/tran_dau.py`.
- Nhìn ảnh chụp thật trước khi nói đẹp hay xong. Nhiều lỗi hình chỉ hiện trên card thật, ví dụ L-029.
- Luật xem trước và luật chơi thật dùng chung một hàm. Viết riêng cho tiện là sẽ lệch.
- Thêm một câu chữ thì sửa cả `text_vi.json` và `text_en.json`, thêm tên riêng thì sửa cả `names_en.json`. Màn có chữ mới phải thử cả hai tiếng vì tiếng Anh hay tràn khung.

**Khi giao**

- Chạy `kiem_tra.py`, rồi `kiem_sau.py 2`, cả hai 0 hỏng. Ghi [Lộ trình](lo-trinh.md) và [Bàn giao](ban-giao.md) trong cùng lần commit.
- Làm ngay trên laptop thì `dong_goi.py` đã để file chơi vào `build/` của thư mục mới, báo người thiết kế mở file đó. Không cần chép qua thư mục cũ nữa.
- Mức 25 MB là giới hạn khi chép file từ mây về máy. Làm trên laptop thì không vướng, nhưng vẫn nên giữ để tải web cho nhanh.

## Gợi ý việc nên làm trước

Chỉ là gợi ý, **người thiết kế quyết**. Không cái nào được tự làm nếu đụng tới game.

1. **Dùng laptop thật để trả lời những câu máy mây không trả lời được.** Chạy game trên card thật, đọc số F3 (nhắm 60), nghe thử nhạc và tiếng. Tới giờ chưa ai làm hai việc này.
2. **Cho người lạ chơi trước khi dựng Vùng 2.** Đây là rủi ro lớn nhất của dự án: mọi con số tới giờ đến từ máy tự chơi. "Chơi mà không biết đang làm gì" đã bị nhắc ba lần, và chỉ năm người lạ ở [việc 64](lo-trinh.md#đường-chính) mới cho biết đã hết chưa. Gửi link web là chơi được.
3. **Khi được bảo mở 5.3.1:** nén file chơi trước. Sau khi nén, engine chừng 9,5 MB, nhạc và tiếng chừng 6 MB, hình cùng phần còn lại chừng 5,5 MB. Ảnh không còn nhiều chỗ để bớt, nên xét cả nhạc, và xét engine dựng lại bỏ phần 3D không dùng. Cách sau là thêm công cụ nên phải hỏi trước.
4. **Vẽ thử Vùng 2 từ phiếu bản bốn**, không từ ảnh phác cũ. Xuất phiếu sang `map.json`, cho `bo_cuc/bo.py` rải ô vài kiểu, chọn kiểu ít lối cắt nhau, rồi mới vẽ một tầng. Đưa một tầng cho duyệt tông trước, đừng vẽ cả ba.
5. **Giải chỗ hở của đội trinh sát trước 5.3.2.** Nằm chờ chưa lần nào chậm hơn quay về, nên người chơi chưa có gì để chọn. Đây là luật người thiết kế dặn ưu tiên.

## Kết nối cần nối lại

| Nối gì | Để làm gì | Bắt buộc |
|---|---|---|
| **GitHub**, đúng tài khoản đang giữ kho này, và cho ứng dụng Claude vào kho `GameBien` | Lấy mã, đẩy nhánh, mở PR | Có |
| **Thư mục dự án trên laptop** | Chép file chơi mới vào máy, hoặc làm thẳng trên máy | Khi làm với laptop |
| **Vercel**, đúng tài khoản đang giữ dự án `gamebien` | [Cập nhật bản web](lo-trinh.md#bản-chơi-trên-web) | Chỉ khi được bảo cập nhật web |
| **Mạng của môi trường Claude trên mây** | Tải thêm tài nguyên mở. Các trang đã từng mở nằm ở [Nguồn mở bằng link](tai-nguyen.md#nguồn-mở-bằng-link) | Khi cần tài nguyên mới |

Không cần kết nối nào khác. Skill của dự án nằm sẵn trong `.claude/skills/`, danh sách ở [Skill](skill.md).

## Trên laptop cũ

- **Lấy mã mới vào một thư mục mới** bằng `git clone`, rồi mở Claude Code ở đó. Thư mục dự án cũ trên máy là mã từ ngày đầu, chỉ có file chơi `build/NamPhutDau.html` là bản mới. Mở nhầm thư mục cũ thì Claude đọc luật cũ.
- Đừng xóa thư mục cũ. `source` trong đó giữ [tiếng tải từ Freesound](tai-nguyen.md#mười-hai-file-freesound).
- Giải nén gói tài nguyên vào một thư mục **ngoài** thư mục mã, để không lẫn vào git.
- Ngày 27/12/2026 lấy mã mới tinh từ GitHub trên Linux rồi chạy `kiem_tra.py`: 0 hỏng, đóng gói ra 24,7 MB. **Chưa ai chạy trọn trên Windows**, nên lần đầu gặp lỗi thì nghi công cụ trước, đừng vội sửa game. Việc 1 trên bảng là việc cài công cụ này.
- Trên Windows gõ `python` thay cho `python3`, và đặt biến kiểu PowerShell:

```
$env:GODOT_BIN = "<file Godot 4.8 bản _console.exe>"
python tools/kiem_tra.py
$env:CHROMIUM = "<file chrome.exe hoặc msedge.exe>"
python tools/kiem_sau.py 2
python tools/dong_goi.py
```

- Đúng bản **Godot 4.8**. `winget` có thể cài bản mới hơn. Bộ mẫu xuất Web để ở `%APPDATA%\Godot\export_templates\4.8.stable`.
- `git` báo tên file quá dài thì bật `git config --global core.longpaths true`.
- Máy có App Control, có thể chặn file exe lạ. Vì vậy game đóng thành một file html.

## Ghi nhớ riêng của máy

Đường dẫn trên máy và ý riêng của người thiết kế thì ghi vào `CLAUDE.local.md` ở gốc dự án. File này không lên GitHub. Mẫu:

```
Kho tài nguyên: <đường dẫn>, các gói trong thư mục goi. Chỉ đọc.
Tiếng Freesound: <đường dẫn>. Chỉ đọc.
Godot: <đường dẫn>. Chromium: <đường dẫn>.
```

Luật chung của dự án thì ghi vào `docs/`, không ghi vào đây.

## Đọc gì, ở đâu

| Muốn biết | Đọc |
|---|---|
| Đã làm những gì, từng mốc, bấm mở lại được từng bản | [Lộ trình](lo-trinh.md) và [bảng dấu mốc](lo-trinh.md#mỗi-khi-xong-một-mốc) |
| Mỗi bản sửa gì, vì sao, kỹ thuật ra sao | [Bàn giao](ban-giao.md) |
| Sẽ làm gì, theo thứ tự nào | [Đường chính](lo-trinh.md#đường-chính), rồi nháp 12, 13, 14 (`backlog draft list`) |
| Việc kế tiếp làm từng bước ra sao | [Vùng 2](features/ban-do/vung-2.md), [Thứ tự làm một map](features/ban-do/design.md#thứ-tự-làm-một-map), [chỗ còn hở](features/ca-dan/design.md#còn-hở-phải-giải-trước-khi-vào-game) |
| Để dành cho chương sau | [Kho](kho.md) |
| Luật làm việc và thứ tự ưu tiên của mọi luật | [CLAUDE.md](../CLAUDE.md) |
| Luật và số của từng tính năng | [Mục lục tính năng](GDD.md#mục-lục-tính-năng-feature-index) |
| Mọi điều đã chốt, chọn gì thay vì gì, vì sao | [Quyết định](GDD.md#quyết-định-decisions) |
| Điều Claude tự đặt, chưa ai chốt | [Chờ duyệt](GDD.md#chờ-duyệt) |
| Câu hỏi đang đợi người thiết kế | [Chờ người thiết kế quyết](lo-trinh.md#chờ-người-thiết-kế-quyết) |
| Đã chê gì, đã từ chối gì, bài học | [Người thiết kế](nguoi-thiet-ke.md) |
| Lỗi đã gặp, gốc ở đâu, giờ chặn ở đâu | [Sổ lỗi](so-loi.md), [Chỗ dễ vấp](ban-giao.md#chỗ-dễ-vấp) |
| Kiểm và giao một bản | [Kiểm thử](kiem-thu.md), [Mỗi khi xong một mốc](lo-trinh.md#mỗi-khi-xong-một-mốc) |
| Hình, tiếng, shader có sẵn của người khác | [Kho tài nguyên](tai-nguyen.md) |
| Tên trong game và tên trong code | [Từ điển](tu-dien.md) |

## Sáu điều dễ làm sai nhất

1. Vẽ hay sửa Vùng 2 khi chưa được bảo đi tiếp.
2. Đổi hình mà chưa đưa ảnh cũ và mới cho xem.
3. Tự cập nhật bản web.
4. Thêm câu chữ mà chỉ có tiếng Việt. Câu nào cũng phải đủ hai tiếng.
5. Để file chơi phình lên. Đang là 24,7 MB trên mức 25, nên Vùng 2 phải nén trước.
6. Nói "xong" khi chưa chạy đủ hai bộ kiểm và chưa nhìn ảnh chụp thật.

## Toàn bộ file

**Trong kho GitHub, đủ để làm tiếp:**

| Chỗ | Có gì |
|---|---|
| `game/` | Dự án Godot: luật ở `systems/`, trạng thái ở `state/`, màn hình ở `ui/`, số và chữ ở `data/`, hình và tiếng đã xong ở `art/`, phép thử ở `tests/` |
| `art/` | Nguồn dựng hình bằng Blender, script soạn nhạc |
| `docs/` | Mọi luật, lộ trình, quyết định, sổ lỗi |
| `backlog/` | Bảng việc. `archive/` là 46 việc của kế hoạch đầu, **đã thay, đừng làm theo** |
| `tools/` | Bộ kiểm, đóng gói, và `mo_hinh_map/`: mô hình tính map cùng phiếu Vùng 2 |
| `.claude/skills/`, `licenses/` | Skill của dự án và giấy phép. Skill tải về thì giữ nguyên văn, không sửa |
| Nhánh `web` | File chơi đang ở trên web |

**Ngoài kho, không bắt buộc.** Đã gói sẵn ở kho file dự án của tài khoản cũ, thư mục `ban-giao/`, để tải về mang theo:

| Gói | Có gì |
|---|---|
| `1-ma-nguon-du-nhan.zip` | Cả kho git, đủ mọi nhánh trừ `web` và đủ nhãn `ban-*` mà GitHub không có |
| `2-goi-tai-nguyen.zip` | 44 gói tài nguyên mở kèm giấy phép và ảnh xem trước |
| `3-ban-thao-va-anh.zip` | Bản thảo thiết kế đầu tiên, ảnh góp ý, ảnh vẽ thử từng bản, script thử số |

Hai gói tiếng Freesound (`tieng-freesound`, `tieng-ran-freesound`, chừng 330 MB) để riêng vì nặng. Bản tải gốc có trên laptop, cách đối chiếu ở [Mười hai file Freesound](tai-nguyen.md#mười-hai-file-freesound). Thiếu gói nào thì tải lại theo nguồn ở [Gói đã cất](tai-nguyen.md#gói-đã-cất).

Các trang claude.ai được nhắc trong `docs/` thuộc tài khoản cũ, có thể không mở được. Không sao: kết luận đã ghi vào `docs/`, và trang đi thử map thì dựng lại bằng `dong.py` và `dong_dan.py` trong `tools/mo_hinh_map/`.
