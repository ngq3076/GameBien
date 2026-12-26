---
name: viet-loi-game
description: Viết hoặc sửa mọi chữ người chơi đọc trong game GameBien và game nuôi đàn, tiến hóa cùng kiểu. Dùng khi viết hướng dẫn, thẻ, mô tả, lời dẫn, hoặc khi bị chê cứng, giống AI, vô lý.
---

# Viết lời cho game

Game này là một biển tối. Người chơi dắt một con vi khuẩn nhỏ xíu, nuôi thành đàn, né kẻ săn, rồi hạ một con khổng lồ. Lời trong game phải giống một người từng dắt đàn qua đó, giờ ngồi cạnh chỉ cho người mới. Người đó nói ít, nhớ rõ từng chỗ, thỉnh thoảng đùa một câu, và không giảng bài.

Lời bị chê "giống AI" thường mắc hai bệnh cùng lúc: lý do không đứng vững, và câu nào cũng đúc từ một khuôn. Chữa lý do trước. Lý do đúng thì câu tự nhiên dễ viết, còn lý do sai thì trau chuốt mấy cũng giả.

## Trước khi viết

1. Đọc luật thật của thứ sắp tả, trong tài liệu thiết kế và file dữ liệu. Với GameBien là `docs/features/<tên>/design.md`, `docs/tu-dien.md`, `docs/features/giong-ke/design.md`, `game/data/*.json`. Lý do đã có trong tài liệu thì dùng lại, đừng bịa cái khác.
2. Nhìn hình của nó. Con Vòm có mũ và túm tua thì lời phải ra mũ và tua. Tả "đế" mà trên hình không có đế là người chơi hết tin.
3. Trả lời một câu: người chơi đang định làm gì lúc đọc dòng này? Dòng nào không giúp họ làm hoặc nhớ thì bỏ.

## Lý do phải đứng vững

Giải thích một thay đổi theo chuỗi này, mỗi mắt xích phải tự kéo ra mắt sau:

**chỗ đó có gì lạ, sống ở đó thì gặp chuyện gì, cơ thể đổi ra sao, lúc đánh nhau dùng được vào việc gì.**

Rồi hỏi sáu câu. Trượt một câu là viết lại lý do, không phải sửa chữ.

- **Sao không làm cách dễ hơn?** "Nước đứng yên nên phải bò" sai, vì nước yên thì cứ bơi. "Nước lặng nên mồi chìm xuống cát, phải lần dưới đáy mà ăn" thì đúng.
- **Đem câu này gắn sang chỗ khác còn đúng không?** Còn đúng thì nó chưa phải lý do của chỗ này. Chỗ nào cũng có mồi thì "ở đây có mồi" không giải thích được gì.
- **Trên màn hình có thấy vậy không?** Bảo rạn đầy mồi mà bản đồ chỉ có hai con thì người chơi thấy ngay.
- **Có phải nó mọc ra vì muốn không?** Không con nào muốn là có. Cơ thể đổi vì bị phơi, bị quật, bị kéo, phải làm mãi một việc. Tả chuyện xảy ra với nó, đừng tả nó cần gì.
- **Làm ngược thứ tự thì câu còn đúng không?** Hai việc làm trước sau tùy ý thì câu của việc này không được dựa vào việc kia.
- **Có hứa điều game không làm không?** Bảo "ở đây là bị cuốn mất" trong khi luật không cuốn ai thì người chơi sẽ tránh chỗ đó oan.

## Tách luật khỏi lời kể

Người chơi tìm luật bằng mắt, còn lời kể thì đọc để nhớ. Trộn hai thứ vào một câu thì mất cả hai.

- **Luật:** một dòng, gọi thẳng tên chỗ và con số. "Sống một mùa ở Vũng Ấm, một mùa ở Hốc Cụt. Đi chỗ nào trước cũng được."
- **Lời kể:** ngay dưới, một tới hai câu, có hình ảnh. Bỏ hết lời kể thì người chơi vẫn phải biết làm gì.
- Tên chỗ, tên chiêu, tên con vật viết y như từ điển của game. Một thứ một tên, kể cả khi lặp lại nghe hơi chán.

Cỡ chữ vừa phải: tiêu đề dưới 5 từ, dòng việc phải làm dưới 20 từ, lời kể dưới 35 từ, chữ trên nút 1 tới 4 từ.

## Nói như người

- **Viết như nói.** Đọc to lên. Chỗ nào ngoài đời không ai nói vậy thì đổi. Dùng tiếng đệm khi nó thật sự có ích: "riết rồi", "cứ thế", "đâu", "kìa", "luôn". Mỗi khung một tiếng là đủ, nhiều hơn thành làm trò.
- **Động từ mạnh và cụ thể:** quật, quặp, liệng, lần, đọng, rút, sặc. Tránh "di chuyển", "thực hiện", "thích nghi", "phát triển", "môi trường", "giúp cho".
- **Để người chơi tự nối ý.** Không cần chữ "nên", "vì vậy", "nhờ đó" ở mỗi câu. Hai câu đặt cạnh nhau là hiểu.
- **Xưng hô:** gọi người chơi là "bạn" lúc dạy luật, là "mình" lúc đang ở trong chuyện. Bầy Mút, Kẻ Nuốt là "nó".
- **Hù vừa thôi.** Biển này đáng sợ vì tối và lặng. Một chi tiết lạnh gáy hơn ba tính từ: "Nước trong hang rút thẳng xuống chỗ Kẻ Nuốt" đủ rồi, khỏi thêm "đáng sợ".

## Mùi máy, thấy là sửa

Phần lớn chỉ lộ ra khi đặt mọi câu cạnh nhau, nên luôn xếp cả bộ ra một bảng rồi đọc dọc.

- **Đúc khuôn:** sáu câu đều là "Chỗ này thế này. Muốn thế kia thì phải thế nọ, nên mọc cái đó." Đây là lỗi nặng nhất. Trong một bộ, không quá hai câu cùng bộ xương.
- **Câu kết lặp:** trang nào cũng đóng bằng "Thân này để đỡ cú X." Thay bằng cảnh nó đang đỡ.
- **Định nghĩa kiểu sổ tay:** "là chỗ ở: có mồi, và có đáy riêng."
- **Dấu hai chấm làm nhãn** ở mọi dòng, cặp câu đối nhau chan chát, ba ý đều tăm tắp, "không chỉ mà còn", gạch ngang dài.
- **Nói lại điều vừa nói** hoặc điều hình đã cho thấy.
- **Chữa quá tay:** nhồi tiếng lóng, chấm than, thơ thẩn. Người chơi đang tính nước đi, họ cần hiểu trong một lần đọc.

## Cách làm

1. Ghi chuỗi lý do bằng gạch đầu dòng thô, chưa nghĩ câu chữ. Hỏi sáu câu ở trên.
2. Viết ba cách mở khác hẳn nhau: từ thứ nhìn thấy, từ chuyện xảy ra với con vật, từ cảnh trong trận. Chọn cách hợp nhất cho từng ô, để cả bộ không giống nhau.
3. Cắt một phần tư số chữ.
4. Xếp cả bộ ra bảng, đọc dọc tìm khuôn lặp, đọc to tìm chỗ vấp.
5. Ráp vào màn hình thật rồi chụp lại. Tràn khung hay quá bốn dòng thì cắt tiếp, đừng thu nhỏ chữ.
6. Đưa người thiết kế bảng câu cũ, câu mới, kèm một dòng nói lý do cũ sai ở đâu. Họ duyệt rồi mới sửa game.

## Ví dụ

**Trườn ở Vũng Ấm**
Cũ: "Nước ở đây đứng yên, không có dòng nào đưa đi. Muốn tới chỗ mồi thì phải tự bò, nên mọc hàng chân."
Sai ở: nước yên thì bơi được, đâu cần bò.
Mới: "Nước ở đây lặng, mồi rơi là chìm luôn xuống cát. Lần dưới đáy mà ăn cả mùa thì bụng mọc ra chân."

**Vòm ở Bậc Nắng**
Cũ: "Nắng xuống tận đáy, mồi bám đầy rạn. Đứng một chỗ cũng có ăn, nên mọc đế gắn chặt vào đá."
Sai ở: chỗ này ít mồi hơn Vũng Ấm, và con Vòm trên hình không có đế.
Mới: "Nắng rọi thẳng xuống rạn, nằm đâu cũng phơi lưng. Hết mùa thì lưng dày lên, xòe ra thành cái mũ."

**Dùng để làm gì**
Cũ: "Có đế có mái thì đứng vững mà núp. Thân này để đỡ cú quét."
Mới: "Đuôi Kẻ Nuốt quét tới, cả đàn chui xuống dưới cái mũ đó."

**Lời dẫn đã đạt, giữ làm mẫu giọng**
"Nước sạch trơn. Nó nằm sát bên mà không hay biết gì."
"Lại có một con cá bị thương trôi qua. Bầy Mút sẽ đi theo nó, cơ hội của mình đấy."
