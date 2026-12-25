---
id: TASK-75
title: 'Bản 5.2, buổi tập ngắn và trận: nút có tên nhóm, thua thì nuôi lại'
status: Done
assignee: []
created_date: '2026-12-25T10:56:25Z'
updated_date: '2026-12-25T17:46:12Z'
field_updated_at:
  status: '2026-12-25T17:46:12.147Z'
  content: '2026-12-25T17:46:12.148Z'
labels: []
milestone: m-13
dependencies:
  - TASK-73
  - TASK-74
priority: high
ordinal: 29000
workflow_history:
  - at: '2026-12-25T10:56:25Z'
    status: To Do
  - at: '2026-12-25T17:46:11Z'
    from: To Do
    status: In Progress
  - at: '2026-12-25T17:46:12Z'
    from: In Progress
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Xong chuyến nào thì tập đúng đòn đó. Trong trận, bấm nút nào thì nhóm đó xông lên trước.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Ba buổi tập ngắn chạy đúng kịch bản, bỏ qua được, tập lại được từ bảng Đội
- [x] #2 Nút lệnh ghi tên nhóm sẽ làm, nhóm hết con thì nút tắt và nói vì sao
- [x] #3 Thua thì về bảng Đội thấy nhóm nào thiếu, nuôi lại từng nhóm rồi đánh tiếp
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
battle_screen.gd, battle_panel.gd, battle_coach.gd. Phép thử: film_battle lesson=..., newcomer sure=0.1 thua rồi nuôi lại.
<!-- SECTION:NOTES:END -->
