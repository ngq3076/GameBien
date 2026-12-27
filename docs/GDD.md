# The Abyss: sổ thiết kế

**Version:** 0.18 · **Updated:** 2026-12-27 · [Bản đầu](#bản-đầu) · [Tính năng](#mục-lục-tính-năng-feature-index) · [Quyết định](#quyết-định-decisions) · [Nhật ký](#nhật-ký-change-log)

Tên chính thức là **The Abyss**, giữ nguyên ở mọi thứ tiếng (D-102). Trang này chỉ nói game là gì, bản đầu gồm những gì, và chỉ đường tới từng tính năng. Luật và con số nằm trong `design.md` của tính năng đó. Thứ để dành cho các chương sau nằm trong [Kho](kho.md).

**Trước khi đổi bất cứ điều gì, đọc [Thứ tự ưu tiên](../CLAUDE.md#thứ-tự-ưu-tiên).**

Thư mục này là bản chính. Bản trên web để đọc và duyệt: [Thiết kế game](https://claude.ai/artifact/TqNZ68VQbFRodzZdKMnZYE).

## Tóm tắt

Người chơi điều khiển một thí nghiệm: nuôi một con vi khuẩn đơn bào thành quần xã có linh trí, rồi tự quyết định số phận của chúng. Mọi thứ diễn ra dưới nước, trên một hành tinh không có đất liền. Game nhìn từ trên, chơi theo lượt, mỗi lượt là một mùa.

Lõi của game là một **bàn cờ nước**. Việc gì đàn làm cũng để lại vết, vết trôi theo dòng, kẻ săn đi theo vết. Game cho thấy trước mùa sau sẽ ra sao, người chơi có vài nước đi để đổi nó. Mỗi phái là một chiêu mà phái khác không làm được.

| | |
|---|---|
| Thể loại | Nuôi quần xã theo lượt, đánh trận bằng đội hình và lệnh |
| Nền tảng | PC trước, điện thoại sau khi luật đã ổn |
| Một vòng | 60 tới 90 phút, khoảng 30 mùa. Chơi nhiều vòng, biển nhớ những gì vòng trước để lại |
| Tiếng | Việt và Anh, chọn ở màn vừa tải xong (D-103) |
| Công cụ | Godot 4.8, GDScript, nền dựng bằng Blender, sinh vật vẽ bằng shader |
| Đang chơi được | Một mạch: [Năm phút đầu](features/nam-phut-dau/design.md), [Nuôi đàn](features/nuoi-dan/design.md) qua sáu dạng, [đánh Kẻ Nuốt](features/chien-dau/design.md). Thêm ba thế cờ và buổi tập đánh. |

| Giai đoạn | Sinh vật | Nội dung chính |
|---|---|---|
| 1. Khởi nguyên | Đơn bào đến sinh vật biển cơ bản | Thí nghiệm, linh trí, văn minh đầu tiên, ba lựa chọn |
| 2. Cự thể | Sinh vật to lớn | Rời vùng thí nghiệm, sống theo con đường vừa chọn |
| 3. Bá chủ | Kẻ thống trị đại dương | Chiến tranh giữa các bá chủ |
| 4. Thần thoại | Rồng, Côn, Long Vương, Leviathan | Vượt thử thách cuối để hóa thần thoại |

Bản đầu kể trọn Giai đoạn 1 ở cỡ nhỏ. Ba giai đoạn sau nằm trong [Kho](kho.md).

## Bốn trụ

1. **Đúng phái, đúng chỗ, đúng thời.** Không phái nào mạnh mọi lúc. Thắng là do chọn, không phải do số to hơn.
2. **Biển có ký ức.** Việc gì cũng để lại vết. Vết trôi, kẻ khác đọc được, lặp đủ lâu thì biển không quên nữa.
3. **Thấy trước, rồi mới quyết.** Game nói trước điều gì thì điều đó phải xảy ra. Khó là ở chỗ chọn, không ở chỗ đoán mò.
4. **Mất mát phải đổi lấy thứ gì đó.** Chết trận, già, thiên lôi hay cả quần xã bị diệt đều để lại di sản cho lần sau.

## Ba câu giữ cho game không to hơn sức

1. Không viết thêm luật chơi nào cho tới khi lõi chơi được và vui.
2. Làm một góc thật đẹp trước, đo mất bao nhiêu giờ, rồi lấy số đó quyết định game to cỡ nào.
3. Hai tuần phải có một bản mở lên chơi được. Thêm một thứ thì bớt một thứ.

## Bản đầu

Phát miễn phí, tiếng Việt trước, chữ nằm trong file riêng để sau này thêm tiếng Anh. Đích: có một nhóm người chơi thích thật.

| Có | Bao nhiêu | Trong kho |
|---|---|---|
| Vùng | 2: Lòng Chảo Ấm, Rừng Tảo Trôi | 4 vùng sâu |
| Phái | 5: Mũi Lao, Rễ Xương, Hàm Cát, Mai Đá, Hoa Nọc. Mỗi phái một chiêu | 4 phái, sáu hệ |
| Nhóm | 3 tới 5, mỗi nhóm một đầu đàn có tên. Đầu đàn chết thì mất chiêu tới khi có con kế thừa | Bầy hàng trăm con tính từng lứa tuổi |
| Cơ quan | 8 | 16 |
| Quái | 6 loài nhỏ, 2 trùm: Kẻ Nuốt, Lưỡi Hái | 3 trùm |
| Kỷ | 1: Kỷ Lôi | 5 kỷ |
| Truyện | Trọn từ vi khuẩn tới lúc đàn hỏi lại người chơi, ba kết cục | Văn minh, di tích, chữ Đáy |

Năm chiêu, mỗi chiêu bẻ bàn cờ theo một kiểu. Con số nằm ở bảng Ngón riêng của [Phái hệ](features/phai-he/design.md):

| Phái | Chiêu | Bẻ bàn cờ thế nào |
|---|---|---|
| Mũi Lao | Đột kích | Đi hai ô một mùa |
| Rễ Xương | Rút xương | Xóa sạch vết ở một ô |
| Hàm Cát | Giăng bẫy | Giữ chân một kẻ săn |
| Mai Đá | Khép tổ | Bịt một khe, cả nước lẫn kẻ săn không qua được |
| Hoa Nọc | Gieo nọc | Thả một vết mà kẻ săn phải tránh |

### Các bản

Bản nào cũng mở lên là chơi được từ đầu tới cuối. Việc cụ thể nằm trên bảng việc: `backlog milestone list`, hoặc mở `backlog browser`.

| Bản | Mốc | Người chơi được gì mới | Xong khi |
|---|---|---|---|
| 1. Năm phút đầu | 24/12/2026 | Lừa bầy săn bằng máu, ngắm biển | Người thiết kế chơi và nói lõi có vui không |
| 2. Đầu đàn có tên | Giữa tháng 1 | Ba nhóm, mỗi nhóm một đầu đàn có tên. Hai phái đầu: Mũi Lao, Rễ Xương | Cùng một bài, hai phái giải theo hai đường khác nhau |
| 3. Kẻ Nuốt | Trước Tết, đầu tháng 2 | Trận đánh theo đội hình, đọc đòn sắp ra rồi đổi lệnh. Thắng thì đầu đàn đổi hình | Thua thì biết vì sao, thắng thì muốn khoe |
| 4. Mười lăm phút đẹp | Cuối tháng 3 | Ba bản trên nối thành một mạch nuôi đàn thật, thêm Mai Đá, năm đội hình, có lưu game và nhạc | Năm người lạ chơi, ít nhất ba người hỏi khi nào có tiếp |
| 5. Năm phái, hai vùng | Chưa đặt mốc | Hai phái còn lại, Rừng Tảo Trôi, Lưỡi Hái, 8 cơ quan, Kỷ Lôi | Không phái nào thừa |
| 6. Đàn hỏi lại | Chưa đặt mốc | Đàn mất dần nghe lời, ba kết cục, biển nhớ giữa các vòng | Chơi vòng hai thấy khác vòng một |
| 7. Phát hành | Chưa đặt mốc | Năm người chơi thử nữa, sửa, đưa lên mạng | Ai cũng tải về chơi được |

Mốc của Bản 5 trở đi chỉ đặt sau Bản 4, khi đã đo được một vùng đẹp và một phái mất bao nhiêu giờ.

## Vòng chơi

```
đọc vết và điềm -> phân việc -> ra lệnh -> qua mùa -> có thức ăn, con non, chuyện mới
      ^                                                          |
      |                                                          v
   để lại vết  <-  đánh, chiếm nơi mới  <-  lên phái, lắp cơ quan  <-  săn lấy Gene
```

## Năm bộ máy

Một người làm được game là nhờ chỉ viết năm bộ máy, còn lại là thêm dòng vào file dữ liệu. Chương sau chỉ thêm vùng, bậc và quái, không thêm bộ máy mới. Cơ chế nào không chạy được bằng năm bộ này thì coi như chưa nên làm.

| Bộ máy | Làm gì | Ai dùng | Bản |
|---|---|---|---|
| Vết | Mỗi ô giữ vết, vết trôi, phai | Kẻ săn, câu đố, năm chiêu | 1, đã chạy |
| Hiệu ứng | Ai được cộng trừ gì, khi nào | Chiêu của phái, cơ quan, trận đánh | 2 |
| Nếu – thì | Đủ điều kiện thì chuyện xảy ra, có món nợ về sau | Nhiệm vụ, chuyện, dòng máy | 4 |
| Quan hệ | Ai nhớ gì về ai | Đầu đàn, lúc đàn phản kháng | 6 |
| Số đông | Sinh, chết, đói, lây | Lưới thức ăn, bệnh | Trong kho |

## Mục lục tính năng (Feature index)

Cột Bản cho biết tính năng vào game từ bản nào. **Kho** là để dành cho chương sau. Trạng thái **idea** là đề xuất chưa duyệt.

### Đang chơi được

| Feature | Status | Bản | Bản đầu lấy gì | Docs |
|---|---|---|---|---|
| Năm phút đầu | implemented | 1, 5 | Bản chơi đầu tiên, bảy nhịp, hai bài đố. 5.2: Kẻ Nuốt chắn cửa, đàn không bị đánh tan | [design](features/nam-phut-dau/design.md) |
| Cả đàn qua tầng | designed | 5 | Từ Vùng 2: nhiều nhóm đi cùng, mẫu gen để nuôi lại, trinh sát map tối, mùi nước, chỗ nấp cạnh trùm | [design](features/ca-dan/design.md) |
| Nuôi đàn | implemented | 4, 5 | Mạch luật từ vi khuẩn tới Kẻ Nuốt: ba thân, ba phái, đủ 12 con, thua thì về nuôi tiếp. 5.2: ba chuyến, mỗi chuyến một nhóm để đỡ một đòn | [design](features/nuoi-dan/design.md), [từng màn](features/nuoi-dan/man-hinh.md) |
| Góc nhìn | implemented | 4, 5 | Lia map bằng đẩy mép, kéo, lăn chuột, phím và bản đồ nhỏ. Máy không bao giờ tự đi. 5.2: mỗi chuyến một khung đứng yên | [design](features/goc-nhin/design.md) |
| Mức đồ họa | implemented | 5 | Năm mức từ Rất nhẹ tới Rất cao, Theo máy và Tự chọn. Map nào cũng phải thiết kế đủ mọi mức | [design](features/do-hoa/design.md) |
| Âm thanh | implemented | 4 | Mỗi phái một nhạc cụ, nghe thấy nguy trước khi nhìn thấy, chỉnh riêng nhạc và tiếng động | [design](features/am-thanh/design.md) |
| Bản đồ | in progress | 1, 5 | Vùng 1 đủ 16 ô có hình thật. Vùng 2 ở Bản 5 | [design](features/ban-do/design.md) |
| Vết trong nước | in progress | 1, 2, 5 | Vết Máu, vết Độc của Hoa Nọc. Vết hằn ở Bản 6 | [design](features/vet-nuoc/design.md) |
| Quái và quần xã đối thủ | in progress | 1, 3, 5 | Hạt Trôi, Bầy Mút. Sáu loài nhỏ và hai trùm đầu | [design](features/quai-va-doi-thu/design.md) |
| Giọng kể và nhật ký máy | in progress | 1, 6 | Giọng "chưa có giác quan" và dòng máy | [design](features/giong-ke/design.md) |

### Lõi: phái và tiến hóa

| Feature | Status | Bản | Bản đầu lấy gì | Docs |
|---|---|---|---|---|
| Điểm thuộc tính | implemented | 2, 5 | Mỗi con còn lại ở chặng một cho 1 điểm, nhiều nhất 5, chia trước lúc nuôi đàn. 5.2: hỏi sau khi đã thấy Kẻ Nuốt, chia sẵn | [design](features/diem-thuoc-tinh/design.md) |
| Phái hệ | in progress | 2, 4, 5 | Năm phái, mỗi phái một chiêu, khắc nhau trong trận, hợp mùa hợp kỷ | [design](features/phai-he/design.md) |
| Nhiệm vụ | designed | 2, 4, 6 | Việc để mở từng phái, và trục truyện rút gọn | [design](features/nhiem-vu/design.md) |
| Cơ quan | designed | 5 | Tám cơ quan đầu, lắp cho đầu đàn | [design](features/co-quan/design.md) |
| Tiến hóa | in progress | 3, 4, 5 | Ba thân đầu có hình riêng. Đầu đàn hóa hình sau khi hạ trùm | [design](features/tien-hoa/design.md) |

### Đàn

| Feature | Status | Bản | Bản đầu lấy gì | Docs |
|---|---|---|---|---|
| Mùa và điểm lệnh | in progress | 2 | Mỗi nhóm một nước mỗi mùa. Mùa 2 tới 3 phút | [design](features/thoi-gian/design.md) |
| Chỉ số và thủ lĩnh | in progress | 2, 3 | Đầu đàn có tên của từng nhóm, truyền ngôi | [design](features/thu-linh/design.md) |
| Chiến đấu | in progress | 3, 4 | Màn riêng, năm đội hình, đọc đòn sắp ra rồi chọn lệnh ngay | [design](features/chien-dau/design.md) |
| Kiếm ăn và săn bắt | designed | 1, 2 | Ăn để tách đôi. Không có bảng phân việc | [design](features/kiem-an/design.md) |
| Địa hình và nơi cư trú | designed | 4 | Một tổ, lớn và sáng dần theo thành tựu | [design](features/noi-cu-tru/design.md) |
| Vòng có tên | designed | 6 | Ba tới năm đầu đàn góp ý và cãi lại | [design](features/vong-co-ten/design.md) |
| Tách bầy và dị loại | designed | 6 | Oán làm đàn chậm nghe, rồi thôi nghe | [design](features/tach-bay/design.md) |
| Lựa chọn tàn nhẫn | designed | 6 | Hai lựa chọn, và xin nước nhớ lại một mùa | [design](features/lua-chon-tan-nhan/design.md) |
| Sinh sôi và tuổi thọ | designed | Kho |  | [design](features/sinh-soi/design.md) |
| Luật và tục | designed | Kho |  | [design](features/luat-va-tuc/design.md) |
| Ngăn tổ | idea | Kho |  | [design](features/ngan-to/design.md) |
| Ngoại giao và kẻ thù nhớ mặt | idea | Kho |  | [design](features/doi-ngoai/design.md) |

### Biển và truyện

| Feature | Status | Bản | Bản đầu lấy gì | Docs |
|---|---|---|---|---|
| Kỷ, cơ duyên và biến cố | designed | 5 | Kỷ Lôi | [design](features/ky-va-bien-co/design.md) |
| Thế giới quan | designed | 6 | Biển có ký ức, sáu mẻ trước, con người ở phía trên | [design](features/the-gioi-quan/design.md) |
| Cốt truyện Giai đoạn 1 | designed | 4, 6 | Năm hồi rút gọn, cảnh đàn hỏi lại | [design](features/cot-truyen/design.md) |
| Câu đố | in progress | 1, 2, 5 | Kiểu "hiểu luật thì qua" | [design](features/cau-do/design.md) |
| Ba lựa chọn và vòng lặp | designed | 6 | Ba kết cục, và biển nhớ gì mang sang vòng sau | [design](features/ba-lua-chon/design.md) |
| Chuyện trong đàn | designed | 6 | Sáu chuyện đầu | [design](features/chuyen-trong-dan/design.md) |
| Lưới thức ăn | designed | Kho |  | [design](features/luoi-thuc-an/design.md) |
| Nước và bệnh | designed | Kho |  | [design](features/nuoc-va-benh/design.md) |
| Văn minh và di tích | designed | Kho |  | [design](features/van-minh/design.md) |
| Đổi đường | designed | Kho |  | [design](features/doi-duong/design.md) |
| Giai đoạn 2 tới 4 | designed | Kho |  | [design](features/giai-doan-2-4/design.md) |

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
| D-026 | 2026-12-24 | ~~Mỗi mùa từ 5 phút, ván đầu từ 8 giờ~~ Thay bằng D-029 | Mỗi mùa 1,5 phút | Người thiết kế chọn | [thoi-gian](features/thoi-gian/design.md) |
| D-027 | 2026-12-24 | ~~Bản chơi thử đầu tiên có Vết và Cơ quan. Vòng có tên và lưới thức ăn làm sau~~ Thay bằng D-028 và D-038 | Làm cả bốn cùng lúc | Người thiết kế chọn | Thứ tự các chặng |
| D-028 | 2026-12-24 | Bản đầu kể trọn câu chuyện ở cỡ nhỏ: 2 vùng, 5 phái, 8 cơ quan, 6 quái, 2 trùm, 1 kỷ, ba kết cục. Phần còn lại cất vào kho | Làm chương 1 dài của game lớn | Người thiết kế chọn | [Bản đầu](#bản-đầu), [Kho](kho.md) |
| D-029 | 2026-12-24 | Một vòng 60 tới 90 phút, chơi nhiều vòng, biển nhớ giữa các vòng | Một ván dài 8 giờ | Người thiết kế chọn | [thoi-gian](features/thoi-gian/design.md) |
| D-030 | 2026-12-24 | Đàn là 3 tới 5 nhóm, mỗi nhóm có một đầu đàn có tên. Đầu đàn chết thì mất chiêu tới khi có con kế thừa | Bầy hàng trăm con không tên | Người thiết kế chọn | [thu-linh](features/thu-linh/design.md) |
| D-031 | 2026-12-24 | Mỗi phái một chiêu riêng, không phái nào làm thay được phái khác. Vẫn giữ khắc nhau, hợp mùa hợp kỷ | Phái khác nhau chủ yếu ở con số | Người thiết kế chọn | [phai-he](features/phai-he/design.md) |
| D-032 | 2026-12-24 | Giữ Godot | Chuyển sang web bằng Three.js | Người thiết kế chọn | Code |
| D-033 | 2026-12-24 | Trận đánh ở màn riêng, xếp ba hàng. Thắng trùm nhờ đọc đòn sắp ra, đổi lệnh đúng nhịp, và chọn đúng phái | Đánh ngay trên bản đồ | Người thiết kế chọn | [chien-dau](features/chien-dau/design.md) |
| D-034 | 2026-12-24 | Đàn phản kháng theo hai cách đi cùng nhau: mất dần quyền (cãi, chậm, thôi nghe) và bắt đầu hỏi lại người chơi | Một cảnh phản kháng duy nhất ở cuối | Người thiết kế chọn | [cot-truyen](features/cot-truyen/design.md) |
| D-035 | 2026-12-24 | Sinh vật phát sáng trong nước tối, nền gần như phim tài liệu. Vàng ấm là mình, bạc hà là ăn được, đỏ là máu và kẻ săn, xanh nhạt là đi được | Hoạt hình, hoặc vẽ tay | Người thiết kế chọn | [nam-phut-dau](features/nam-phut-dau/design.md) |
| D-036 | 2026-12-24 | Phát miễn phí. Tiếng Việt trước, chừa sẵn chỗ cho tiếng Anh. Lượng chữ vừa phải | Bán, hoặc nhiều chữ như tiểu thuyết | Người thiết kế chọn | `game/data/text_vi.json` |
| D-037 | 2026-12-24 | Thần thoại biển Việt có trong game nhưng ẩn trong truyện và tên gọi | Đặt thẳng lên bề mặt | Người thiết kế chọn | [the-gioi-quan](features/the-gioi-quan/design.md) |
| D-038 | 2026-12-24 | Mỗi bản khoảng hai tuần, mở lên là chơi được. Lõi chưa vui thì không viết thêm luật | Làm xong hết luật rồi mới làm hình | Kế hoạch cũ có 43.000 chữ mà mới 62 dòng code | [Các bản](#các-bản) |
| D-039 | 2026-12-24 | Thành tựu thấy được ở bốn chỗ: đầu đàn đổi hình, tổ lớn và sáng dần, danh hiệu, cây dòng họ | Chỉ cộng số | Người thiết kế chọn | Bản 3, 4, 6 |
| D-040 | 2026-12-24 | Trước khi nói một bản là xong thì phải qua mười hai câu của `soi-game` | Tin cảm giác của người vừa làm | Người thiết kế giao cho Claude chọn | [skill](skill.md) |
| D-041 | 2026-12-24 | Trong bản đang chơi, cả vết xuôi một ô rồi phai 1 | Một nửa trôi, một nửa ở lại | Nhìn một đám máu là đoán được mùa sau nó ở đâu | [vet-nuoc](features/vet-nuoc/design.md) |
| D-042 | 2026-12-24 | Có người dẫn đường nói thẳng với người chơi: câu dẫn, việc cần làm, mũi tên. Tắt được | Chỉ dạy bằng hình, không dùng lời | Người thiết kế chơi thử, lúc đầu không biết nên làm gì | [giong-ke](features/giong-ke/design.md), [nam-phut-dau](features/nam-phut-dau/design.md) |
| D-043 | 2026-12-24 | Mỗi con còn lại sau lượt đầu cho 1 điểm thuộc tính tự do, nhiều nhất 5, chia cho lượt sau | Lượt nào cũng bắt đầu như nhau | Người thiết kế đặt luật | [diem-thuoc-tinh](features/diem-thuoc-tinh/design.md) |
| D-044 | 2026-12-24 | Hai phái đầu là Mũi Lao, đi hai ô một mùa, và Rễ Xương, xóa vết ở một ô | | Người thiết kế chốt | [phai-he](features/phai-he/design.md) |
| D-045 | 2026-12-24 | Đầu đàn chết thì nhóm chờ 3 mùa mới có con kế thừa dùng được chiêu | | Người thiết kế chốt | [thu-linh](features/thu-linh/design.md) |
| D-046 | 2026-12-24 | Nhóm từ 4 con che được đầu đàn, ít hơn thì đầu đàn chết trước. Tên đến từ chuyện vừa xảy ra | Bầy bắt ngẫu nhiên một con | Người chơi phải biết trước và tự chọn mất ai | [thu-linh](features/thu-linh/design.md) |
| D-047 | 2026-12-24 | Nhóm vào phái bằng việc đã làm: bơi liền 3 mùa thành Mũi Lao, 2 mùa đứng giữa máu thành Rễ Xương | Chọn phái từ một bảng | Cách chơi của mình quyết định mình là ai | [phai-he](features/phai-he/design.md) |
| D-048 | 2026-12-24 | Mục tiêu luôn nằm trên màn hình, có nút Gợi ý chỉ nước đi an toàn, có mục Hướng dẫn chơi | Chỉ dẫn bằng lời, để người chơi tự mò | Người thiết kế góp ý: chơi vẫn mông lung | [giong-ke](features/giong-ke/design.md) |
| D-049 | 2026-12-24 | Mạch phải liền từ đầu tới cuối: đàn có gì là do tự nuôi, chơi lại là sạch, chưa đủ con và đủ dạng thì chưa gặp trùm | Tổ đẻ bù cho đủ quân, đổi phái trước trận | Người thiết kế chơi bản 4.2: đàn nhỏ xíu đã gặp trùm, đánh thử xong có luôn con tiến hóa | [nuoi-dan](features/nuoi-dan/design.md) |
| D-050 | 2026-12-24 | Trước trùm phải đi qua ba thân rồi ba phái, sáu dạng. Mai Đá vào game từ Bản 4 | Chỉ hai phái, hoặc chỉ thêm số con | Người thiết kế chọn | [nuoi-dan](features/nuoi-dan/design.md), [phai-he](features/phai-he/design.md) |
| D-051 | 2026-12-24 | Đánh thử mở ngay từ đầu, chỉ để dạy cách đánh. Trận thật trùm không đứng chờ, thấy dấu hiệu là phải chọn lệnh ngay | Trùm luôn đợi người chơi bấm | Người thiết kế đặt luật | [chien-dau](features/chien-dau/design.md) |
| D-052 | 2026-12-24 | Thua Kẻ Nuốt thì về nuôi tiếp với số con còn sống, mỗi nhóm ít nhất 1 con | Đánh lại ngay, hoặc nuôi lại từ đầu | Người thiết kế chọn | [nuoi-dan](features/nuoi-dan/design.md) |
| D-053 | 2026-12-24 | Đội hình có nhiều hình dạng, chọn tùy đối thủ. Sửa phần "xếp ba hàng" của D-033 | Chỉ ba hàng trước, giữa, sau | Người thiết kế đặt luật | [chien-dau](features/chien-dau/design.md) |
| D-054 | 2026-12-25 | Góc nhìn là của người chơi. Game chỉ mượn máy quay cho cảnh truyện hoặc chuyện lớn ngoài khung, mượn xong trả đúng chỗ cũ | Máy tự bay theo nhóm đang chọn | Người thiết kế muốn lia như Liên Minh Huyền Thoại | [goc-nhin](features/goc-nhin/design.md) |
| D-055 | 2026-12-25 | Bản 5 làm hai phái còn lại trước, ngay trong Vùng 1: Trườn và Vòm mỗi thân hai ngả, việc đã làm quyết định ngả nào. Claude đặt, người thiết kế chưa chơi thử | Làm Rừng Tảo Trôi hoặc Lưỡi Hái trước | Năm phái cho bốn đội khác nhau và lý do chơi vòng hai, mà không cần vẽ vùng mới | [phai-he](features/phai-he/design.md) |
| D-056 | 2026-12-25 | Khóa trước, chìa sau: Kẻ Nuốt nằm chắn Cửa Vực từ cuối chặng một, bảng Đội đánh Kẻ Nuốt cho thấy mỗi đòn cần nhóm nào, và mục tiêu nào cũng nói để làm gì. Bỏ chuyện đàn bị đánh tan làm ba | Kẻ Nuốt lướt qua rồi đánh tan đàn, như bản 5.1 | Người thiết kế chơi 5.1 mà không biết mình đang làm gì. Về tới nhà rồi mất sạch, và chưa bao giờ thấy thứ mình phải chuẩn bị cho | [nuoi-dan](features/nuoi-dan/design.md), [nam-phut-dau](features/nam-phut-dau/design.md), [giong-ke](features/giong-ke/design.md) |
| D-057 | 2026-12-25 | Nuôi đội qua ba chuyến theo thứ tự Trườn, Vòm, Lướt, mỗi chuyến một nhóm, bấm là đi. Điều khiển ba nhóm cùng lúc (mốc 2.1) dời sang Vùng 2 | Giữ ba nhóm cùng lúc và thêm lời dẫn. Mở dần từng nhóm. Cho chọn thứ tự | Ba nhóm, hai ngả, năm chiêu dồn vào cùng một phút thì không ai học kịp | [nuoi-dan](features/nuoi-dan/design.md), [thoi-gian](features/thoi-gian/design.md), [goc-nhin](features/goc-nhin/design.md) |
| D-058 | 2026-12-25 | Vừa mọc thân thì chọn ngả bằng hai thẻ, rồi vẫn phải làm đủ việc mới lên phái. Lên phái là lột xác, máu loang ra đánh thức Bầy Mút. Sửa D-047 | Phái đến từ số đếm ngầm như 5.1. Chọn thẻ là có phái ngay | Cách chơi của mình vẫn quyết định mình là ai, nhưng giờ là chọn có chủ ý, và chiêu mới có việc để làm ngay | [phai-he](features/phai-he/design.md), [nuoi-dan](features/nuoi-dan/design.md) |
| D-059 | 2026-12-25 | Trong trận, mỗi lệnh thuộc về một nhóm: Dồn là Trườn, Giữ là Vòm, Vòng sườn là Lướt. Mất nhóm nào mất lệnh đó | Chỉ Vòng sườn cần Mũi Lao, như 5.1 | Nối thẳng việc nuôi với việc đánh. Thử 300 trận mỗi đội thì độ khó gần như không đổi | [chien-dau](features/chien-dau/design.md) |
| D-060 | 2026-12-25 | Sau mỗi chuyến có buổi tập chừng nửa phút, dùng chính nhóm vừa nuôi để đỡ đúng đòn của nó | Để tới trận thật mới gặp cả ba đòn cùng lúc | Nuôi xong là thấy dùng được ngay | [chien-dau](features/chien-dau/design.md) |
| D-061 | 2026-12-26 | Hướng nước chảy tự hiện trên biển bằng vài chùm sợi mảnh mờ, hiện rồi tan. Máu ở đâu thì chùm chảy ra từ đó nhuốm đỏ | Rê chuột vào từng ô mới thấy | Người thiết kế chơi rồi nói: không thấy hướng nước thì không tính được gì | [vet-nuoc](features/vet-nuoc/design.md) |
| D-062 | 2026-12-26 | Mọi thay đổi về hình phải đưa ảnh cho người thiết kế duyệt trước, rồi mới sửa game | Làm xong cả bản rồi mới đưa xem | Vệt nước 5.2.1 làm trọn rồi phải làm lại. Duyệt sớm thì chỉnh ít thứ hơn | [Luật làm việc](../CLAUDE.md) |
| D-063 | 2026-12-26 | Người chơi đặt tên cho đầu đàn lúc nó mọc thân, trên một thẻ giữa màn, mỗi nhóm đúng một lần. Con lên thay thì tự có tên | Máy tự đặt từ mùa đầu. Gõ tên ngay dưới con vật giữa biển | Người thiết kế muốn vậy và đã duyệt hình. Tên tự đặt thì tiếc hơn khi mất | [nuoi-dan](features/nuoi-dan/design.md) |
| D-064 | 2026-12-26 | Thế cờ chơi bằng bất kỳ dạng nào đã nuôi ra được, dạng chưa có thì khóa | Luôn chỉ có Mũi Lao và Rễ Xương | Dạng mình nuôi mà không thấy ở đó thì vô lý. Thế 3 phải đổi chỗ bắt đầu thì cả năm mới giải được | [cau-do](features/cau-do/design.md) |
| D-065 | 2026-12-26 | Mỗi chiêu một tờ mô tả có cảnh mẫu tự chạy, dùng chung ở mọi chỗ có chiêu | Mỗi màn một câu riêng | Người thiết kế nói cơ chế và mô tả chiêu chưa rõ. Nhìn cảnh thì hiểu nhanh hơn đọc | [phai-he](features/phai-he/design.md) |
| D-066 | 2026-12-26 | Cảnh mẫu của chiêu là ba khung đứng yên, mỗi khung một bước. Sửa D-065 | Một cảnh diễn đi diễn lại qua ba chỗ trên biển. Một cảnh rộng không có khung | Ba vòng tròn nối bằng mũi tên trông như ba bước, mà ô giữa lại là chỗ nước trống, lâu lâu nháy lên. Người thiết kế không biết đó là gì, đã duyệt hình mới | [phai-he](features/phai-he/design.md) |
| D-067 | 2026-12-26 | Mỗi nhóm có đủ sáu chỉ số: Công, Thủ, Né, Tốc độ, Lý trí, Sinh sản. Có việc trong trận trùm, và từ map thứ hai thì cả trên đường đi, theo tỉ lệ và báo trước. Map mới nào cũng phải điền bảng chỉ số mới được coi là xong | Chỉ số chỉ dùng trong trận. Bật luôn phần đường đi ở map tân thủ | Người thiết kế đặt luật và dặn đừng để sót khi làm map mới | [thu-linh](features/thu-linh/design.md) |
| D-068 | 2026-12-26 | Bản đồ tách chỗ ở và lối qua. Vùng 1 còn sáu chỗ ở, mỗi thân đúng hai, phải tới cả hai mới mọc thân. Mồi chỉ có ở chỗ ở | Gần như ô nào cũng mọc được thân, như bản 5.2.5 | Người thiết kế thấy quá nhiều điểm tiến hóa nên quá dễ, và phải có lý do để đi xa | [ban-do](features/ban-do/design.md) |
| D-069 | 2026-12-26 | Địa hình phải nhìn ra được: cát vàng trắng ấm tối, rạn lấp lánh nhiều màu, xoáy thấy hướng xoáy, cả map vẫn tối. Có màn hướng dẫn bản đồ sau bài về Tổ | Chỉ ghi tên địa hình bằng chữ | Không nhìn ra đất gì thì không tính được sống ở đâu | [ban-do](features/ban-do/design.md) |
| D-070 | 2026-12-26 | Map nào cũng làm phiếu tối giản trước, đi thử và máy giải được, rồi mới dựng map thật. Người thiết kế cũng tự làm phiếu và gửi | Dựng thẳng map thật rồi mới thử | Sửa một dòng chữ rẻ hơn sửa một bức tranh. Hai bên cùng nói một thứ tiếng về map | [mo_hinh_map](../tools/mo_hinh_map/README.md) |
| D-071 | 2026-12-26 | Mọi chữ trong game theo giọng u tối biển sâu, gãy gọn, như sinh vật từ trên cao nhìn xuống sự sống nhỏ bé | Người dẫn đường nói như người ngồi cạnh | Người thiết kế thấy giọng nói chuyện thường không hợp game | [giong-ke](features/giong-ke/design.md) |
| D-072 | 2026-12-26 | Chỉ số ghi bằng số nhỏ, mỗi thứ vài điểm, không trần. Kẻ địch cũng có số. Mọi chỗ dùng một phép tính: số mình chia tổng hai số | Vẽ thanh. Số hàng chục, hàng trăm | Thanh thì dạng mạnh hơn sau này không vẽ nổi. Số to từ đầu thì các dạng sau khó ghi và khó cân | [thu-linh](features/thu-linh/design.md) |
| D-073 | 2026-12-26 | Xếp quân có ý nghĩa: đứng chỗ nào hứng đòn đó. Sai chỗ thì đỡ được một phần theo quãng bơi và Tốc độ, thiếu nhóm thì nhóm khác gượng đỡ. Có bài học xếp quân | Chỗ đứng gần như không ảnh hưởng, như bản 5.2.5 | Đo bản 5.2.5: đáp đúng thì xếp kiểu nào cũng thắng từ 99% | [chien-dau](features/chien-dau/design.md) |
| D-074 | 2026-12-26 | Ra trận nhiều nhất ba nhóm, mỗi nhóm 4 tới 5 con, tổ giữ được cả năm dạng, chọn quân ở góc màn xếp quân. Bảng số nhỏ của năm dạng và Kẻ Nuốt mạnh hơn. Thứ tự nuôi là Vòm, Lướt, Trườn, sửa D-057 | Mang hết quân ra trận. Giữ thứ tự Trườn, Vòm, Lướt | Người chơi có thể không đánh mà nuôi đủ năm dạng. Trên map mới, Trườn phải đi xa nhất nên để sau cùng | [chien-dau](features/chien-dau/design.md), [nuoi-dan](features/nuoi-dan/design.md) |
| D-075 | 2026-12-26 | Một lệnh gọi ba nhịp liền thì Kẻ Nuốt đoán ra, chỉ còn đỡ được 0,35. Máu của nó 800 lên 1.800. Claude tự đặt, người thiết kế cho phép tự tối ưu | Để nguyên, hoặc bắt nhóm nghỉ một nhịp | Đo thấy năm con mỗi nhóm mà bấm mãi Dồn thắng 72 tới 93 trận trên 100. Đọc đúng đòn thì không bao giờ gặp luật này | [chien-dau](features/chien-dau/design.md) |
| D-076 | 2026-12-26 | Vùng 2 đi theo bảy bước: ba chuyến dời tổ, ba chuyến lên bậc hai, trận Lưỡi Hái. Chỉ số trên đường dùng chung phép tính của trận, cộng dồn từng mùa và báo trước. Vẫn từng nhóm một. Claude quyết, người thiết kế giao toàn quyền | Tung xúc xắc xem có kẹt không. Ba nhóm cùng lúc ngay ở Vùng 2 | Game luôn cho thấy trước mùa sau, may rủi thì không tính được. Vùng này đã có ba luật mới | [vung-2](features/ban-do/vung-2.md) |
| D-077 | 2026-12-26 | Map mới phải được phép tính nói "chắc chắn đi được" cho mọi dạng, và đủ rối: không ô cụt, không chỗ thắt, từ mười vòng lối trở lên. Số của trùm mới cũng chọn bằng phép tính trước, đo bằng trận thật sau. Claude tự tìm cách, người thiết kế giao | Chơi thử nhiều lần. Chỉ dựa vào máy đi thử hết mọi cách | Người thiết kế muốn đỡ phải test. Tránh được mùi thì quái chỉ còn là lịch biết trước, nên chứng minh được | [toan-map](features/ban-do/toan-map.md) |
| D-078 | 2026-12-26 | Map lấy tông của bản 5.2.5 làm gốc: một vũng nhỏ giữa đáy sâu. Vũng và lối đi giữ ánh sáng, vách đá quanh đó chìm vào nước xanh đen, cát dịu và bớt vàng, không chỗ nào chói. Người thiết kế xem hai kiểu và chọn kiểu B | Sáng đều như bản cũ | Người thiết kế cần sự u tối của bản cũ và cảm giác một vùng nước nhỏ sâu dưới biển. Chỗ đi được sáng hơn chỗ không đi được nên nhìn là biết lối | [ban-do](features/ban-do/design.md) |
| D-079 | 2026-12-26 | Đồ họa có năm mức cộng Theo máy và Tự chọn. Map, hiệu ứng, con vật mới nào cũng phải thiết kế đủ mọi mức, mức thấp chỉ bớt phần đẹp chứ không bớt thứ để tính đường | Chỉ hạ độ nét như trước 5.2.9 | Người thiết kế sợ máy yếu gặp lỗi hình, và muốn máy mạnh được đẹp hơn. Đo thấy chỉ hạ nét thì bớt được bốn phần mười | [do-hoa](features/do-hoa/design.md) |
| D-080 | 2026-12-26 | Vùng 2 là ba tầng nối nhau, mỗi thân đi cả ba, 71 tới 80 mùa một nhóm. Tầng chia thành khu, sang khu khác chỉ có cửa riêng của từng thân và phải dùng chiêu. Map từ đây do máy tính đường trước rồi mới dựng: chắc chắn đi được, không dùng chiêu thì không qua, ít nhất bốn cách giải, không ô thừa. Chín phiếu và số mùa ở đây đã thay bằng D-088. Thay phần ba chuyến dời tổ của D-076 và phần đếm vòng lối của D-077 | Thêm lối, thêm vòng vào map một màn | Người thiết kế thấy map cũ chồng chéo mà bốn mùa đã xong. Thêm lối chỉ thêm đường tắt, vách mới làm đường dài ra và mỗi thân một đường | [vung-2](features/ban-do/vung-2.md), [toan-map](features/ban-do/toan-map.md) |
| D-081 | 2026-12-26 | Quy trình cao nhất cho mọi việc: tự tìm cách, nêu, bàn, duyệt rồi mới cập nhật quy tắc, thiết kế, duyệt lần hai rồi mới sửa game. *D-096 đã rút còn một lần duyệt* | Tự làm luôn rồi báo sau | Người thiết kế khóa quy trình này để không phải sửa lại nhiều thứ, và để luật mới được bàn kỹ trước khi vào game | [CLAUDE.md](../CLAUDE.md) |
| D-082 | 2026-12-26 | Từ Vùng 2, cả đàn bơi chung một khối, tách nhiều nhất hai đoàn, mỗi mùa mỗi đoàn một việc. Giúp nhau là dùng chiêu và tốn trọn lượt. Thay phần từng nhóm một của D-076 | Lần lượt từng nhóm. Giúp nhau miễn phí | Đi lần lượt thì hai nhóm kia không có việc gì. Người thiết kế muốn giúp nhau cũng phải tính vào lượt | [ca-dan](features/ca-dan/design.md) |
| D-083 | 2026-12-26 | Dạng đã mất thì nuôi lại theo ba đường: tại tầng, rút từ mẫu gen, lùi về map cũ. Mẫu gen đếm một lần khi tới mỗi tầng, cứ 4 con sống là 1 mẫu, hết tầng thì hỏng | Giữ một con ở nhà làm giống. Kho gen giữ mãi | Gen phải còn mới và chỉ con sống mới cho được. Mẫu có hạn thì nuôi đông trước khi xuống tầng mới có nghĩa | [ca-dan](features/ca-dan/design.md) |
| D-084 | 2026-12-26 | Map mới tối đen, phải cử đội trinh sát mở đủ mọi ngách rồi cả đàn mới đi. Mở xong một con vỡ sáng để truyền tin. Vùng 1 không có | Cho thấy cả map ngay từ đầu | Người thiết kế muốn người chơi phải tính cử ai đi, và có nhiều lối sau khi mở xong | [ca-dan](features/ca-dan/design.md) |
| D-085 | 2026-12-26 | Mùi nước: ở một tầng càng lâu thì quái càng thức nhiều, nhiều nhất ba mốc | Đói thì mất con. Mồi có hạn. Chấm điểm | Phải có thứ khiến mùa đắt lên thì mọi cái giá tính bằng mùa mới là giá. Đói và mồi có hạn dễ thua dồn thua | [ca-dan](features/ca-dan/design.md) |
| D-086 | 2026-12-26 | Map có trùm chắn lối thì phải có chỗ nấp cho đoàn tới trước: hốc ngay trong vực trùm, ô trú cạnh vực, hoặc cả hai, máy bốc theo từng map | Bắt cả đàn tới cùng lúc mới gặp trùm | Người thiết kế nêu: đoàn tới trước mà thiếu dạng thì không dọn được trùm và không có chỗ ở | [ca-dan](features/ca-dan/design.md) |
| D-087 | 2026-12-26 | Bản tinh gọn ngay ngắn, map thật phải hỗn loạn tự nhiên mà giữ đúng ô nối ô. Mười luật map mới. Ba tầng Vùng 2 dựng lại cho dài hơn, chừng 30, 40, 50 mùa cho cả đàn, sửa D-080 | Dựng map thật theo đúng lưới của phiếu | Map thẳng hàng thì không thật và không huyền bí. Cả đàn đi chung thì ba tầng cũ chỉ còn 22 tới 25 mùa | [ban-do](features/ban-do/design.md#luật-cho-mọi-map-từ-vùng-2) |
| D-088 | 2026-12-26 | Người thiết kế duyệt lần hai bản bốn của Vùng 2: ba tầng 26, 34, 41 ô cho cả đàn, thay chín phiếu của D-080. Chốt thêm: nút Vào trận khóa tới khi đủ ba thân và đủ con; máu loang vào vực thì mỗi nhóm trong hốc mất một con; thua thì lùi về chỗ nấp; xác còn ấm chỉ bớt mồi, vẫn tốn một mẫu gen; tới ô có mồi là ăn luôn trong mùa đó | Xác thay được mẫu gen. Thua thì về đầu vùng. Ăn tốn một mùa riêng | Xác thay được mẫu thì mẫu hết giá trị. Chỗ nấp phải có ích cả sau trận thua | [ca-dan](features/ca-dan/design.md), [vung-2](features/ban-do/vung-2.md) |
| D-089 | 2026-12-26 | Mọi luật nằm trong một bảng thứ tự ưu tiên tám bậc ở đầu `CLAUDE.md`. Bậc trên thắng bậc dưới, bậc nào cũng bắt buộc. Làm map thì theo chín bước cố định, mười luật map có thứ tự giữ khi kéo ngược nhau | Để mỗi luật một mục, không nói cái nào trước | Người thiết kế yêu cầu xếp đúng độ ưu tiên để về sau không bỏ sót | [CLAUDE.md](../CLAUDE.md#thứ-tự-ưu-tiên), [ban-do](features/ban-do/design.md#thứ-tự-làm-một-map) |
| D-090 | 2026-12-26 | Mỗi nhóm nhiều nhất 5 con, bằng số con một hàng ra trận được. Biển đếm số còn thiếu rồi mới sinh mồi, đủ thì thôi. Mồi mọc ở ô ngẫu nhiên trong các ô đủ điều kiện | Mồi mọc lại mãi đúng chỗ cũ, nhóm lớn tới 12 con. Giữ số dư làm quân thay | Người thiết kế nuôi sáu con mà ra trận còn năm, và mồi vô hạn thì tiến hóa vô hạn | [nuoi-dan](features/nuoi-dan/design.md#ăn-và-về-tổ) |
| D-091 | 2026-12-26 | Xếp quân bằng một luật: bấm hàng rồi bấm quân để đưa vào, bấm hai hàng để đổi chỗ. Bài học chỉ gợi ý, không khóa cú bấm nào | Bài học từng bước, mỗi bước chỉ mở vài chỗ | Trận đầu người thiết kế không xếp được gì và không biết vì sao | [chien-dau](features/chien-dau/design.md#cách-xếp-quân) |
| D-092 | 2026-12-26 | Có nút tốc độ qua mùa: x1, x1.5, x2, x3. Chuyện lớn thì tự về x1. Trận trùm và cảnh truyện giữ nhịp gốc | Bấm thêm lần nữa lúc đang diễn để tua, không ai biết | Người thiết kế yêu cầu. Chơi quen rồi thì đợi hết mùa là lâu | [nuoi-dan](features/nuoi-dan/man-hinh.md#nút-tốc-độ) |
| D-093 | 2026-12-26 | Kẻ Nuốt chui từ đáy hố lên, mắc bụng ở miệng hố, giãy không thoát rồi nằm chắn. Nửa thân sau vẫn ở dưới | Nó trượt từ mép bản đồ lên rồi nằm yên | Phải nhìn ra là nó bị kẹt, vì đó là lý do nó chắn cửa mà không đuổi theo đàn | [nuoi-dan](features/nuoi-dan/man-hinh.md#thấy-kẻ-nuốt) |
| D-094 | 2026-12-27 | D-090 **chỉ áp cho Vùng 1**, map tân thủ, trước khi hạ Kẻ Nuốt. Từ Vùng 2 không có mức 5 con và biển không ngừng sinh mồi, mồi theo số "mọc" trong phiếu của tầng | Áp cho mọi map | Người thiết kế xác nhận chỉ cần như thế | [nuoi-dan](features/nuoi-dan/design.md#ăn-và-về-tổ) |
| D-095 | 2026-12-27 | Đàn dừng ở 5 con vì **mồi chia ra chỉ vừa đủ sống**, không vì hết mồi. Năm phút đầu nói lý do đó đúng hai lần, mỗi lần một câu, và máy ghi một dòng. Thuật toán mồi giữ nguyên | Để im, hoặc nói nước đặc mùi nên không tách nữa | Đủ 5 con mà mồi vẫn mọc, người thiết kế không hiểu vì sao ăn mãi không thêm con. Mùi thì bơi sang chỗ khác phải tan, lý do không đứng vững | [nam-phut-dau](features/nam-phut-dau/design.md#đủ-5-con-mà-mồi-vẫn-còn) |
| D-096 | 2026-12-27 | Mỗi việc chỉ **duyệt một lần**, ở lúc nêu đề xuất, rồi làm thẳng tới lúc giao. Xin duyệt bằng câu chữ, con số và ảnh tĩnh, không quay phim. Chỉ hỏi lại khi phải làm khác hẳn điều đã duyệt. Map mới thì phiếu và hình mỗi thứ duyệt một lần. Thay phần hai lần duyệt của D-081 | Giữ hai lần duyệt, hoặc bỏ duyệt hẳn | Người thiết kế: quay phim mỗi lần duyệt tốn token quá, duyệt rồi còn duyệt lại thì quá tốn thời gian | [CLAUDE.md](../CLAUDE.md#bậc-1-tự-tìm-cách-nêu-duyệt-một-lần-rồi-làm-tới-lúc-giao) |
| D-097 | 2026-12-27 | **Nọc đứng trên hết.** Nọc trôi tới đúng ô bầy săn thì ngay trong mùa đó bầy run lên rồi chạy hai ô, tránh phía nọc tới. Đang ngủ cũng bật dậy, đang lần theo máu cũng bỏ. Nọc mới ở ô bên thì bầy ngủ không biết. Hết đường thì co rúm, không cắn ai | Bầy dạt một ô ở mùa sau (luật cũ), hoặc nọc chỉ đuổi được bầy đang thức | Người thiết kế thấy nọc trôi tới mà bầy vẫn nằm yên, không hiểu nọc để làm gì | [phai-he](features/phai-he/design.md#nọc-gặp-bầy-mút) |
| D-098 | 2026-12-27 | Mũi Lao **không lao qua khúc cua gấp**, từ 85 độ trở lên. Ô cách hai chặng luôn ghi lao tới được, cua gấp, hay còn mấy mùa nữa | Lao được mọi ô cách hai chặng (luật cũ), hoặc chỉ lao thẳng | Người thiết kế: đang lao thì không bẻ kịp khúc cua khúc khuỷu, còn cua nhẹ thì vẫn qua. Trước đó lúc được lúc không mà game không nói vì sao | [phai-he](features/phai-he/design.md#khúc-cua-của-mũi-lao) |
| D-099 | 2026-12-27 | **Trùm nào cũng đủ sáu cảnh:** xuất hiện, nằm chờ, hù dọa, ra đòn, trúng đòn, chết. Mỗi con một kiểu hù dọa riêng. Hù dọa chỉ là cảnh, chỉ diễn khi có nhóm tới gần, không chặn người chơi. Kẻ Nuốt há miệng hút nước rồi vùng vẫy mà không thoát | Trùm nằm im tới lúc vào trận, hoặc hù dọa có gây hại | Người thiết kế muốn thấy con quái chực chờ mồi mà với không tới, và áp cho mọi tầng sau | [quai-va-doi-thu](features/quai-va-doi-thu/design.md#sáu-cảnh-của-một-trùm) |
| D-100 | 2026-12-27 | Con cá bị thương **nhìn từ trên xuống** như mọi con vật khác, bị cắn miếng đầu thì mới lật ngang lộ sườn, xé ba miếng rồi còn bộ xương | Vẽ nghiêng từ đầu | Game nhìn từ trên. Người thiết kế duyệt đúng cách này | [quai-va-doi-thu](features/quai-va-doi-thu/design.md#con-cá-bị-thương) |
| D-101 | 2026-12-27 | Có bản chơi trên web qua Vercel, lấy từ nhánh `web`. **Chỉ cập nhật khi người thiết kế bảo**, không theo từng lần giao bản | Mỗi lần giao bản mới thì cập nhật luôn | Người thiết kế: cập nhật nhỏ lẻ hoài tốn thời gian | [lo-trinh](lo-trinh.md#bản-chơi-trên-web) |
| D-102 | 2026-12-27 | Tên chính thức là **The Abyss**. Tải xong thì hiện một màn gần như trống: tên, mô tả ngắn, nút Khởi động, Cài đặt, chọn tiếng. Bấm Khởi động mới tới màn đầu cũ, rồi mới tới các màn dạy | Vào thẳng màn đầu như trước, hoặc làm một cảnh truyện mở đầu riêng | Người thiết kế: người chơi vừa tải xong cần biết đây là game gì, chỉnh máy xong rồi mới học chơi | [nam-phut-dau](features/nam-phut-dau/design.md#màn-vừa-tải-xong) |
| D-103 | 2026-12-27 | Game có **tiếng Việt và tiếng Anh**. Tiếng Anh viết lại theo giọng biển sâu, không dịch từng chữ. Đổi tiếng chỉ ở màn vừa tải xong. Câu nào thêm sau này cũng phải có đủ hai tiếng | Đổi tiếng được ở mọi màn, hoặc chỉ dịch giao diện mà giữ tên riêng tiếng Việt | Người thiết kế muốn tiếng Anh hay và sát concept. Đổi ở một chỗ thì không màn nào phải dựng lại giữa chừng | [giong-ke](features/giong-ke/design.md#tiếng-anh) |

## Chờ duyệt

Những phần Claude tự thêm cho bản đầu, người thiết kế chưa chốt. Mục nào thì chốt trước khi làm tới bản đó. Mục của phần trong kho nằm ở [Kho](kho.md).

| Trước bản | Mục chờ chốt | Nằm ở |
|---|---|---|
| 5.2 | Mọi con số của ba chuyến nuôi: điều kiện của từng dạng 2 hoặc 3 mùa, mồi mọc lại sau 3 mùa, Bầy Mút thức 3 mùa rồi ngủ 3 mùa, mỗi nhóm nhiều nhất 5 con vào sân | [nuoi-dan](features/nuoi-dan/design.md) |
| 4 | Nhạc cụ của từng phái: Rễ Xương là kalimba, Mai Đá là đàn ống, Mũi Lao là đàn hạc | [am-thanh](features/am-thanh/design.md) |
| 5.2.7 | Luật đoán lệnh và Máu mới của Kẻ Nuốt (D-075) | [chien-dau](features/chien-dau/design.md) |
| 4 | Năm đội hình và số của từng hình. Thời gian chọn lệnh 3,2 giây, lúc trùm yếu 2,2 giây | [chien-dau](features/chien-dau/design.md) |
| 4 | Bản chơi kết ở sau Cửa Vực: sáu chiếc vỏ trống xếp thẳng hàng, một chỗ còn chừa | [cot-truyen](features/cot-truyen/design.md) |
| 3 | Hạ Kẻ Nuốt thì chọn một đầu đàn để hóa hình, danh hiệu là Mang Đèn, không cộng chỉ số. Đã làm vào game để chơi thử | [tien-hoa](features/tien-hoa/design.md) |
| 3 | Ba đòn của Kẻ Nuốt và lệnh khắc từng đòn: Nuốt thì Dồn, Quét đuôi thì Giữ, Lao thì Vòng sườn. Đã làm vào game để chơi thử | [chien-dau](features/chien-dau/design.md) |
| 4 | Biển nhớ ba thứ giữa các vòng: vết hằn, xương của đầu đàn, tên của chúng | [ba-lua-chon](features/ba-lua-chon/design.md) |
| 5 | Hai phái còn lại, và tám cơ quan lắp cho đầu đàn thay vì cho cả loài | [co-quan](features/co-quan/design.md) |
| 6 | Trước đàn này có sáu mẻ thử, mỗi kỷ là một thảm họa từng xóa một mẻ. Hệ Thống ngừng phát xung sau mẻ 6 vì mẻ đó biết buồn | [the-gioi-quan](features/the-gioi-quan/design.md) |
| 6 | Không ai trong đàn dùng chữ "buồn" cho tới khi tìm ra chữ đó | [giong-ke](features/giong-ke/design.md) |
| 5.2.13 | Nút Khởi động tiếng Anh là "Descend". Lần đầu mở thì theo tiếng của máy. Chỉ đổi tiếng ở màn vừa tải xong. Tên riêng tiếng Anh: the Swallower, Leech Pack, Bone Root và các tên khác | [giong-ke](features/giong-ke/design.md) |
| 2 | Ba thuộc tính của điểm tự do là Giáp, Sinh sản, Lý trí, và 5 điểm tính cho cả đàn (D-043) | [diem-thuoc-tinh](features/diem-thuoc-tinh/design.md) |
| 5 | Điều kiện lên Hàm Cát và Hoa Nọc, chiêu Giăng bẫy và Gieo nọc, số của chúng trong trận trùm (D-055). Nhạc cụ: Hàm Cát là piano trầm, Hoa Nọc là chuông tay | [phai-he](features/phai-he/design.md), [am-thanh](features/am-thanh/design.md) |
| 7 | Tên loài, tên vùng và tên trùm đều là tạm. Tên game đã chốt là The Abyss (D-102) | [tu-dien](tu-dien.md) |

## Tham khảo

Học ý tưởng, không chép tên, hình hay lời của game nào.

| Game | Học được gì | Dùng ở |
|---|---|---|
| [Niche](https://store.steampowered.com/app/440650) | Muốn điểm mạnh thì phải nhận điểm yếu, bệnh lây trong bầy | Cơ quan, Nước và bệnh |
| [Into the Breach](https://gamedeveloper.com/design/-i-into-the-breach-i-dev-on-ui-design-sacrifice-cool-ideas-for-the-sake-of-clarity-every-time-) | Cho thấy trước kẻ địch sẽ làm gì, bỏ mọi ý hay nếu nó làm rối | Bàn cờ nước, xem trước mùa sau |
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

**0.18 (2026-12-27):** tên chính thức The Abyss, màn vừa tải xong, tiếng Việt và tiếng Anh. D-102, D-103. Vào game ở 5.2.13.

**0.17 (2026-12-27):** có bản chơi trên web, chỉ cập nhật khi người thiết kế bảo. D-101. Game không đổi.

**0.16 (2026-12-27):** nọc đứng trên hết, Mũi Lao không lao qua cua gấp, trùm nào cũng đủ sáu cảnh, con cá nhìn từ trên. D-097 tới D-100. Vào game ở 5.2.12.

**0.15 (2026-12-27):** mỗi việc duyệt một lần, bằng chữ và ảnh tĩnh. D-096. Game không đổi.

**0.14 (2026-12-27):** lý do đàn dừng ở 5 con và lời dẫn cho nó ở năm phút đầu. D-095. Thuật toán mồi không đổi. Duyệt cả hai lần, vào game ở 5.2.11.

**0.13 (2026-12-27):** luật đủ 5 con thì ngừng sinh mồi chỉ áp cho Vùng 1. D-094. Game không đổi.

**0.12 (2026-12-26):** bốn chỗ sau khi chơi thử 5.2.9: mồi sinh theo số còn thiếu, cách xếp quân, nút tốc độ, cảnh Kẻ Nuốt mắc kẹt. D-090 tới D-093. Duyệt cả hai lần, vào game ở 5.2.10.

**0.11 (2026-12-26):** duyệt lần hai luật cả đàn và ba tầng bản bốn của Vùng 2 (D-088). Một bảng thứ tự ưu tiên cho mọi luật, chín bước làm một map (D-089). Chưa vẽ, chưa vào game.

**0.10 (2026-12-26):** cả đàn đi chung, mẫu gen, trinh sát, mùi nước, chỗ nấp cạnh trùm, luật bố cục map thật. D-082 tới D-087, trang mới [Cả đàn qua tầng](features/ca-dan/design.md). Chưa vào game.

**0.9 (2026-12-26):** Vùng 2 thành ba tầng, có cửa riêng cho từng thân, máy tính đường trước rồi mới dựng map. D-080. Mới là phiếu, chưa vào game.

**0.8 (2026-12-26):** năm mức đồ họa, map nào cũng phải thiết kế đủ mọi mức. D-079. Vào game ở 5.2.9.

**0.7 (2026-12-26):** tông tối của map, vũng nhỏ giữa đáy sâu. D-078. Vào game ở 5.2.8.
**0.6 (2026-12-26):** người thiết kế duyệt map mới, địa hình, giọng lời, phiếu map tối giản, chỉ số bằng số và cách xếp quân. D-068 tới D-074. Map mới, địa hình, giọng lời vào game ở 5.2.6, chỉ số và xếp quân ở 5.2.7.
**0.5.3 (2026-12-26):** luật sáu chỉ số cho mọi nhóm và mọi map mới. D-067.

**0.5.2 (2026-12-26):** cảnh mẫu của chiêu thành ba khung. D-066, sửa D-065.

**0.5.1 (2026-12-26):** đặt tên đầu đàn, thế cờ đủ năm dạng, tờ mô tả chiêu. D-063 tới D-065, người thiết kế duyệt hình trước.

**0.5 (2026-12-25):** viết lại mạch từ chặng một tới Kẻ Nuốt cho người chơi biết mình đang làm gì và để làm gì. Thấy trùm trước, rồi nuôi từng nhóm để đỡ từng đòn. D-056 tới D-060, trang mới [Từng màn](features/nuoi-dan/man-hinh.md). Người thiết kế duyệt cả năm.

**0.4 (2026-12-24):** nối các bản thành một mạch nuôi đàn thật, trang mới [Nuôi đàn](features/nuoi-dan/design.md). Năm đội hình, trận thật không chờ. Chốt D-049 tới D-053. Bản 4.4 thêm trang [Âm thanh](features/am-thanh/design.md).

**0.3 (2026-12-24):** có bản chơi thật đầu tiên, Năm phút đầu. Gọt bản đầu còn 2 vùng, 5 phái, 60 tới 90 phút một vòng, phần còn lại chuyển sang trang Kho. Thay các chặng bằng bảy bản. Chốt D-028 tới D-041, thay D-026 và D-027. Trụ 3 đổi từ "Mạnh ăn yếu" sang "Thấy trước, rồi mới quyết".

**0.2 (2026-12-24):** thêm 14 trang: phái hệ, nhiệm vụ, cơ quan, vết trong nước, lưới thức ăn, nước và bệnh, vòng có tên, luật và tục, lựa chọn tàn nhẫn, chuyện trong đàn, giọng kể, câu đố, ngăn tổ, ngoại giao. Chốt D-015 tới D-027. Cân lại trận đánh theo chín phái, mọi con số trong Chiến đấu đã chạy lại. Điền các con số còn thiếu cho bản chơi thử: quái hai vùng đầu, trữ lượng bãi ăn, luật về xác, đi lại, cách cộng dồn.

**0.1 (2026-12-23):** tách bản thiết kế thành 17 tính năng, chốt công cụ, kiểu map và nền tảng (D-012, D-013, D-014).
