# Người thiết kế: cách làm việc và những góp ý đã nhận

Đọc trước khi đề xuất bất cứ điều gì. Trang này ghi người thiết kế muốn được làm việc cùng thế nào, đã chê gì, và bài học rút ra. Luật cụ thể thì ở nhà của nó, ở đây chỉ để link.

## Cách làm việc

- Nói tiếng Việt, ngắn, dễ hiểu, trả lời trước rồi mới giải thích.
- **Phản biện thẳng.** Thấy ý nào yếu thì nói yếu ở đâu và nên làm gì, không chiều theo ý.
- Muốn một game **làm ra được thật**. Câu gốc: không muốn "plan cao xa quá mà ra dự án không xứng, lệch, nhỏ và thô hẳn so với plan".
- Quyết định lớn về game thì hỏi. Công nghệ thì tự đề xuất rồi xin xác nhận. Chi tiết thì tự hoàn thiện. Công cụ kiểm thử thì được tự cài.
- Mỗi việc duyệt một lần, kèm ảnh tĩnh nếu đổi hình. Không quay phim, vì vừa lâu vừa tốn token. Luật ở [Bậc 1](../CLAUDE.md#bậc-1-tự-tìm-cách-nêu-duyệt-một-lần-rồi-làm-tới-lúc-giao).
- "Chưa sửa vội", "phân tích trước đã" nghĩa là chỉ nêu, chưa đụng tới game. "Chỉ sửa những phần này thôi" nghĩa là không đụng phần khác, kể cả khi thấy có thể làm hay hơn.
- Có lần giao toàn quyền ("tự làm đi", "toàn quyền quyết định"). Quyền đó cho **đúng việc đó**. Hình vẫn phải đưa xem trước, và đổi chỗ đã chốt thì phải nói rõ.
- Không muốn mỗi bản mới lại phải tải về. Muốn có một lộ trình để khỏi mò lại từ đầu, và commit sau mỗi mốc lớn.
- Hay ghim góp ý thẳng lên ảnh chụp màn hình. Nhận ảnh thì tìm vòng khoanh, mũi tên và chữ trên đó trước.

## Đã góp ý gì, bài học là gì

Xếp theo chủ đề, không theo ngày. Chỗ nào cũng đã sửa trong game. Giữ lại để đừng vấp lần nữa.

### Chơi mà không biết mình đang làm gì

Bị nhắc **ba lần**: Bản 1, 2.4 và 5.1. Hai lần đầu chỉ thêm chữ, không trúng. Lần ba phải làm lại cả luồng chơi (5.2).

- Thêm lời dẫn không chữa được luồng chơi mơ hồ. Người chơi phải thấy mục tiêu trước, rồi mới tới việc phải làm.
- Màn nào cũng phải hiện sẵn: mục tiêu, tên chỗ, bước kế cụ thể, nút Gợi ý. Màn mới phải có đủ ngay từ bản đầu.
- Logic phải liền từ đầu tới cuối. Từng có lỗi đánh thử trùm xong thì đàn nhỏ có luôn con đã tiến hóa.
- Tên trong điều kiện phải chỉ đúng một chỗ. "Sống ở dòng chảy" là câu hỏng, vì cả biển đều có dòng chảy. Từ đó mới có [vùng sống](features/nuoi-dan/design.md) và màn hướng dẫn bản đồ.
- Luật nào nhìn vô lý thì phải có lý do trong truyện. Ví dụ đàn dừng ở 5 con dù mồi vẫn mọc (D-095).

### Nhịp độ

- Gặp trùm quá sớm. Phải nuôi đủ dạng, đủ số rồi mới tới trận (4.3).
- Trận thật không đứng chờ ra lệnh. Buổi tập thì chờ. Đánh thử mở sẵn từ đầu.
- Map sau phải dài và phức tạp hơn hẳn map trước. Bản đầu của Vùng 2 đi 4 mùa là xong, bị chê "quá ngắn" và "cố lồng chồng chéo".
- Muốn đường của từng dạng khác nhau thì dựng **vách và cửa riêng**, đừng thêm lối. Càng thêm lối thì các dạng càng đi giống nhau.

### Hình

- **Sáng và tươi là sai tông.** Muốn "một vùng nước nhỏ sâu dưới biển", u tối. Bản 5.2.7 bị phủ màng xanh trên card thật vì một shader dùng quá nhiều ảnh, giờ nhiều nhất bảy (L-029, D-078).
- Cát phải ra cát, xoáy phải ra xoáy, nhưng không được sáng tới mức phá bố cục tối (D-069).
- Dòng nước phải làm ba lần mới được: 5.2.1 quá sáng và đều, như con vật bơi. 5.2.2 thành đường lẻ, không giống nước. 5.2.3 là chùm sợi mảnh, được duyệt.
- Quái phải chi tiết và rùng rợn ngay từ bản đầu. Miệng Kẻ Nuốt đầu tiên bị chê đơn giản.
- Con vật vẽ nghiêng trong game nhìn từ trên là sai (D-100).
- Cảnh lớn phải kể được chuyện. "Trồi lên rồi kẹt nửa người" mà nhìn không thấy kẹt thì coi như chưa làm (D-093).
- Cảnh mẫu phải đọc được ở bất cứ giây nào. Khung trống nhấp nháy bị hỏi ngay "cái ô ở giữa là gì" (D-066).
- Ảnh so cũ và mới thì chụp cùng map, cùng lúc, cùng chỗ đứng.

### Lời

- Bị chê hai kiểu ngược nhau: giống AI, và giống nói chuyện thường. Giọng đúng là [u tối biển sâu](features/giong-ke/design.md), lý do nào cũng phải đứng vững.
- Tiếng Anh viết lại theo concept, không dịch từng chữ (D-103).

### Thao tác

- Xếp quân bằng kéo thả không ai tự tìm ra. Giờ là bấm hàng rồi bấm quân, bấm hai hàng thì đổi chỗ (D-091).
- Góc nhìn mượt như lia map trong Liên Minh, máy không tự đi trái ý người chơi (D-054).
- Con vật không được biến mất mà không nói. Từng có con thứ sáu mất khi ra trận.

### Cách sửa lỗi

- Gặp lỗi thì đào tới gốc: do cách nghĩ lúc thiết kế hay do sơ suất, rồi chặn từ khâu đó. Quy trình ở [Kiểm thử](kiem-thu.md), sổ ở [Sổ lỗi](so-loi.md).

## Không làm, đừng đề xuất lại

| Thứ | Vì sao không |
|---|---|
| Đổi sang Three.js hay làm hẳn bằng web | Đã đề xuất, người thiết kế chọn giữ Godot. Mã three.js chỉ để học công thức |
| Đánh trận ngay trên bản đồ | Đã đề xuất, người thiết kế chọn màn trận riêng ba hàng |
| Một cảnh truyện mở đầu riêng trước màn đầu | Người thiết kế chỉ muốn màn vừa tải xong: tên, mô tả, Khởi động, Cài đặt, chọn tiếng |
| Tự cập nhật bản web theo từng bản nhỏ | Tốn thời gian (D-101) |
| Quay phim, dựng trang riêng để xin duyệt | Tốn token (D-096) |
| Thêm mức 5 con cho Vùng 2 | Chỉ là luật của map tân thủ (D-094) |
| Sửa Vùng 1 | Người thiết kế nói đã ổn |

Đã cân nhắc rồi bỏ còn có ở cột Thay vì của [Quyết định](GDD.md#quyết-định-decisions) và [bảng lý do](ban-giao.md#đã-chọn-gì-vì-sao-không-chọn-khác). Chưa làm nhưng không bỏ thì ở [Kho](kho.md).

## Đích của dự án

Các câu người thiết kế đã chọn ngày 24/12/2026:

- Phát miễn phí, có một nhóm người chơi thích thật. Không nhắm bán trên Steam.
- Sau chừng ba tháng có 15 phút chơi đẹp thật, đưa 10 người quen chơi thử.
- Trọn một câu chuyện thu nhỏ: 2 vùng, 5 phái, ba kết cục, một vòng 60 tới 90 phút.
- Trễ thì cũng **không bao giờ cắt** hai thứ: mỗi phái có việc riêng, và đàn phản kháng với ba kết cục.
- Thắng trùm nhờ đọc được đòn sắp ra, chọn đúng phái và xếp đúng hàng.
- Nhìn ảnh chụp thì nghĩ tới sinh vật phát sáng trong nước tối, gần như phim tài liệu.
