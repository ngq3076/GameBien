# Skill của dự án

Skill nằm trong `.claude/skills/` và chỉ có tác dụng khi mở Claude Code ở thư mục này, nên không lẫn sang dự án khác.

## Tự viết cho dự án

| Skill | Dùng khi |
|---|---|
| `lam-tiep` | Lấy việc kế tiếp và làm tới khi chạy được |
| `doi-luat` | Đổi một luật, con số hoặc tên mà không sót chỗ nào |
| `ket-phien` | Kiểm, lưu và ghi lại đang ở đâu |
| `viet-loi-game` | Viết hoặc sửa bất cứ chữ nào người chơi đọc |
| `soi-game` | Tự soi trước khi nói một bản chơi hay một con vật là xong. Mười hai câu và một phép đo |

## Tải về, giữ nguyên văn

| Skill | Dùng khi | Nguồn |
|---|---|---|
| `game-docs` | Viết thêm hoặc sửa sổ thiết kế | gamedev-skills |
| `godot-gdscript` | Viết GDScript, gặp lỗi cú pháp hoặc lỗi kiểu | gamedev-skills |
| `godot-nodes-scenes` | Dựng cảnh, cảnh hỏng sau khi dời file | gamedev-skills |
| `godot-ui-control` | Làm bảng, nút, bố cục màn hình | gamedev-skills |
| `godot-gdscript-headless-testing` | Viết và chạy test không cần màn hình | gamedev-skills |
| `art-direction-and-readability` | Chọn hình, màu, độ nổi của thứ cần thấy | gamestack |
| `onboarding-and-teaching` | Dạy một luật mới mà không cần chữ | gamestack |
| `game-feel-and-juice` | Bấm vào có thấy đã tay không, hiệu ứng bao nhiêu là đủ | gamestack |
| `ui-ux-and-feedback` | Màn hình, menu, chữ, người mù màu | gamestack |
| `combat-design` | Trận đánh, báo đòn trước, trùm | gamestack |
| `systematic-debugging` | Gặp lỗi mà chưa rõ nguyên nhân | superpowers |
| `verification-before-completion` | Sắp nói một việc là xong | superpowers |

- **gamedev-skills:** https://github.com/gamedev-skills/awesome-gamedev-agent-skills, commit `2edd54a`, giấy phép Apache-2.0.
- **superpowers:** https://github.com/obra/superpowers, commit `522986d`, giấy phép MIT.
- **gamestack:** https://github.com/rondorkerin/gamestack, commit `0419358`, giấy phép MIT. Lấy 5 trong 26 skill, đúng những chỗ dự án đang yếu. Phần nói về sinh nội dung tự động thì không dùng.
- **Bảng việc:** https://github.com/MrLesk/Backlog.md, bản 2.0.5, giấy phép MIT. Đây là công cụ cài bằng npm, không phải skill.

Bản đầy đủ của giấy phép nằm trong `licenses/`. Vài skill tải về có nhắc tới skill khác không có ở đây, gặp thì bỏ qua. Muốn đổi cách làm thì viết vào `CLAUDE.md` hoặc skill tự viết, đừng sửa skill tải về.

## Để dành

Tới bản nào mới tải cho bản đó, và hỏi trước khi tải.

| Bản | Cần cho | Lấy ở |
|---|---|---|
| 4 | Lưu game | `save-systems` trong gamedev-skills |
| 5 | Nhân cách làm Vùng 1 sang Vùng 2 | https://github.com/EL4CTEO/blender-skills (MIT), `create-game-assets` trong gamedev-skills |
| 6 | Viết truyện và lời thoại | https://github.com/danjdewhurst/story-skills (MIT), `dialogue-systems` trong gamedev-skills |
| 7 | Phát hành | `itch-publish` trong gamedev-skills |

## Đã xem và không lấy

| Repo | Vì sao |
|---|---|
| Claude-Code-Game-Studios, BMAD Game Dev Studio | Quy trình nhiều vai như một đội, quá nặng cho một người |
| spec-kit, OpenSpec | Viết đặc tả kiểu phần mềm, trùng với sổ thiết kế |
| claude-task-master, beads, ccpm, vibe-kanban, planning-with-files | Trùng việc với Backlog.md, chỉ cần một bảng |
| get-shit-done | Kho này đã đóng, dự án dời sang chỗ khác |
