---
id: TASK-74
title: >-
  Bản 5.2, màn chuyến nuôi: bấm là đi, bốn việc, hai thẻ ngả, thẻ mừng, khung
  đứng yên
status: Done
assignee: []
created_date: '2026-12-25T10:56:24Z'
updated_date: '2026-12-25T17:46:11Z'
field_updated_at:
  status: '2026-12-25T17:46:11.742Z'
  content: '2026-12-25T17:46:11.742Z'
labels: []
milestone: m-13
dependencies:
  - TASK-71
  - TASK-72
priority: high
ordinal: 28000
workflow_history:
  - at: '2026-12-25T10:56:25Z'
    status: To Do
  - at: '2026-12-25T17:46:11Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:11Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Thay màn ba nhóm của 5.1. Cách bấm giống hệt chặng một.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Bấm một chỗ là bơi và qua mùa, phím cách là ở lại, rê chuột là xem trước
- [x] #2 Góc trái có đầu đàn, bốn chấm con và bốn việc, tự đánh dấu
- [x] #3 Mọc thân và lên phái có thẻ mừng, hai thẻ ngả đổi được tới lúc lên phái
- [x] #4 Khung nhìn không tự đi trong chuyến, F về khung của chuyến
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
trip_screen.gd, trip_panel.gd, fork_cards.gd, cheer_card.gd. Phép thử: film_trip, steer, test_trip_panel.
<!-- SECTION:NOTES:END -->
