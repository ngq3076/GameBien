# Tiếp tục dự án từ một tài khoản Claude khác

Tài khoản mới không thấy bộ nhớ, chat và kho file của tài khoản cũ. Mọi thứ cần để làm tiếp đã được chép vào kho GitHub này. Trang này chỉ đường. Tình trạng hiện tại thì luôn ở [Bàn giao](ban-giao.md).

## Câu mở đầu, dán vào phiên đầu tiên

```
Tiếp nhận dự án game The Abyss ở https://github.com/ngq3076/GameBien để làm tiếp.
Trong phiên này chỉ tiếp nhận, chưa sửa gì.

1. Lấy nhánh main mới nhất. PR 2 chưa nhập thì dùng nhánh claude/project-thread-94qyou.
2. Đọc theo thứ tự: docs/tai-khoan-moi.md, CLAUDE.md, docs/lo-trinh.md, docs/ban-giao.md, docs/nguoi-thiet-ke.md, docs/kiem-thu.md. Không quét lại cả dự án.
3. Cài công cụ theo docs/ban-giao.md, chạy tools/kiem_tra.py, báo kết quả thật.
4. Kể lại bằng tiếng Việt, ngắn: game đang ở mốc nào, việc kế tiếp là gì, đang dừng vì sao, luật nào phải theo trước khi sửa, còn thiếu kết nối nào.

Đang DỪNG trước mốc 5.3.1. Chỉ vẽ Vùng 2 khi tôi bảo đi tiếp.
Mỗi việc tự tìm cách, nêu, tôi duyệt một lần, rồi làm tới lúc giao. Bản web chỉ cập nhật khi tôi bảo.
```

Phiên đầu kể lại đúng thì từ phiên sau chỉ cần gõ **làm tiếp**.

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
- Đừng xóa thư mục cũ. `source` trong đó giữ tiếng tải từ Freesound, chỉ có ở máy này.
- Bộ kiểm chạy tốt trên Linux. **Chưa ai chạy trọn trên Windows**, nên lần đầu gặp lỗi thì nghi công cụ trước, đừng vội sửa game. Việc 1 trên bảng là việc cài công cụ này.
- Máy có App Control, có thể chặn file exe lạ. Vì vậy game đóng thành một file html.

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
5. Để file chơi vượt 25 MB. Đang là 24,7, nên Vùng 2 phải nén trước.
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

Hai gói tiếng Freesound (`tieng-freesound`, `tieng-ran-freesound`, chừng 330 MB) để riêng ở `kho-tai-nguyen/goi/` vì nặng. Thiếu gói nào thì tải lại theo nguồn ở [Kho tài nguyên](tai-nguyen.md#gói-đã-cất).

Các trang claude.ai được nhắc trong `docs/` thuộc tài khoản cũ, có thể không mở được. Không sao: kết luận đã ghi vào `docs/`, và trang đi thử map thì dựng lại bằng `dong.py` và `dong_dan.py` trong `tools/mo_hinh_map/`.
