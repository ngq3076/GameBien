---
id: TASK-54
title: Ba thế cờ giải được theo hai đường
status: Done
assignee: []
created_date: '2026-12-24T03:28:11Z'
updated_date: '2026-12-24T14:24:33Z'
field_updated_at:
  status: '2026-12-24T14:24:33.271Z'
  content: '2026-12-24T14:24:33.271Z'
labels:
  - luật
milestone: m-11
dependencies:
  - TASK-53
documentation:
  - docs/features/cau-do/design.md
  - docs/features/ban-do/design.md
ordinal: 8000
workflow_history:
  - at: '2026-12-24T03:28:11Z'
    status: To Do
  - at: '2026-12-24T14:24:33Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Ba thế mới trên chính Vùng 1, chưa vẽ thêm vùng nào.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Máy giải được cả ba thế bằng từng phái, và không thế nào giải được khi không dùng chiêu
- [x] #2 Đường giải của hai phái khác nhau ít nhất một nửa số nước
- [x] #3 Mỗi thế chỉ dạy một điều mới
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Ba thế ở puzzle_1..3.json. Máy vét hết nước đi trong test_puzzles.gd. Điều mới của từng thế ghi ở cau-do/design.md.
<!-- SECTION:NOTES:END -->
