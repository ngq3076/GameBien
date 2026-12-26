---
id: TASK-78
title: Bản 5.2.1, vẽ hướng nước chảy lên biển
status: Done
assignee: []
created_date: '2026-12-26T01:23:26Z'
updated_date: '2026-12-26T01:45:54Z'
field_updated_at:
  content: '2026-12-26T01:45:54.754Z'
  status: '2026-12-26T01:45:54.859Z'
labels: []
milestone: m-13
dependencies: []
ordinal: 32000
workflow_history:
  - at: '2026-12-26T01:23:26Z'
    status: In Progress
  - at: '2026-12-26T01:45:54Z'
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-26T01:45:54Z'
    from: In Progress
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế chơi 5.2: không thấy hướng nước nên không tính toán được. Vẽ những vệt mờ luôn hiện, theo đúng hướng nước của luật.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Nhìn biển là biết nước ở mỗi ô chảy sang ô nào, không cần rê chuột
- [x] #2 Vệt khớp luật ở mọi bản đồ, có phép thử
- [x] #3 kiem_tra.py và kiem_sau.py đều 0 hỏng, file dưới 25 MB
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Vệt nước lấy từ flows_to, 128 sợi, dựng 15 phần nghìn giây. kiem_tra 44.402 phép thử, kiem_sau 471 lần bấm dồn và 48 ván bấm bừa. File chơi 24.252.233 byte.
<!-- SECTION:NOTES:END -->
