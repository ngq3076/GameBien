---
id: TASK-66
title: 'Tối ưu: chạy mượt trên máy yếu, file nhẹ'
status: Done
assignee: []
created_date: '2026-12-24T20:56:08Z'
updated_date: '2026-12-24T20:56:23Z'
field_updated_at:
  status: '2026-12-24T20:56:23.800Z'
  content: '2026-12-24T20:56:23.800Z'
labels:
  - hình
milestone: m-13
dependencies: []
ordinal: 20000
workflow_history:
  - at: '2026-12-24T20:56:09Z'
    status: To Do
  - at: '2026-12-24T20:56:23Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3, 4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế muốn game nhẹ và mượt trước khi mời người lạ chơi thử. Luật chơi và hình không đổi.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Mỗi khung hình tốn ít hơn bản 4.4 ở cả lượt nuôi đàn lẫn trận đánh
- [x] #2 Máy yếu thì game tự hạ độ nét của biển, chữ vẫn sắc, người chơi chỉnh tay được
- [x] #3 Hình so với bản 4.4 mắt thường không thấy khác
- [x] #4 File chơi nhỏ hơn bản 4.4.1
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Đo trên máy mây không có card đồ họa, 1280 x 720: lượt nuôi đàn từ 104-126 còn 65-80 mili giây mỗi hình. Buổi tập trong Chromium từ 2,5 lên 3,5 hình mỗi giây ở độ nét cao, 5,2 khi tự hạ. Lượt vẽ mỗi hình 316 còn 191. File 23,8 còn 22,5 MB. Chưa đo trên laptop thật, cần người chơi bấm F3.
<!-- SECTION:NOTES:END -->
