# Kho tài nguyên

Nguồn hình, hiệu ứng, sinh vật, map, âm thanh của người khác mà game này dùng được. Lập ngày 24/12/2026. **Đọc trang này trước khi tự làm từ đầu bất cứ hình, shader, hiệu ứng, con vật, cảnh hay tiếng nào.** Khác với [Kho](kho.md): trang kia cất ý tưởng, trang này cất nguồn.

Gọi nhanh: người thiết kế nói "mở kho tài nguyên" là mở trang này, tìm theo việc đang làm, đề xuất một tới ba món.

## Cách lấy ra

1. Tìm việc đang làm ở bảng Theo từng bản, mở gói tương ứng.
2. Gói nén nằm ở thư mục chung của project trên Claude: `/mnt/project-files/kho-tai-nguyen/goi/<tên gói>.zip`. Máy không có thư mục đó thì lấy từ repo, đúng commit ghi trong bảng Gói đã cất.
3. Chỉ lấy đúng file cần, không kéo cả repo hay cả addon vào `game/`. Muốn cài addon, thư viện, công cụ thì hỏi trước, theo `CLAUDE.md`.
4. Giữ luật màu của [Năm phút đầu](features/nam-phut-dau/design.md): vàng ấm, bạc hà, đỏ, xanh nhạt đã có nghĩa. Đồ lấy về phải đổi màu, không giữ màu gốc.
5. Đồ chụp từ bên cạnh phải dựng lại góc máy, vì game nhìn từ trên. Lấy file dựng hình thì hợp hơn lấy ảnh có sẵn.
6. Qua `soi-game` như mọi hình khác, rồi ghi một dòng vào bảng Đã lấy ra dùng. MIT và BSD bắt buộc giữ tên tác giả và giấy phép kèm bản phát hành. CC0 thì không bắt buộc.

Repo three.js là để học công thức rồi viết lại bằng shader Godot. Không phải để đổi công cụ: xem D-032.

## Theo từng bản

| Bản | Cần gì | Mở gì trước |
|---|---|---|
| 1 | Máu trôi mềm hơn, nắng đáy thật hơn, nếu người chơi thấy chưa đẹp | `khoi-chat-long-webgl`, `caustics-threejs`, `nhieu-webgl` |
| 2 | Ba đầu đàn khác bóng nhau, viền sáng nhóm đang chọn, vệt Đột kích | Tranh Haeckel, `sua-aurelia`, `shader-gdquest` (outline2D), `vfx-godot` (dash_trail) |
| 3 | Đòn của Kẻ Nuốt, trúng đòn, đầu đàn hóa hình | `shader-gdquest` (shockwave, dissolve2D), `vfx-godot` (flash_white, radial_blur), `hat-sang-cc0`, `bien-song-abyssal` (AnimalMotion.js) |
| 4 | Chuyển cảnh, nhạc và tiếng riêng từng phái | `chuyen-canh-cc0`, Freesound, Sonniss |
| 5 | Rừng Tảo Trôi, đá và cát mới, Kỷ Lôi | `infinigen-bien` (kelp.py, seaweed.py), `ran-blender-reef-tank` (plants.py), Poly Haven, ambientCG, `vfx-godot` (lightning_chain) |
| Kho | Rạn Nghìn Màu, Đồng Xác, Rãnh Tối | Smithsonian, `infinigen-bien` (corals), `ran-quet-tranquil-reef`, `bien-song-abyssal` |

## Gói đã cất

| Gói | Có gì | Giấy phép | Nguồn và commit |
|---|---|---|---|
| `infinigen-bien` | Script Blender tự sinh san hô, cá, sứa, cua, ốc, nhum, rong, tảo bẹ | BSD-3 | [princeton-vl/infinigen](https://github.com/princeton-vl/infinigen) `3a33ea7` |
| `ran-blender-reef-tank` | Script Blender dựng rạn, cỏ biển, hải quỳ, sao biển, cua, sứa, cá đuối, kèm ảnh render sẵn | MIT | [ArpanDe/reef-tank](https://github.com/ArpanDe/reef-tank) `f230d28` |
| `ran-quet-tranquil-reef` | Script Blender xếp san hô quét 3D thành rạn, biến ảnh cá thành cá bơi | MIT, ảnh CC0 hoặc công cộng | [ferrellsl/Tranquil-Reef](https://github.com/ferrellsl/Tranquil-Reef) `f1e9697` |
| `bien-song-abyssal` | three.js: rạn, rừng tảo, khe sâu, cách bơi của từng loài, tiếng biển bằng công thức | MIT | [emollick/abyssal-living-deep](https://github.com/emollick/abyssal-living-deep) `ae30cdd` |
| `sua-aurelia` | three.js: chuông sứa co bóp, râu mềm, tia nắng, phù du | MIT, tác giả gốc Holtsetio | [jellyfish-three.js](https://github.com/sebastianvasquezechavarria1234/jellyfish-three.js) `93d01db` |
| `khoi-chat-long-webgl` | WebGL: khói, mực loang như chất lỏng thật | MIT | [PavelDoGreat/WebGL-Fluid-Simulation](https://github.com/PavelDoGreat/WebGL-Fluid-Simulation) `a2d2929` |
| `caustics-threejs` | GLSL: nắng gợn dưới đáy tính theo mặt nước | BSD-3 | [martinRenou/threejs-caustics](https://github.com/martinRenou/threejs-caustics) `e24fa18` |
| `nuoc-threejs` | three.js: gợn nước, khúc xạ, nắng đáy | MIT | [jeantimex/threejs-water](https://github.com/jeantimex/threejs-water) `f35a700` |
| `nhieu-webgl` | GLSL: các hàm nhiễu nền tảng | MIT | [ashima/webgl-noise](https://github.com/ashima/webgl-noise) `6abed1e` |
| `shader-gdquest` | Shader Godot: viền, tan biến, sóng xung kích, phát sáng | MIT, chỉ phần code | [gdquest-demos/godot-shaders](https://github.com/gdquest-demos/godot-shaders) `158a490` |
| `vfx-godot` | Shader và hạt Godot: trúng đòn, độc, sét, vệt lướt, làm mờ | MIT | [haowg/GODOT-VFX-LIBRARY](https://github.com/haowg/GODOT-VFX-LIBRARY) `6e8fc84` |
| `hat-sang-cc0` | Ảnh hạt, quầng sáng, tia sáng | CC0 | [RPicster/Godot-particle-and-vfx-textures](https://github.com/RPicster/Godot-particle-and-vfx-textures) `9bb6fe7` |
| `chuyen-canh-cc0` | Một shader Godot cho nhiều kiểu chuyển cảnh | CC0 | [cashew-olddew/Universal-Transition-Shader](https://github.com/cashew-olddew/Universal-Transition-Shader) `c4e3e65` |

**Đã thử tới đâu:** 53 shader 2D của `shader-gdquest`, `vfx-godot`, `chuyen-canh-cc0` được nạp trong Godot 4.8 với bộ vẽ Compatibility: 50 cái biên dịch được. Ba cái hỏng vì viết theo Godot cũ là `mirror_y`, `water_sidescroll_2D_full`, `water_sidescroll_2D_simple`. Mới thử biên dịch, chưa ngắm từng cái. Shader 3D và các file cảnh hạt chưa thử. Các script Blender chưa chạy thử. Infinigen ghi Windows ở mức thử nghiệm và cần Python 3.11 với Blender 4.2, nên tính chạy trên Linux hoặc WSL.

## Nguồn mở bằng link

Chưa tải về vì nặng hoặc phải tự chọn từng món.

| Nguồn | Lấy gì | Giấy phép |
|---|---|---|
| [Smithsonian, bộ san hô](https://3d.si.edu/corals) | 89 mục san hô và sinh vật rạn quét 3D | Đã xem [một mẫu](https://3d.si.edu/object/3d/seriatopora-hystrix:4313ff92-0816-476e-aa74-46f296f10074) là CC0. Xem lại từng mẫu |
| [Haeckel, Kunstformen der Natur](https://archive.org/details/KunstformenDerNaturErnstHaeckel) | 100 tranh sứa, trùng tia, hải quỳ. Hợp nhất để nghĩ dáng loài | Phạm vi công cộng |
| [Poly Haven](https://polyhaven.com) | Đá, cát, vách biển cho nền Blender | [CC0](https://polyhaven.com/license) |
| [ambientCG](https://ambientcg.com) | Hơn 2.000 vật liệu đá, cát, rêu | CC0 |
| [Quaternius, bộ cá](https://quaternius.itch.io/lowpoly-animated-fish) | Cá, cá mập, cá voi, cá đuối có sẵn cử động bơi, có file Blender | CC0. Kiểu ít mặt, chỉ hợp làm bóng hoặc thử nhanh |
| [Kenney, hạt khói](https://kenney.nl/assets/smoke-particles) | 70 ảnh khói | CC0 |
| [Freesound](https://freesound.org) | Tiếng nước. Đã xem [Underwater Ambience](https://freesound.org/s/482167), 2 phút | Mỗi tiếng một kiểu, chỉ lọc CC0. Tải cần tài khoản |
| [Sonniss GDC 2026](https://gdc.sonniss.com/) | 7,47 GB tiếng chuyên nghiệp | Dùng trong game được, không cần ghi tên, không bán lại nguyên tiếng. Bản giấy phép đã đọc là của năm 2023, đọc lại bản đi kèm |
| [godotshaders.com](https://godotshaders.com) | Shader Godot theo từng hiệu ứng, ví dụ [god rays](https://godotshaders.com/shader/god-rays/) | Mỗi trang một kiểu: CC0, MIT, GPL. Bỏ GPL và "Shadertoy port". Bài cũ phải sửa cho Godot 4 |
| [awesome-threejs](https://github.com/AxiomeCG/awesome-threejs), [awesome-blender](https://github.com/agmmnn/awesome-blender), [awesome-cc0](https://github.com/madjin/awesome-cc0) | Danh sách để tìm tiếp khi kho này thiếu | Xem từng món |

## Đã xem và không lấy

| Nguồn | Vì sao |
|---|---|
| Hình và mô hình trong repo của gdquest | CC BY-NC-SA, ràng buộc cả thứ làm ra từ nó. Chỉ lấy code |
| [jasonwebb](https://github.com/jasonwebb/2d-space-colonization-experiments), cách mọc nhánh như san hô | CC BY-NC-SA. Đọc để hiểu thuật toán rồi tự viết, không chép code |
| Shadertoy, trừ bài ghi rõ giấy phép | Mặc định CC BY-NC-SA |
| [gtibo/VFX-sketchbook](https://github.com/gtibo/VFX-sketchbook-Godot-4.x) | Không ghi giấy phép. Chỉ ngắm |
| [Âm thanh biển của NOAA](https://www.pmel.noaa.gov/acoustics/sounds.html) | Tiếng cá voi và băng rất hay, nhưng trang không ghi điều kiện dùng. Hỏi rõ rồi mới lấy |
| [mint.gg](https://github.com/mintdotgg/free-3d-models) | CC0 nhưng đa số do AI tạo, lệch kiểu hình |
| Gói trả tiền ở CGTrader, Superhive, Motion Array | Chưa cần, đồ miễn phí đã đủ |
| Mặt biển nhìn từ trên trời (FFT ocean) | Game nằm hẳn dưới nước |

## Đáng cân nhắc, cần hỏi trước khi cài

| Công cụ | Được gì |
|---|---|
| [Juicee](https://github.com/Kelpekk/Juicee), MIT | 117 hiệu ứng "đã tay" cho Godot 4. Xét ở Bản 3 |
| [Sozai Search](https://github.com/kanaworksai-hue/sozai-search-mcp), MIT | Cho Claude tự tìm mô hình và vật liệu miễn phí. Xét ở Bản 5 |

## Đã lấy ra dùng

Lấy món nào vào game thì ghi ngay ở đây. Bảng này cũng là trang cảm ơn lúc phát hành.

| Ngày | Món | Từ | Giấy phép | Nằm ở đâu trong game |
|---|---|---|---|---|
| | Chưa có | | | |
