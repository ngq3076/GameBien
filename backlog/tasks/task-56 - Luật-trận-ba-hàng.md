---
id: TASK-56
title: Luật trận ba hàng
status: Done
assignee: []
created_date: '2026-12-24T03:28:12Z'
updated_date: '2026-12-24T16:24:20Z'
field_updated_at:
  status: '2026-12-24T16:24:20.574Z'
  content: '2026-12-24T16:24:20.574Z'
labels:
  - luật
milestone: m-12
dependencies:
  - TASK-55
documentation:
  - docs/features/chien-dau/design.md
ordinal: 10000
workflow_history:
  - at: '2026-12-24T03:28:12Z'
    status: To Do
  - at: '2026-12-24T16:21:25Z'
    from: To Do
    status: In Progress
  - at: '2026-12-24T16:24:20Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Con số đã có trong sổ và đã chạy thử bằng tools/tran_dau.py, việc này là viết lại trong game.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Ba hàng, bốn lệnh, Khí thế chạy đúng design.md, không gọi Node nào
- [x] #2 Test: 1.000 trận trong game lệch tools/tran_dau.py không quá 3 điểm
- [x] #3 Cùng seed và cùng lệnh thì ra cùng kết quả
<!-- AC:END -->
