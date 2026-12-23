---
id: TASK-26
title: Máy tự chơi trọn Hồi 1 và 2
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
field_updated_at:
  content: '2026-12-23T20:18:27.507Z'
labels:
  - luật
milestone: m-4
dependencies:
  - TASK-21
  - TASK-23
  - TASK-24
  - TASK-41
  - TASK-42
  - TASK-43
documentation:
  - docs/features/thoi-gian/design.md
  - docs/features/sinh-soi/design.md
  - docs/features/phai-he/design.md
ordinal: 26000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Kiểm cả nhịp game trước khi nhờ người thật chơi.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Một lệnh cho máy chơi 1.000 ván tới hết Hồi 2
- [ ] #2 Linh trí chạm 50 quanh mùa 51 như lúc mô phỏng, lệch quá 10% thì ghi rõ vì sao
- [ ] #3 Dưới 1% số ván chưa hết Hồi 2 sau 100 mùa
- [ ] #4 In ra đoạn đàn đứng yên cuối Hồi 2 dài bao nhiêu mùa
- [ ] #5 Bắt máy chỉ nuôi một phái: phái nào cũng qua được Hồi 2 ở ít nhất 80% số ván, phái nào không đạt thì ghi rõ vì sao
<!-- AC:END -->
