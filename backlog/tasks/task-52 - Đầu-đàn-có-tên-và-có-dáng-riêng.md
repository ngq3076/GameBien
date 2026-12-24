---
id: TASK-52
title: Đầu đàn có tên và có dáng riêng
status: Done
assignee: []
created_date: '2026-12-24T03:28:10Z'
updated_date: '2026-12-24T14:07:08Z'
field_updated_at:
  status: '2026-12-24T14:07:08.609Z'
  content: '2026-12-24T14:07:08.609Z'
labels:
  - luật
  - hình
milestone: m-11
dependencies:
  - TASK-51
documentation:
  - docs/features/thu-linh/design.md
  - docs/features/vong-co-ten/design.md
ordinal: 6000
workflow_history:
  - at: '2026-12-24T03:28:10Z'
    status: To Do
  - at: '2026-12-24T14:07:08Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người chơi phải tiếc một con cụ thể, không phải tiếc một con số.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Mỗi nhóm có một đầu đàn với tên, dáng và nhân riêng. Tô đen cả ba vẫn nhận ra con nào là con nào
- [x] #2 Đầu đàn chết thì nhóm mất chiêu, 3 mùa sau con kế thừa lên thay với tên mới
- [x] #3 Tên lấy từ file dữ liệu, không lặp trong một vòng
- [x] #4 Tên và cái chết của đầu đàn được ghi lại, để sau này biển nhớ
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Mất chiêu: nhóm không có đầu đàn thì leader rỗng, mốc 2.3 nối chiêu vào đó.
<!-- SECTION:NOTES:END -->
