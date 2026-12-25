---
id: TASK-70
title: 'Bản 5.2, luật: ba chuyến nuôi, lột xác, mất nhóm mất lệnh, kịch bản tập ngắn'
status: Done
assignee: []
created_date: '2026-12-25T10:56:23Z'
updated_date: '2026-12-25T17:46:09Z'
field_updated_at:
  status: '2026-12-25T17:46:09.862Z'
  content: '2026-12-25T17:46:09.862Z'
labels: []
milestone: m-13
dependencies: []
priority: high
ordinal: 24000
workflow_history:
  - at: '2026-12-25T10:56:23Z'
    status: To Do
  - at: '2026-12-25T17:46:09Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:09Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3, 4, 5]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Luật và số đã nháp ở nhánh phu/ba-chuyen-nuoi. Việc này nối nốt những chỗ còn hở và viết phép thử cho từng dòng luật ở docs/features/nuoi-dan/design.md.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Thế cờ đứng đúng chỗ như file puzzle ghi, đáp án cũ vẫn đúng
- [x] #2 Vào tổ mà nhóm đang không có đầu đàn thì chuyến chưa xong
- [x] #3 Bầy Mút không bao giờ vào tổ, kể cả khi có máu trong tổ
- [x] #4 Mất nhóm nào trong trận thì lệnh của nhóm đó không gọi được, đồng hồ vẫn chạy
- [x] #5 Buổi tập ngắn ra đúng kịch bản đòn của từng chuyến, trả lời sai thì làm lại đòn đó
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Luật ở systems/trips.gd, kins.gd, boss_battle.gd. Phép thử: test_trip, test_puzzles, test_boss.
<!-- SECTION:NOTES:END -->
