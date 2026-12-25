---
id: TASK-67
title: Quy trình kiểm thử nhiều cửa, sửa lỗi chơi lại
status: Done
assignee: []
created_date: '2026-12-24T23:56:46Z'
updated_date: '2026-12-25T00:17:59Z'
field_updated_at:
  status: '2026-12-25T00:17:59.340Z'
  content: '2026-12-25T00:17:59.340Z'
labels:
  - chất lượng
milestone: m-13
dependencies: []
ordinal: 21000
workflow_history:
  - at: '2026-12-24T23:56:46Z'
    status: To Do
  - at: '2026-12-25T00:17:59Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế bấm Chơi lại thì màn nuôi đàn bị dựng chồng, và muốn có quy trình tìm lỗi từ gốc như một đội chuyên nghiệp.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Lỗi chơi lại lặp lại được, sửa ở gốc, và có chỗ bắt nó
- [x] #2 Có quy trình viết ra, công cụ chạy được, sổ lỗi có gốc của từng lỗi
- [x] #3 Bấm dồn từng nút ở mọi chỗ và bấm bừa đều không ra lỗi
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Bảy lỗi, gốc ghi ở docs/so-loi.md. Phá lại từng chỗ sửa thì máy đều báo đỏ. Đường người thiết kế gặp lỗi đã thử lại bằng bản đóng gói trong Chromium.
<!-- SECTION:NOTES:END -->
