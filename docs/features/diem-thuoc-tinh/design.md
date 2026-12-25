# Điểm thuộc tính

**Status:** changed — code pending · **Updated:** 2026-12-25 · [GDD](../../GDD.md)

> **Chỗ nào ghi 5.2 là đang chờ người thiết kế duyệt, chưa có code.** Luật tính điểm không đổi, chỉ đổi lúc hiện ra và cách nói.

Giữ được nhiều con ở lượt đầu thì lượt sau mạnh hơn. Người thiết kế đặt luật này, ngày 24/12: "số lương sua khi người chơi vượt qua lượt đầu sẽ cộng điểm cho lượt sau (mỗi con tăng 1 điểm thuộc tính tự do có thể phân phối, tối đa 5 điểm)".

## Luật

- Lượt đầu tới Khe Đá còn bao nhiêu con thì được bấy nhiêu điểm, **nhiều nhất 5**. Đây là cách hiểu câu trên: tối đa 5 cho cả đàn, không phải 5 cho mỗi con.
- Điểm thuộc về ván đang chơi. Chơi lại từ đầu thì tính lại theo số con của ván mới, không cộng dồn.
- **5.2:** màn chia điểm hiện đúng một lần, ngay sau khi xem [bảng Đội đánh Kẻ Nuốt](../nuoi-dan/design.md) lần đầu, và tên là "Mang theo gì cho ba chuyến đi". Bản 5.1 hỏi trước khi người chơi biết điểm dùng để làm gì, nên không ai chọn được.
- **5.2:** điểm được chia sẵn, bấm một cái là đi. Muốn đổi thì đổi tới lúc bấm Lên đường.

| Thuộc tính | Mỗi điểm | Dành cho người |
| --- | --- | --- |
| Giáp | Đỡ trọn một lần bị cắn, không mất con nào. Bầy săn vẫn tưởng đã no. Dùng chung cho cả ba chuyến | Muốn lấy thân làm mồi nhử |
| Sinh sản | Tổ đẻ thêm một con đi cùng: điểm đầu cho chuyến 1, rồi 2, rồi 3, rồi quay lại từ 1 | Muốn đông, chịu được mất mát |
| Lý trí | Lùi lại được một mùa. Dùng chung cho cả ba chuyến | Muốn thử nước liều |

Chia sẵn thế nào (5.2):

| Có mấy điểm | Giáp | Sinh sản | Lý trí |
| --- | --- | --- | --- |
| 3 | 1 | 1 | 1 |
| 4 | 2 | 1 | 1 |
| 5 | 2 | 2 | 1 |

Claude chọn ba thuộc tính này vì mỗi cái đổi một cách chơi trên bàn cờ, không chỉ là con số to hơn. Khi có trận đánh ở Bản 3 thì chúng nối vào chỉ số cùng tên ở [Tiến hóa](../tien-hoa/design.md).

## Chỗ cần để ý

Về Khe Đá phải có ít nhất 3 con nên ai cũng có từ 3 điểm. Ở lượt đầu, ngồi yên ăn trong Vũng Ấm vẫn đông dần lên, nên đủ 5 điểm không khó với người kiên nhẫn. Nếu chơi thử thấy ai cũng 5 điểm thì bớt mồi hoặc trừ điểm theo số mùa.

Con số ở `game/data/attributes.json`, luật ở `game/systems/reward.gd` và `turn.gd`, màn chia điểm ở `game/ui/points_screen.gd`.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn chia điểm nằm trong `second_run.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn nút đi tiếp | Chỉ tính một lần |
| Đang bấm dồn từ màn trước thì màn này hiện ra | 0,6 giây đầu chưa nhận bấm, để không lỡ tay bỏ hết điểm |
| Đi lại một chuyến từ đầu (5.2) | Giáp và Lý trí trở về như lúc lên đường chuyến đó. Không chia lại điểm |
| Đóng game lúc đang chia (5.2) | Mở lại đúng màn này, theo cách chia sẵn |

## History

- 2026-12-25: hiện sau bảng đội, nói theo ba chuyến, chia sẵn. Luật điểm giữ nguyên (D-043). Bản 5.2, chờ duyệt.
- 2026-12-24: điểm theo ván đang chơi, không giữ lần tốt nhất của ván cũ.
- 2026-12-24: luật mới, chạy được trong Bản 2 (D-043).
