---
id: TASK-71
title: Bản 5.2, sổ đội và file lưu bản 3
status: Done
assignee: []
created_date: '2026-12-25T10:56:23Z'
updated_date: '2026-12-25T17:46:10Z'
field_updated_at:
  status: '2026-12-25T17:46:10.311Z'
  content: '2026-12-25T17:46:10.311Z'
labels: []
milestone: m-13
dependencies:
  - TASK-70
priority: high
ordinal: 25000
workflow_history:
  - at: '2026-12-25T10:56:24Z'
    status: To Do
  - at: '2026-12-25T17:46:10Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:10Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Sổ đội giữ ba nhóm đã nuôi, Giáp, Lý trí, điểm và những đòn đã tập. File lưu lên VERSION 3.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Mở lại đúng chỗ đang dở: cảnh Kẻ Nuốt, bảng Đội, mang theo gì, giữa chuyến, thẻ ngả, buổi tập, trận
- [x] #2 Ván lưu của bản 5.1 chuyển sang theo đúng bảng Tình huống xấu, có một câu nói vì sao màn hình khác
- [x] #3 Thua trận thì mỗi nhóm còn ít nhất 1 con, giữ phái và đầu đàn, đủ 4 con cả ba thì đánh lại được
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Sổ đội ở state/roster.gd, file lưu VERSION 3. Phép thử: test_roster, test_save, film_save ở sáu chỗ.
<!-- SECTION:NOTES:END -->
