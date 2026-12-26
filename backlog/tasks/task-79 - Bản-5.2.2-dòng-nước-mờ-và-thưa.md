---
id: TASK-79
title: Bản 5.2.2, dòng nước mờ và thưa
status: Done
assignee: []
created_date: '2026-12-26T02:58:29Z'
updated_date: '2026-12-26T03:08:19Z'
field_updated_at:
  content: '2026-12-26T03:08:19.022Z'
  status: '2026-12-26T03:08:19.150Z'
labels: []
milestone: m-13
dependencies: []
ordinal: 33000
workflow_history:
  - at: '2026-12-26T02:58:29Z'
    status: In Progress
  - at: '2026-12-26T03:08:19Z'
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-26T03:08:19Z'
    from: In Progress
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế chê vệt 5.2.1 quá sáng, dày, đều, như con vật bơi. Chỉ cần vài đường mỏng mờ hiện rồi tan.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Mỗi ô mỗi lúc nhiều nhất một đường, các ô lệch nhịp, có phép thử
- [x] #2 Rê vào ô nào thì đường ở đó hiện ngay
- [x] #3 kiem_tra.py và kiem_sau.py đều 0 hỏng, file dưới 25 MB
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Mỗi ô bảy đường dựng sẵn, mỗi lúc hiện một. kiem_tra 72.350 phép thử, kiem_sau 471 lần bấm dồn và 48 ván bấm bừa, soi_hinh đạt cả bốn thứ. File chơi 24.233.553 byte.
<!-- SECTION:NOTES:END -->
