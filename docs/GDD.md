# Game Biển: sổ thiết kế

**Version:** 0.2 · **Updated:** 2026-12-24 · [Tính năng](#mục-lục-tính-năng-feature-index) · [Quyết định](#quyết-định-decisions) · [Nhật ký](#nhật-ký-change-log)

Tên game là tên tạm. Trang này chỉ nói game là gì và chỉ đường tới từng tính năng. Luật và con số nằm trong `design.md` của tính năng đó.

Thư mục này là bản chính. Bản trên web để đọc và duyệt: [Thiết kế game](https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE).

## Tóm tắt

Người chơi điều khiển một thí nghiệm: nuôi một con vi khuẩn đơn bào thành quần xã có linh trí, rồi tự quyết định số phận của chúng. Mọi thứ diễn ra dưới nước, trên một hành tinh không có đất liền. Game nhìn từ trên, chơi theo lượt, mỗi lượt là một mùa.

Lõi của game là chín phái tiến hóa, mỗi phái mạnh ở một chỗ và một thời. Không khí tàn nhẫn, mất mát là thật.

| | |
|---|---|
| Thể loại | Nuôi quần xã theo lượt, đánh trận bằng đội hình và lệnh |
| Nền tảng | PC trước, điện thoại sau khi luật đã ổn |
| Một ván | Giai đoạn 1 lần đầu khoảng 100 mùa, từ 8 giờ, mỗi mùa chừng 5 phút |
| Công cụ | Godot 4.8, GDScript, hình render từ Blender |
| Bản chơi thử | Hồi 1 và Hồi 2: khoảng 50 mùa, hơn 4 giờ. Nhờ người khác thử thì chỉ cần 25 mùa đầu |

| Giai đoạn | Sinh vật | Nội dung chính |
|---|---|---|
| 1. Khởi nguyên | Đơn bào đến sinh vật biển cơ bản | Thí nghiệm, linh trí, văn minh đầu tiên, ba lựa chọn |
| 2. Cự thể | Sinh vật to lớn | Rời vùng thí nghiệm, sống theo con đường vừa chọn |
| 3. Bá chủ | Kẻ thống trị đại dương | Chiến tranh giữa các bá chủ |
| 4. Thần thoại | Rồng, Côn, Long Vương, Leviathan | Vượt thử thách cuối để hóa thần thoại |

## Bốn trụ

1. **Đúng phái, đúng chỗ, đúng thời.** Không phái nào mạnh mọi lúc. Thắng là do chọn, không phải do số to hơn.
2. **Biển có ký ức.** Việc gì cũng để lại vết. Vết trôi, kẻ khác đọc được, lặp đủ lâu thì biển không quên nữa.
3. **Mạnh ăn yếu.** Mọi sinh vật trên bản đồ hiện màu so với đàn: xanh ăn được, vàng ngang sức, đỏ nên né.
4. **Mất mát phải đổi lấy thứ gì đó.** Chết trận, già, thiên lôi hay cả quần xã bị diệt đều để lại di sản cho lần sau.

## Vòng chơi

```
đọc vết và điềm -> phân việc -> ra lệnh -> qua mùa -> có thức ăn, con non, chuyện mới
      ^                                                          |
      |                                                          v
   để lại vết  <-  đánh, chiếm nơi mới  <-  lên phái, lắp cơ quan  <-  săn lấy Gene
```

## Năm bộ máy

Một người làm được game rộng như vầy là nhờ chỉ viết năm bộ máy, còn lại là thêm dòng vào file dữ liệu. Giai đoạn sau chỉ thêm vùng, bậc và quái, không thêm bộ máy mới. Cơ chế nào không chạy được bằng năm bộ này thì coi như chưa nên làm.

| Bộ máy | Làm gì | Ai dùng | Viết ở chặng |
|---|---|---|---|
| Vết | Mỗi ô giữ vết, vết trôi, lan, đọng, phai, hằn | Kẻ săn, câu đố, ngoại giao, giấu tổ | 1 |
| Nếu – thì | Đủ điều kiện thì chuyện xảy ra, có món nợ về sau | Nhiệm vụ, chuyện, tục, dòng máy, hiện trường | 2 |
| Hiệu ứng | Ai được cộng trừ gì, khi nào | Bản năng của phái, cơ quan, hệ, hợp kỵ, Đỉnh, Di huấn, luật, ngăn tổ | 3 |
| Số đông | Sinh, chết, đói, lây | Đàn, loài hoang, bệnh | 2, rồi 8 |
| Quan hệ | Ai nhớ gì về ai | Oán, vòng có tên, tộc khác, kẻ thù | 4, rồi 6 |

## Mục lục tính năng (Feature index)

Cột Chặng cho biết tính năng được làm ở chặng nào. Trạng thái **idea** là đề xuất chưa duyệt.

### Lõi: phái và tiến hóa

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Phái hệ | designed | 3, 4, 8 | Chín phái, sáu hệ, ai khắc ai, hợp kỵ theo nhà, mùa, kỷ | [design](features/phai-he/design.md) |
| Nhiệm vụ | designed | 2, 3, 8 | Trục của năm hồi, đường của từng phái, Mệnh lệnh | [design](features/nhiem-vu/design.md) |
| Cơ quan | designed | 3, 8 | 24 cơ quan lắp vào ô thân, được này mất kia | [design](features/co-quan/design.md) |
| Tiến hóa | designed | 3 | Bốn bậc, chọn số con để tiến hóa, ép thì đàn oán | [design](features/tien-hoa/design.md) |

### Biển sống

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Bản đồ | designed | 1 | Sáu vùng, mỗi vùng là một bức tranh liền chia khoảng 16 ô hình dạng tự do | [design](features/ban-do/design.md) |
| Vết trong nước | designed | 1, 3 | Máu, mùi, tiếng, sợ, độc, sáng. Trôi theo dòng, lặp lại thì hằn | [design](features/vet-nuoc/design.md) |
| Địa hình và nơi cư trú | designed | 1, 3 | Chín địa hình, mười nơi chiếm được, nâng cấp và giữ đất | [design](features/noi-cu-tru/design.md) |
| Kiếm ăn và săn bắt | designed | 2, 3 | Bốn tài nguyên, năm việc, bãi ăn cạn và hồi, săn lấy Gene | [design](features/kiem-an/design.md) |
| Quái và quần xã đối thủ | designed | 3, 8 | Quái nhỏ, năm trùm, bảy quần xã, loài nào theo vết gì | [design](features/quai-va-doi-thu/design.md) |
| Lưới thức ăn | designed | 8 | Loài hoang có số con thật, săn quá tay thì cả vùng đói | [design](features/luoi-thuc-an/design.md) |
| Nước và bệnh | designed | 3, 8 | Nóng, tối, sâu, thiếu khí. Năm bệnh, ba kẻ bám | [design](features/nuoc-va-benh/design.md) |
| Kỷ, cơ duyên và biến cố | designed | 4, 8 | Sáu kỷ có điềm mơ hồ, mạnh yếu xoay vòng, sống sót thì thành hệ | [design](features/ky-va-bien-co/design.md) |

### Đàn

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Mùa và điểm lệnh | designed | 2, 4 | Mỗi lượt một mùa, chừng 5 phút, tắt game thì đàn ngủ | [design](features/thoi-gian/design.md) |
| Sinh sôi và tuổi thọ | designed | 2 | Bốn lứa tuổi, ba nếp sinh sản, sống 4 tới 10 năm | [design](features/sinh-soi/design.md) |
| Chỉ số và thủ lĩnh | designed | 3 | Tám chỉ số, hào quang, truyền ngôi, Di huấn, linh trí | [design](features/thu-linh/design.md) |
| Chiến đấu | designed | 3 | Xếp ba hàng, ra lệnh theo dòng nước, Khí thế về 0 thì tháo chạy | [design](features/chien-dau/design.md) |
| Tách bầy và dị loại | designed | 4, 8 | Thanh Oán của từng loài, đầy thì một nhóm bỏ đi thành dị loại | [design](features/tach-bay/design.md) |
| Vòng có tên | designed | 6 | Năm tới bảy con góp ý, cãi nhau, ganh ngôi, mang vết lòng | [design](features/vong-co-ten/design.md) |
| Luật và tục | designed | 8 | Người chơi ban luật, đàn tự sinh tục, hai thứ có thể chống nhau | [design](features/luat-va-tuc/design.md) |
| Lựa chọn tàn nhẫn | designed | 4, 6, 8 | Bốn việc được phép làm, và xin nước nhớ lại một mùa | [design](features/lua-chon-tan-nhan/design.md) |
| Ngăn tổ | idea | 8 | Mỗi tổ có vài ngăn, phải chọn làm ngăn nào | [design](features/ngan-to/design.md) |
| Ngoại giao và kẻ thù nhớ mặt | idea | 8 | Nói được với ai có chung giác quan, kẻ sống sót nhớ một điều | [design](features/doi-ngoai/design.md) |

### Truyện

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Thế giới quan | designed | 6 | Biển có ký ức, và lý do trong truyện của từng cơ chế | [design](features/the-gioi-quan/design.md) |
| Cốt truyện Giai đoạn 1 | designed | 6, 8 | Năm hồi, manh mối rải từ đầu, cảnh phản kháng | [design](features/cot-truyen/design.md) |
| Chuyện trong đàn | designed | 4, 6 | 24 chuyện phải quyết, có món nợ về sau | [design](features/chuyen-trong-dan/design.md) |
| Giọng kể và nhật ký máy | designed | 4, 6, 8 | Đàn nói theo giác quan, máy xen vào từng dòng | [design](features/giong-ke/design.md) |
| Câu đố | designed | 4, 7, 8 | Bốn kiểu, 36 chữ Đáy, sáu hiện trường | [design](features/cau-do/design.md) |
| Văn minh và di tích | designed | 8 | Chín công trình, ba văn hóa, bốn di tích | [design](features/van-minh/design.md) |

### Vòng lặp và giai đoạn sau

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Ba lựa chọn và vòng lặp | designed | 8 | Tự Do, Quân Chủ, Cực Đoan và những gì mang sang vòng sau | [design](features/ba-lua-chon/design.md) |
| Đổi đường | designed | 8, 9 | Chế độ thì thay, dấu ấn thì cộng dồn, ba dấu ấn ra một thần thoại | [design](features/doi-duong/design.md) |
| Giai đoạn 2 tới 4 | designed | 9 | Cự thể, bá chủ, mười thần thoại | [design](features/giai-doan-2-4/design.md) |

### Khung

| Feature | Status | Chặng | Tóm tắt | Docs |
|---|---|---|---|---|
| Lưu game và mùa ngủ | idea | 4 | Tắt giữa chừng mở lại đúng chỗ, tắt game thì đàn ngủ | Luật mùa ngủ nằm trong Mùa và điểm lệnh |
| Giao diện chính | idea | 1 tới 7 | Map ở giữa, bảng phân việc và nhật ký mùa ở cạnh | |
| Hình và âm thanh | idea | 5, 7 | Render từ Blender, chốt phong cách ở Chặng 5 | |

## Các chặng

Chặng, việc và cổng nằm trên bảng việc. Xem nhanh bằng `backlog milestone list` và `backlog task flow`, hoặc mở `backlog browser`.

Bản chơi thử đầu tiên phải có Vết và Cơ quan. Vòng có tên vào ở Chặng 6, lưới thức ăn ở Chặng 8.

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
| D-015 | 2026-12-24 | Biển có ký ức là luật gốc, và là cơ chế thật: việc gì cũng để lại vết trong nước | Chỉ dùng làm nền truyện | Người thiết kế chọn | [vet-nuoc](features/vet-nuoc/design.md), [the-gioi-quan](features/the-gioi-quan/design.md) |
| D-016 | 2026-12-24 | Phái hệ là lõi của game: nhiều phái, ưu nhược, chỉ số và thời kỳ của từng phái phải rõ | Ba nhánh chung cho mọi thân | Người thiết kế chọn | [phai-he](features/phai-he/design.md) |
| D-017 | 2026-12-24 | Nhiệm vụ chặt cho tiến hóa, phần còn lại tự do thứ tự | Tự do hoàn toàn | Người thiết kế chọn | [nhiem-vu](features/nhiem-vu/design.md) |
| D-018 | 2026-12-24 | Thân thể ghép từ cơ quan theo ô, được cái này mất cái kia | Chỉ có nhánh tiến hóa | Người thiết kế chọn | [co-quan](features/co-quan/design.md) |
| D-019 | 2026-12-24 | Một vòng 5 tới 7 con có tên. Bắt làm trái tính thì nó vẫn làm nhưng mang vết | Chỉ thủ lĩnh có tên | Người thiết kế chọn | [vong-co-ten](features/vong-co-ten/design.md) |
| D-020 | 2026-12-24 | Có cả luật của người chơi lẫn tục của đàn, và hai thứ có thể chống nhau | Chỉ có luật | Người thiết kế chọn | [luat-va-tuc](features/luat-va-tuc/design.md) |
| D-021 | 2026-12-24 | Không khí tàn nhẫn. Cho phép bốn lựa chọn: diệt ổ bệnh, hiến con có tên, bỏ con già con non, ăn xác đồng loại | Nhẹ nhàng hơn | Người thiết kế chọn | [lua-chon-tan-nhan](features/lua-chon-tan-nhan/design.md) |
| D-022 | 2026-12-24 | Sửa sai bằng cách lùi một mùa và trả giá | Lưu tải tự do, không cho sửa | Người thiết kế chọn | [lua-chon-tan-nhan](features/lua-chon-tan-nhan/design.md) |
| D-023 | 2026-12-24 | Lưới thức ăn thật, tính bằng số con | Loài hoang tự tiến hóa | Người thiết kế chọn | [luoi-thuc-an](features/luoi-thuc-an/design.md) |
| D-024 | 2026-12-24 | Có đủ bốn kiểu câu đố: hiểu luật, ghép dấu vết, đọc chữ cổ, máy cổ | Chỉ có câu đố ở di tích | Người thiết kế chọn | [cau-do](features/cau-do/design.md) |
| D-025 | 2026-12-24 | Hệ Thống xen vào bằng nhật ký máy, càng về sau càng rõ. Đàn nói theo giác quan đã chọn | Một người kể chuyện chung | Người thiết kế chọn | [giong-ke](features/giong-ke/design.md) |
| D-026 | 2026-12-24 | Mỗi mùa từ 5 phút, ván đầu từ 8 giờ | Mỗi mùa 1,5 phút | Người thiết kế chọn | [thoi-gian](features/thoi-gian/design.md) |
| D-027 | 2026-12-24 | Bản chơi thử đầu tiên có Vết và Cơ quan. Vòng có tên và lưới thức ăn làm sau | Làm cả bốn cùng lúc | Người thiết kế chọn | Thứ tự các chặng |

## Chờ duyệt

Những phần Claude tự thêm, người thiết kế chưa chốt. Không cần chốt hết một lần: mục nào thì chốt trước khi làm tới chặng của nó.

| Trước chặng | Mục chờ chốt | Nằm ở |
|---|---|---|
| 1 | Mỗi ô có đúng một hướng nước chảy, vết trôi theo hướng đó. Vết lặp đủ 8 mùa thì hằn và theo sang vòng sau | [vet-nuoc](features/vet-nuoc/design.md) |
| 1 | Chỉ viết năm bộ máy chung, nội dung nằm trong file dữ liệu | Mục Năm bộ máy ở trang này |
| 1 | Đoàn nhiều loài đi theo con chậm nhất, gặp kẻ khác thì dừng lại hỏi | [ban-do](features/ban-do/design.md) |
| 2 | Trữ lượng từng địa hình, con kiếm ăn chỉ làm ở ô có tổ và ô kề | [kiem-an](features/kiem-an/design.md) |
| 2 | Ở Hồi 1, con cuối cùng chết thì mùa sau nước trả lại một con | [sinh-soi](features/sinh-soi/design.md) |
| 2 | Con bậc 1 tới 4 sống 4, 6, 8, 10 năm. Hóa kén làm trẻ lại một nửa số tuổi | [sinh-soi](features/sinh-soi/design.md) |
| 3 | Con số của sáu quái nhỏ và hai trùm đầu. Kẻ nằm chờ được đánh trước nếu đàn không có gác | [quai-va-doi-thu](features/quai-va-doi-thu/design.md) |
| 3 | Luật về xác, và thứ tự cộng dồn chỉ số | [kiem-an](features/kiem-an/design.md), [thu-linh](features/thu-linh/design.md) |
| 3 | Gene chỉ có từ săn và đánh, nên tắt game không kiếm được Gene | [kiem-an](features/kiem-an/design.md) |
| 3 | Tên chín phái: Hàm Cát, Rễ Xương, Thợ Hang, Hoa Nọc, San Hô, Mai Đá, Mũi Lao, Vây Lụa, Anh Vũ | [phai-he](features/phai-he/design.md) |
| 3 | Bảng chỉ số, bản năng, hai vòng khắc, và luật hợp +10%, kỵ −10% theo nhà, mùa, kỷ | [phai-he](features/phai-he/design.md) |
| 3 | Việc riêng để Khai và Luyện từng phái. Ép thì khóa nấc Luyện | [nhiem-vu](features/nhiem-vu/design.md) |
| 3 | Tám cơ quan đầu tiên. Cả loài dùng chung một mẫu thân, đổi mẫu mất gần một đời | [co-quan](features/co-quan/design.md) |
| 3 | Đã chọn nhánh tiến hóa thì không đổi lại được | [tien-hoa](features/tien-hoa/design.md) |
| 3 | Lối mòn: bậc nào đã có 20 con lên tới thì về sau rẻ hơn 30% | [tien-hoa](features/tien-hoa/design.md) |
| 3 | Bản đầu có 4 Di huấn: Kho Chung, Thân Làm Khiên, Không Bỏ Con Non, Nghe Sấm | [thu-linh](features/thu-linh/design.md) |
| 4 | Thanh Oán chỉ hiện trạng thái, không hiện con số | [tach-bay](features/tach-bay/design.md) |
| 4 | Thú di cư có Sức bằng 20–40% Sức cả đàn, nhắm nơi ít quân nhất | [ky-va-bien-co](features/ky-va-bien-co/design.md) |
| 4 | Sáu hệ khắc nhau một vòng, hệ nào cũng có một cái giá | [phai-he](features/phai-he/design.md) |
| 4 | Xin nước nhớ lại: lùi đúng 1 mùa, đổi bằng một Di huấn hoặc một con có tên, nghỉ 12 mùa | [lua-chon-tan-nhan](features/lua-chon-tan-nhan/design.md) |
| 6 | Trước đàn này có sáu mẻ thử, mỗi kỷ là một thảm họa từng xóa một mẻ. Mẹ Vực là con cuối cùng của mẻ 5 | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Hệ Thống ngừng phát xung điện sau mẻ 6 vì mẻ đó biết buồn, rồi chờ người chơi tới quyết định. Thiên lôi trong ván là do biển nhớ lại | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Mọi thứ có hai tên, tên huyền bí và tên kỹ thuật | [cot-truyen](features/cot-truyen/design.md) |
| 6 | Con người chọn hành tinh này vì nước ở đây giữ vết lâu hơn nơi khác | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Chín phái là chín khuôn Hệ Thống nạp sẵn vào mẻ 7 | [phai-he](features/phai-he/design.md) |
| 6 | Mười sáu nét tính, vết lòng và năm kiểu sụp đổ | [vong-co-ten](features/vong-co-ten/design.md) |
| 6 | Không ai trong đàn dùng chữ "buồn" cho tới khi tìm ra chữ đó. Chữ đó do mẻ 6 tự nghĩ ra | [giong-ke](features/giong-ke/design.md), [cau-do](features/cau-do/design.md) |
| 6 | Hai mươi bốn chuyện đầu tiên | [chuyen-trong-dan](features/chuyen-trong-dan/design.md) |
| 6 | Tên game, tên loài, tên vùng, tên kỷ, tên dị loại và tên trùm đều là tạm | [tu-dien](tu-dien.md) |
| 8 | Lúc phản kháng, các nút bị khóa dần và thủ lĩnh đọc lại những việc người chơi đã làm | [cot-truyen](features/cot-truyen/design.md) |
| 8 | Ba văn hóa: Thống trị, Che chở, Để mặc | [van-minh](features/van-minh/design.md) |
| 8 | Từ Hồi 4 Hệ Thống ra Mệnh lệnh: thưởng lớn, giá là đàn, từ chối được | [nhiem-vu](features/nhiem-vu/design.md) |
| 8 | Mười lăm luật, mười hai tục | [luat-va-tuc](features/luat-va-tuc/design.md) |
| 8 | Năm loại bệnh, nấc sâu và khí | [nuoc-va-benh](features/nuoc-va-benh/design.md) |
| 8 | Đề xuất mới: chia ngăn trong tổ | [ngan-to](features/ngan-to/design.md) |
| 8 | Đề xuất mới: nói chuyện theo giác quan, kẻ thù nhớ một điều | [doi-ngoai](features/doi-ngoai/design.md) |
| 8 | Dị loại thôi nghe thủ lĩnh, quay sang nghe ký ức của mẻ cũ. Chúng không sinh con được nên phải về cướp con non | [tach-bay](features/tach-bay/design.md) |
| 9 | Đổi đường thì mất hẳn chế độ cũ nhưng giữ dấu ấn. Ba dấu ấn cho ra một trong mười thần thoại | [doi-duong](features/doi-duong/design.md) |
| 9 | Quân Chủ quay lại Tự Do được. Cực Đoan đốt ký ức nên không lấy lại được | [doi-duong](features/doi-duong/design.md) |
| 9 | Phái đông nhất để lại một thần lực. Ngoài Bức Màn mùa không còn đều | [phai-he](features/phai-he/design.md), [giai-doan-2-4](features/giai-doan-2-4/design.md) |

## Tham khảo

Học ý tưởng, không chép tên, hình hay lời của game nào.

| Game | Học được gì | Dùng ở |
|---|---|---|
| [Niche](https://store.steampowered.com/app/440650) | Muốn điểm mạnh thì phải nhận điểm yếu, bệnh lây trong bầy | Cơ quan, Nước và bệnh |
| [Hollow Knight](https://saschb2b.github.io/game-mechanics/games/hollow-knight/lessons) | Bùa tốn ô, ít ô nên phải chọn, được lắp lố với một cái giá | Cơ quan |
| [Portal 2](https://gamedeveloper.com/design/portal-2-game-design-review-part-2) | Mỗi phòng dạy một ý rồi mới ghép | Câu đố, Nhiệm vụ |
| [Chants of Sennaar](https://gmtk.substack.com/p/a-puzzle-game-where-you-decipher) | Chữ học từ ngữ cảnh, chốt theo trang | Câu đố |
| [Rain World](https://unity.com/blog/exploring-procedural-design-rain-world) | Mỗi loài có cách riêng để dò ra mồi và mối đe dọa | Vết trong nước, Lưới thức ăn |
| [Empires of the Undergrowth](https://hoodedhorse.com/wiki/Empires_of_the_Undergrowth/Basic_Mechanics) | Đàn dắt bằng mùi, tổ chia ngăn | Vết trong nước, Ngăn tổ |
| [King of Dragon Pass](https://en.wikipedia.org/wiki/King_of_Dragon_Pass) và [Six Ages](https://blog.sixages.com/index.php/category/design/) | Vòng cố vấn vừa góp ý vừa là quân cờ, chuyện rút từ kho | Vòng có tên, Chuyện trong đàn |
| [Frostpunk](https://www.pcgamer.com/frostpunk-developers-on-hope-misery-and-the-ultimately-terrifying-book-of-laws) | Luật nào cũng có người đau vì nó | Luật và tục, Lựa chọn tàn nhẫn |
| [Against the Storm](https://adrianhon.substack.com/p/against-the-storm) | Mở vùng mù vừa được của vừa rước họa | Bản đồ |
| RimWorld, Dwarf Fortress, Crusader Kings 3 | Người kể chuyện giữ nhịp, ký ức đổi tính, làm trái tính thì mang vết | Vòng có tên, Chuyện trong đàn |
| Age of Empires, Northgard | Mỗi phe mạnh vào một thời, mỗi ô xây được ít nên phải chọn | Phái hệ, Ngăn tổ |

## Nhật ký (Change log)

**0.2 (2026-12-24):** thêm 14 trang: phái hệ, nhiệm vụ, cơ quan, vết trong nước, lưới thức ăn, nước và bệnh, vòng có tên, luật và tục, lựa chọn tàn nhẫn, chuyện trong đàn, giọng kể, câu đố, ngăn tổ, ngoại giao. Chốt D-015 tới D-027. Cân lại trận đánh theo chín phái, mọi con số trong Chiến đấu đã chạy lại. Điền các con số còn thiếu cho bản chơi thử: quái hai vùng đầu, trữ lượng bãi ăn, luật về xác, đi lại, cách cộng dồn.

**0.1 (2026-12-23):** tách bản thiết kế thành 17 tính năng, chốt công cụ, kiểu map và nền tảng (D-012, D-013, D-014).
