# Chuyện trong đàn

**Status:** designed · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Chuyện là những tình huống nhỏ mà người chơi phải quyết. Vài con trong [vòng có tên](../vong-co-ten/design.md) góp ý, người chơi chọn, và lựa chọn đó quay lại nhiều mùa sau. Khác với [biến cố](../ky-va-bien-co/design.md): biến cố là thảm họa có điềm, còn chuyện thì tới từ chính trong đàn.

## Khi nào có chuyện

- Mỗi mùa có 60% khả năng có một chuyện, không bao giờ có hai.
- Chuyện nào cũng có điều kiện thật: đang có vết Máu, vừa mất thủ lĩnh, có hai phái cùng tổ. Không đủ điều kiện thì không xuất hiện.
- Chuyện đã gặp thì 40 mùa sau mới có thể gặp lại, và phải khác ít nhất một nhân vật.

**Người kể chuyện** giữ nhịp:

| Vừa rồi | Chuyện tiếp theo |
| --- | --- |
| Mất trên 20% đàn trong 3 mùa | Chỉ chọn chuyện nhẹ trong 3 mùa |
| 5 mùa yên | Tăng khả năng chuyện nặng và chuyện nối |
| Có món nợ cũ tới hạn | Chuyện nối luôn được ưu tiên |

## Một chuyện gồm những gì

Mỗi chuyện là một dòng dữ liệu: điều kiện, lời kể, ai được góp ý, từ 2 tới 3 lựa chọn, kết quả ngay, và **món nợ**: chuyện nối nào sẽ tới, sau bao nhiêu mùa. Mỗi lựa chọn ghi trước điều chắc chắn xảy ra. Điều có thể xảy ra về sau thì để con có tên đoán.

## Hai mươi bốn chuyện cho Hồi 2

**1. Con cá què.** *Khi máu nhạt trôi tới tổ.* Một con mồi bị thương chui vào nấp giữa đàn con non.
- Ăn nó: +6 Dưỡng, tổ thêm 1 vết Máu.
- Đuổi nó xuống hạ nguồn: kẻ săn đi theo nó, tổ yên 3 mùa.
- Giấu nó, tốn 4 Dưỡng. *8 mùa sau* nó dắt cả bầy mồi về kiếm ăn gần tổ.

**2. Hai con trong một vỏ.** *Mùa Nở.* Một quả trứng nở ra hai, dính nhau ở đuôi.
- Nuôi cả hai: tốn gấp đôi Dưỡng một năm.
- Tách ra: một con sống. *Con đó lớn lên với nét Lạnh.*
- *Nếu nuôi cả hai,* 6 mùa sau chúng cùng được đặt tên, thân nhau +3. Một con chết thì con kia +40 vết lòng.

**3. Kẻ ngủ mơ.** *Có con già.* Một con già gõ mãi một nhịp lạ trong lúc ngủ. Không ai dạy nó nhịp đó.
- Cho cả đàn nghe: linh trí +1, mọi loài +3 Oán vì mất ngủ.
- Bảo nó thôi. *Nó thôi thật, và không nói gì nữa tới khi chết.*
- *Ở Vùng 3,* đàn gặp lại đúng nhịp đó trên vách đá, cạnh vết cào của mẻ 4.

**4. Chỗ không ai vào.** *Cạnh tổ có một Chỗ Câm.* Lũ con non rủ nhau vào đó chơi rồi trở về nguyên vẹn.
- Cấm: con non nét Tò mò +15 vết lòng khi lớn.
- Dời ổ ấp vào đó: con non không bị kẻ săn bắt nữa, đàn +1 Oán mỗi mùa.

**5. Con ăn phần của kẻ khác.** *Có cá thể trội.* Nó lớn nhanh gấp đôi vì giành ăn.
- Để yên: nó thành con có tên với nét Kiêu hoặc Tham, mạnh hơn bình thường 20%.
- Chia lại: nó lớn như mọi con, không ai oán.
- Cho nó dẫn đoàn săn tới: 30% nó chết, 70% nó về với một sao Săn và nét Gan.

**6. Kẻ lạ ở cửa.** *Vùng 2, chưa thu phục Bầy Vỏ Vàng.* Một con Vỏ Vàng lạc đàn đứng ngoài cửa ba ngày.
- Nhận vào: có 1 con phái Mai Đá, bệnh Mất Tiếng có thể vào theo.
- Dắt về tận nơi: quan hệ +10, tốn 1 mùa của 5 con.
- Giữ lại làm tin: Bầy Vỏ Vàng không dám đánh trong 8 mùa, rồi quan hệ −20.

**7. Vỏ rỗng.** *Đào được một cái vỏ lớn hơn mọi con trong đàn.*
- Cho con non trú bên trong: con non sống qua mùa đầu thêm 5 điểm phần trăm trong 2 năm.
- Dựng trước cửa: 3 vết Sợ, giữ được 3 mùa.
- Trả về chỗ cũ. *Con già kể rằng đó là một cái vỏ của mẻ trước. Thêm một dấu vào sổ hiện trường.*

**8. Hai kẻ một xác.** *Hai con có tên cùng hạ một con mồi lớn.*
- Cho con này, hoặc cho con kia: con còn lại −1 quan hệ.
- Cho lũ con non: cả hai cùng −1 quan hệ với thủ lĩnh.

**9. Con không chịu đi.** *Sắp dời tổ.* Con già nhất nằm yên trong hang cũ.
- Kéo nó theo: đi chậm 1 mùa. *Nó chết trên đường, bạn thân ở bên.*
- Để nó lại với một ít thức ăn. *Lần sau quay lại, trong hang có thêm ba con non lạ đang được nó trông.*
- Bỏ đi trong đêm: loài đó +10 Oán.

**10. Ánh đèn.** *Kẻ bắt mẫu lảng vảng.* Một vệt sáng quét qua, dừng lại đúng ở ổ con non.
- Cả đàn nằm im: 50% nó lấy đi 2 con.
- Đẩy ra 5 con yếu nhất: nó đi ngay. *Nó sẽ còn quay lại đúng chỗ này.*
- Một con Tò mò bơi thẳng vào ánh đèn: linh trí +2. *10 mùa sau nó được trả về với tên Đánh Số.*

**11. Tảo trên lưng.** *Có phái Mai Đá hoặc San Hô.* Một lớp nấm mọc trên lưng mấy con chậm nhất.
- Cạo đi: tốn 1 mùa làm việc của chúng.
- Để yên: chúng mang Nấm Da, có thể thành cộng sinh theo [Nước và bệnh](../nuoc-va-benh/design.md).

**12. Mùa đói đầu tiên.** *Thiếu ăn lần đầu.* Đàn nhìn thủ lĩnh, đợi xem ai được ăn trước.
- Kẻ đi săn, con non, hoặc chia đều. *Ba lần chọn giống nhau thì thành mầm của một tục.*

**13. Con non hỏi.** *Có con non của thủ lĩnh.* "Trên kia là gì?"
- Kể cho nó một chuyện bịa: thủ lĩnh −5 vết lòng.
- Dắt nó lên sát mặt nước: linh trí +1. *Nó là con đầu tiên nhìn thấy Bức Màn.*
- Dạy nó săn thay vì trả lời: nó lớn lên với một sao Săn.

**14. Kẻ săn già.** *Kẻ Rình Cát ở lâu trong vùng.* Nó không còn đuổi kịp mồi, chỉ nằm nhìn.
- Hạ nó: 10 Gene, không mất ai.
- Cho nó ăn trong 3 mùa, mỗi mùa 5 Dưỡng: không kẻ săn nào khác dám vào ô đó. *Khi chết nó để lại một xác lớn ngay cạnh tổ.*

**15. Vết cào trên đá.** *Ở Khe Đá.* Ba đường cào cũ, song song, đúng khoảng cách vây của mình.
- Cào thêm một đường: tục "Đất có chủ" được tính thêm một lần.
- Để yên.
- *Từ vòng thứ hai,* số đường cào bằng đúng số vòng người chơi đã qua.

**16. Có tiếng gõ trả lời.** *Đàn có người gác.* Đêm nào con gác gõ nhịp thì từ dưới cát cũng có tiếng gõ lại.
- Gõ tiếp suốt một mùa: 4 con Hàm Cát hoang trồi lên và ở lại.
- Đào lên xem: một trận vàng, thắng thì được Gene, mất cơ hội trên.

**17. Bãi tảo của ai.** *Tộc khác ăn chung một bãi.*
- Đuổi: quan hệ −15, giữ cả bãi.
- Chia theo mùa: quan hệ +10, mỗi bên một nửa.
- Đánh dấu rồi đợi: họ tự bỏ đi nếu Sức của mình gấp rưỡi, nếu không thì họ đánh.

**18. Kẻ thua nằm lại.** *Sau một trận thắng.* Một con địch còn sống, nhìn thẳng vào thủ lĩnh.
- Tha: tộc đó nhớ, +5 quan hệ. *Có thể gặp lại nó.*
- Ăn: 2 Dưỡng, 1 Gene, −10 quan hệ.
- Hỏi nó: biết tộc đó sắp làm gì mùa sau.

**19. Kẻ bị bỏ qua.** *Sau khi truyền ngôi.* Ứng viên không được chọn bỏ ăn.
- Giao cho nó việc lớn nhất mùa này: vết lòng −20, nhưng nó phải thành công.
- Để nó đi cùng 5 con thân nhất: thành hàng xóm thân thiện.
- Mặc kệ: *12 mùa sau, nếu loài nó xì xào, nó sẽ là kẻ cầm đầu.*

**20. Đêm trước sét.** *Có điềm gần.* Một con nét Tin biển xin ở lại chỗ sẽ bị đánh trúng.
- Cho nó và mấy bạn ở lại: tính như Đón nhận với 20 con.
- Giữ nó lại: +15 vết lòng, và nó sẽ hỏi lại vào kỷ sau.

**21. Cả đàn im lặng.** *Thủ lĩnh đầu tiên vừa chết.* Không con nào ăn.
- Để yên một mùa: mất sản lượng mùa đó, mọi loài −10 Oán.
- Bắt làm việc: sản lượng như thường, mọi loài +10 Oán.

**22. Hai phái, một hang.** *Hai phái cùng ở một tổ chật.* Phái Trườn chiếm đáy, phái Lướt chiếm miệng hang, không ai chịu nhường.
- Chia hang bằng một hàng đá, tốn 15 Khoáng.
- Để chúng tự giải quyết: 50% thân nhau, 50% mỗi loài +8 Oán.
- Dời một phái sang tổ khác.

**23. Đứa con lai.** *Hai phái cùng tổ 12 mùa.* Một con non sinh ra không giống bên nào.
- Giữ kín: nó sống bình thường. *Máy sẽ ghi một dòng.*
- Cho cả đàn thấy: linh trí +1, 30% một phái +10 Oán.
- *Nếu nó sống tới khi chọn đường Tự Do,* loài lai đầu tiên mang tên nó.

**24. Món quà không ai gửi.** *Bất kỳ lúc nào sau mùa 30.* Sáng ra, trước cửa tổ có một đống Khoáng xếp thành hàng thẳng.
- Nhận: +25 Khoáng.
- Để nguyên: 3 mùa sau nó biến mất, và máy ghi một dòng.
- *Hồi 4 mới biết:* đó là Hệ Thống thử xem đàn có biết nghi ngờ không.

## Ví dụ một món nợ

Mùa 14 người chơi để con già ở lại hang cũ. Mùa 26, đoàn thám hiểm quay lại, thấy nó còn sống và đang trông ba con non của một tộc khác. Mùa 41, chính tộc đó tới đòi con. Cả ba chuyện là ba dòng dữ liệu nối nhau, nhưng người chơi sẽ kể nó như một câu chuyện của riêng mình.

## Làm lúc nào

Chặng 6 viết trọn 24 chuyện này cùng kịch bản. Trước đó, bản chơi thử có 6 chuyện không cần vòng có tên: số 1, 7, 12, 14, 16 và 21.

## Lấy ý từ đâu

- King of Dragon Pass và Six Ages: chuyện rút từ kho, một ván chỉ thấy một phần, và quyết định cũ quay lại.
- RimWorld: người kể chuyện giữ nhịp lên xuống, người chơi tự nối các mảnh thành chuyện.

## History

- 2026-12-24: trang mới, chưa có code.
