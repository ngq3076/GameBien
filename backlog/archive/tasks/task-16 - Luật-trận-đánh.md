---
id: TASK-16
title: Luật trận đánh
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
updated_date: '2026-12-24T01:29:21Z'
field_updated_at:
  content: '2026-12-24T01:29:21.098Z'
labels:
  - luật
milestone: m-3
dependencies:
  - TASK-15
documentation:
  - docs/features/chien-dau/design.md
  - docs/features/thu-linh/design.md
  - docs/features/noi-cu-tru/design.md
  - docs/features/phai-he/design.md
  - docs/features/quai-va-doi-thu/design.md
ordinal: 16000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Làm phần luật trước, chưa cần hình. tools/tran_dau.py là bản mẫu viết bằng Python, đã có chín phái, hai vòng khắc, hợp kỵ và sáu hệ. Code trong game phải ra kết quả như nó. Xong thì chuyển bảng so vào test của game rồi xóa bản mẫu, để luật trận chỉ còn một nhà.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Test: mỗi dòng trong bảng của tran_dau.py chạy 5.000 trận, lệch sổ thiết kế không quá 3 điểm phần trăm
- [ ] #2 Test: cùng seed thì trận diễn ra giống hệt
- [ ] #3 Test: bảng chín phái đấu nhau ở bậc 2 và 3 lệch bản mẫu không quá 4 điểm phần trăm
- [ ] #4 Test: cộng dồn theo đúng bốn bước trong design.md của Chỉ số, một đòn luôn còn ít nhất 25%
- [ ] #5 Có một lệnh cho máy đánh thử hai đội bất kỳ, kể cả quái, thay được cho tools/tran_dau.py. Bốn trang Chiến đấu, Phái hệ, Cơ quan, Quái trỏ sang lệnh đó, kiem_tra.py vẫn báo 0 hỏng
<!-- AC:END -->
