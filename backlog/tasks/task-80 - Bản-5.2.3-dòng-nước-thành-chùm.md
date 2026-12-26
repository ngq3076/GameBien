---
id: TASK-80
title: Bản 5.2.3, dòng nước thành chùm
status: Done
assignee: []
created_date: '2026-12-26T03:25:20Z'
updated_date: '2026-12-26T03:34:16Z'
field_updated_at:
  content: '2026-12-26T03:34:16.700Z'
  status: '2026-12-26T03:34:16.832Z'
labels: []
milestone: m-13
dependencies: []
ordinal: 34000
workflow_history:
  - at: '2026-12-26T03:25:21Z'
    status: In Progress
  - at: '2026-12-26T03:34:16Z'
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-26T03:34:16Z'
    from: In Progress
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế: một đường thì không giống nước, cần thành cụm. Đã duyệt kiểu B2 qua phim thử.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Trong game giống phim đã duyệt
- [x] #2 Mỗi chùm ít nhất năm sợi, không gãy, không lấn khỏi ô nước đứng, có phép thử
- [x] #3 kiem_tra.py và kiem_sau.py đều 0 hỏng, file dưới 25 MB
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Bảy đường mỗi ô, mỗi đường sáu sợi. kiem_tra 134.865 phép thử, kiem_sau 471 lần bấm dồn và 48 ván bấm bừa, soi_hinh đạt. File chơi 24.239.627 byte.
<!-- SECTION:NOTES:END -->
