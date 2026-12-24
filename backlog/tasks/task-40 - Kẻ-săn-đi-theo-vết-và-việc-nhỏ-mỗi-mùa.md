---
id: TASK-40
title: Kẻ săn đi theo vết, và việc nhỏ mỗi mùa
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T01:29:21Z'
field_updated_at:
  content: '2026-12-24T01:29:21.690Z'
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
- [ ] #1 Kẻ săn đói làm đúng bốn bước trong design.md: tìm vết nó theo, chọn chỗ đậm nhất, đi tối đa 2 ô, gặp đàn thì đánh rồi nghỉ 3 mùa
- [ ] #2 Mỗi mùa có một việc nhỏ miễn phí: gõ, dọa, dắt, đánh dấu hoặc đổ sang nhà khác, mở dần đúng cột Dùng được từ. Làm thêm thì tốn điểm lệnh
- [ ] #3 Ô có Sợ từ 3 thì quân chỉ vào khi có thủ lĩnh, từ 5 thì không ai vào
- [ ] #4 Test: trên 1.000 map ngẫu nhiên, săn ở thượng nguồn sát tổ bị kẻ săn vào tổ nhiều gấp ít nhất 5 lần săn ở hạ nguồn
<!-- AC:END -->
