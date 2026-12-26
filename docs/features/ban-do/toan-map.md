# Tính map bằng toán

**Status:** designed · **Updated:** 2026-12-26 · [Vùng 2](vung-2.md) · [Mô hình map](../../../tools/mo_hinh_map/README.md) · [GDD](../../GDD.md)

Map mới có đi được không thì tính ra, không phải chơi thử nhiều lần (D-077). Người thiết kế đổi chỉ số của dạng, của quái, của trùm hay đổi chính cái map, rồi xem kết quả ngay trên [trang map tối giản](https://claude.ai/artifact/QYPoJjQdFU8roex5JrSHVm).

## Bài toán nào hợp với game này

| Bài toán | Hỏi gì | Dùng được không |
| --- | --- | --- |
| Đường Euler | Đi qua mỗi **lối** đúng một lần. Được khi map liền và có 0 hoặc 2 ô mang số lối lẻ | Không quyết định thắng thua, vì game cho đi lại lối cũ. Hiện trên trang cho biết |
| Đường Hamilton | Ghé mỗi **ô** đúng một lần. Chưa ai có công thức nhanh cho mọi map | Không cần. Mỗi chuyến chỉ phải ghé vài ô, không phải ghé hết |
| Số vòng độc lập | Số lối − số ô + số mảnh rời | Có. Là thước đo độ rối. Map kiểu cây là 0 vòng |
| Định lý Menger | Số đường không chung ô nào giữa hai nơi bằng số ô ít nhất phải bịt để cắt đứt chúng | Có. Biết quái chặn một ô thì còn đường khác không |
| Dijkstra | Đường ngắn nhất khi mỗi ô tốn một giá khác nhau | Có. Giá của ô là số mùa kẹt, tùy chỉ số của dạng, nên mỗi dạng thấy một map khác |
| Tránh vật cản biết trước lịch | Trải map theo thời gian, mỗi ô chỉ vào được ở những mùa an toàn | Có. Là phần chính của phép tính |
| Xích Markov | Xác suất chảy từ thế này sang thế khác cho tới lúc đọng lại | Có. Dùng cho trận trùm |

## Đường êm

Cái khó của game là quái **đuổi theo mùi máu**: mình đi thế nào thì nó đi thế ấy, nên không biết trước nó ở đâu.

Nhưng quái không ngửi thấy gì thì chỉ thức và ngủ theo nhịp của nó. Nhịp đó biết trước tới mùa nào cũng được. Vậy chỉ tìm trong những đường mà **máu của mình không bao giờ lọt vào tầm ngửi của một con đang thức**. Gọi là đường êm.

> Có đường êm thì chắc chắn đi được. Không cần thử.

Lý do: trên đường êm, không con nào rời ổ. Con duy nhất có thể cắn mình là con đang thức ngay tại ổ, và phép tính đã cấm bước vào ô đó đúng mùa đó. Dây Thắt chỉ siết ai nằm lại, và phép tính cấm nằm lại cạnh nó.

Trong lúc tính phải nhớ bảy thứ: đang ở ô nào, đã ở đó mấy mùa, chiêu còn nghỉ mấy mùa, cạy vỏ tới đâu, máu đang trôi cùng mình đậm mấy, mùa thứ mấy trong nhịp của quái, mỗi ô còn mấy mồi. Không phải nhớ quái đang ở đâu, và bớt được phần đó thì nhanh hẳn.

## Số mùa ít nhất

Bỏ hết quái ra, coi mồi ăn mãi không hết, rồi tính đường ngắn nhất. Thật thì chỉ có khó hơn, nên không ai đi nhanh hơn số này được. Không ra số nào thì map **chắc chắn không đi được**.

## Ba câu trả lời

| Câu | Nghĩa |
| --- | --- |
| Chắc chắn được, N mùa | Có đường êm dài N mùa. Đường nhanh nhất nằm đâu đó giữa số mùa ít nhất và N |
| Chắc chắn không | Bỏ hết quái ra cũng không tới |
| Chưa chắc | Không có đường nào êm. Có thể vẫn được nhờ dụ quái, dùng chiêu hay lao qua. Lúc này mới cần máy đi thử hết mọi cách |

Đối chiếu trên 2.000 map vẽ bừa, đủ năm dạng, với máy giải đi thử hết mọi cách:

| | Số map | Đúng |
| --- | --- | --- |
| Chắc chắn được | 615 | Cả 615. Đi lại từng đường bằng luật thật, không lần nào bị cắn |
| Chắc chắn không | 1.151 | Cả 1.151. Máy giải cũng không tìm ra đường |
| Chưa chắc | 234 | 154 đi được bằng mẹo, 35 không đi được, 45 máy giải cũng chưa biết |

Toán tự trả lời được 88 trên 100 map, nhanh hơn máy giải chừng 30 lần. Chạy lại: `node tools/mo_hinh_map/soat.js <hạt> <số map>`.

**Toán không nói được:** map có vui không, có dễ hiểu không, người chơi có tự tìm ra đường không. Những điều đó vẫn phải có người đi thử.

## Trận trùm

Trận là một xích Markov. Một thế trận gồm Máu của ba nhóm, Máu của trùm và đòn vừa ra. Mỗi nhịp, xác suất ở mỗi thế chảy sang các thế kế theo đúng luật trận. Hết trận, phần đọng ở "trùm gục" là khả năng thắng.

Nhẩm nhanh bằng tay, khi cả đội còn đủ:

- Số nhịp để hạ trùm = Máu của trùm ÷ sức đánh trung bình một nhịp.
- Số nhịp mình chịu được = Máu cả đội ÷ số Máu mất trung bình một nhịp.
- Số thứ hai lớn hơn số thứ nhất thì nghiêng về mình. Với Kẻ Nuốt, đáp đúng 60 trên 100 đòn thì hai số xấp xỉ bằng nhau.

So với 16 thế đã đo bằng trận thật, mỗi thế 300 trận, đội đủ ba thân: lệch trung bình 2,8 điểm trên 100. Vành trăng bốn con lệch tới 12. Vòng tròn bốn con mà đáp đúng hết thì phép tính ra 71, đo thật là 99. Đội thiếu một thân thì lệch tới 26. Vì vậy phép tính dùng để **chọn số ban đầu**, chốt số thì vẫn đo bằng trận thật. Chạy lại: `node tools/mo_hinh_map/soat_trum.js het`.

**Số nháp của Lưỡi Hái**, chọn bằng phép tính này để ba nhóm bậc hai gặp nó khó như ba nhóm bậc một gặp Kẻ Nuốt: Công 9, Thủ 5, Tốc độ 12, Lý trí 12, Máu 1.800, nửa sau Công 10, Tốc độ 13.

| Đáp đúng | Kẻ Nuốt, 4 con | Lưỡi Hái, 4 con | Kẻ Nuốt, 5 con | Lưỡi Hái, 5 con |
| --- | --- | --- | --- | --- |
| 100% | 100 | 100 | 100 | 100 |
| 80% | 64 | 59 | 90 | 88 |
| 60% | 16 | 12 | 47 | 41 |
| Bấm bừa | 0 | 0 | 3 | 2 |

Cả bảng là số tính, chưa phải số đo. Trận Lưỡi Hái có thêm luật nấp nên phải tính lại khi làm.

## Cửa riêng

Từ Vùng 2, map chia thành **khu**, giữa hai khu là vách. Trên vách chỉ có cửa riêng của từng thân, qua cửa là tốn chiêu, chiêu nghỉ hai mùa. Phép tính đường êm nhớ thêm một thứ: chiêu còn nghỉ mấy mùa.

Nhờ vậy có thêm hai câu chắc chắn trước khi ai chơi:

- **Bắt buộc dùng chiêu.** Bỏ hết cửa ra rồi tính lại số mùa ít nhất. Không ra số nào thì không dùng chiêu là không qua được.
- **Không kẹt.** Mọi khu mà thân đó cần đều nối với nhau bằng cửa của chính nó, cửa mở được cả hai chiều.

## Đếm cách giải

Hai đường chỉ khác nhau chỗ đứng chờ thì không phải hai cách giải. Đổi thứ tự cửa cũng không. Ở đây hai **cách giải** phải dùng **khác nhau ít nhất một cửa**.

1. Tìm đường êm ngắn nhất, ghi lại những cửa nó dùng.
2. Lần lượt bịt từng cửa vừa dùng rồi tính lại. Ra đường mới với bộ cửa mới thì ghi thêm, và lại bịt tiếp từ đó.
3. Dừng khi đường mới dài hơn đường ngắn nhất quá 7 mùa.

Đây là ý của thuật toán Yen tìm k đường ngắn nhất, đổi từ bịt lối sang bịt cửa. Số ra là **ít nhất chừng đó cách**, vì đường liều và đường dài hơn không được đếm.

## Máy tự dựng tầng

Người thiết kế đặt yêu cầu bằng số, máy tìm map. Yêu cầu nằm ở đầu `tang.js`: cỡ lưới, số khu, số con, số quái, khoảng số mùa, số cách giải.

1. Chia lưới thành khu, đặt cửa trên vách, chặn bớt vài lối trong khu cho khu có hình dạng.
2. Rải mồi, quái, nước, chỗ xa, chỗ rậm.
3. Chấm điểm bằng phép tính ở trên, rồi đổi một thứ và chấm lại. Tốt hơn thì giữ. Lúc đầu cho phép kém đi một chút để không mắc ở một bản tạm được (luyện kim mô phỏng).

Điểm trừ khi: có dạng không có đường êm, đường ngắn hay dài quá khoảng đã đặt, ít cách giải, hai thân đi chung quá nhiều ô, có ô không cách giải nào dùng tới, quái không làm ai phải đổi đường.

Điểm còn nhìn vào **người chơi thường**, một người chơi máy biết đường tới mồi gần nhất nhưng không tính trước quái. Người này phải qua được, mà phải lâu hơn hẳn người biết tính. Khoảng cách đó là phần để người chơi giỏi dần lên. Người **bấm bừa** thì phải gần như không qua.

## Tham khảo

- [Đường Euler và Hamilton](https://www.cs.sfu.ca/~ggbaker/zju/math/euler-ham.html), [bài toán Hamilton](https://en.wikipedia.com/wiki/Hamiltonian_path_problem)
- [Khoảng an toàn khi vật cản di chuyển, SIPP](https://www.ri.cmu.edu/publications/sipp-safe-interval-path-planning-for-dynamic-environments)
- [Thuật toán Yen, k đường ngắn nhất](https://en.wikipedia.org/wiki/Yen%27s_algorithm)
- [Sinh màn hành động phiêu lưu dựa trên đồ thị](https://researchportal.bath.ac.uk/en/publications/graph-based-generation-of-action-adventure-dungeon-levels-using-a/)
