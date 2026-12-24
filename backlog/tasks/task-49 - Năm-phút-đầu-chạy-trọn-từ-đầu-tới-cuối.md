---
id: TASK-49
title: Năm phút đầu chạy trọn từ đầu tới cuối
status: Done
assignee: []
created_date: '2026-12-24T03:28:09Z'
updated_date: '2026-12-24T13:07:34Z'
field_updated_at:
  status: '2026-12-24T13:07:34.195Z'
  content: '2026-12-24T13:07:34.195Z'
labels:
  - luật
  - hình
  - tiếng
milestone: m-10
dependencies: []
documentation:
  - docs/features/nam-phut-dau/design.md
  - docs/features/ban-do/design.md
  - docs/features/vet-nuoc/design.md
ordinal: 3000
workflow_history:
  - at: '2026-12-24T03:28:09Z'
    status: To Do
  - at: '2026-12-24T03:59:50Z'
    from: To Do
    status: In Progress
    checked: {ac: [1, 2, 3]}
  - at: '2026-12-24T04:03:52Z'
    checked: {ac: [5]}
  - at: '2026-12-24T13:07:34Z'
    from: In Progress
    status: Done
    checked: {ac: [4]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Bản chơi thật đầu tiên. Ít nhưng không thô: thà một vùng đẹp hẳn còn hơn sáu vùng ô màu.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Chơi được từ con vi khuẩn tới Khe Đá, rê chuột vào ô nào cũng thấy trước mùa sau
- [x] #2 Vùng 1 có hình thật, năm loài vật có hình riêng, việc gì cũng có tiếng
- [x] #3 Phép thử luật đạt hết, máy tự giải được từ mọi thế cờ lộn xộn
- [x] #4 python tools/soi_hinh.py đạt, và qua mười hai câu của soi-game
- [x] #5 Đóng thành một file, bấm đúp là chơi trong trình duyệt
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
Xem mục Còn lại trong docs/ban-giao.md
<!-- SECTION:PLAN:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Bản 1 chơi trọn, soi_hinh đạt cả ván, chạm màn hình thử xong. File chơi: build/NamPhutDau.html
<!-- SECTION:FINAL_SUMMARY:END -->
