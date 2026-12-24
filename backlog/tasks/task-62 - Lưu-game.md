---
id: TASK-62
title: Lưu game
status: Done
assignee: []
created_date: '2026-12-24T03:28:15Z'
updated_date: '2026-12-24T17:09:46Z'
field_updated_at:
  status: '2026-12-24T17:09:46.046Z'
  content: '2026-12-24T17:09:46.046Z'
labels:
  - luật
milestone: m-13
dependencies:
  - TASK-61
documentation:
  - docs/features/thoi-gian/design.md
ordinal: 16000
workflow_history:
  - at: '2026-12-24T03:28:15Z'
    status: To Do
  - at: '2026-12-24T17:09:46Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Trạng thái ván đã nằm gọn trong game/state nên việc này nhỏ, miễn là không để muộn hơn.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Tắt giữa chừng mở lại đúng chỗ, đúng seed
- [x] #2 File lưu hỏng thì mở được bản lưu trước đó
- [x] #3 Bản mới đọc được file lưu của bản cũ, hoặc báo rõ là không đọc được
<!-- AC:END -->
