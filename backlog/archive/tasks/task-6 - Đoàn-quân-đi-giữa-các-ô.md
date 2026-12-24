---
id: TASK-6
title: Đoàn quân đi giữa các ô
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T01:29:20Z'
field_updated_at:
  content: '2026-12-24T01:29:20.479Z'
labels:
  - map
milestone: m-1
dependencies:
  - TASK-4
documentation:
  - docs/features/ban-do/design.md
  - docs/features/noi-cu-tru/design.md
  - docs/features/thu-linh/design.md
  - docs/features/thoi-gian/design.md
ordinal: 6000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Tốc là số ô đi được mỗi mùa. Luật đi lại nằm ở docs/features/ban-do/design.md, người thiết kế chưa duyệt nên hỏi trước khi làm.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Chọn đoàn quân thì những ô tới được trong mùa này sáng lên
- [ ] #2 Bấm vào ô đích thì đoàn đi theo đường ngắn nhất
- [ ] #3 Test: Tốc 2, 3 và 5 đi đúng số ô, xuôi dòng chảy thêm 2 ô, mùa Dòng thêm 1 ô
- [ ] #4 Đoàn có nhiều loài thì đi theo con chậm nhất
- [ ] #5 Gặp kẻ khác thì đoàn dừng và hỏi: đánh, đi vòng, hay lùi
<!-- AC:END -->
