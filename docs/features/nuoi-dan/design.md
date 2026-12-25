# Nuôi đàn

**Status:** implemented · **Updated:** 2026-12-24 · [GDD](../../GDD.md)

Trang này giữ **mạch luật từ con vi khuẩn đầu tiên tới Kẻ Nuốt**. Game chạy đúng theo đây. Người thiết kế góp ý khi chơi bản 4.2: đàn mới có vài con nhỏ mà đã gặp trùm, đánh thử xong thì bầy có luôn con tiến hóa. Từ giờ thứ gì đàn có cũng phải tự nuôi mà có.

## Cả mạch

| Chặng | Bắt đầu với | Làm gì | Qua được khi | Mang sang chặng sau |
| --- | --- | --- | --- | --- |
| 1. [Năm phút đầu](../nam-phut-dau/design.md) | 1 vi khuẩn | Ăn, học lừa Bầy Mút bằng máu | Về Khe Đá với ít nhất **3 con** | Số con còn lại thành [điểm thuộc tính](../diem-thuoc-tinh/design.md) |
| 2. Nuôi đàn | Kẻ Nuốt đánh đàn tan làm ba nhóm, mỗi nhóm 1 vi khuẩn | Mọc thân, lên phái, đẻ thêm | Cả ba nhóm về Khe Đá, mỗi nhóm ít nhất **4 con** và đã lên phái | Đúng ba nhóm đó, đúng số con đó |
| 3. [Trận Kẻ Nuốt](../chien-dau/design.md) | Ba nhóm vừa về | Chọn đội hình, đọc đòn, ra lệnh kịp | Hạ được nó | Một đầu đàn [hóa hình](../tien-hoa/design.md), qua Cửa Vực |

Thua trận thì về lại chặng 2, nuôi tiếp với những con chạy thoát.

Sáu dạng phải đi qua trước khi gặp trùm: ba thân rồi ba phái. Người thiết kế chọn cách này (D-050).

## Chặng 2: luật nuôi

### Mọc thân

Vi khuẩn sống **3 mùa** ở nhà của một thân thì mọc thân đó, không cần liền nhau.

| Thân | Nhà | Ô ở Vùng 1 |
| --- | --- | --- |
| Trườn | Đồng cát, hang | Vũng Ấm, Bãi Sạn, Khe Hẹp, Khe Thứ Hai, Hốc Cụt |
| Vòm | Rạn, rừng tảo | Trước Khe, Bậc Nắng, Cửa Đá, Sườn Nghiêng, Thềm Rêu |
| Lướt | Nước mở, dòng chảy | Máng Dưới, Hố Xoáy, Khoảng Trời, Máng Sâu |

- Mỗi thân chỉ **một nhóm** theo. Nhờ vậy ba nhóm luôn ra ba phái khác nhau, và người chơi phải chia chúng ra ba nơi.
- Có thân rồi thì ở nhà mình một con mồi bằng **hai**.

### Lên phái

Nhóm có thân và từ **3 con** trở lên, làm đủ việc thì lên phái. Phái nào, chiêu gì xem [Phái hệ](../phai-he/design.md).

| Thân | Việc | Thành |
| --- | --- | --- |
| Trườn | Đứng giữa máu 2 mùa, kể cả máu do mình ăn | Rễ Xương |
| Trườn | Nằm yên 2 mùa liền ở nhà mình, nước sạch máu | Hàm Cát |
| Vòm | Nằm yên 3 mùa liền | Mai Đá |
| Vòm | 2 mùa ở ô kề một bầy săn còn đói | Hoa Nọc |
| Lướt | Bơi 3 mùa liền | Mũi Lao |

Việc đếm từ lúc có thân, xong việc nào trước thì theo phái đó. Việc nào cần làm liền mà đứt quãng thì đếm lại từ đầu, nhưng đã xong rồi thì không mất nữa: chưa đủ con thì đợi, đủ con là lên ngay. Mỗi vòng vẫn đúng ba thân và ba phái, nên phải chơi ít nhất hai vòng mới gặp đủ năm phái.

### Ăn và đẻ

- Hai phần ăn đẻ một con, mỗi nhóm nhiều nhất 12 con.
- Mồi mọc lại sau **2 mùa**, nhanh gấp đôi chặng 1, vì phải nuôi cả ba nhóm.
- Vũng Ấm, Khoảng Trời và Thềm Rêu có 3 con mồi mỗi nơi. Ba nhóm bắt đầu ở đúng ba chỗ này.

### Mất nhóm

Nhóm chết hết thì nhóm đông nhất tách một con sang gây lại, từ vi khuẩn. Các nhóm còn lại đều chỉ có một con thì nước trả lại một con, không ai phải chia. Chỉ thua khi cả ba nhóm mất cùng lúc.

### Vào tổ

Chưa đủ 4 con hay chưa lên phái thì Khe Đá không cho vào, và game nói rõ còn thiếu gì. Nhóm đã vào thì nằm yên trong đó đợi hai nhóm kia.

### Kẻ Nuốt nhắc mặt

Đàn được 6 con thì nó lướt qua phía dưới, 9 con thì lại gần hơn. Nhờ vậy trận cuối không từ trên trời rơi xuống.

## Thua trận thì sao

- Con nào chạy thoát thì về. Nhóm nào cũng còn **ít nhất 1 con**.
- Giữ nguyên phái, đầu đàn, Giáp và Lý trí còn lại. Mỗi nhóm về đúng nhà mình, mồi mọc đầy, Bầy Mút về chỗ cũ.
- Nuôi mỗi nhóm lên lại 4 con, đưa về Khe Đá là đánh tiếp. Người thiết kế chọn cách này (D-052).

## Không để lại dấu

- Buổi tập đánh dùng đội mượn, không cho gì và không lấy gì.
- Chơi lại từ đầu là sạch: không còn đầu đàn hóa hình hay điểm của ván trước.

## Có kẹt không

Máy chơi theo nút Gợi ý từ 3 tới 8 con mang sang: về tổ sau 22 tới 29 mùa, không bị cắn lần nào. Đi bừa vài mùa rồi mới theo gợi ý thì vẫn về được cả 16 thế đã thử.

Hai con cá bị thương trôi qua cách nhau 9 và 10 mùa. Hồi cả hai cùng 9 mùa, chúng trùng lịch mãi, con ở phía dưới không bao giờ trôi qua nữa và Bầy Mút nằm chắn Khe Hẹp vĩnh viễn.

Số nằm ở `game/data/second_run.json` và `kins.json`, luật ở `game/systems/turn.gd` và `kins.gd`.

## Chưa biết

- Nuôi đủ 12 con mất bao nhiêu phút với người chơi thật. Máy chỉ đếm được mùa.
- Con số nào ở trang này cũng do Claude đặt, trừ những chỗ ghi người thiết kế chọn.

## Tình huống xấu

Câu hỏi chung ở [Kiểm thử](../../kiem-thu.md).

Màn `second_run.tscn`.

| Người chơi làm | Game làm |
|---|---|
| Bấm dồn Qua mùa | Một mùa. Mùa đang diễn thì cú bấm chỉ làm nó nhanh lên |
| Bấm đúp Lùi một mùa | Lùi một mùa, vì lượt lùi có hạn |
| Bấm dồn lúc màn thua hiện ra | 0,6 giây đầu chưa nhận bấm, để không trúng Làm lại từ đầu |
| Chơi lại giữa chừng | Về màn chia điểm. Ván cũ chỉ bị thay khi ván mới vào mùa đầu |
| Đóng game giữa mùa | Mở lại ở đầu mùa đó |

## History

- 2026-12-25: Trườn và Vòm có hai ngả lên phái (Bản 5.1). Việc đã xong thì không mất.
- 2026-12-24: trang mới, thay cho "lượt hai" của Bản 2.
