---
name: doi-luat
description: Đổi một luật chơi, một con số, một cơ chế hoặc một cái tên mà không bỏ sót chỗ nào. Dùng khi người dùng muốn sửa luật, cân bằng lại, thêm hoặc bỏ cơ chế, đổi tên loài, vùng hay khái niệm, hoặc trả lời một mục đang chờ duyệt.
---

# Đổi luật

Mỗi con số có một nhà là `design.md`. Đổi ở nhà trước, rồi lần theo những chỗ dùng nó.

## 1. Tìm nhà và những chỗ dùng

```bash
grep -rn "tên luật hoặc con số" docs game backlog/tasks tools
```

Nhà là đoạn mô tả luật đó trong `docs/features/<tên>/design.md`. Chỗ dùng gồm file dữ liệu chép từ đó, code, test, tính năng khác có nhắc tới, và việc chưa làm trên bảng.

## 2. Nêu, rồi đợi duyệt

Không quá 5 dòng: đổi gì thành gì, kéo theo những gì, có chỗ nào hại cho game không, trái với dòng nào trong bảng Quyết định, nằm ở bậc nào của mục Thứ tự ưu tiên trong `CLAUDE.md`. Kèm con số thật hay câu chữ thật, để duyệt một lần là đủ. Chưa được duyệt thì chưa sửa gì, kể cả sổ thiết kế.

## 3. Sửa theo thứ tự

1. Được duyệt: sửa `design.md` đúng đoạn đó, thêm một dòng vào History.
2. Sửa `game/data/*.json`, rồi code và test, làm thẳng tới lúc giao. Test đổi vì luật đổi, không phải để cho qua. Chỉ hỏi lại khi phải làm khác hẳn điều đã duyệt.
3. Đổi tên thì sửa cột trái của `docs/tu-dien.md` và chữ hiện trên màn hình. Tên trong code giữ nguyên.
4. Chưa sửa code ngay được thì đổi trạng thái tính năng thành `changed — code pending` ở cả `design.md` và `GDD.md`, rồi tạo việc.

## 4. Ghi quyết định

- Thêm một dòng vào bảng Quyết định trong `docs/GDD.md` khi thay đổi đụng từ hai tính năng trở lên, hoặc khi đã cân nhắc cách khác rồi bỏ. Chỉnh một con số nhỏ thì chỉ cần History.
- Luật mới áp cho nhiều việc về sau thì thêm vào đúng một bậc trong bảng Thứ tự ưu tiên của `CLAUDE.md`.
- Mục vừa được chốt thì xóa khỏi phần Chờ duyệt.
- Việc trên bảng bị ảnh hưởng thì sửa mô tả hoặc tiêu chí ngay.

## 5. Kiểm

`python tools/kiem_tra.py` báo 0 hỏng. Tìm lại số cũ một lần nữa để chắc không sót.
