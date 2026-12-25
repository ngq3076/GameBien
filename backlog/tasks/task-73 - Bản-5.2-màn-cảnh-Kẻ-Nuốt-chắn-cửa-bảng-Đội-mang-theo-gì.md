---
id: TASK-73
title: 'Bản 5.2, màn: cảnh Kẻ Nuốt chắn cửa, bảng Đội, mang theo gì'
status: Done
assignee: []
created_date: '2026-12-25T10:56:24Z'
updated_date: '2026-12-25T17:46:11Z'
field_updated_at:
  status: '2026-12-25T17:46:11.226Z'
  content: '2026-12-25T17:46:11.226Z'
labels: []
milestone: m-13
dependencies:
  - TASK-71
priority: high
ordinal: 27000
workflow_history:
  - at: '2026-12-25T10:56:24Z'
    status: To Do
  - at: '2026-12-25T17:46:10Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:11Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Khóa trước chìa sau. Hình phác ở docs/features/nuoi-dan/man-hinh.md.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Cuối chặng một thấy Kẻ Nuốt nằm chắn Cửa Vực, đọc ba câu rồi tới bảng Đội
- [x] #2 Bảng Đội có ba cột, bốn kiểu chỗ, và đúng một nút chính trong mọi trường hợp
- [x] #3 Mang theo gì hiện đúng một lần, đã chia sẵn, bấm một cái là đi được
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Cảnh ở first_minutes.gd và stage.gd, bảng Đội ở roster_screen.gd, mang theo gì ở points_screen.gd. Người gác canh một nút chính.
<!-- SECTION:NOTES:END -->
