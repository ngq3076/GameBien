# Luật và tục

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

**Luật** là điều người chơi ban xuống. **Tục** là điều đàn tự sinh ra từ những việc mình hay làm. Hai thứ này có thể cãi nhau, và cuộc cãi đó kể đúng câu chuyện của game: ai đang điều khiển ai.

## Luật

- Mở ở Hồi 3, sau khi tục đầu tiên thành hình. Linh trí 50 giữ được 2 luật, linh trí 80 giữ được 3 luật.
- Ban một luật tốn 1 điểm lệnh, có hiệu lực từ mùa sau, giữ ít nhất 8 mùa mới bỏ được, trừ khi nó chống một tục.
- Mỗi chủ đề chỉ có một luật.
- Lúc ban, phái ghét luật đó +10 Oán, phái thích −5 Oán.

| Chủ đề | Luật | Được | Mất | Thích | Ghét |
| --- | --- | --- | --- | --- | --- |
| Chia ăn | Ai làm người đó ăn trước | Mọi việc +10% | Thiếu ăn thì con già và con non chết trước | Mũi Lao, Thợ Hang | Mai Đá, San Hô |
| | Chia đều | Thiếu dưới 20% thì không ai chết đói | Mọi việc −5% | San Hô, Vây Lụa | Hàm Cát |
| | Con non ăn trước | Con non sống qua mùa đầu thêm 10 điểm phần trăm | Đoàn quân −5% Sức | San Hô, Anh Vũ | Mũi Lao |
| Kẻ lạ | Không nhận ai | Oán mọi loài −1 mỗi mùa | Không thu phục được | Mai Đá, Hoa Nọc | Vây Lụa |
| | Ai theo thì nhận | Thu phục 32% thay vì 22%, nhóm mới về với 20 Oán thay vì 40 | Bệnh lạ vào tổ dễ gấp đôi | Vây Lụa, Rễ Xương | Mai Đá |
| | Nhận rồi thử | Nhóm mới đứng hàng trước 4 mùa, qua được thì hết Oán | Nhóm mới chết nhiều | Hàm Cát, Mũi Lao | Vây Lụa |
| Con già | Nuôi tới cùng | Oán mọi loài −1 mỗi mùa | Không tiết kiệm được gì | Mai Đá, Anh Vũ | Mũi Lao |
| | Tự rời tổ | Đàn ăn ít hơn 8% | Đọc điềm kém 1 bậc, mỗi mùa có một con ra đi mà ai cũng thấy | Mũi Lao | Mai Đá, San Hô |
| | Đứng hàng đầu | Con già ra trận được, ở hàng trước | Con có tên nét Thương đàn +10 vết lòng mỗi trận | Hàm Cát | Vây Lụa |
| Cái chết | Trả về nước | Bạn thân chỉ +10 vết lòng thay vì +20 | Mỗi trận thêm 1 vết Máu trong ô | Vây Lụa, Anh Vũ | Rễ Xương |
| | Để dành cho đàn | Mỗi xác đồng loại cho 2 Dưỡng | Dễ mắc Thối Ruột. Xem [Lựa chọn tàn nhẫn](../lua-chon-tan-nhan/design.md) | Rễ Xương | San Hô, Vây Lụa |
| | Giữ trong mộ | Di huấn tác dụng thêm 10% | Tổ luôn có 1 vết Sợ | Mai Đá, Thợ Hang | Rễ Xương |
| Trận mạc | Không lùi | Khí thế tụt chậm hơn 15% | Không ra lệnh Rút được | Mai Đá, Hàm Cát | Vây Lụa, Mũi Lao |
| | Biết lùi | Rút lui không mất quân | Khí thế tụt nhanh hơn 10% | Mũi Lao, Anh Vũ | Mai Đá |
| | Không đánh mùa Nở | Sinh sản mùa Nở +15% | Mùa Nở không tấn công được | San Hô, Vây Lụa | Hàm Cát |

Mỗi chủ đề có ba luật, không luật nào sai. Quân Chủ giữ thêm được 1 luật.

## Tục

- Một việc làm đủ 5 lần trong 12 mùa thì thành tục. Game chỉ báo một câu: "Từ nay, đàn làm thế."
- Giữ cùng lúc tối đa 5 tục. Tục mới tới thì tục ít làm nhất phai đi.
- Không làm trong 16 mùa thì tục cũng tự phai.
- Có tục thì được lợi. Làm trái tục thì mọi loài +3 Oán.

| Tục | Sinh ra khi | Được | Làm trái là |
| --- | --- | --- | --- |
| Không bỏ lại ai | Rút hoặc quay lại đón quân kẹt | Khí thế tụt chậm hơn 5% | Bỏ một đoàn quân |
| Máu gọi máu | Trả đũa trong vòng 2 mùa sau khi bị đánh | Sức +5% trước tộc vừa đánh mình | Tha tộc đó |
| No rồi mới đánh | Xuất quân lúc kho trên 70% | Đoàn quân −15% thức ăn | Xuất quân lúc thiếu ăn |
| Nghe kẻ già | Con già chiếm từ 10% đàn suốt một năm | Đọc điềm rõ hơn 1 bậc | Bỏ mặc con già |
| Đón sét | Chọn Đón nhận một kỷ hoặc biến cố | Dấu có thêm 10% khả năng đậm lên một nấc | Dời đi |
| Rửa đường về | Rửa vết Máu sau trận | Tổ luôn bớt 1 vết Máu | Săn ở thượng nguồn sát tổ |
| Đất có chủ | Đánh dấu lãnh thổ | Đất Nhà hằn nhanh gấp đôi | Nhường một ô đang giữ |
| Cho đi | Tặng hoặc chia cho tộc khác | Quan hệ với mọi tộc +1 mỗi mùa | Cướp kho |
| Nuôi đứa lạ | Thu phục kẻ thua | Nhóm mới về với ít hơn 10 Oán | Giết sạch kẻ thua |
| Đêm im | Giữ tổ không có vết Tiếng cả mùa | Tổ bớt 2 vết Tiếng | Đào hoặc xây lúc có kẻ săn mù gần đó |
| Con non trước đã | Hoãn đánh vì ổ đang đông con non | Con non sống qua biến cố | Cho ăn con non |
| Ăn hết không chừa | Dọn sạch xác sau trận | Mỗi trận thêm 10% Dưỡng | Trả xác về nước |

Tới Hồi 3, văn hóa mà game gợi ý trong [Văn minh](../van-minh/design.md) dựa trên các tục đang có.

## Khi luật chống tục

Ban "Không nhận ai" trong khi đàn có tục "Nuôi đứa lạ" là một ví dụ.

1. Mỗi mùa mọi loài +2 Oán. Con có tên bắt đầu cãi nhau về chuyện đó.
2. Sau 8 mùa, đàn chọn một trong hai:
   - **Tục chết.** Xảy ra nếu tổng Oán còn dưới mức Chia phe ở mọi loài. Ba con có tên lớn tuổi nhất +10 vết lòng.
   - **Luật bị lờ đi.** Xảy ra nếu có loài đã Chia phe. Luật mất hiệu lực, và chủ đề đó khóa 16 mùa.
3. Người chơi có thể rút luật bất cứ lúc nào trong 8 mùa đó, mất 1 điểm lệnh, không ai oán thêm.

Tục giữ được qua hai đời thủ lĩnh thì có thể khắc thành Di huấn lúc truyền ngôi, thay cho một trong ba Di huấn được mời.

## Trong cảnh phản kháng

Thủ lĩnh đọc hai danh sách cạnh nhau: "Đây là luật của ngươi. Đây là tục của chúng ta." Càng nhiều chỗ hai bên giống nhau thì giọng nó càng dịu.

## Làm lúc nào

Chặng 8. Bản chơi thử không có luật và tục, nhưng nhật ký mùa đã đếm sẵn các việc ở cột "Sinh ra khi", để sau này bật lên là chạy.

## Lấy ý từ đâu

- Frostpunk: luật nào cũng có người hiểu được và người đau vì nó. Khác ở chỗ luật trong Frostpunk đã ký là không rút lại, còn ở đây thì đàn có quyền lờ nó đi.
- Dwarf Fortress và RimWorld: thói quen của đàn tự kể chuyện, không cần kịch bản.

## History

- 2026-12-24: trang mới, chưa có code.
