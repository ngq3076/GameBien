---
id: TASK-18
title: Tiến hóa bậc 1, bậc 2 và chín phái
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
field_updated_at:
  content: '2026-12-23T20:18:25.654Z'
labels:
  - luật
  - giao diện
milestone: m-3
dependencies:
  - TASK-13
  - TASK-15
  - TASK-16
  - TASK-39
documentation:
  - docs/features/tien-hoa/design.md
  - docs/features/phai-he/design.md
  - docs/features/nhiem-vu/design.md
ordinal: 18000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Tiến hóa tính theo nhóm con. Bậc 2 là lúc thành phái, và phái là lõi của game, nên người chơi phải đọc được ngay mỗi phái mạnh lúc nào, yếu lúc nào.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Chọn loài, chọn nhánh, kéo số con thì giá hiện ngay
- [ ] #2 Con hóa kén nghỉ đúng 1 mùa, ra kén thì trẻ lại một nửa số tuổi
- [ ] #3 Test: bậc nào đã có 20 con lên tới thì về sau rẻ hơn 30%
- [ ] #4 Nấc Khai của chín phái chạy bằng bộ nhiệm vụ. Chưa xong mà ép thì trả gấp rưỡi Gene và khóa nấc Luyện
- [ ] #5 Trang Phái hiện chỉ số, bản năng, ăn được ai, sợ ai, hợp và kỵ lúc nào
- [ ] #6 Test: chỉ số và mức làm việc của chín phái khớp design.md
<!-- AC:END -->
