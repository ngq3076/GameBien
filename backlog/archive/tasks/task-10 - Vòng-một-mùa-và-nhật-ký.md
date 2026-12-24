---
id: TASK-10
title: Vòng một mùa và nhật ký
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
field_updated_at:
  content: '2026-12-23T20:18:23.843Z'
labels:
  - luật
  - giao diện
milestone: m-2
dependencies:
  - TASK-9
documentation:
  - docs/features/thoi-gian/design.md
ordinal: 10000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Đầu mùa xem báo cáo, phân việc, ra lệnh, rồi qua mùa. Mọi thứ về sau cắm vào vòng này.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Bấm Qua mùa thì đi lần lượt Nở, Ấm, Dòng, Lạnh rồi lặp lại
- [ ] #2 Mỗi mùa có 2 điểm lệnh, hết điểm thì nút lệnh mờ đi
- [ ] #3 Nhật ký ghi chuyện vừa xảy ra, xem lại được các mùa trước
- [ ] #4 Test: cùng seed và cùng lệnh thì ra đúng một kết quả
- [ ] #5 Trạng thái đầu mùa chép ra được một bản và nạp lại y nguyên, để sau này xin lùi được
<!-- AC:END -->
