# Cả đàn qua tầng

**Status:** designed · **Updated:** 2026-12-26 · [GDD](../../GDD.md) · [Bản đồ](../ban-do/design.md) · [Vùng 2](../ban-do/vung-2.md)

Luật cho mọi map từ Vùng 2 trở đi: nhiều nhóm đi cùng lúc, mất dạng thì nuôi lại, map tối phải cử đội đi mở, và tới trước trùm thì nấp ở đâu. Vùng 1 là map tân thủ, giữ nguyên. Người thiết kế duyệt cả hai lần ngày 26/12/2026 (D-082 tới D-088). **Chưa vào game**, và chưa bắt đầu khi người thiết kế chưa bảo.

Khi làm map hay làm màn, luật ở trang này đứng trên mọi luật bố cục và hình, xem [Thứ tự ưu tiên](../../../CLAUDE.md#thứ-tự-ưu-tiên). Đi thử cả ba tầng: [trang Cả đàn qua tầng](https://claude.ai/artifact/LcacUQiJPmPeWGRFECPyBs). Phiếu, mô hình và máy soát ở [mo_hinh_map](../../../tools/mo_hinh_map/README.md#cả-đàn-qua-tầng-bản-bốn).

**Gọi tên bậc trên đường đi.** Bậc 1 là con trơn, chưa có thân. Bậc 2 là thân: Vòm, Lướt, Trườn. Bậc 3 là dạng, có chiêu. Bậc 4 là lần lớn lên ở đáy rừng. Cây bốn bậc của cả loài ở trang [Tiến hóa](../tien-hoa/design.md) đếm khác, đừng lẫn hai bảng.

## Một tầng diễn ra thế nào

1. **Tới tầng mới.** Đếm mẫu gen. Tất cả tối đen, chỉ Hốc Trú là sáng. Hốc Trú là ô vào, quái không vào được.
2. **Chọn đội trinh sát.** Màn chọn nói tầng có bao nhiêu ngách, bao nhiêu cửa mỗi loại. Đầu đàn không được đi.
3. **Mở map.** Đội đi mò từng ngách, cả đàn chờ ở Hốc Trú.
4. **Vỡ sáng.** Mở đủ thì một con tự vỡ, cả map sáng lóa lên rồi dịu xuống, từ đó lối đi thấy rõ.
5. **Xem lại bản đồ.** Nơi sống của từng thân, cửa, dòng nước, quái, chỗ nấp, nơi nuôi lại được dạng đã mất. Mở lại lúc nào cũng được.
6. **Cả đàn đi.** Vừa đi vừa đón đội trinh sát, ăn đủ, nuôi lại nhóm đã mất.
7. **Qua cửa xuống.** Mỗi nhóm còn sống phải ăn ở đủ hai nơi sống của mình và đủ số con cửa đòi. Nhóm vừa nuôi lại ở tầng này chỉ cần 4 con. Tầng có trùm thì thay cửa xuống bằng nút Vào trận, xem [Chỗ nấp cạnh trùm](#chỗ-nấp-cạnh-trùm).

## Cả đàn di chuyển

- Bơi chung một khối. Tách được thành **nhiều nhất hai đoàn**, gặp nhau ở một ô thì nhập lại.
- Mỗi mùa mỗi đoàn làm **đúng một việc**: bơi một ô, dùng chiêu, hoặc nằm yên. Đoàn không có lệnh thì nằm yên.
- **Ăn không tốn lượt riêng.** Tới ô có mồi là ăn luôn trong mùa đó, nằm lại thì mùa sau ăn tiếp. Mồi có vỏ thì phải cạy trước nếu Công chưa đủ (D-088).
- Con trơn và con mới có thân thì bám theo đoàn mà qua cửa.

| Đi chung thì | Tính theo |
| --- | --- |
| Quãng xa | Nhóm chậm nhất. Muốn nhanh thì tách nhóm nhanh ra |
| Rừng rậm | Nhóm khôn nhất, nó dẫn đường cho cả đoàn |
| Bị cắn | Nhóm đứng mũi hứng, theo Thủ và Né của nhóm đó. Người chơi chọn ai đứng mũi |
| Ăn | Mỗi mùa một con mồi, cho một nhóm. Mặc định là nhóm hợp với nơi đó |

**Qua cửa riêng** thì trong đoàn phải có đúng thân đó. Đoàn từ 5 con trở xuống qua trong một mùa. Đông hơn thì hai mùa: một mùa nhóm đó giữ cửa, một mùa cả đoàn qua.

## Giúp nhau

Giúp là một nhóm dùng chiêu của mình cho cả đoàn. Luôn tính là một lượt.

| Nhóm | Giúp được gì | Cần gì |
| --- | --- | --- |
| Vòm | Giữ cửa gai | Cùng ô với đoàn |
| Mai Đá | Khép tổ, cả đoàn trong ô an toàn một mùa | Cùng ô |
| Hoa Nọc | Gieo nọc, quái ở ô dưới dòng bỏ chạy hai ô, đang ngủ cũng vậy | Đứng trên dòng nước |
| Lướt | Giữ cửa xiết. Vọt ra cách hai ô thả mùi máu nhử Bầy Mút rồi quay về | Đường vọt còn trống |
| Trườn | Giữ cửa kẽ | Cùng ô |
| Rễ Xương | Rút xương, xóa mùi máu ở ô cả đoàn đang đứng | Cùng ô |
| Hàm Cát | Giăng bẫy, ghìm một bầy hai mùa | Bầy phải bơi vào ô đó |

- Tốn trọn lượt của đoàn mùa đó, nên giúp thì không bơi được.
- Chiêu nghỉ hai mùa. Vừa giữ cửa xong thì không còn chiêu để đỡ.
- Nhóm giúp phải còn đầu đàn và đi cùng đoàn. Đã chết hay đang ở đoàn khác thì không giúp được từ xa.

## Mẫu gen

Dạng nào từng lột xác thì đàn **nhớ dạng đó mãi**, và luôn được nuôi lại từ đầu. **Mẫu gen** là thứ khác: nó để rút thẳng ra một con bậc 3, khỏi đi đường dài, và nó có hạn.

- Đếm **một lần khi cả đàn tới một tầng**, trước khi cử trinh sát. Cứ **4 con còn sống** của một dạng thì được **1 mẫu** của dạng đó, lẻ thì bỏ. 4 tới 7 con là 1 mẫu, 8 tới 11 con là 2, 12 con là 3.
- Trong tầng thì số mẫu không tăng không giảm theo con sinh ra hay chết đi. Chỉ mất khi đem ra dùng.
- Sang tầng sau thì mẫu cũ hỏng hết, đếm lại từ đầu.
- **Vì sao:** gen phải còn mới, và chỉ con đang sống mới cho được gen. Tới một vùng nước lạ, cả đàn góp gen một lần. Gen giữ được tới hết vùng nước đó.

Nhờ vậy nuôi đông trước khi xuống tầng là một khoản để dành: 8 con cho hai lần cứu, 7 con chỉ cho một.

## Nuôi lại một dạng đã mất

Chỉ nuôi lại được dạng không còn con nào, mỗi lúc một dạng. Nuôi lại thì mất bậc 4, phải lên lại.

| Đường | Khi nào dùng | Tốn | Mất |
| --- | --- | --- | --- |
| Nuôi ngay tại tầng | Tầng có đủ hai nơi sống của thân đó | 1 mồi từ nhóm bất kỳ ra 1 con trơn. Hoặc 2 mồi từ nhóm cùng thân ra 1 con đã có thân | Không |
| Rút thẳng từ mẫu gen | Đang vội, hoặc tầng không có địa hình đó | 5 mồi ra ngay 1 con bậc 3 | 1 mẫu của dạng đó |
| Lùi về map cũ | Tầng thiếu địa hình mà không muốn mất mẫu, hoặc lùi nhanh hơn | Một đội men đường cũ | Mùa, và có thể bị cắn |

- Những bữa ăn đó không đẻ con.
- Con trơn chỉ cần **sống** một mùa ở mỗi nơi của thân đó, không bắt phải ăn. Có thân rồi thì làm việc lên dạng như [Nuôi đàn](../nuoi-dan/design.md#chọn-dạng). Lột xác vẫn loang máu, vẫn đánh thức quái.
- Lên tới bậc 2 thì được chọn dạng khác cùng thân, kể cả dạng chưa từng nuôi.
- Con trơn không có chiêu, không đứng mũi. Chết thì làm lại.
- **Xác còn ấm:** nhóm chết hết để lại xác 5 mùa tại chỗ. Đàn tới ăn kịp thì rút dạng đó chỉ tốn 2 mồi thay vì 5. Xác chỉ bớt mồi, **vẫn tốn 1 mẫu gen** (D-088). Hết mẫu thì xác không giúp được gì.

### Lùi về map cũ

- Vào từ cửa đã đi xuống: Cửa Vực của Vùng 1, hoặc cửa xuống của tầng trên. Nhiều nhất lùi **một** tầng.
- Đội có một nhóm bậc 3 đi cùng. Nó ăn để tách con trơn, và đỡ đòn: bị cắn thì trừ con bậc 3 trước.
- **Lần đầu ở mỗi map phải tự tay đi.** Đàn ngủ ở Hốc Trú, màn hình theo đội. Đội chết hết thì chưa tính là đã đi.
- **Từ lần sau chỉ chọn quân, chọn số lượng rồi chờ.** Một lần tự đi mở cho mọi dạng ở map đó. Đội không chết. Số mùa lấy theo đường an toàn ngắn nhất máy đã tính, hoặc kỷ lục của người chơi nếu nhanh hơn.
- Mỗi con bậc 3 dắt về được một con mới, nhiều nhất 3, thêm mỗi con chừng 2 mùa.
- Đội vắng tính là đoàn thứ hai. Đội chưa về thì đàn chưa xuống tầng được. Cử thân cuối cùng mở được một loại cửa thì màn chọn quân cảnh báo.
- Map cũ vẫn sáng, mồi đã mọc lại, quái ngủ ở chỗ cũ. Lần đầu lùi về Vùng 1, xác Kẻ Nuốt ở Cửa Vực là 3 mồi.

Đi ngược Vùng 1 từ Cửa Vực rồi trở lại, đường không bị cắn ngắn nhất: Hoa Nọc 10 mùa, Mai Đá 14, Mũi Lao 17, Rễ Xương 18, Hàm Cát 20. Không phải sửa map tân thủ.

## Trinh sát

**Ba mức sáng.** Tối đen là chưa biết gì. Mờ là ô kề ô đã mở: thấy có chỗ đó, không thấy bên trong hay lối đi tiếp. Rõ là đã mở. Mở rồi thì địa hình luôn thấy, quái đang thức chỉ thấy khi có người mình ở gần.

**Đội.** Ít nhất 3 con, tầng lớn thì 4, trộn thân nào cũng được. Trong đội có một con dẫn đường: nó mở được cửa và nhìn, vọt, nghe như dưới đây, không có chiêu đỡ.

| Thân | Giỏi gì khi đi mò |
| --- | --- |
| Vòm | Tới đâu mở luôn các ô kề cùng khu. Qua cửa gai |
| Lướt | Vọt hai ô một mùa, mở cả hai, rồi nghỉ hai mùa. Qua cửa xiết |
| Trườn | Biết ô mờ kề bên có quái trước khi bước vào. Qua cửa kẽ |

- Bước mù vào ô có Bầy Mút đang thức thì mất một con.
- Đội không ăn, nên không để lại máu và không lấy mồi của đàn.
- Rút người đi mà nhóm còn dưới 4 con thì vẫn cho, có báo trước: không ai che đầu đàn.
- Đội chết giữa chừng thì khu nào mở trọn được giữ, khu dở dang tối lại. Cử đội khác.
- Mỗi nhóm chỉ còn đầu đàn, không có ai để cử, thì lùi lên khu cuối tầng trên ăn thêm rồi xuống.
- Lần đầu có bài hướng dẫn chọn đội: ba đội mẫu, mỗi đội hay dở chỗ nào.

**Tiếng vọng** nhắc đã mở hết chưa và đi hướng nào:

- Góc màn luôn ghi còn bao nhiêu ngách, chia theo từng khu.
- Nút Nghe vọng không tốn mùa: ngách gần nhất mà đội tới được nhấp nháy trong tối. Ở ngoài màn thì mép màn có vệt sáng chỉ hướng.
- Cửa chưa qua rung nhẹ, mang dấu của thân mở được nó. Đội thiếu thân thì nói rõ thiếu thân nào, cho về Hốc Trú đổi người.
- Mở trọn một khu thì khu đó sáng một nhịp.

**Vỡ sáng.** Loài này không có tiếng nói. Ký ức chỉ truyền được khi một thân vỡ ra. Người chơi chọn một con, chọn chỗ. Chỗ nó vỡ có máu, quái gần đó tỉnh. Vỡ ở nhà thì an toàn mà tốn mùa bơi về. Ánh sáng lan theo dòng nước chừng một giây rồi dịu, có nút giảm chớp, đủ [mọi mức đồ họa](../do-hoa/design.md).

| Sau khi vỡ | Được gì | Mất gì |
| --- | --- | --- |
| Lúc mở xong chỉ còn một con | Nó vỡ là xong, đàn đi ngay | Cả đội |
| Quay về | Giữ đủ con | Mùa bơi về, đường về có quái vừa tỉnh |
| Nằm chờ ở chỗ nấp | Không tốn mùa. Soi sáng quanh đó, thấy quái thật | Đàn phải ghé đón trước khi xuống tầng, không thì mất |
| Bơi song song | Là đoàn thứ hai: dò quái, nhử, giữ cửa sẵn | Mỗi mùa lo hai đoàn, dễ bị cắn chết |

## Mùi nước

Không có gì khiến mùa trở nên đắt thì mọi cái giá tính bằng mùa đều là miễn phí. Vì vậy ở một tầng càng lâu, mùi đàn càng đậm. Qua mỗi mốc, Bầy Mút thức thêm **1 mùa mỗi giấc**, nhiều nhất **3 mốc**. Mốc đặt theo độ dài từng tầng và ghi trong phiếu. Ba tầng Vùng 2:

| Tầng | Mốc 1 | Mốc 2 | Mốc 3 |
| --- | --- | --- | --- |
| 1. Mái Tán | mùa 45 | 65 | 85 |
| 2. Lưng Rừng | mùa 60 | 90 | 120 |
| 3. Lòng Rễ | mùa 80 | 120 | 160 |

- Đếm cả lúc trinh sát, lúc chờ đội và lúc nấp cạnh trùm. Sang tầng mới thì về không.
- Màn hình có một thanh nhỏ, ghi còn mấy mùa tới mốc sau.
- Ở mốc cao nhất vẫn phải có đường an toàn cho mọi dạng. Máy kiểm.

## Chỗ nấp cạnh trùm

Người thiết kế nêu ngày 26/12/2026: trùm chắn lối sang vùng sau, đoàn tới trước mà chưa đủ dạng thì không dọn được nó. Vậy phải có chỗ cho đoàn đó đợi. Map nào có trùm chắn lối cũng phải có ít nhất một trong hai kiểu. Máy bốc kiểu nào khi dựng map, và ghi vào phiếu.

| Kiểu | Là gì | Phải có |
| --- | --- | --- |
| **Hốc trong vực trùm** | Khu của trùm làm to hẳn ra, có địa hình nấp được ngay trong đó | Hốc hẹp hơn thân trùm, nhìn là biết nó không thò vào được |
| **Ô trú cạnh vực** | Một ô an toàn sát khu của trùm | Quái không vào được |
| **Cả hai** | Hốc cho đoàn tới trước, ô trú cho đoàn tới sau | Cả hai điều trên |

Người thiết kế duyệt thêm những điều sau ở lần duyệt thứ hai (D-088):

- **Đủ chỗ** cho mọi nhóm, thân nào cũng vào được. Hốc chỉ hợp một thân thì đoàn tới trước mà khác thân sẽ chết oan.
- **Trùm nằm im** cho tới khi người chơi bấm Vào trận.
- **Nút Vào trận khóa tới khi đủ cả:** đủ ba thân; mỗi nhóm đủ số con như cửa xuống của tầng đó (ở Lòng Rễ là 8), nhóm vừa nuôi lại thì 4; nhóm nào cũng đã ăn đủ hai nơi sống; mọi đoàn đã ở chỗ nấp; không còn dạng nào đang nuôi dở. Thiếu gì thì nút ghi rõ thiếu nấy.
- **Trong hốc thì không ăn, không dùng chiêu, không lột xác.**
- **Máu loang vào vực thì trùm quẫy**, mỗi nhóm đang nấp trong hốc mất một con. Ô trú thì máu không loang vào vực, nên không sợ.
- **Gần chỗ nấp phải có mồi**, cách nhiều nhất ba ô, để còn nuôi lại từ đó. Mồi nằm ngoài vực.
- **Đi nuôi dạng còn thiếu:** đoàn kia nấp lại, một đội đi theo ba đường ở mục Nuôi lại. Đội vắng tính là đoàn thứ hai.
- **Thua trận thì lùi về chỗ nấp** với những con còn sống, không về tận đầu vùng. Mỗi nhóm vẫn giữ ít nhất một con (D-052).
- **Cửa xuống tầng không có trùm** cũng là chỗ nấp, vì đoàn tới trước cũng phải đợi đoàn kia.

Vùng 2 bốc trúng kiểu cả hai: hốc H1 trong vực, ô trú G5 sát bên.

## Tình huống xấu

| Khi | Thì |
| --- | --- |
| Chỉ còn một thân | Vẫn tới được mọi ô của tầng, nên luôn nuôi lại được. Luật map số 7, máy kiểm |
| Thiếu một dạng lúc xuống tầng | Xuống được, khó hơn vì thiếu chiêu. Riêng trận trùm phải đủ ba thân |
| Lúc tới tầng có dạng dưới 4 con | Không có mẫu của dạng đó. Vẫn nuôi lại từ đầu được |
| Dùng hết mẫu rồi dạng đó lại chết | Nuôi tại tầng hoặc lùi về, hai đường này không cần mẫu |
| Đi lên tầng trên rồi xuống lại để đếm mẫu lần nữa | Mỗi tầng chỉ đếm lần đầu tới |
| Cả đàn chết hết | Đi lại tầng đó với số con và số mẫu lúc vào. Map đã mở thì vẫn mở |
| Lùi một mùa để nhìn trộm chỗ tối | Được, tốn Lý trí như mọi lần lùi |
| Cố tình cho chết rồi nuôi lại | Không lợi. Bắt đầu từ một con và mất bậc 4 |

## Còn hở, phải giải trước khi vào game

| Chỗ hở | Đã biết gì | Khi nào phải xong |
| --- | --- | --- |
| Lối quay về của đội trinh sát hơi yếu | Trong 15 lần máy thử, nằm chờ ở cửa chưa lần nào chậm hơn quay về, song song luôn nhanh nhất. Quay về chỉ lợi là đàn đủ con khi đi, và nó đang đụng [luật map số 9](../ban-do/design.md#luật-cho-mọi-map-từ-vùng-2) | Trước 5.3.2, nêu cách sửa rồi đợi duyệt |
| Trận trùm chưa có trong mô hình | Mới có chỗ nấp và nút Vào trận | 5.3.4 |
| Bước lên bậc 4 chưa có trong mô hình | Mới có bảng số nháp ở [Vùng 2](../ban-do/vung-2.md#bậc-4-bản-nháp) | 5.3.3 |

## Để dành

Bào tử ngủ gửi trước ở Hốc Trú, và tầng cố ý thiếu một loại đất: để Vùng 3.

## History

- 2026-12-26: người thiết kế duyệt lần hai (D-088). Chốt nút Vào trận, máu loang vào vực, thua lùi về chỗ nấp, xác còn ấm vẫn tốn mẫu, tới ô có mồi là ăn luôn, mốc mùi từng tầng.
- 2026-12-26: trang mới. Người thiết kế duyệt sau hai vòng bàn, thêm luật đếm mẫu gen và chỗ nấp cạnh trùm.
