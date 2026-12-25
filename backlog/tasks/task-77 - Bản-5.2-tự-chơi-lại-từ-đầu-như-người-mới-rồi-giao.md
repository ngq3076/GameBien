---
id: TASK-77
title: Bản 5.2, tự chơi lại từ đầu như người mới rồi giao
status: Done
assignee: []
created_date: '2026-12-25T10:56:26Z'
updated_date: '2026-12-25T17:55:57Z'
field_updated_at:
  status: '2026-12-25T17:55:57.601Z'
  content: '2026-12-25T17:55:57.482Z'
labels: []
milestone: m-13
dependencies:
  - TASK-76
priority: high
ordinal: 31000
workflow_history:
  - at: '2026-12-25T10:56:26Z'
    status: To Do
  - at: '2026-12-25T17:46:12Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:55:57Z'
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-25T17:55:57Z'
    from: In Progress
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Chơi bằng chuột từ màn đầu tới lúc hạ Kẻ Nuốt, ghi mọi chỗ phải đoán rồi sửa.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Chơi trọn một lượt chỉ bằng chuột, không có chỗ nào phải đoán
- [x] #2 kiem_tra.py và kiem_sau.py đều 0 hỏng
- [x] #3 File chơi dưới 25 MB, đã chép vào máy người thiết kế
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Máy chơi như người mới bằng chuột, ba lượt suôn sẻ và ba lượt vụng về, không chỗ nào phải đoán, 13 tới 21 phút. kiem_tra 42.383 phép thử và kiem_sau 471 lần bấm dồn, 48 ván bấm bừa, 3 màn trên trình duyệt, đều 0 hỏng. File chơi 24.194.186 byte.
<!-- SECTION:NOTES:END -->
