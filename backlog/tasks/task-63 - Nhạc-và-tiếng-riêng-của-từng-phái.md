---
id: TASK-63
title: Nhạc và tiếng riêng của từng phái
status: Done
assignee: []
created_date: '2026-12-24T03:28:15Z'
updated_date: '2026-12-24T19:09:24Z'
field_updated_at:
  status: '2026-12-24T19:09:24.287Z'
  content: '2026-12-24T19:09:24.287Z'
labels:
  - tiếng
milestone: m-13
dependencies:
  - TASK-61
documentation:
  - docs/features/nam-phut-dau/design.md
  - docs/features/phai-he/design.md
ordinal: 17000
workflow_history:
  - at: '2026-12-24T03:28:15Z'
    status: To Do
  - at: '2026-12-24T19:09:24Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Nhắm mắt vẫn biết phái nào vừa ra chiêu.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Mỗi phái một nhạc cụ, vào ra theo nhóm đang chọn
- [x] #2 Lúc có bầy săn kề bên thì nhạc đổi trước khi người chơi kịp nhìn thấy
- [x] #3 Chơi 15 phút không thấy tiếng nào lặp tới mức khó chịu
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Ba phái ba nhạc cụ thu thật (CC0). Nhạc đổi theo nhóm đang chọn và báo nguy ngay khi luật tính xong mùa. Tiêu chí 3 kiểm bằng máy 15 phút mỗi phái, tai người chưa nghe.
<!-- SECTION:NOTES:END -->
