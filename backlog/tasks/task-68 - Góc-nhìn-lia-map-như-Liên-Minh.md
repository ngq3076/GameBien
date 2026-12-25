---
id: TASK-68
title: 'Góc nhìn: lia map như Liên Minh'
status: Done
assignee: []
created_date: '2026-12-25T00:41:42Z'
updated_date: '2026-12-25T00:55:38Z'
field_updated_at:
  status: '2026-12-25T00:55:38.260Z'
  content: '2026-12-25T00:55:38.260Z'
labels:
  - chất lượng
milestone: m-13
dependencies: []
documentation:
  - docs/features/goc-nhin/design.md
priority: high
ordinal: 22000
workflow_history:
  - at: '2026-12-25T00:41:43Z'
    status: To Do
  - at: '2026-12-25T00:55:38Z'
    from: To Do
    status: Done
    checked: {ac: [1, 2, 3]}
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Người thiết kế chơi bản 4.6 thấy góc nhìn giật và đi không theo ý, muốn lia mượt như bản đồ Liên Minh Huyền Thoại.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 Không ai đụng thì máy đứng yên hẳn, qua mùa xong về đúng khung cũ
- [x] #2 Đẩy mép, kéo, lăn chuột, phím, chụm ngón và bản đồ nhỏ đều chạy, đo được là mượt
- [x] #3 Lia đi xa vẫn biết nhóm của mình ở đâu
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Gốc lỗi ở L-008 và L-009. Đo bằng game/tests/steer.gd, 111 phép. Đặt lại hai lỗi thì bài thử đều đỏ.
<!-- SECTION:NOTES:END -->
