---
id: TASK-15
title: Đi săn và ba màu sức mạnh
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T01:29:20Z'
field_updated_at:
  content: '2026-12-24T01:29:20.978Z'
labels:
  - luật
milestone: m-3
dependencies:
  - TASK-14
  - TASK-38
documentation:
  - docs/features/kiem-an/design.md
  - docs/features/thu-linh/design.md
  - docs/features/vet-nuoc/design.md
ordinal: 15000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Gene chỉ có từ săn và đánh, nên không đi săn thì không tiến hóa được.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Mọi sinh vật trên map hiện màu: xanh từ 1,5 lần, vàng từ 0,9 tới 1,5, đỏ dưới 0,9
- [ ] #2 Săn thường tự giải, mỗi con mang về 0,35 Dưỡng và 0,2 Gene cộng 0,17 cho mỗi bậc
- [ ] #3 Test: Sức tính đúng công thức trong design.md, kẻ đi một mình nhân thêm 1,6
- [ ] #4 Mỗi lần săn để lại 1 vết Máu ở ô đó, trước khi săn thấy được máu sẽ trôi về đâu
- [ ] #5 Ô có xác sinh ra, thối và hết đúng luật Xác trong design.md
<!-- AC:END -->
