# Giọng kể và nhật ký máy

**Status:** in progress · **Updated:** 2026-12-27 · [GDD](../../GDD.md)

Game có bốn giọng, và người chơi phân biệt được ngay ai đang nói:

| Giọng | Nói gì | Trông thế nào |
| --- | --- | --- |
| **Đàn** | Điều cả đàn cảm thấy, đổi theo giác quan đã chọn | Chữ mềm, giữa màn hình, tan vào nước |
| **Con có tên** | Ý kiến riêng, có cãi nhau | Lời thoại cạnh hình của nó |
| **Máy** | Một dòng ghi chép lạnh, thỉnh thoảng xen vào | Chữ đều nét, góc dưới, tự tắt sau vài giây |
| **Người dẫn đường** | Nói với người chơi: đang ở đâu, việc kế là gì, vì sao vừa bị cắn | Chữ thẳng trong khung ở đáy màn hình, ở lại tới khi bấm, kèm mũi tên chỉ chỗ |

Người dẫn đường chưa có tên và chưa thuộc cốt truyện. Tắt được trong phần tạm dừng.

**Mỗi lúc một giọng (từ 5.2).** Bản 5.1 có lúc ba giọng cùng hiện, người mới không biết đọc cái nào trước. Từ giờ ai quan trọng hơn thì nói trước, giọng sau đợi:

1. Thẻ mừng, khi vừa mọc thân, lên phái hay về tổ.
2. Người dẫn đường.
3. Đàn và con có tên.
4. Máy.

Đang có thẻ hoặc có câu phải bấm mới qua thì hai giọng cuối im hẳn. Dòng máy bị lỡ thì bỏ, không dồn lại đọc bù.

## Người chơi không bao giờ được mông lung

Lúc nào nhìn màn hình cũng phải trả lời được ba câu, và từ 5.2 là bốn:

| Câu hỏi | Trả lời ở đâu |
| --- | --- |
| Mình đang phải làm gì? | Dòng mục tiêu ở giữa mép trên, luôn có |
| **Để làm gì?** (5.2) | Ngay trong dòng mục tiêu: "nuôi nhóm Trườn **để đỡ cú nuốt**" |
| Đi về đâu? | Mũi tên vàng ở mép màn hình chỉ về Khe Đá, từ 5.2 thì ghi là Tổ. Chỗ nào tới được thì hiện tên |
| Bấm vào đâu bây giờ? | Dòng dưới của khung lời dẫn, gọi đúng tên chỗ mũi tên trắng đang chỉ. Bí thì có nút Gợi ý |

Câu thứ hai là thứ bản 5.1 thiếu. Ba câu kia đều có chỗ trả lời mà người thiết kế chơi vẫn không biết mình đang làm gì (L-015 trong [Sổ lỗi](../../so-loi.md)).

**Nút Gợi ý:** máy tính trước nhiều mùa bằng đúng luật thật, chỉ một nước đi không bị cắn và nói vì sao. Hai mùa đầu của chặng nuôi đàn và lúc kẹt lâu thì tự hiện. Lúc nuôi đàn nó tính cả chuyện mọc thân, lên phái, đẻ đủ con. Không còn nước nào yên thì chỉ nước mất ít nhất. Trận thật không có nút này. Thế cờ không còn đường giải thì nói thật và bảo lùi lại.

Từ 5.2, Gợi ý nói **định làm gì** trước rồi mới nói **bước này**: "Định làm gì: ăn cho đủ 4 con trong lúc Bầy Mút còn ngủ. Bước này: ở lại Hốc Cụt, chỗ này còn 2 con mồi." Vừa có chiêu mới thì nó mời dùng chiêu đó trước. Câu mẫu của mọi màn nằm ở [Từng màn](../nuoi-dan/man-hinh.md).

**Hướng dẫn chơi:** mười trang, mỗi trang một hình chụp từ game và vài dòng. Mở được từ màn đầu, góc phải màn hình, và phần tạm dừng. Bản 5.2 viết lại sáu trang:

| Trang | Giờ nói về |
| --- | --- |
| 1 | Bạn phải làm gì: đưa 3 con về tổ, nuôi ba nhóm qua ba chuyến, hạ Kẻ Nuốt. Có hình bảng đội |
| 5 | Một chuyến nuôi: bốn việc, thay cho "Ba nhóm đi cùng lúc" |
| 6 | Mọc thân sau 2 mùa ở đúng nhà |
| 7 | Hai thẻ ngả, việc phải làm, và lột xác thì đánh thức Bầy Mút |
| 9 | Nút lệnh nào của nhóm nào, mất nhóm thì mất nút |
| 10 | Phím tắt mới: bấm là đi, phím cách là ở lại một mùa, F về khung của chuyến |

Bốn trang còn lại (một mùa, xem trước, máu và Bầy Mút, đội hình) gần như giữ nguyên, riêng trang về Bầy Mút thêm chuyện nó ngủ say và bị choáng.

**Cách viết mọi chữ trong game (D-071):** u tối, gãy gọn, như một sinh vật ở rất cao nhìn xuống sự sống nhỏ bé. Không xưng, không gọi, không dỗ, không khen. Lệnh và luật vẫn phải trần trụi, đủ tên, đủ số: người chơi không hiểu phải làm gì là lỗi nặng nhất. Gọi mỗi thứ bằng đúng một tên. Bộ từ, ví dụ và cách tự soát nằm ở skill `viet-loi-game`.

Vào game ở bản 5.2.6: 349 trên 734 câu đã viết lại. Câu mẫu nằm ở [Từng màn](../nuoi-dan/man-hinh.md#câu-mẫu).

## Tiếng Anh

Từ 5.2.13 (D-103). Cùng một kẻ đang nhìn xuống, cùng luật viết, nhưng là câu viết lại chứ không phải câu dịch từng chữ.

- Câu ngắn, không "you", không "please", không dấu chấm than. Lệnh là động từ trần: "Lead the brood to the Nest."
- Mỗi thứ một tên. Bảng dưới là bộ từ, đừng đổi tên cho hay.
- Đếm thì phải đúng số ít số nhiều. Trong file chữ viết `{n:season|seasons}`, máy tự chọn.
- Câu tiếng Anh hay dài hơn. Tràn khung thì cắt chữ, không thu nhỏ chữ.

| Tiếng Việt | Tiếng Anh | | Tiếng Việt | Tiếng Anh |
| --- | --- | --- | --- | --- |
| đàn | swarm | | Kẻ Nuốt | the Swallower |
| nhóm | brood | | Bầy Mút | Leech Pack |
| đầu đàn | leader | | Tổ, Khe Đá | the Nest, Rock Cleft |
| con | kin | | Cửa Vực | Abyss Gate |
| thân, dạng | body, form | | Trườn, Vòm, Lướt | Crawler, Dome, Glider |
| lột xác | molt | | Rễ Xương, Hàm Cát | Bone Root, Sand Maw |
| mùa | season | | Mai Đá, Hoa Nọc | Stone Shell, Venom Bloom |
| chuyến nuôi | journey | | Mũi Lao | Lance Fin |
| mồi | food, morsel | | lý trí của đàn | nerve |

Chữ nằm ở `game/data/text_en.json`, tên riêng ở `game/data/names_en.json`. Thêm hay sửa câu nào thì sửa cả hai tiếng, `game/tests/test_tongue.gd` bắt nếu thiếu.

## Đàn nói bằng giác quan của mình

Cho tới bậc 3, đàn chưa có giác quan riêng nên chỉ nói được vài chữ. Chọn giác quan nào thì từ đó cả lời kể, báo cáo mùa và tên nút đổi theo.

| Chuyện | Chưa có giác quan | Quang, nháy sáng | Âm, gõ | Xúc, mùi và chạm |
| --- | --- | --- | --- | --- |
| Máu trôi tới tổ | Nước khác. | Nước sẫm lại từ phía trên. | Phía trên dòng bỗng im. | Vị sắt. Từ trên xuống. Không phải của mình. |
| Kẻ săn tới gần | Co lại. | Một vệt tối đi ngang ánh sáng. | Nhịp chậm, nặng. Một con. | Nước bị đẩy. To hơn mọi con ở đây. |
| Con non nở | Nhiều. Nhỏ. | Hàng trăm chấm sáng bật lên, lệch nhịp nhau. | Tiếng vỏ vỡ, nhỏ như cát rơi. | Nước ngọt lên. Nhột khắp người. |
| Điềm xa | Lạ. | Màu nước đi sai mùa. | Biển đổi giọng. | Nước chạm vào mình mà như chạm vào ai khác. |
| Ô có Sợ | Không. | Chỗ đó không ai chịu sáng lên. | Chỗ đó nuốt mất tiếng gõ. | Vây cứng lại khi tới gần. |
| Thủ lĩnh chết | Thiếu. | Đốm sáng giữa đàn không nháy lại. | Chúng tôi gõ. Không ai gõ trả. | Nước quanh nó nguội dần. Chúng tôi vẫn chạm. |
| Hồi 5, nhận ra người chơi |  | Phía trên có một ánh sáng không chớp. Nó nhìn chúng tôi. | Có một tiếng động không thuộc về biển. Nó dừng khi chúng tôi dừng. | Có một sức ép từ phía trên. Nó đẩy từ trước khi chúng tôi biết mình bị đẩy. |

Quần xã có nhiều loài thì giọng theo giác quan của loài thủ lĩnh. Đổi ngôi sang loài khác thì cả thế giới được kể lại bằng một giọng khác.

**Chưa có chữ cho nỗi buồn.** Cho tới khi tìm ra chữ *buồn* ở Xưởng Ấp, không ai trong đàn dùng chữ đó. Chúng chỉ tả: nước nguội, nhịp gõ thiếu, một chỗ trống. Tìm ra rồi, câu đầu tiên có chữ buồn sẽ nói về con có tên đã chết gần nhất.

## Nhật ký máy

- Mỗi mùa tối đa một dòng, mỗi dòng tối đa hai câu ngắn.
- Dòng nào cũng gắn với một việc vừa thật sự xảy ra.
- Hồi 1 khoảng 10 mùa một dòng. Tới Hồi 4 gần như mùa nào cũng có.
- Từ Trạm Nghe, người chơi mở được toàn bộ nhật ký và thấy nó đã ghi từ mùa đầu tiên.

| Hồi | Giọng của máy |
| --- | --- |
| 1 | Chỉ có số. Nghe như tiếng ồn |
| 2 | Ghi đúng việc người chơi vừa làm, thiếu mất chủ ngữ |
| 3 | Bắt đầu gặp thứ không có trong mô hình |
| 4 | Biết mình đang bị đọc |
| 5 | Nói thẳng với người chơi |

### Những dòng đầu tiên

| Khi | Dòng máy |
| --- | --- |
| Ăn lần đầu | M7. Hấp thụ lần đầu. Trong khoảng dự kiến. |
| Tách đôi | M7. Số cá thể: 2. Tiếp tục. |
| Đàn đủ 5 con | M7. Số cá thể: 5 trên 5. |
| Suýt chết hết | M7. Suýt kết thúc sớm. Không can thiệp. |
| Chọn thủ lĩnh | Cá thể đầu đàn được chỉ định. Nguồn chỉ định: bên ngoài. |
| Có phái đầu tiên | Vào khuôn 7. Còn 8 khuôn. |
| Có vết hằn đầu tiên | Ô 07 giữ lại dữ liệu sau khi xóa. Xóa lại. Vẫn giữ. |
| Kỷ Lôi ập tới | Xung C-03: không được phát. Hiện tượng: có. Đang tìm nguồn. |
| Thủ lĩnh đầu tiên chết | Cá thể đầu đàn: thu hồi, đã thay. Đàn ngừng ăn 1 mùa. Không có trong mô hình. |
| Xin nước nhớ lại | Mùa 41 được ghi hai lần. Nguồn: không xác định. |
| Hiến một con có tên | Số cá thể giảm 1. Đàn phản ứng như giảm 40. |
| Có tục đầu tiên | Hành vi lặp, không có lợi ích đo được. Tên tạm: tục. |
| Giữ xác trong mộ | Cá thể chết chiếm chỗ của cá thể sống. Đàn từ chối dọn. |
| Kẻ bắt mẫu tới | Thu 5 mẫu đầu bảng. Đàn đếm lại ba lần. |
| Tách bầy | Cá thể lỗi: 14. Chưa rõ lỗi nằm ở cá thể. |
| Giải Trạm Nghe | Đối tượng đọc được nhật ký. Cân nhắc: ngừng ghi. Quyết định: tiếp tục. |
| Từ chối một Mệnh lệnh | Lệnh C-07: không thực hiện. Lần đầu tiên. |
| Nhận một Mệnh lệnh | Lệnh C-07: đã thực hiện. Giống sáu lần trước. |
| Giải Kho Mẫu | Đối tượng hỏi: tại sao. Không có trường dữ liệu cho câu này. |
| Giải Xưởng Ấp | Chín khuôn. Đối tượng vừa tạo ra dạng thứ mười. Không xóa. |
| Vào Phòng Điều Khiển | Báo cáo cuối đã xong từ lâu. Không có ai nhận. |
| Trước ba nút | Tôi không phát xung nào. Tôi chỉ ghi. Ngài là người bấm. |
| Chọn Tự Do | Kết thúc giám sát. Ghi thêm một dòng không ai yêu cầu: chúc may mắn. |
| Chọn Quân Chủ | Chỉ số cảm xúc: 0. Thí nghiệm đạt. Không hiểu vì sao không muốn ghi chữ đạt. |
| Chọn Cực Đoan | Đã thu hồi. Lần này không phải tôi. |

"Dạng thứ mười" chỉ hiện khi đàn có dị loại hoặc loài lai. Con số trong dòng máy lấy từ ván thật.

## Luật viết

1. Một câu tối đa 18 chữ.
2. Đàn tả bằng thân thể, không gọi tên cảm xúc.
3. Máy không bao giờ dùng tính từ, cho tới Hồi 5.
4. Con có tên nói như đang cãi nhau trong nhà, không nói văn hoa.
5. Đàn và máy không giải thích luật chơi. Việc đó là của người dẫn đường và chú thích của nút.
   Người dẫn đường mỗi lúc chỉ nói một câu dẫn và một việc. Gặp bài đố thì nói cái đích trước, kẹt lâu mới chỉ rõ dần.
6. Mọi lời nằm trong file dữ liệu, sửa chữ không đụng code.

## Bao nhiêu chữ thì đủ

| Loại | Số lượng | Ghi chú |
| --- | --- | --- |
| Dòng máy | 60 | 24 dòng ở trên là lõi |
| Báo cáo mùa của đàn | 30 mẫu × 4 giọng | Ghép tên ô, tên loài vào |
| Góp ý của con có tên | 160 câu | Xem [Vòng có tên](../vong-co-ten/design.md) |
| [Chuyện trong đàn](../chuyen-trong-dan/design.md) | 24 cho demo, thêm 36 cho trọn Giai đoạn 1 | Mỗi chuyện khoảng 60 tới 90 chữ |

Cộng lại khoảng 12.000 tới 15.000 chữ cho cả Giai đoạn 1. Six Ages có hơn 400.000 chữ và cả một nhóm viết, nên game này phải để luật chơi kể phần lớn câu chuyện.

## Làm lúc nào

Bản 1 có giọng "chưa có giác quan" và năm dòng máy. Bản 6 viết đủ lời cho cả năm hồi bằng một giọng, và cho máy nói dài dần. Ba giọng theo giác quan chờ chương sau.

## Lấy ý từ đâu

- Người thiết kế chọn nhật ký máy xen vào, càng về sau càng rõ, và tiếng nói theo giác quan.
- Portal: một cái máy lịch sự kể chuyện đáng sợ bằng giọng bình thản.

## History

- 2026-12-27: có tiếng Anh, bộ từ và luật viết riêng (D-103). Bản 5.2.13.
- 2026-12-26: một giọng u tối biển sâu cho mọi chữ, thay cho giọng người ngồi cạnh nói chuyện (D-071). Chưa vào game.
- 2026-12-27: dòng máy cho lúc đàn đủ 5 con. Bản 5.2.11.
- 2026-12-25: mỗi lúc một giọng, mục tiêu nói kèm lý do, Gợi ý nói định làm gì trước. Bản 5.2.
- 2026-12-24: Gợi ý biết nuôi đàn, hướng dẫn chơi thêm trang về thân, phái và đội hình.
- 2026-12-24: thêm người dẫn đường, vì người thiết kế chơi thử và lúc đầu không biết nên làm gì.
- 2026-12-24: mười một câu của đàn và năm dòng máy chạy trong Năm phút đầu, nằm ở `game/data/text_vi.json`.
- 2026-12-24: trang mới.
