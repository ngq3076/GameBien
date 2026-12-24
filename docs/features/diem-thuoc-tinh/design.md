# Điểm thuộc tính

**Status:** implemented · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Giữ được nhiều con ở lượt đầu thì lượt sau mạnh hơn. Người thiết kế đặt luật này, ngày 24/12: "số lương sua khi người chơi vượt qua lượt đầu sẽ cộng điểm cho lượt sau (mỗi con tăng 1 điểm thuộc tính tự do có thể phân phối, tối đa 5 điểm)".

## Luật

- Lượt đầu tới Khe Đá còn bao nhiêu con thì được bấy nhiêu điểm, **nhiều nhất 5**. Đây là cách hiểu câu trên: tối đa 5 cho cả đàn, không phải 5 cho mỗi con.
- Điểm giữ lại sau khi tắt game. Chơi lại lượt đầu thì chỉ tính lần tốt nhất, không cộng dồn.
- Trước lượt hai có màn chia điểm. Chia lại được mỗi lần chơi lại lượt hai.

| Thuộc tính | Mỗi điểm | Dành cho người |
| --- | --- | --- |
| Giáp | Đỡ trọn một lần bị cắn, không mất con nào. Bầy săn vẫn tưởng đã no | Muốn lấy thân làm mồi nhử |
| Sinh sản | Thêm một con ngay từ đầu, chia lần lượt cho nhóm 1, 2, 3 | Muốn đông, chịu được mất mát |
| Lý trí | Lùi lại được một mùa | Muốn thử nước liều |

Claude chọn ba thuộc tính này vì mỗi cái đổi một cách chơi trên bàn cờ, không chỉ là con số to hơn. Khi có trận đánh ở Bản 3 thì chúng nối vào chỉ số cùng tên ở [Tiến hóa](../tien-hoa/design.md).

## Chỗ cần để ý

Ở lượt đầu, ngồi yên ăn trong Vũng Ấm vẫn đông dần lên, nên đủ 5 điểm không khó với người kiên nhẫn. Nếu chơi thử thấy ai cũng 5 điểm thì bớt mồi hoặc trừ điểm theo số mùa.

Con số ở `game/data/attributes.json`, luật ở `game/systems/reward.gd` và `turn.gd`, màn chia điểm ở `game/ui/points_screen.gd`.

## History

- 2026-12-24: luật mới, chạy được trong Bản 2 (D-043).
