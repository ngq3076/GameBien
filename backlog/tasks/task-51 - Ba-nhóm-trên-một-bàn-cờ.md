---
id: TASK-51
title: Ba nhóm trên một bàn cờ
status: Done
assignee: []
created_date: '2026-12-24T03:28:10Z'
updated_date: '2026-12-24T13:51:09Z'
field_updated_at:
  status: '2026-12-24T13:51:09.473Z'
  content: '2026-12-24T13:51:09.473Z'
labels:
  - luật
  - giao diện
milestone: m-11
dependencies:
  - TASK-50
documentation:
  - docs/features/thoi-gian/design.md
  - docs/features/nam-phut-dau/design.md
ordinal: 5000
workflow_history:
  - at: '2026-12-24T03:28:10Z'
    status: To Do
  - at: '2026-12-24T13:51:09Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Mỗi mùa mỗi nhóm đi một nước, rồi biển đi một nước. Khó nhất là phần xem trước: phải tính cả ba nước cùng lúc mà nhìn vẫn không rối.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Chọn nhóm bằng chuột hoặc phím 1, 2, 3. Nhóm chưa đi thì sáng, đi rồi thì dịu
- [x] #2 Rê chuột vào một ô thì thấy kết quả của cả ba nước đã đặt. Test: 200 ván ngẫu nhiên, xem trước khớp hoàn toàn với chơi thật
- [x] #3 Đặt nước rồi vẫn đổi được cho tới khi bấm Qua mùa
- [x] #4 Máy tự giải được bài Khe Thứ Hai bằng ba nhóm, và giải nhanh hơn một nhóm
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Lời giải mẫu 14 mùa, không bị cắn. Nhóm ở Vũng Ấm đi một mình mất 16 mùa.
<!-- SECTION:NOTES:END -->
