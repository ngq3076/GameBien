---
id: TASK-76
title: >-
  Bản 5.2, chữ: mỗi lúc một giọng, màn đầu, Hướng dẫn chơi, sáu chỗ rõ ở chặng
  một
status: Done
assignee: []
created_date: '2026-12-25T10:56:25Z'
updated_date: '2026-12-25T17:46:12Z'
field_updated_at:
  status: '2026-12-25T17:46:12.512Z'
  content: '2026-12-25T17:46:12.512Z'
labels: []
milestone: m-13
dependencies:
  - TASK-74
  - TASK-75
priority: high
ordinal: 30000
workflow_history:
  - at: '2026-12-25T10:56:26Z'
    status: To Do
  - at: '2026-12-25T17:46:12Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:12Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Câu mẫu ở docs/features/nuoi-dan/man-hinh.md.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Không lúc nào có hai giọng cùng nói
- [x] #2 Mục tiêu ở mép trên lúc nào cũng có lý do đi kèm
- [x] #3 Màn đầu có biển sống phía sau, nói trọn mục tiêu, nút chơi tiếp nói đang ở đâu
- [x] #4 Hướng dẫn chơi đúng với luồng mới
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
voices.gd giữ một giọng, người gác canh mục tiêu có lý do. Hướng dẫn chơi viết lại bảy trang, thay sáu hình.
<!-- SECTION:NOTES:END -->
