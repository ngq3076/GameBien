# Kiểm thử

Quy trình tìm lỗi của dự án. Ý chính: **bắt lỗi ở khâu sớm nhất có thể**. Một câu hỏi lúc thiết kế rẻ hơn một test, một test rẻ hơn một lần người chơi gặp lỗi. Lỗi đã gặp ghi ở [Sổ lỗi](so-loi.md).

## Sáu cửa, từ trái sang phải

| Cửa | Ai đứng gác | Kiểm gì | Chạy khi nào |
|---|---|---|---|
| 1. Thiết kế | Người viết `design.md` | Mục **Tình huống xấu**: trả lời trước xem bấm dồn, chơi lại, thoát giữa chừng thì chuyện gì xảy ra | Trước khi viết code. Màn nào chưa có mục này thì `kiem_tra.py` báo hỏng |
| 2. Viết code | Trình dịch Godot | Mọi cảnh báo đều tính là lỗi, đặt trong `project.godot` | Ngay lúc lưu file |
| 3. Soi code | `tools/kiem_tra.py`, phần Luật code | Luật riêng rút từ lỗi đã gặp, mỗi luật ghi mã lỗi sinh ra nó | Trước mỗi commit, chừng năm phút trên máy mây |
| 4. Luật và màn hình | `tools/kiem_tra.py`, phần Godot | Test luật chơi, máy tự chơi trọn ván, một ít bấm bừa | Trước mỗi commit |
| 5. Người chơi khó tính | `tools/kiem_sau.py` | Bấm dồn vào từng nút ở mọi chỗ, bấm bừa với seed mới, mở file thật trên trình duyệt | Trước mỗi lần giao bản, chừng mười phút vì thử cả hai thứ tiếng |
| 6. Người thật | Người thiết kế và người lạ | Vui không, hiểu không, và lỗi máy không nghĩ ra | Sau khi giao. Gặp lỗi thì bấm **F8** rồi dán báo lỗi |

Lỗi lọt tới cửa nào thì việc phải làm là đẩy chỗ bắt nó **sang trái**, càng gần cửa 1 càng tốt.

## Tình huống xấu: câu hỏi cho mọi màn mới

Trả lời trong `design.md` trước khi viết code. Câu nào không hợp với màn đó thì bỏ.

1. Bấm hai lần thật nhanh, hoặc bấm dồn lúc máy khựng?
2. Đang diễn dở mà bấm?
3. Nút vừa hiện ra nằm ngay dưới chuột lúc người chơi còn đang bấm dồn?
4. Chơi lại, về màn đầu, hoặc đóng game giữa chừng? Mở lại thì đứng ở đâu?
5. Tạm dừng, rời cửa sổ, đổi cỡ cửa sổ?
6. Chơi bằng cách chạm, hoặc chỉ dùng bàn phím?
7. Thứ gì có hạn (lượt lùi, điểm) có bị mất oan không?
8. Góc nhìn, con trỏ, tốc độ lúc này là của ai? Game mượn thì trả lại lúc nào?
9. Nhìn màn này, người chơi trả lời được ba câu không: **đang làm gì, để làm gì, xong thì được gì?** Câu trả lời phải nằm trên màn hình, không nằm trong đầu người viết (L-015).
10. Muốn tính trước một nước đi thì người chơi cần biết những gì? Thứ nào trong đó phải rê, phải bấm mới thấy thì phải có lý do (L-021).
11. Hình minh họa: người chưa biết gì sẽ đọc nó thành gì? Dừng ở bất kỳ giây nào thì có chỗ nào trống hay khó hiểu không (L-023)?

## Gặp một lỗi thì làm gì

1. **Lặp lại được đã.** Chưa lặp lại được thì chưa sửa. Có báo lỗi F8 hoặc seed thì dùng luôn.
2. **Hỏi "vì sao" tới khi gặp một quyết định của người**, không dừng ở dòng code hỏng. Gốc thường là một trong bốn: thiết kế bỏ sót câu hỏi, hai nơi cùng giữ một thứ, chép code mà sót, hoặc test không đi qua đường đó. Góp ý nào quay lại lần thứ hai thì lần trước chưa trúng gốc, đào lại từ đầu.
3. **Viết chỗ bắt lỗi trước, thấy nó báo đỏ, rồi mới sửa.**
4. **Sửa ở gốc.** Tìm luôn những chỗ khác có cùng gốc.
5. **Dời cửa.** Thêm luật soi code hoặc câu hỏi thiết kế để loại lỗi này bị bắt sớm hơn.
6. **Ghi một dòng vào sổ lỗi.** Thiếu ô nào thì `kiem_tra.py` báo hỏng.

## Các công cụ

- `game/tests/watch.gd`: người gác. Soi màn hình đang chạy và báo điều không bao giờ được phép xảy ra: chữ lộ ruột như `<null>`, nút trống, nút đè nhau hoặc lòi ra ngoài, một màn có hai bảng, sổ và hình lệch nhau, tốc độ kẹt, đứng quá lâu không có gì để bấm, phao đè nhau, bảng hứa điều luật không cho, bản đồ nhỏ báo trước kết quả, và mọi lỗi của engine. Người gác đi cùng người chơi quậy, từng nút, và cả phim tự chơi `film.gd`, `film_trip.gd`.
- `game/tests/every_button.gd`: mở từng chỗ, bấm dồn từng nút, bấm hai nút liền nhau, rồi chơi lại mười lần để tìm thứ không được dọn.
- `game/tests/monkey.gd`: bấm bừa bằng chuột, chạm, phím, đổi cửa sổ. Chạy lại đúng `from` và `seed` trong báo lỗi là ra y như cũ.
- `game/tests/newcomer.gd`: người mới. Đọc hết chữ vừa hiện rồi chỉ làm đúng điều màn hình đang mời, từ màn đầu tới lúc hạ Kẻ Nuốt. Tới lượt mình mà không có gì mời, hoặc mời hai thứ, thì in "PHẢI ĐOÁN". `say=yes` in từng bước kèm giây, `sure=0.1` là người vụng tay, thua rồi nuôi lại.
- `game/tests/steer.gd`: lia map như tay người rồi đo: có mượt không, có tự đi không, chữ có đi cùng biển không.
- `game/tests/situations.gd`: mở thẳng tới một chỗ bất kỳ. Thêm chỗ mới trong game thì thêm vào đây, rồi thêm tên chỗ đó vào `PLACES` của `every_button.gd` và `tools/kiem_sau.py`. `others1:<n>`, `others2:<n>` và `rivals:<n>` là đàn có Hàm Cát và Hoa Nọc.
- `game/tests/hand.gd`: bấm qua đúng đường tay người đi. Đừng gọi thẳng `pressed.emit()` khi muốn kiểm một cái nút, vì cách đó bỏ qua đúng những lỗi người chơi gặp.
- `tools/thu_trinh_duyet.js`: mở file `.html` thật bằng Chromium. Cần Node và Playwright.
- F8 trong game: chép báo lỗi. Trong đó chỉ có chuyện trong game, tên hệ máy và tên card đồ họa.

Đã thử gdlint (gdtoolkit) và không lấy: nó chỉ bắt chuyện trình bày. Cảnh báo có sẵn của Godot bắt được lỗi thật nên dùng cái đó. Cảnh báo `missing_await` để tắt, vì nhiều cảnh diễn cố ý chạy song song.

## Thêm khi làm bản 5.2

- Cứ bấm theo Gợi ý thì xong cả ba chuyến. Mùa nào Gợi ý bảo đứng yên thì phải nói đang đợi gì và mấy mùa.
- Người gác báo hỏng khi hai giọng cùng hiện trong một hình, hoặc khi dòng mục tiêu thiếu phần "để làm gì".
- Mở từng chỗ trong `game/tests/situations.gd`, chỗ nào cũng phải có đúng một nút chính.
- Người mới (`game/tests/newcomer.gd`) chơi từ màn đầu tới lúc hạ Kẻ Nuốt bằng chuột, không có chỗ nào phải đoán.

## Chưa làm được

- Mượt theo mắt người thì máy chưa chấm được. Bài thử lia map chỉ đo vận tốc và độ lệch.
- Trình duyệt thật mới thử màn đầu, chặng một và Chơi lại. Chặng nuôi đàn và trận đánh thì thử bằng bản chạy trực tiếp trên Godot.
- Chưa có máy điện thoại thật và chưa có tai người nghe tiếng.
- Chưa tự chạy trên GitHub sau mỗi lần đẩy code.
