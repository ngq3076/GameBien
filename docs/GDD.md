# Game Biển: sổ thiết kế

**Version:** 0.1 · **Updated:** 2026-12-23 · [Tính năng](#mục-lục-tính-năng-feature-index) · [Quyết định](#quyết-định-decisions) · [Nhật ký](#nhật-ký-change-log)

Tên game là tên tạm. Trang này chỉ nói game là gì và chỉ đường tới từng tính năng. Luật và con số nằm trong `design.md` của tính năng đó.

Thư mục này là bản chính. Bản trên web để đọc và duyệt: [Thiết kế game](https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE).

## Tóm tắt

Người chơi điều khiển một thí nghiệm: nuôi một con vi khuẩn đơn bào thành quần xã có linh trí, rồi tự quyết định số phận của chúng. Mọi thứ diễn ra dưới nước, trên một hành tinh không có đất liền. Game nhìn từ trên, chơi theo lượt, mỗi lượt là một mùa.

| | |
|---|---|
| Thể loại | Nuôi quần xã theo lượt, đánh trận bằng đội hình và lệnh |
| Nền tảng | PC trước, điện thoại sau khi luật đã ổn |
| Một ván | Giai đoạn 1 lần đầu khoảng 100 mùa, chừng 2,5 giờ |
| Công cụ | Godot 4.8, GDScript, hình render từ Blender |
| Bản chơi thử | Hồi 1 và Hồi 2: khoảng 50 mùa, hơn 1 giờ |

| Giai đoạn | Sinh vật | Nội dung chính |
|---|---|---|
| 1. Khởi nguyên | Đơn bào đến sinh vật biển cơ bản | Thí nghiệm, linh trí, văn minh đầu tiên, ba lựa chọn |
| 2. Cự thể | Sinh vật to lớn | Rời vùng thí nghiệm, sống theo con đường vừa chọn |
| 3. Bá chủ | Kẻ thống trị đại dương | Chiến tranh giữa các bá chủ |
| 4. Thần thoại | Rồng, Côn, Long Vương, Leviathan | Vượt thử thách cuối để hóa thần thoại |

## Ba trụ

1. **Một bộ cơ chế cho cả bốn giai đoạn.** Giai đoạn sau chỉ thêm vùng, bậc tiến hóa và quái, không thêm luật mới.
2. **Mạnh ăn yếu.** Mọi sinh vật trên bản đồ hiện màu so với đàn: xanh ăn được, vàng ngang sức, đỏ nên né.
3. **Mất mát phải đổi lấy thứ gì đó.** Chết trận, già, thiên lôi hay cả quần xã bị diệt đều để lại di sản cho lần sau.

## Vòng chơi

```
phân việc -> qua mùa -> có thức ăn, con non, điềm báo
   ^                              |
   |                              v
thêm chỗ ở <- chiếm nơi mới <- tiến hóa <- săn lấy Gene
```

## Mục lục tính năng (Feature index)

Cột Chặng cho biết tính năng được làm ở chặng nào.

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Bản đồ | designed | 1 | Sáu vùng, mỗi vùng là một bức tranh liền chia khoảng 16 ô hình dạng tự do | [design](features/ban-do/design.md) |
| Địa hình và nơi cư trú | designed | 1, 3 | Chín địa hình, mười nơi chiếm được, nâng cấp và giữ đất | [design](features/noi-cu-tru/design.md) |
| Mùa và điểm lệnh | designed | 2, 4 | Mỗi lượt một mùa, mỗi mùa vài điểm lệnh, tắt game thì đàn ngủ | [design](features/thoi-gian/design.md) |
| Kiếm ăn và săn bắt | designed | 2, 3 | Bốn tài nguyên, năm việc, bãi ăn cạn và hồi, săn lấy Gene | [design](features/kiem-an/design.md) |
| Sinh sôi và tuổi thọ | designed | 2 | Bốn lứa tuổi, ba nếp sinh sản, sống 4 tới 10 năm | [design](features/sinh-soi/design.md) |
| Chiến đấu | designed | 3 | Xếp ba hàng, ra lệnh theo dòng nước, Khí thế về 0 thì tháo chạy | [design](features/chien-dau/design.md) |
| Tiến hóa | designed | 3 | Bốn bậc, chọn số con để tiến hóa, ép thì đàn oán | [design](features/tien-hoa/design.md) |
| Chỉ số và thủ lĩnh | designed | 3 | Tám chỉ số, hào quang, truyền ngôi, Di huấn, linh trí | [design](features/thu-linh/design.md) |
| Quái và quần xã đối thủ | designed | 3, 8 | Quái nhỏ, năm trùm, bảy quần xã, quan hệ | [design](features/quai-va-doi-thu/design.md) |
| Kỷ, cơ duyên và biến cố | designed | 4, 8 | Sáu kỷ có điềm mơ hồ, mạnh yếu xoay vòng, sống sót thì mang dấu | [design](features/ky-va-bien-co/design.md) |
| Tách bầy và dị loại | designed | 4, 8 | Thanh Oán của từng loài, đầy thì một nhóm bỏ đi thành dị loại | [design](features/tach-bay/design.md) |
| Thế giới quan | designed | 6 | Biển có ký ức: sáu mẻ thử cũ lặp lại thành sáu kỷ | [design](features/the-gioi-quan/design.md) |
| Cốt truyện Giai đoạn 1 | designed | 6, 8 | Năm hồi, từ bản năng tới cảnh phản kháng | [design](features/cot-truyen/design.md) |
| Văn minh và di tích | designed | 8 | Chín công trình, ba văn hóa, bốn di tích có câu đố | [design](features/van-minh/design.md) |
| Ba lựa chọn và vòng lặp | designed | 8 | Tự Do, Quân Chủ, Cực Đoan và những gì mang sang vòng sau | [design](features/ba-lua-chon/design.md) |
| Đổi đường | designed | 8, 9 | Chế độ thì thay, dấu ấn thì cộng dồn, ba dấu ấn ra một thần thoại | [design](features/doi-duong/design.md) |
| Giai đoạn 2 tới 4 | designed | 9 | Cự thể, bá chủ, mười thần thoại | [design](features/giai-doan-2-4/design.md) |
| Lưu game và mùa ngủ | idea | 4 | Tắt giữa chừng mở lại đúng chỗ, tắt game thì đàn ngủ | Luật mùa ngủ nằm trong Mùa và điểm lệnh |
| Giao diện chính | idea | 1 tới 7 | Map ở giữa, bảng phân việc và nhật ký mùa ở cạnh | |
| Hình và âm thanh | idea | 5, 7 | Render từ Blender, chốt phong cách ở Chặng 5 | |

## Các chặng

Chặng, việc và cổng nằm trên bảng việc. Xem nhanh bằng `backlog milestone list` và `backlog task flow`, hoặc mở `backlog browser`.

## Quyết định (Decisions)

| ID | Ngày | Quyết định | Đã cân nhắc | Vì sao | Ảnh hưởng |
|---|---|---|---|---|---|
| D-001 | 2026-12-23 | Game 2D, hình render từ Blender | 3D | Vừa sức một người và một laptop | Hình |
| D-002 | 2026-12-23 | Nhìn từ trên, người chơi ra quyết định cho cả đàn | Điều khiển trực tiếp một con | Hợp chuyện nuôi quần xã qua nhiều đời | Tất cả |
| D-003 | 2026-12-23 | Mỗi lượt là một mùa, tắt game đàn vẫn sống chậm | Thời gian thực | Người thiết kế chọn | [thoi-gian](features/thoi-gian/design.md) |
| D-004 | 2026-12-23 | Trận đánh: xếp đội hình rồi ra lệnh từng nhịp | Tự đánh hoàn toàn | Người thiết kế chọn | [chien-dau](features/chien-dau/design.md) |
| D-005 | 2026-12-23 | Quần xã bị diệt thì bắt đầu dòng dõi mới, giữ một phần di sản | Chơi lại từ đầu | Người thiết kế chọn | [ba-lua-chon](features/ba-lua-chon/design.md) |
| D-006 | 2026-12-23 | Thiên lôi chỉ là một trong các cơ duyên, mở kỷ đầu tiên. Kỷ sau có luật riêng, mạnh yếu xoay vòng | Chỉ có thiên lôi | Người thiết kế chọn | [ky-va-bien-co](features/ky-va-bien-co/design.md) |
| D-007 | 2026-12-23 | Điềm chỉ nói đại khái, không nói lúc nào, rồi ập tới bất ngờ | Báo trước 1 mùa | Người thiết kế chọn | [ky-va-bien-co](features/ky-va-bien-co/design.md) |
| D-008 | 2026-12-23 | Đại sự kiện có ba đối thủ: quần xã máy, quần xã đã thả, bầy dị loại | Đua với người thật | Không cần máy chủ | [ba-lua-chon](features/ba-lua-chon/design.md) |
| D-009 | 2026-12-23 | Đường nào cũng có thể tách bầy, Cực Đoan nhiều nhất, Quân Chủ hiếm nhất, thủ lĩnh không bao giờ tách | | Người thiết kế chọn | [tach-bay](features/tach-bay/design.md) |
| D-010 | 2026-12-23 | Cuối mỗi giai đoạn được chọn lại đường | Khóa đường từ Giai đoạn 2 | Người thiết kế chọn | [doi-duong](features/doi-duong/design.md) |
| D-011 | 2026-12-23 | Nút Đi tiếp mở từ vòng thứ hai | Mở ngay | Để người chơi gặp quần xã đã thả ít nhất một lần | [doi-duong](features/doi-duong/design.md) |
| D-012 | 2026-12-23 | Dựng bằng Godot 4.8 và GDScript | TypeScript với PixiJS, Unity 6 | Nhẹ, mạnh về nước và ánh sáng 2D, cảnh lưu bằng chữ nên Claude Code sửa được | Code |
| D-013 | 2026-12-23 | Mỗi vùng là một bức tranh liền, chia thành ô có hình dạng tự do | Lưới lục giác, các điểm nối nhau | Hợp hình render, giữ cảm giác khám phá biển thật | [ban-do](features/ban-do/design.md) |
| D-014 | 2026-12-23 | Bản chơi thử chạy trên PC trước | Điện thoại trước, cả hai cùng lúc | Dễ xếp map và bảng số, dễ nhờ người chơi thử | Giao diện |

## Chờ duyệt

Những phần Claude tự thêm, người thiết kế chưa chốt. Không cần chốt hết một lần: mục nào thì chốt trước khi làm tới chặng của nó.

| Trước chặng | Mục chờ chốt | Nằm ở |
|---|---|---|
| 2 | Con bậc 1 tới 4 sống 4, 6, 8, 10 năm. Hóa kén làm trẻ lại một nửa số tuổi | [sinh-soi](features/sinh-soi/design.md) |
| 3 | Gene chỉ có từ săn và đánh, nên tắt game không kiếm được Gene | [kiem-an](features/kiem-an/design.md) |
| 3 | Đã chọn nhánh tiến hóa thì không đổi lại được | [tien-hoa](features/tien-hoa/design.md) |
| 3 | Lối mòn: bậc nào đã có 20 con lên tới thì về sau rẻ hơn 30% | [tien-hoa](features/tien-hoa/design.md) |
| 3 | Bản đầu có 4 Di huấn: Kho Chung, Thân Làm Khiên, Không Bỏ Con Non, Nghe Sấm | [thu-linh](features/thu-linh/design.md) |
| 4 | Thanh Oán chỉ hiện trạng thái, không hiện con số | [tach-bay](features/tach-bay/design.md) |
| 6 | Biển có ký ức là luật gốc của cả thế giới | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Trước đàn này có sáu mẻ thử, mỗi kỷ là một thảm họa từng xóa một mẻ. Mẹ Vực là con cuối cùng của mẻ 5 | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Hệ Thống ngừng phát xung điện sau mẻ 6 vì mẻ đó biết buồn, rồi chờ người chơi tới quyết định. Thiên lôi trong ván là do biển nhớ lại | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Mọi thứ có hai tên, tên huyền bí và tên kỹ thuật | [cot-truyen](features/cot-truyen/design.md) |
| 6 | Tên game, tên loài, tên vùng, tên kỷ, tên dị loại và tên trùm đều là tạm | [tu-dien](tu-dien.md) |
| 8 | Lúc phản kháng, các nút bị khóa dần và thủ lĩnh đọc lại những việc người chơi đã làm | [cot-truyen](features/cot-truyen/design.md) |
| 8 | Ba văn hóa: Thống trị, Che chở, Để mặc | [van-minh](features/van-minh/design.md) |
| 8 | Dị loại thôi nghe thủ lĩnh, quay sang nghe ký ức của mẻ cũ. Chúng không sinh con được nên phải về cướp con non | [tach-bay](features/tach-bay/design.md) |
| 9 | Đổi đường thì mất hẳn chế độ cũ nhưng giữ dấu ấn. Ba dấu ấn cho ra một trong mười thần thoại | [doi-duong](features/doi-duong/design.md) |
| 9 | Quân Chủ quay lại Tự Do được. Cực Đoan đốt ký ức nên không lấy lại được | [doi-duong](features/doi-duong/design.md) |

## Nhật ký (Change log)

**0.1 (2026-12-23):** tách bản thiết kế thành 17 tính năng, chốt công cụ, kiểu map và nền tảng (D-012, D-013, D-014).
