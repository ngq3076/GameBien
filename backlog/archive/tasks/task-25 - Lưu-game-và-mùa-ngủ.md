---
id: TASK-25
title: Lưu game và mùa ngủ
status: To Do
assignee: []
created_date: '2026-12-23T13:50:00Z'
labels:
  - luật
milestone: m-4
dependencies:
  - TASK-23
  - TASK-24
documentation:
  - docs/features/thoi-gian/design.md
ordinal: 25000
workflow_history:
  - at: '2026-12-23T13:50:00Z'
    status: To Do
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Tắt game mà mất đàn thì không ai chơi lại. Hỏi rồi tải skill save-systems trước khi làm.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 Tắt giữa mùa rồi mở lại thì đúng chỗ cũ
- [ ] #2 Cứ 30 phút ngoài đời là một mùa ngủ, tối đa 16 mùa mỗi lần
- [ ] #3 Test: mùa ngủ cho một nửa Dưỡng và Khoáng, không có Gene, không con nào già đi
- [ ] #4 File lưu của bản trước vẫn mở được
- [ ] #5 Chỉnh đồng hồ máy lùi lại thì game không hỏng
<!-- AC:END -->
