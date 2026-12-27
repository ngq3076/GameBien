---
name: ket-phien
description: Khép một việc hoặc một phiên làm game cho gọn, để phiên sau mở ra là biết đang ở đâu. Dùng khi một việc vừa xong, hoặc khi người dùng nói "kết phiên", "nghỉ thôi", "lưu lại đi".
---

# Kết phiên

## 1. Kiểm lần cuối

`python tools/kiem_tra.py`. Còn hỏng thì sửa. Sửa không kịp thì ghi rõ ở bước 2, không coi là xong.

## 2. Cập nhật bảng việc

- Đủ mọi tiêu chí: `backlog task edit <số> -s Done --final-summary "Ra được gì, nằm ở file nào"`.
- Còn dở: giữ In Progress, thêm `--append-notes "Đã tới đâu, bước kế là gì, vướng gì"`.
- Cần người thiết kế quyết: `backlog task ask <số> "Câu hỏi kèm phương án đề xuất"`.
- Việc vừa làm khiến việc sau không còn đúng thì sửa việc sau luôn.

## 3. Cập nhật sổ thiết kế

Trạng thái tính năng nằm ở hai chỗ và phải khớp: `design.md` và `docs/GDD.md`. Ghi `in progress` khi bắt đầu có code, `implemented` khi mọi việc của tính năng đó đã xong.

## 4. Đóng gói và commit

Có đổi gì người chơi thấy được thì chạy `python tools/dong_goi.py`, mở file vừa ra chơi thử một phút. Hỏng thì chưa commit.

Một việc một commit, ví dụ `git commit -m "Việc 51: ba nhóm trên một bàn cờ"`. Nếu người thiết kế đã nối GitHub ở việc 2 thì push để sao lưu.

## 5. Viết lộ trình và bàn giao

Xong một mốc thì đổi dấu mốc đó trong `docs/lo-trinh.md`, dời ▶, và gắn tag.

Cập nhật `docs/ban-giao.md`: đang ở đâu, còn lại gì theo thứ tự, vừa chọn gì thay vì gì và vì sao, chỗ nào dễ vấp. Phần đầu trang (từ đầu tới hết mục Đang dừng) thì viết lại cho đúng hiện tại và giữ ngắn. Phần kể từng bản bên dưới là sổ lý do, giữ nguyên, chỉ thêm mục mới lên trên.

## 6. Nói lại

Không quá 5 dòng: ra được gì, thử bằng cách nào, việc kế là gì, câu nào đang chờ trả lời.
