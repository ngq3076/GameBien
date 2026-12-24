---
id: TASK-11
title: Phân việc, thức ăn và khoáng
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T01:29:20Z'
field_updated_at:
  content: '2026-12-24T01:29:20.717Z'
labels:
  - luật
  - giao diện
milestone: m-2
dependencies:
  - TASK-10
  - TASK-38
documentation:
  - docs/features/kiem-an/design.md
  - docs/features/thoi-gian/design.md
  - docs/features/vet-nuoc/design.md
ordinal: 11000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Chặng này chạy bốn việc: kiếm ăn, đào, ấp, gác. Theo quân để Chặng 3. Trữ lượng từng địa hình đã cho máy thử nhưng người thiết kế chưa duyệt, nên hỏi trước khi làm.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Kéo thanh phân việc thì thấy ngay mùa tới dư hay thiếu bao nhiêu thức ăn
- [ ] #2 Test: năng suất mỗi con và mức ăn theo bậc khớp design.md
- [ ] #3 Test: ăn dưới nửa bãi thì mùa sau đầy lại, vét cạn thì 8 mùa mới hồi
- [ ] #4 Test: kho giữ tối đa 5 Dưỡng mỗi chỗ ở, thiếu ăn thì chết không quá 12% đàn một mùa
- [ ] #5 Đàn ở yên để vết Mùi, đào thì để vết Tiếng, đúng mức trong design.md của Vết
- [ ] #6 Test: trữ lượng từng địa hình khớp design.md. Con kiếm ăn làm ở ô có tổ và ô kề, máy tự chia theo sức của bãi
<!-- AC:END -->
