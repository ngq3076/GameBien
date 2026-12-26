# Luật làm việc

Game nuôi quần xã dưới biển, chơi theo lượt, nhìn từ trên. Godot 4.8, GDScript, chạy trên PC trước. Người dùng là người thiết kế game: nói chuyện bằng tiếng Việt, ngắn, trả lời trước rồi mới giải thích.

## Thứ tự ưu tiên

Đọc bảng này trước khi làm bất cứ việc gì. Người thiết kế bảo xếp lại ngày 26/12/2026 để về sau không sót luật nào (D-089).

- **Hai luật vướng nhau thì bậc trên thắng.** Cùng một bậc thì quyết định mới hơn thắng.
- **Bậc dưới vẫn bắt buộc.** Thứ tự chỉ để biết làm gì trước và nhường cái nào, không phải để bỏ bớt.
- **Lời mới của người thiết kế thắng dòng đã ghi.** Nghe xong thì ghi lại thành quyết định mới, đừng để hai nơi nói khác nhau.

| Bậc | Khi | Phải | Nhà của luật |
|---|---|---|---|
| **1** | Mọi việc | **Tự tìm cách, nêu, bàn, duyệt lần một, ghi quy tắc, thiết kế, duyệt lần hai, rồi mới sửa** (D-081) | [Bậc 1](#bậc-1-tự-tìm-cách-nêu-bàn-duyệt-rồi-mới-sửa) |
| **2** | Đổi thứ nhìn thấy trên màn hình | Đưa hình xem, được gật đầu rồi mới làm (D-062) | [Bậc 2](#bậc-2-hình-thì-duyệt-trước-làm-sau) |
| **3** | Đụng tới điều đã chốt | Không làm trái một quyết định đã chốt mà chưa hỏi | [GDD](docs/GDD.md#quyết-định-decisions) |
| **4** | Map từ Vùng 2, hay việc nào có nhiều nhóm cùng đi | Đủ luật **cả đàn qua tầng**: đi chung, giúp nhau tốn lượt, mẫu gen, nuôi lại, trinh sát, mùi nước, chỗ nấp cạnh trùm (D-082 tới D-086, D-088). Vùng 1 giữ nguyên | [ca-dan](docs/features/ca-dan/design.md) |
| **5** | Làm map hay màn mới | Theo đúng [thứ tự làm một map](docs/features/ban-do/design.md#thứ-tự-làm-một-map): **phiếu tối giản** trước (D-070), tách chỗ ở và lối qua (D-068), đủ **mười luật map** (D-087), **sáu chỉ số** đều có việc trên đường đi (D-067) | [ban-do](docs/features/ban-do/design.md#luật-cho-mọi-map-từ-vùng-2), [thu-linh](docs/features/thu-linh/design.md#làm-map-mới-thì-điền-bảng-này) |
| **6** | Đặt chỉ số, làm trận, đội hình | Số nhỏ, vài điểm, không vẽ thanh, chung một phép tính (D-072). Đứng chỗ nào hứng đòn đó (D-073) | [thu-linh](docs/features/thu-linh/design.md#cách-ghi-và-cách-tính), [chien-dau](docs/features/chien-dau/design.md#đứng-chỗ-nào-hứng-đòn-đó) |
| **7** | Vẽ map, địa hình, hiệu ứng, con vật | Map thật hỗn loạn tự nhiên mà giữ đúng ô nối ô (D-087). Tông tối, vũng nhỏ giữa đáy sâu (D-078). Nhìn là biết đất gì (D-069). Đủ **mọi mức đồ họa**, mức nào cũng đủ thứ để tính đường (D-079) | [ban-do](docs/features/ban-do/design.md#nhìn-ra-địa-hình), [do-hoa](docs/features/do-hoa/design.md) |
| **8** | Viết chữ người chơi đọc | Giọng u tối biển sâu, dùng skill `viet-loi-game` (D-071) | [giong-ke](docs/features/giong-ke/design.md) |

Bậc 4 tới 8 xếp theo thứ tự làm: sai ở bậc trên thì mọi thứ ở bậc dưới phải làm lại. Thêm luật mới thì đặt nó vào đúng một bậc ở bảng này, luật chi tiết ghi ở nhà của nó.

## Bậc 1: tự tìm cách, nêu, bàn, duyệt, rồi mới sửa

Người thiết kế khóa quy trình này ngày 26/12/2026 (D-081). Áp cho **mọi việc**: luật chơi, map, hình, lời, code.

1. **Tự tìm cách.** Tự soi hết lỗ hổng, câu hỏi mâu thuẫn, tình huống xấu, rồi tự nghĩ cách tối ưu. Thử được bằng máy thì thử. Không đẩy câu hỏi sang người thiết kế khi mình tự nghĩ được.
2. **Nêu.** Gửi bản phân tích: hiểu ý người thiết kế ra sao, lỗ nào, cách lấp nào, chỗ nào mình muốn sửa khác đi và vì sao.
3. **Bàn.** Người thiết kế góp ý thì sửa bản phân tích rồi gửi lại. Chưa sửa gì trong thiết kế hay game.
4. **Duyệt lần một, rồi cập nhật quy tắc.** Được duyệt mới ghi vào `docs/`.
5. **Thiết kế, rồi đợi duyệt lần hai.** Làm phiếu, bản vẽ, bản thử theo quy tắc vừa ghi, đưa xem.
6. **Duyệt lần hai mới sửa game.**

Im lặng không phải là duyệt. Trong lúc đợi thì được phân tích, tính thử, vẽ nháp ở chỗ riêng, trừ khi người thiết kế bảo dừng hẳn. Lời giao "tự làm đi" ngày trước không thay được hai lần duyệt này. Sửa lỗi cho game chạy lại đúng như bản đã duyệt thì không phải hỏi.

## Bậc 2: hình thì duyệt trước, làm sau

Người thiết kế dặn ngày 26/12/2026 (D-062). Áp cả khi được giao "tự làm đi".

Việc nào làm đổi thứ nhìn thấy trên màn hình thì **đưa hình cho người thiết kế xem và đợi gật đầu, rồi mới sửa game**. Tính cả màu, ánh sáng, shader, hiệu ứng, chuyển động, sinh vật, bản đồ, bố cục màn, nút, cỡ chữ.

1. Nói một câu: định đổi gì, vì sao.
2. Vẽ thử ở một nhánh hay bản nháp riêng, đủ để chụp. Chưa sửa bản chính, chưa viết test, chưa chụp lại hình hướng dẫn, chưa đóng gói.
3. Đưa ảnh cũ và mới cạnh nhau, chụp trong game thật. Có hai ba cách thì đưa cả và nói nên chọn cách nào. Thứ chuyển động thì đưa đoạn phim ngắn hoặc vài ảnh liền nhau.
4. Người thiết kế duyệt thì mới làm cho xong. Chê thì sửa bản nháp rồi đưa xem lại.

Trong lúc đợi thì làm việc khác không đụng tới hình. Sửa lỗi mà hình trở lại đúng như bản đã duyệt thì không phải hỏi.

## Mỗi thứ một nhà

| Cần tìm hoặc sửa | Nhà của nó |
|---|---|
| **Đang ở mốc nào, mốc kế là gì, nhánh phụ nào đang mở. Đọc đầu tiên** | `docs/lo-trinh.md` |
| **Việc đang dở tới đâu, vì sao chọn vậy, chỗ dễ vấp. Đọc thứ hai** | `docs/ban-giao.md` |
| Luật chơi và con số | `docs/features/<tên>/design.md`, bản chép cho máy đọc ở `game/data/*.json` |
| Game là gì, bản đầu gồm gì, trạng thái từng tính năng, quyết định đã chốt | `docs/GDD.md` |
| Thứ để dành cho chương sau | `docs/kho.md` |
| Việc phải làm, thứ tự, tiến độ | `backlog/`, chỉ sửa bằng lệnh `backlog` |
| **Hình, shader, hiệu ứng, sinh vật, map, âm thanh có sẵn của người khác.** Mở trước khi tự làm từ đầu, hoặc khi người thiết kế nói "mở kho tài nguyên" | `docs/tai-nguyen.md` |
| Tên dùng trong code | `docs/tu-dien.md` |
| Skill nào đang có, lấy từ đâu | `docs/skill.md` |
| Cách tìm và chặn lỗi, sáu cửa kiểm | `docs/kiem-thu.md` |
| Lỗi đã gặp, gốc ở đâu, giờ bắt ở đâu | `docs/so-loi.md` |
| Code | `game/` |
| File hình và âm thanh gốc | `art/` |

Không chép một luật sang chỗ thứ ba. Cần nhắc tới thì đặt link. Backlog.md cũng có mục Docs và Decisions, nhưng dự án này không dùng: hai thứ đó đã có nhà trong `docs/`.

## Cách làm một việc

1. Mỗi phiên một việc. Bắt đầu bằng skill `lam-tiep`, khép bằng `ket-phien`.
2. Đọc `design.md` của tính năng trước khi viết code. Thiếu số hay thiếu luật thì đề xuất rồi đợi duyệt theo Bậc 1, không tự điền.
   Việc có phần nhìn hay nghe thì mở thêm `docs/tai-nguyen.md`, nói cho người thiết kế biết kho có món nào hợp, rồi mới làm.
   Cần bất cứ thứ gì thì tìm nguồn mở trước, trong kho rồi trên mạng. Không có món hợp mới tự làm (người thiết kế dặn 2026-12-24). Lấy món nào thì xem giấy phép và ghi vào bảng Đã lấy ra dùng.
3. Đổi luật, đổi số, đổi tên thì đi theo skill `doi-luat`, vẫn đủ hai lần duyệt.
4. Chỉ nói "xong" khi đã chạy thật, đã xem ảnh chụp nếu có phần nhìn thấy được, và `python tools/kiem_tra.py` báo 0 hỏng.
   Trước khi giao bản cho người thiết kế thì chạy thêm `python tools/kiem_sau.py`, cũng phải 0 hỏng.
   Gặp lỗi thì đi đủ sáu bước ở `docs/kiem-thu.md`. Màn mới thì viết mục Tình huống xấu trước khi viết code.
5. Ý mới nảy ra giữa chừng, hoặc người thiết kế nói "ghi vào nháp", thì `backlog draft create`, rồi quay lại việc đang làm. Chốt làm thì mở nhánh phụ theo `docs/lo-trinh.md`.
6. Xong một mốc là commit và gắn tag ngay, theo mục Mỗi khi xong một mốc của `docs/lo-trinh.md`.

## Giữ cho game không to hơn sức

- Lõi chưa vui thì không viết thêm luật chơi nào.
- Bản nào cũng phải mở lên là chơi được từ đầu tới cuối. Đang làm dở thì bản cũ vẫn phải chạy.
- Thêm một thứ vào bản đầu thì cất một thứ khác vào kho, và hỏi người thiết kế trước.
- Phần nhìn thấy được phải qua skill `soi-game` trước khi nói là xong.

## Hỏi trước khi

- Làm trái một dòng trong bảng Quyết định của `docs/GDD.md`.
- Thêm skill, addon, thư viện hay công cụ mới.
- Xóa thứ không phải mình vừa tạo trong phiên này.
- Đưa code hay hình lên mạng.

## Code

- `game/systems/` là luật chơi thuần, không gọi Node, không biết màn hình. Nhờ vậy máy tự chơi được hàng nghìn ván.
- `game/state/` là trạng thái một ván, cũng là thứ sẽ được lưu.
- `game/ui/` chỉ hiện trạng thái và gửi lệnh, không tự tính luật.
- Số của luật chơi đọc qua `DataFiles.read()`, không viết thẳng vào code.
- Chữ hiện trên màn hình nằm ở `game/data/text_vi.json`, đọc qua `Words.of()`. Thêm tiếng Anh thì thêm một file cùng khóa.
- Xem trước mùa sau phải gọi cùng một hàm với chơi thật, trên bản chép của trạng thái.
- Ngẫu nhiên luôn lấy từ một `RandomNumberGenerator` có seed nằm trong trạng thái ván, để cùng seed thì ra cùng kết quả.
- Khai báo kiểu cho mọi biến và hàm. Tên trong code là tiếng Anh theo `docs/tu-dien.md`, chữ hiện ra là tiếng Việt.
- Bộ vẽ là Compatibility, vì sau này có bản chạy trên web.

<!-- BACKLOG.MD GUIDELINES START -->
<!-- backlog.md-instructions-version: 2.0.0 -->
## Backlog.md

This project uses Backlog.md for tasks (plans, acceptance criteria, Q&A), drafts, milestones, docs and project decisions.

- `backlog agent-instructions` — Start here for Backlog work.
- `backlog <command> --help` — Commands and options (record changes via CLI only).
<!-- BACKLOG.MD GUIDELINES END -->
