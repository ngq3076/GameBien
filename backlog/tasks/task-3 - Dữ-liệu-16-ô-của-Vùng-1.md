---
id: TASK-3
title: Dữ liệu 16 ô của Vùng 1
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
field_updated_at:
  content: '2026-12-23T20:18:22.928Z'
labels:
  - map
milestone: m-1
dependencies:
  - TASK-1
documentation:
  - docs/features/ban-do/design.md
  - docs/features/noi-cu-tru/design.md
  - docs/features/vet-nuoc/design.md
ordinal: 3000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Lòng Chảo Ấm có rạn, nước mở, đồng cát và một miệng phun. Mỗi ô là một đa giác trong game/data/zone_1.json, kèm địa hình, ai đang ở và các ô nối được. Bố cục này sẽ là nền cho cảnh Blender ở Chặng 5, nên phác ra cho người thiết kế xem trước khi viết code vẽ.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 zone_1.json có 16 ô, trong đó có Khe Đá, Miệng Phun Cũ, chỗ của Kẻ Nuốt và cửa sang Vùng 2
- [ ] #2 Test: từ ô bắt đầu đi được tới mọi ô, lối đi nào cũng hai chiều
- [ ] #3 Test: không ô nào đè lên ô khác, không có khe hở giữa hai ô kề nhau
- [ ] #4 Người thiết kế đã xem bản phác và đồng ý
- [ ] #5 Mỗi ô có một hướng nước chảy, chỉ sang đúng một ô kề hoặc ra ngoài vùng. Khe Đá có cả ô phía trên dòng lẫn phía dưới dòng
- [ ] #6 Test: đi theo hướng nước từ ô nào cũng ra khỏi vùng, không quẩn vòng
<!-- AC:END -->
