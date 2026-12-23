---
id: TASK-40
title: Kẻ săn đi theo vết, và việc nhỏ mỗi mùa
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
labels:
  - luật
milestone: m-3
dependencies:
  - TASK-15
documentation:
  - docs/features/vet-nuoc/design.md
  - docs/features/quai-va-doi-thu/design.md
  - docs/features/thoi-gian/design.md
ordinal: 15500
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Tới đây vết mới có ý nghĩa: săn sai chỗ thì kẻ săn tìm về tổ. Loài hoang chưa có số con thật, nên mỗi kẻ săn cứ ba mùa đói một mùa.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Kẻ săn đói tìm vết nó theo trong tầm, chọn chỗ đậm nhất, đi tối đa 2 ô, gặp đàn thì đánh, ăn no thì nghỉ 3 mùa
- [ ] #2 Mỗi mùa có một việc nhỏ miễn phí: dắt, đánh dấu, dọa, gõ hoặc đổ sang nhà khác. Làm thêm thì tốn điểm lệnh
- [ ] #3 Ô có Sợ từ 3 thì quân chỉ vào khi có thủ lĩnh, từ 5 thì không ai vào
- [ ] #4 Test: trên 1.000 map ngẫu nhiên, săn ở thượng nguồn sát tổ bị kẻ săn vào tổ nhiều gấp ít nhất 5 lần săn ở hạ nguồn
<!-- AC:END -->
