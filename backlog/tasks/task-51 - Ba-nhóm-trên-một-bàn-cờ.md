---
id: TASK-51
title: Ba nhóm trên một bàn cờ
status: To Do
assignee: []
created_date: '2026-12-24T03:28:10Z'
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
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Mỗi mùa mỗi nhóm đi một nước, rồi biển đi một nước. Khó nhất là phần xem trước: phải tính cả ba nước cùng lúc mà nhìn vẫn không rối.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Chọn nhóm bằng chuột hoặc phím 1, 2, 3. Nhóm chưa đi thì sáng, đi rồi thì dịu
- [ ] #2 Rê chuột vào một ô thì thấy kết quả của cả ba nước đã đặt. Test: 200 ván ngẫu nhiên, xem trước khớp hoàn toàn với chơi thật
- [ ] #3 Đặt nước rồi vẫn đổi được cho tới khi bấm Qua mùa
- [ ] #4 Máy tự giải được bài Khe Thứ Hai bằng ba nhóm, và giải nhanh hơn một nhóm
<!-- AC:END -->
