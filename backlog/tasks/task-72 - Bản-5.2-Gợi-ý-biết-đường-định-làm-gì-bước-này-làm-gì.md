---
id: TASK-72
title: 'Bản 5.2, Gợi ý biết đường: định làm gì, bước này làm gì'
status: Done
assignee: []
created_date: '2026-12-25T10:56:24Z'
updated_date: '2026-12-25T17:46:10Z'
field_updated_at:
  status: '2026-12-25T17:46:10.722Z'
  content: '2026-12-25T17:46:10.722Z'
labels: []
milestone: m-13
dependencies:
  - TASK-70
priority: high
ordinal: 26000
workflow_history:
  - at: '2026-12-25T10:56:24Z'
    status: To Do
  - at: '2026-12-25T17:46:10Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:10Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Máy tìm đường cho một nhóm trong chuyến. Bản 5.1 tính cho ba nhóm cùng lúc.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Cứ làm theo Gợi ý thì xong cả năm ngả và cả chuyến nuôi lại, không lần nào bị cắn
- [x] #2 Vừa có chiêu mới thì gợi ý mời dùng chiêu đó
- [x] #3 Không lần nào nghĩ lâu quá một khung hình
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Phép thử: test_tip đi hết năm ngả và chuyến nuôi lại, theo từng hình chỉ tính 3 tới 10 phần nghìn giây.
<!-- SECTION:NOTES:END -->
