# Điểm thuộc tính

**Status:** implemented · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Giữ được nhiều con ở lượt đầu thì lượt sau mạnh hơn. Người thiết kế đặt luật này, ngày 24/12: "số lương sua khi người chơi vượt qua lượt đầu sẽ cộng điểm cho lượt sau (mỗi con tăng 1 điểm thuộc tính tự do có thể phân phối, tối đa 5 điểm)".

## Luật

- Lượt đầu tới Khe Đá còn bao nhiêu con thì được bấy nhiêu điểm, **nhiều nhất 5**. Đây là cách hiểu câu trên: tối đa 5 cho cả đàn, không phải 5 cho mỗi con.
- Điểm thuộc về ván đang chơi. Chơi lại từ đầu thì tính lại theo số con của ván mới, không cộng dồn.
- Trước chặng [Nuôi đàn](../nuoi-dan/design.md) có màn chia điểm. Muốn chia lại thì nuôi lại từ lúc bị sóng đánh tan.

| Thuộc tính | Mỗi điểm | Dành cho người |
| --- | --- | --- |
| Giáp | Đỡ trọn một lần bị cắn, không mất con nào. Bầy săn vẫn tưởng đã no | Muốn lấy thân làm mồi nhử |
| Sinh sản | Thêm một con ngay từ đầu, chia lần lượt cho nhóm 1, 2, 3 | Muốn đông, chịu được mất mát |
| Lý trí | Lùi lại được một mùa | Muốn thử nước liều |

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
| Chơi lại từ chặng nuôi đàn | Được chia lại điểm từ đầu, số điểm như cũ |

## History

- 2026-12-24: điểm theo ván đang chơi, không giữ lần tốt nhất của ván cũ.
- 2026-12-24: luật mới, chạy được trong Bản 2 (D-043).
