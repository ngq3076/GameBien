---
id: TASK-2
title: Sao lưu lên GitHub
status: Done
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T15:35:22Z'
field_updated_at:
  content: '2026-12-24T15:35:22.783Z'
  status: '2026-12-24T15:35:22.783Z'
labels:
  - khung
milestone: m-11
dependencies:
  - TASK-1
priority: low
ordinal: 2000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
  - at: '2026-12-24T15:35:22Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Không bắt buộc, nhưng cả dự án chỉ nằm trên một laptop. Kho để riêng tư, người thiết kế tự đăng nhập GitHub. Họ muốn bỏ qua thì chuyển việc này vào Nháp: backlog task demote 2.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Kho riêng tư có đúng commit mới nhất
- [x] #2 Clone sang thư mục khác, chạy kiem_tra.py vẫn báo 0 hỏng
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Người thiết kế tự tạo kho và chọn công khai ngày 24/12/2026, không để riêng tư như dự định. Clone về chạy kiem_tra.py 0 hỏng.
<!-- SECTION:NOTES:END -->
