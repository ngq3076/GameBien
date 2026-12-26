# Vết trong nước

**Status:** in progress · **Updated:** 2026-12-26 · [GDD](../../GDD.md)

"Biển có ký ức" bắt đầu từ cơ chế nhỏ nhất này. Việc gì đàn làm cũng để lại vết trong nước. Vết trôi theo dòng, kẻ khác đọc được, và vết nào lặp đi lặp lại đủ lâu thì biển không quên nữa.

![Săn ở thượng nguồn thì máu trôi về tổ, săn ở hạ nguồn thì không](vet-troi.png)

## Bản đang chơi

Bảng này là tất cả những gì đang chạy trong game. Phần còn lại của trang nằm trong kho, tới bản nào cần thì mới lấy ra.

| Luật | Bản đang chơi | Trong kho |
| --- | --- | --- |
| Loại vết | Máu, và Độc do Hoa Nọc gieo | Đủ sáu loại |
| Độc làm gì | Bầy săn không vào, không ở lại được. Ô có nọc thì không ai ăn được | Mất quân theo mức |
| Gieo một lần | 3 vết Độc, trôi và phai y như Máu | 2 tới 5 tùy nguồn |
| Ăn một con mồi | Để lại 3 vết Máu | 1 |
| Lên phái (từ 5.2) | Lột xác, để lại 3 vết Máu. Đây là thứ duy nhất đánh thức được bầy đang ngủ say | Chưa có |
| Cuối mùa | Cả vết xuôi một ô rồi phai 1 | Một nửa xuôi dòng, một nửa ở lại, rồi phai 1 |
| Ô nước đứng | Vết tan luôn trong mùa đó | Vết ở lại rồi phai dần |
| Bốn mùa | Mùa nào cũng như nhau | Ấm phai nhanh, Dòng trôi hai lần, Lạnh không phai |
| Vết hằn | Chưa có | Đủ 8 điểm thì biển không quên |

Vì sao không chia đôi vết: người chơi phải nhìn một đám máu là biết mùa sau nó ở đâu. Chia đôi thì một đám thành hai, rồi thành bốn, không ai nhẩm kịp. Bảng "Săn ở đâu" bên dưới tính theo luật chia đôi, chưa chạy lại theo luật mới.

## Sáu loại vết

Mỗi ô giữ vết theo mức từ 0 tới 6. Màn hình chỉ hiện ba nấc: nhạt (1–2), rõ (3–4), đậm (5–6).

| Vết | Kiểu | Ai để lại | Ai đọc |
| --- | --- | --- | --- |
| **Máu** | Trôi | Trận đánh: 1 cho mỗi 4 con chết. Săn thường: 1 | Kẻ săn đói, Rễ Xương |
| **Mùi** | Trôi | Đàn ở yên: 1 cho mỗi 15 con. Đánh dấu: 3 | Tộc khác, dị loại, mồi để tránh |
| **Độc** | Trôi | Trận có Hoa Nọc hoặc Túi Nọc: 2. Ô có xác thối: 1 mỗi mùa. Rò độc: 5 | Ai cũng dính. Từ 3 mất 5% quân mỗi mùa, từ 5 mất 10% |
| **Tiếng** | Lan | Đào: 1 cho mỗi 10 con. Xây: 3. Trận đánh: 4 | Kẻ săn mù, loài Âm |
| **Sáng** | Lan | Hệ Lôi: 1. Đốm Sáng: 2. Đèn của máy: 4 | Kẻ săn đêm, loài Quang |
| **Sợ** | Đọng | Đồng loại chết: 1 cho mỗi 5 con. Trùm đi qua: 3 | Đàn và mồi không chịu vào |

Vết Máu, Mùi và Độc còn nhớ hai điều: của ai, và bắt đầu từ ô nào. Vết Mùi nhớ thêm trong đó có con non hay không, vì Gai Tảo chỉ theo mùi con non. Hai vết cùng loại gặp nhau thì giữ lý lịch của vết đậm hơn.

## Ba kiểu đi của vết

- **Trôi:** cuối mùa, một nửa số vết chảy sang ô cuối dòng, rồi ở đâu cũng phai 1. Số lẻ thì phần dư ở lại.
- **Lan:** ô kề nhận ít hơn 2, ô kế nữa ít hơn 4. Nhiều nguồn cùng tới một ô thì lấy số lớn nhất. Hết mùa là tắt.
- **Đọng:** nằm yên, mỗi mùa phai 1.

Không ô nào quá 6. Trong một mùa, thứ tự là: việc của đàn để lại vết, kẻ săn đi theo vết, rồi vết mới trôi và phai.

Mỗi ô có một mũi tên cho biết nước chảy về ô nào. Hướng nước giữ nguyên cả ván, trừ khi gặp Kỷ Dung Nham hoặc biến cố Lở vực.

| Mùa | Nước làm gì với vết |
| --- | --- |
| Nở | Tổ có con non thêm 1 vết Mùi |
| Ấm | Phai 2 thay vì 1 |
| Dòng | Trôi hai lần rồi mới phai |
| Lạnh | Không phai |

Ví dụ một trận 24 con chết ở đầu dòng: 6 vết Máu. Sau một mùa, ô đó còn 2 và ô dưới có 2. Sau hai mùa chỉ còn 1 ở ô dưới. Sau ba mùa thì sạch.

## Săn ở đâu mới là câu hỏi

Máy chạy 3.000 bản đồ 16 ô, ba kẻ săn trong vùng, tầm 3 ô, cứ hai mùa có một trận 12 con chết. Bảng là số lần kẻ săn tìm vào tổ trong 40 mùa.

| Nơi săn | Kẻ săn vào tổ |
| --- | --- |
| Ngay tại tổ | 20 lần |
| Ô kề, phía thượng nguồn | 17 lần |
| Không săn gì cả | 2,2 lần |
| Ô kề, phía hạ nguồn | 1,8 lần |
| Hạ nguồn, cách 2 ô | 1,1 lần |
| Xa từ 3 ô | 0,2 lần |

Hai điều người chơi sẽ tự nhận ra: máu ở đầu dòng thì trôi về nhà mình, và một vệt máu ở xa lại giữ kẻ săn tránh khỏi tổ.

## Kẻ săn đi theo vết

Mỗi mùa, kẻ săn nào đói thì làm theo thứ tự này:

1. Tìm vết mà loài nó theo, trong tầm của loài đó, từ mức 1 trở lên.
2. Chọn chỗ đậm nhất, bằng nhau thì chọn chỗ gần hơn, rồi đi tối đa 2 ô về đó.
3. Không thấy vết nào thì một nửa số mùa nó đi bừa sang một ô kề.
4. Gặp đàn thì đánh. Ăn no hoặc bị đuổi thì bỏ đi và nghỉ 3 mùa.

Loài nào theo vết gì, tầm bao xa và mạnh cỡ nào nằm ở [Quái và quần xã đối thủ](../quai-va-doi-thu/design.md). Khi nào thì đói nằm ở [Lưới thức ăn](../luoi-thuc-an/design.md).

## Đàn dùng vết thế nào

Mỗi mùa có một **việc nhỏ** miễn phí cho năm việc đầu, làm thêm thì tốn điểm lệnh, theo [Mùa và điểm lệnh](../thoi-gian/design.md).

| Việc | Cách làm | Dùng được từ |
| --- | --- | --- |
| Gõ | Đập đá gây 4 vết Tiếng để kéo kẻ mù đi chỗ khác | Xong T1-4, khi biết nếm nước |
| Dọa | Treo xác kẻ thù ở cửa: 3 vết Sợ, mồi và kẻ săn tránh cho tới khi phai | Vừa thắng một trận, còn xác |
| Dắt | Thả 3 con mồi bị thương ở ô mình muốn kẻ săn tới: 3 vết Máu | Xong T2-4 |
| Đánh dấu | Để 3 vết Mùi. Tộc lạ biết đất có chủ, bước vào là họ mất 5 quan hệ với mình | Xong T2-4 |
| Đổ sang nhà khác | Để máu ở thượng nguồn tổ địch rồi chờ | Biết tổ của một tộc khác |

**Rửa** không phải việc nhỏ mà tự xảy ra: 8 con nhánh Rêu ở một ô, dù ở tổ hay đi theo quân, thì ô đó bớt 2 vết Máu hoặc Độc mỗi mùa.

**Sợ** cản cả quân mình. Ô có Sợ từ 3 thì đoàn quân không chịu vào nếu không có thủ lĩnh hoặc một con có tên gan dạ dẫn đầu. Từ 5 thì không ai vào.

## Ai thấy được gì

Lớp phủ Vết bật tắt bằng một phím. Nó chỉ hiện những gì đàn thật sự cảm được.

| Đàn có | Thấy |
| --- | --- |
| Chưa có giác quan | Loại vết ở ô mình đang đứng và ô kề |
| Quang | Thêm vết Sáng từ 4 ô, và thấy kẻ săn đang di chuyển |
| Âm | Thêm vết Tiếng từ 3 ô, và biết có kẻ nấp |
| Xúc | Thêm vết Máu, Mùi, Độc từ 3 ô, biết là của ai |
| Cơ quan Râu Nếm, Mắt Lớn, Bóng Nghe | Như một phần của giác quan tương ứng, có từ bậc 1 |

Ô nào đã biết hướng nước thì game luôn vẽ trước mùa sau vết sẽ ở đâu. Đọc được không khó, dùng được mới khó.

## Vết hằn: khi biển không quên nữa

Mùa nào một ô có cùng một loại vết từ mức 3 thì ô đó thêm 1 điểm hằn, mùa nào sạch loại vết đó thì bớt 1. Đủ 8 điểm thì thành **vết hằn**, ở lại hết ván và theo sang vòng sau.

| Vết hằn | Tên | Tác dụng |
| --- | --- | --- |
| Máu | Bãi Đỏ | Luôn có kẻ săn. Săn lớn ở đây được thêm 20% Gene |
| Mùi | Đất Nhà | Loài đã để mùi đó coi ô này là nhà |
| Độc | Nước Đắng | Thành một vùng chết nhỏ |
| Tiếng | Khe Vọng | Đứng đây nghe được mọi vết Tiếng trong 4 ô |
| Sáng | Mắt Nước | Lúc nào cũng sáng, kể cả trong Kỷ Đêm Dài |
| Sợ | Chỗ Câm | Không loài hoang nào vào. Đàn ở đó thì +1 Oán mỗi mùa |

Vòng thứ ba, người chơi sẽ nhìn bản đồ và thấy chính mình đã làm nó thành ra như vậy.

## Vết cũ

Sáu mẻ trước cũng để lại vết. Chúng không phai, không trôi, và chỉ hiện ra với đúng giác quan hoặc đúng hệ. Ghép chúng lại là một kiểu [câu đố](../cau-do/design.md). Ổ Sét, nơi một kỷ đánh trúng, là vết cũ mới nhất.

## Bốn lớp ký ức

| Lớp | Nhớ bằng | Nhớ bao lâu | Nằm ở |
| --- | --- | --- | --- |
| Nước nhớ | Vết | Vài mùa | Trang này |
| Thân nhớ | Cơ quan, hệ, sẹo | Cả dòng | [Cơ quan](../co-quan/design.md), [Phái hệ](../phai-he/design.md) |
| Bầy nhớ | Tục, Di huấn, biên niên sử | Cả quần xã | [Luật và tục](../luat-va-tuc/design.md), [Thủ lĩnh](../thu-linh/design.md) |
| Biển nhớ | Vết hằn, vết cũ, kỷ | Mãi mãi | Trang này, [Kỷ](../ky-va-bien-co/design.md) |

Kỷ chính là một vết hằn lớn cỡ cả đại dương. Người chơi hiểu vết từ mùa thứ năm, và hiểu ra kỷ là gì ở Hồi 4.

## Bản đầu lấy gì

Hai vết: Máu từ Bản 1, Độc từ Bản 5 cho chiêu của Hoa Nọc. Vết hằn vào ở Bản 6, vì đó là thứ biển nhớ giữa các vòng. Bốn vết còn lại nằm trong [Kho](../../kho.md).

## Nhìn là biết nước chảy đi đâu

Người thiết kế chơi 5.2 rồi nói: không thấy hướng nước thì không tính toán được gì, phải tới tận nơi rê chuột. Đúng vậy, vì cả luật dụ Bầy Mút dựa vào hướng nước (D-061).

- **Mỗi ô một chùm sợi mờ, hiện rồi tan.** Chùm có sáu sợi mảnh, dài ngắn và đậm nhạt khác nhau, xòe thưa ở hai đầu và chụm lại một chút ở giữa. Chùm mọc dần từ ô đó sang ô mà nước chảy tới, sống chừng 4 tới 6 giây, rồi tan dần từ phía đầu nguồn. Nghỉ 2 tới 5 giây thì hiện một chùm khác, không lần nào đúng chỗ cũ. Các ô lệch nhịp nhau, nên trên màn hình lúc nào cũng chỉ có vài chùm. Bản 5.2.2 chỉ vẽ một đường lẻ, người thiết kế thấy không giống nước.
- **Không có đầu, không có đuôi.** Bản 5.2.1 vẽ tám vệt mỗi ô, đầu sáng đuôi thuôn, chạy không nghỉ. Người thiết kế thấy quá sáng, quá dày, quá đều, như có con gì đang bơi. Thứ gì có đầu có đuôi mà chạy thì mắt đọc là con vật.
- **Nước đứng thì chỉ lượn quanh.** Vũng Ấm, Hố Xoáy và Cửa Vực không có vệt nào chạy ra, nghĩa là máu ở đó không trôi đi đâu.
- **Máu nhuốm màu dòng nước.** Ô đang có máu thì đường chảy ra từ đó thành đỏ và rõ hơn, có nọc thì tím nhạt. Nhìn là biết mùa sau vết sang ô nào.
- **Rê chuột vào một ô thì chùm của ô đó hiện ngay và ở yên đó**, rõ hơn, kèm mũi tên nhỏ như cũ. Không ai phải ngồi đợi tới lượt nó hiện.
- **Qua mùa thì nước chảy nhanh lên**, cùng lúc máu trôi.
- Vệt lấy thẳng hướng nước từ `flows_to` của bản đồ, nên không bao giờ nói khác luật. `test_current_view.gd` giữ điều đó. Đổi hướng nước trong file bản đồ thì vệt đổi theo.
- Vệt nằm sát đáy biển, dưới mọi con vật, chữ và dấu xem trước. Màu nhạt hơn viền các ô bơi tới được.

## Lấy ý từ đâu

- Rain World: mỗi loài có cách riêng để dò ra con mồi và mối đe dọa.
- Empires of the Undergrowth: đàn được dắt bằng mùi.
- Portal 2: một luật đơn giản, rồi người chơi tự tìm ra cách dùng không ngờ.

## History

- 2026-12-26: đường lẻ thành chùm sáu sợi, người thiết kế duyệt kiểu B2 qua phim thử. Bản 5.2.3.
- 2026-12-26: vệt nước thưa, mảnh, hiện rồi tan. Bản 5.2.2.
- 2026-12-26: vệt nước luôn hiện trên biển, có máu thì nhuốm đỏ. D-061, bản 5.2.1.
- 2026-12-25: lên phái cũng để lại máu. Bản 5.2.
- 2026-12-24: vết Máu chạy trong game. Bản đang chơi cho cả vết xuôi một ô thay vì chia đôi, để đoán được bằng mắt.
- 2026-12-24: trang mới, chưa có code. "Biển có ký ức" thành luật gốc theo quyết định D-015.
