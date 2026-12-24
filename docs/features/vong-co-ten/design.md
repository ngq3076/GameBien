# Vòng có tên

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Cả đàn có vài trăm con, nhưng người chơi chỉ cần nhớ năm tới bảy con. Chúng góp ý, cãi nhau, ganh ngôi, làm việc trái tính rồi mang vết, và chết có tên. Đây là chỗ câu chuyện của một ván thành chuyện để kể lại.

## Ai ngồi trong vòng

| Linh trí | Số con | Gồm |
| --- | --- | --- |
| 20 | 5 | Thủ lĩnh và 4 con |
| 50 | 6 | Thủ lĩnh và 5 con |
| 80 | 7 | Thủ lĩnh và 6 con |

- Mỗi phái có từ 8 con phải có ít nhất một ghế. Phái nào không có ghế thì mỗi mùa +1 Oán.
- Ghế trống thì người chơi chọn một trong ba con vừa làm nên chuyện.
- Con có tên vẫn là một con trong đàn: vẫn già, vẫn bệnh, vẫn chết trận. Trong trận nó mạnh gấp 2 lần con cùng loài.

## Tên đến từ chuyện đã xảy ra

Không con nào sinh ra đã có tên. Nó được gọi bằng việc đầu tiên khiến cả đàn nhớ mặt.

| Chuyện | Tên hay gặp |
| --- | --- |
| Con duy nhất trở về từ một ô | Sót, Một Mình, Thừa |
| Sinh đúng mùa có kỷ | Sấm, Khói, Đêm Rơi |
| Hạ được kẻ màu đỏ | Cắn Đá, Lì, Nanh Mẻ |
| Che con non lúc tổ bị đánh | Che, Vây Rách, Ấm |
| Cá thể trội vừa lớn | Vượt, Lớn Sớm, Mắt Trong |
| Theo về từ tộc khác | Khách, Tiếng Lạ, Nửa Dòng |
| Bị bắt mẫu rồi trả về | Đánh Số, Lặng |

Mỗi dòng có khoảng 12 tên trong file dữ liệu, một ván không lặp lại.

## Hai nét tính

Mỗi con có hai nét, lấy từ hai cặp khác nhau. Nét quyết định nó khuyên gì, và việc nào làm nó đau.

| Nét | Hay khuyên | Trái tính khi bị giao |
| --- | --- | --- |
| Gan | Đánh ngay | Rút lui, nấp chờ |
| Nhát | Tránh, đi vòng | Dẫn quân vào trận vàng hoặc đỏ |
| Tham | Giữ lại, tích thêm | Chia kho, tha kẻ thua |
| Nhường | Chia cho kẻ yếu | Cướp, đuổi kẻ xin ăn |
| Thẳng | Nói rõ ra | Lừa, đặt mồi giả |
| Khéo | Để kẻ khác đánh nhau | Đánh trực diện |
| Thù dai | Trả đũa | Kết thân với kẻ từng giết đồng loại |
| Mau quên | Bỏ qua | Truy cùng giết tận |
| Tò mò | Tới xem thử | Ở nhà quá 6 mùa |
| Thủ thế | Gác cho chắc | Đi xa quá 3 ô |
| Thương đàn | Cứu đã | Bỏ lại con già, con non |
| Lạnh | Tính số | Liều quân để cứu vài con |
| Kiêu | Để tôi làm | Theo lệnh con khác |
| Kín | Đợi thêm | Đi sứ |
| Tin biển | Đón nhận kỷ | Che chắn, trốn điềm |
| Ngờ vực | Đừng tin | Nhận quà, vào di tích |

Hai nét cùng một cặp thì không bao giờ ở chung một con.

## Tài và việc được giao

Năm tài, mỗi tài 0 tới 5 sao, lên thêm 1 sao sau mỗi 6 mùa làm đúng việc đó. Mỗi con nhận một việc mỗi mùa, **không tốn điểm lệnh**.

| Việc | Tài | Mỗi sao được |
| --- | --- | --- |
| Dẫn quân | Săn | Đoàn quân +4% Sức |
| Giữ tổ | Giữ | Nơi đó nhận ít hơn 4% sát thương |
| Coi ổ | Nuôi | Con non sống qua mùa đầu thêm 3 điểm phần trăm |
| Đi dò | Dò | Thêm 1 ô ở sao thứ 2 và thứ 4, đọc được vết của ai |
| Đi sứ | Nói | Mỗi lần gặp +2 quan hệ |
| Nghỉ |  | Vết lòng −15 |

Từ vòng thứ hai, có thể giao hẳn một nơi cư trú cho một con coi. Nó tự phân việc theo nét của mình, và đó là cách để mùa yên trôi nhanh hơn.

## Góp ý

Mỗi mùa có [chuyện](../chuyen-trong-dan/design.md) thì hai hoặc ba con lên tiếng.

- Nét quyết định nó nghiêng về lựa chọn nào.
- Tài quyết định nó nói đúng hay sai. Từ 3 sao ở tài liên quan thì điều nó nói về hậu quả luôn đúng. Dưới 3 sao thì có thể sai.
- Hai con ghét nhau thì luôn nghiêng về hai phía khác nhau.

> Có vết Máu lạ trôi vào tổ.
> **Nanh Mẻ** (Gan, Thù dai, Săn ba sao): "Một con lớn, đang què. Đi bây giờ là được."
> **Ấm** (Thương đàn, Thủ thế, Nuôi bốn sao): "Mùa này nhiều con non. Đừng để tổ trống."

Người chơi học dần ai hay đúng chuyện gì. Mỗi câu ghép từ nét và loại chuyện: 16 nét × 10 loại chuyện là 160 câu ngắn, viết được trong một bản.

## Quan hệ trong vòng

Mỗi cặp có một mức từ −3 tới +3.

| Tăng | Giảm |
| --- | --- |
| Cứu nhau trong trận +1 | Cùng muốn ngôi −1 |
| Cùng thắng một trận vàng +1 | Một con bị hiến theo lời con kia −2 |
| Cùng phái, lúc mới vào +1 | Cãi nhau ba lần liền −1 |

- Từ +2 mà đi cùng đoàn quân: Khí thế tụt chậm hơn 10%.
- Từ −2 mà đi cùng đoàn quân: Sức −5%.
- Bạn thân chết: vết lòng +20.

## Vết lòng

Bắt một con làm trái tính thì **nó vẫn làm, nhưng mang vết**. Vết lòng chạy từ 0 tới 100, hiện bằng vết nứt trên hình của nó, không hiện số.

| Tăng | | Giảm | |
| --- | --- | --- | --- |
| Làm việc trái một nét | +15 | Mỗi mùa trôi qua | −1 |
| Thấy một [lựa chọn tàn nhẫn](../lua-chon-tan-nhan/design.md) | +10. Thương đàn +20, Lạnh 0 | Được nghỉ một mùa | −15 |
| Bạn thân chết | +20 | Xong khao khát | −30 |
| Dẫn quân mà thua | +10 | Thủ lĩnh quy tụ đàn | −5 |

| Mức | Chuyện gì |
| --- | --- |
| 40 | Sinh một **tật**: Gan thành liều, Nhát thành trốn việc, Kín thành câm. Tài liên quan tính như bớt 1 sao |
| 70 | Một nét **đổi sang nét đối** của nó. Con hiền nhất đàn có thể thành kẻ lạnh nhất |
| 100 | **Sụp đổ** |

| Sụp đổ | Hay gặp ở | Chuyện xảy ra |
| --- | --- | --- |
| Bỏ đi | Ngờ vực, Kiêu | Rời đàn. Từ 10 tới 20 mùa sau gặp lại, bạn hay thù tùy lúc chia tay |
| Câm | Kín, Nhường | Ở lại nhưng không góp ý, không nhận việc, cho tới khi bạn thân gọi nó dậy |
| Cuồng | Gan, Thù dai | Trận kế tiếp tự lao lên, đánh gấp đôi, không rút. Một nửa khả năng chết |
| Lập phe | Thẳng, Tham | Loài của nó +20 Oán, và nó đứng đầu phe đó |
| Ở lại | Thương đàn, Tin biển | Lần tới cần kẻ chặn hậu, nó tự bước ra |

Máy thử 2.000 ván, mỗi ván 100 mùa: người biết cho nghỉ thì không con nào sụp đổ. Người chơi bình thường thì cứ hai ván có một con đổi tính. Người hay ép thì mỗi ván khoảng 7 lần sụp đổ.

## Khao khát

Mỗi con có một điều muốn, lộ ra sau 4 mùa ở trong vòng. Làm xong thì vết lòng −30, và một phần tư khả năng mở một Di huấn hiếm.

| Khao khát | Xong khi |
| --- | --- |
| Nhìn thấy đáy | Tới ô sâu nhất đã biết |
| Trả món nợ máu | Hạ đúng kẻ đã giết bạn nó |
| Đứng dưới sét | Còn sống ở nơi bị một kỷ đánh trúng |
| Không đứa nào chết | Bốn mùa liền không mất con non nào |
| Được gọi tên | Dẫn quân thắng 3 trận |
| Nghe kẻ lạ nói | Một tộc đạt 50 quan hệ |
| Về chỗ mình sinh ra | Ở một mùa tại ô đó |
| Có đứa giống mình | Một con non của nó lớn lên thành cá thể trội |
| Biết ai đang nhìn | Đọc được một mẩu nhật ký máy |
| Được yên | Ba mùa không bị giao việc |

## Ganh ngôi

Ba ứng viên nối ngôi trong [Chỉ số và thủ lĩnh](../thu-linh/design.md) lấy từ vòng này. Con bị bỏ qua thì −1 quan hệ với thủ lĩnh mới, loài của nó +10 Oán. Nếu nó mang nét Kiêu hoặc Tham và vết lòng từ 40, nó sẽ là kẻ cầm đầu khi chia phe.

## Khi một con chết

- Biên niên sử ghi một câu: tên, tuổi, chết vì gì, ai ở bên.
- Ghế của nó để trống đúng một mùa. Không ai được ngồi vào.
- Bạn thân nhất nhắc tới nó một lần trong 10 mùa sau, đúng lúc có chuyện giống chuyện cũ.
- Cảnh phản kháng gọi tên từng con đã bị hiến hoặc bị bỏ lại.

## Làm lúc nào

Bản 2 có đầu đàn mang tên cho từng nhóm. Bản 6 cho chúng góp ý, cãi lại và chậm nghe. Vòng năm tới bảy con với mười sáu nét thì chờ chương sau.

## Lấy ý từ đâu

- King of Dragon Pass và Six Ages: vòng cố vấn vừa góp ý vừa là quân cờ.
- Crusader Kings 3: làm trái tính thì tích căng thẳng, để người chơi phải nghĩ lại.
- Dwarf Fortress: ký ức mạnh quay lại và đổi tính. Người chơi chê khi tính cách không nhìn thấy được, nên ở đây nét nào cũng hiện ra bằng lời hoặc bằng vết nứt.

## History

- 2026-12-24: trang mới, chưa có code.
