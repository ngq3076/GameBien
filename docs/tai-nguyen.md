# Kho tài nguyên

Nguồn hình, hiệu ứng, sinh vật, map, âm thanh của người khác mà game này dùng được. Lập ngày 24/12/2026. **Đọc trang này trước khi tự làm từ đầu bất cứ hình, shader, hiệu ứng, con vật, cảnh hay tiếng nào.** Khác với [Kho](kho.md): trang kia cất ý tưởng, trang này cất nguồn.

Gọi nhanh: người thiết kế nói "mở kho tài nguyên" là mở trang này, tìm theo việc đang làm, đề xuất một tới ba món.

## Cách lấy ra

1. Tìm cảnh ở mục Theo cốt truyện, hoặc tìm việc ở bảng Theo từng bản, rồi mở gói tương ứng.
2. Gói nằm ngoài kho GitHub vì nặng, mỗi gói một file `goi/<tên gói>.zip`. Tìm theo thứ tự này, thấy ở đâu dùng ở đó, và **chỉ đọc, không sửa trong kho gốc**:
   - Thư mục kho tài nguyên trên máy người thiết kế. Đường dẫn do người thiết kế nói ở câu mở đầu, ghi lại vào `CLAUDE.local.md`, xem [Tài khoản mới](tai-khoan-moi.md#ghi-nhớ-riêng-của-máy).
   - Dự án Claude cũ trên mây: `/mnt/project-files/kho-tai-nguyen/goi/`.
   - Không có cả hai thì tải lại từ nguồn, đúng commit ở bảng [Gói đã cất](#gói-đã-cất).
3. Chỉ lấy đúng file cần, không kéo cả repo hay cả addon vào `game/`. Muốn cài addon, thư viện, công cụ thì hỏi trước, theo `CLAUDE.md`.
4. Giữ luật màu của [Năm phút đầu](features/nam-phut-dau/design.md): vàng ấm, bạc hà, đỏ, xanh nhạt đã có nghĩa. Đồ lấy về phải đổi màu, không giữ màu gốc.
5. Font chữ phải thử đủ dấu tiếng Việt ở đúng cỡ sẽ dùng. VT323 nét gọn nhất ở cỡ 16, 32, 48, nhưng dấu ngã nằm sát chữ nên "gõ" dễ đọc lầm thành "gỗ". Câu quan trọng thì dùng IBM Plex Mono.
6. Đồ chụp từ bên cạnh phải dựng lại góc máy, vì game nhìn từ trên. Lấy file dựng hình thì hợp hơn lấy ảnh có sẵn.
7. Qua `soi-game` như mọi hình khác, rồi ghi một dòng vào bảng Đã lấy ra dùng. MIT và BSD bắt buộc giữ tên tác giả và giấy phép kèm bản phát hành. CC BY bắt buộc ghi tên ở phần cảm ơn. CC0 thì không bắt buộc.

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

## Theo cốt truyện

Tra theo cảnh trong truyện, không theo loại file. Cột cuối nói rõ lấy phần nào, vì nhiều nguồn vốn không làm ra cho game. Tên in `kiểu này` là gói đã cất, còn lại nằm ở bảng Nguồn mở bằng link.

### Hồi 1 và đời sống hằng ngày của đàn

| Cảnh | Mở gì | Lấy phần nào |
|---|---|---|
| Vi khuẩn tách đôi, Vùng 1 | `tach-te-bao-metaball` | Cách hai khối dính nhau rồi đứt ra. Viết cho Godot 3, phải viết lại |
| Đàn tụ lại, tránh nhau, bám đầu đàn | `luat-hut-day-particle-life`, `bay-dan-godot` | Luật hút và đẩy giữa các nhóm. Mỗi loài một bộ số là thành tính nết |
| Hướng nước, máu trôi theo dòng tới Bầy Mút | `dong-chay-webgl-wind`, `khoi-chat-long-webgl` | Cách vẽ hàng nghìn hạt trôi theo mũi tên của từng ô. Bản đồ của game đã có sẵn mũi tên đó |
| Vết loang trong nước, vết hằn mà biển nhớ | `loang-turing` | Phép loang tự sinh hoa văn, dùng làm rìa vết |
| Quái dài: Dây Thắt, Hàm Cát, cá thân uốn | `than-uon-dong-vat`, `ran-uon-godot` | Chuỗi khớp cho cá, rắn, thằn lằn nhìn đúng từ trên xuống |
| Tua Hoa Nọc, mực, rễ của Rễ Xương | `xuc-tu-godot`, `sinh-vat-symbiont` | Tua mềm với tới con mồi, giật lại khi bị chạm |
| Cá Lá và Lưỡi Hái nấp, đổi màu da | `da-muc-chromatophore`, [Almost Invisible Character](https://godotshaders.com/shader/almost-invisible-character/) | Tế bào màu của mực nang nở ra co lại. Lộ mặt thì dừng đổi màu |
| Dáng thủ lĩnh, tâm trạng của đàn | `sinh-vat-symbiont` | Năm tâm trạng nối nhau không giật: trôi, tò mò, mừng, giật mình, nghỉ |
| Giọng Âm: "Chúng tôi gõ. Không ai gõ trả" | [Tiếng gõ dưới nước ở Glacier Bay](https://home.nps.gov/glba/learn/nature/impulsive-knocks-recorded-underwater-in-glacier-bay.htm) | Tiếng gõ thật, có cả đoạn một con gõ và một con đáp. Đoạn đáp để dành cho lúc đàn được trả lời |
| Nền biển, đàn bơi qua | `tieng-freesound` (DCSFX, Tim_Verberne) | Nền dưới nước lặp được, tiếng vật lướt trong nước. Từ Bản 4 |
| Tiếng nước, tiếng gõ khi chưa được dùng tiếng của ai (Bản 1) | `tieng-nuoc-nereid` | Cách sinh tiếng gõ, cá voi, giọt nước, tim đập ngay bằng GDScript, và bộ lọc nghe như ở dưới nước. Hợp luật Bản 1 vì không dùng file tiếng nào |
| Phái Mai Đá, con sam | `mau-bien-smithsonian` (sam) | Con sam thật quét 3D, nhìn từ trên rất rõ mai và đuôi. Dùng để chép dáng hoặc render nền |
| Máu, mực, độc tan trong nước | `khoi-loang-unity-labs` | Khói từng khung hình, tô đỏ hoặc xanh rồi phát chậm |
| Đầu đàn chết, cây dòng họ | `cay-gia-pha-d3` | Cách xếp cây nhiều đời không đè nhau |

### Sáu mẻ thử, sáu kỷ

| Mẻ và kỷ | Mở gì | Lấy phần nào |
|---|---|---|
| 1. Thảm sống, Kỷ Dung Nham | `mang-song-gpu-io` (physarum), phim NOAA | Mạng sợi sống lan ra tìm thức ăn rồi co lại. Miệng phun thật để ngắm hình dáng |
| 2. Loài sống nhờ ánh sáng, Kỷ Đêm Dài | `bong-toi-godot`, `bien-dao-atoll` (dragonfish.js, jelly.js) | Tối dần, chỉ chỗ có đèn mới thấy. Cá rồng tự soi đèn, sứa sáng lên khi tới gần |
| 3. Loài lọc nước, Kỷ Nước Chết | `loang-turing`, `dong-chay-webgl-wind` | Chất độc loang rồi trôi về cuối dòng, khớp hiện trường vỏ rỗng xếp dọc dòng nước |
| 4. Loài nghe giỏi nhất, Kỷ Tiếng Gọi | `mang-song-gpu-io` (wave2d), [Distortion/Shockwave](https://godotshaders.com/shader/distortion/), MBARI | Vòng sóng đi qua bản đồ, dội vào vật cản. Tiếng thì lấy hydrophone thật rồi kéo chậm |
| 5. Loài lớn nhất, Kỷ Xác Khổng Lồ, Mẹ Vực | Bộ xương cá voi hóa thạch của Smithsonian, `bien-dao-atoll` (humpback.js) | Bộ xương thật nằm trên đất, nhìn từ trên. Dựng Thành Xương và nền Đồng Xác bằng Blender |
| 6. Loài biết buồn, Kỷ Lôi | `set-almios` (chỉ lightning_lite) | Tia sét có nhánh. Đã chạy thật trong Godot 4.8, tô trắng tím được ngay |
| 5. Mẹ Vực, Kỷ Xác Khổng Lồ | `tieng-freesound` (Lewooz, MPooman, McDrok) | Khối nặng chạm đáy, hai tiếng cá voi do người làm ra nên không phải tiếng loài thật |
| 6. Kỷ Lôi, Xưởng Ấp | `tieng-freesound` (carroll27, parabolix, pryanic) | Sấm nghe từ dưới nước, tia điện chạy, tiếng hồ quang |
| 4. Rìa Rạn Nghìn Màu | `tieng-ran-freesound` | Rạn lách tách thật, 13 phút rưỡi. Người ghi đoán là tôm gõ mõ |
| Chuyển kỷ, mỗi kỷ một kiểu | `chuyen-canh-gl-transitions` | Physarum cho Kỷ Dung Nham và thảm sống. DarkAdapt hoặc Nightfall cho Kỷ Đêm Dài. InkBleed hoặc ViscousFingers cho Kỷ Nước Chết. Cymatics cho Kỷ Tiếng Gọi. LichtenbergBurn cho Kỷ Lôi. Neurons cho lúc đàn học được chữ "buồn". Đều phải đổi màu theo luật màu |
| 5. Nền Đồng Xác, Thành Xương | `mau-bien-smithsonian` (cá voi), `nen-san-ho-polyhaven` | Bộ xương thật đặt lên nền san hô vụn trong Blender, render từ trên |

### Trạm và Hệ Thống

| Cảnh | Mở gì | Lấy phần nào |
|---|---|---|
| Nhật ký máy, giọng Hệ Thống | `man-hinh-may-crt` | Hạt màn hình cũ và quầng mờ, chỉ phủ ô chữ của máy, không phủ cả game |
| Chữ của Hệ Thống | `font-nhat-ky-may` | VT323 cho không khí máy cũ, IBM Plex Mono cho câu phải đọc rõ như "Chúng tôi gõ". Đủ dấu tiếng Việt |
| Trạm Nghe, máy nghe biển | `tieng-nuoc-nereid`, `tieng-that-glacier-bay` | listener_ai và silence_director: máy nghe thấy tiếng thì phản ứng, và biết lúc nào nên im. Tiếng tàu, chân vịt, mưa nghe từ dưới nước |
| Biểu tượng loài, chất, phái | `icon-bien-game-icons` | 220 hình một màu, tô màu nào cũng được. CC BY, phải ghi tên tác giả |
| Kho Mẫu, sáu cái lồng, hồ sơ loài | `tranh-mau-vat-fishdraw` | Tự vẽ tranh tiêu bản kiểu sách cổ, mỗi con một tên Latin giả. Đây là cách máy nhìn đàn: một mẫu vật có tên, không có tiếng nói |
| Thành Phố Câm, Linh Canh | `may-moc-tu-sinh` | Cách đùn khối thành tháp, ống, ăng ten, có đèn cửa sổ. Mô hình sinh ra theo CC BY 3.0, phải ghi tên |
| Quần xã lao vào Bức Màn | `chuyen-canh-gl-transitions` (ForceField), [Shield with impact waves](https://godotshaders.com/shader/shield-with-impact-waves/) | Màng gần như không thấy, chỉ gợn lên đúng chỗ bị đâm vào |
| Rãnh Tối | `bong-toi-godot` | Đen đặc, chỉ còn ánh sáng của đàn |
| Rãnh Tối, vách nứt | `tieng-freesound` (csaszi, Vrymaa) | Nền trầm và tiếng băng nứt vọng xa |
| Trạm cũ, thép chịu áp lực | `tieng-freesound` (Ubehag) | Tiếng thép rên của tàu ngầm chìm, chưa có vang nên tự thêm được |

### Nhạc, thần thoại, Giai đoạn 2 tới 4

| Cảnh | Mở gì | Lấy phần nào |
|---|---|---|
| Tiếng va, tiếng trầm, tiếng máy | `tieng-sfx-kit`, `tieng-bien-opengameart` | Trầm sâu, rung, lấp lánh, tiếng máy và nút bấm. Từ Bản 4 trở đi mới được dùng |
| Mở truyện thần thoại | `chuyen-canh-gl-transitions` (Woodcut) | Cảnh hiện ra như tranh khắc gỗ |
| Nhạc nền đổi theo tình thế, tiếng riêng từng phái | `nhac-hush-engine` | 8 nhạc cụ CC0 đã chỉnh cao độ (ly thủy tinh, chuông tay, kalimba, đàn hạc…) và cách chuyển nhạc không gãy |
| Rồng, Giao Long, Cửu Anh | `than-uon-dong-vat`, `ran-uon-godot` | Thân dài uốn theo đầu. Chín đầu là chín chuỗi khớp chung một thân |
| Vượt Vũ Môn, bơi ngược thác | `set-almios` (waterfall_lite) | Thác nước không cần ảnh. Mới thử biên dịch |
| Hoa văn cho thần thoại Việt | Trống đồng Đông Sơn ở bảo tàng Met | Ảnh mặt trống thật. Đồ họa lại, không dán ảnh |
| Quái biển kiểu bản đồ cổ | Rắn biển của Gesner, 1558 | Dáng và nét khắc |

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
| `than-uon-dong-vat` | Chuỗi khớp cho cá, rắn, thằn lằn, viết bằng Processing, rất ngắn | MIT | [argonautcode/animal-proc-anim](https://github.com/argonautcode/animal-proc-anim) `cb171e8` |
| `ran-uon-godot` | Thân rắn nhiều đốt cho Godot 4.5 | MIT | [DwellerComplex/godot-snake2d](https://github.com/DwellerComplex/godot-snake2d) `0b20345` |
| `xuc-tu-godot` | Tua mềm và con mắt nhìn theo cho Godot 4.5, Compatibility | MIT | [Smitner-Studio/tentacle-arm-showcase](https://github.com/Smitner-Studio/tentacle-arm-showcase) `b61e9e1` |
| `bay-dan-godot` | Bầy đàn né nhau, né kẻ săn, Godot 4.3 | Apache-2.0 | [sergioabreu-g/boids](https://github.com/sergioabreu-g/boids) `ec79ddb` |
| `bong-toi-godot` | Màn tối chỉ tan ở chỗ có đèn, Godot 4.1 | MIT | [87PizzaStudios/godot_light_fow](https://github.com/87PizzaStudios/godot_light_fow) `7864881` |
| `set-almios` | Shader sét và thác nước cho Godot 4 | MIT | [dimensionalmios/godot-vfx-shaders-lite](https://github.com/dimensionalmios/godot-vfx-shaders-lite) `41d559c` |
| `man-hinh-may-crt` | Shader màn hình CRT cho Godot 4 | MIT | [art-oria/Flowerwall-CRT-shader-for-Godot](https://github.com/art-oria/Flowerwall-CRT-shader-for-Godot) `e13130b` |
| `tach-te-bao-metaball` | Khối nhầy dính nhau, Godot 3 | MIT | [CaptainProton42/2DMetaballs](https://github.com/CaptainProton42/2DMetaballs) `93881a8` |
| `dong-chay-webgl-wind` | WebGL: hạt trôi theo bản đồ gió thật | ISC | [mapbox/webgl-wind](https://github.com/mapbox/webgl-wind) `b1f6468` |
| `loang-turing` | WebGL: phản ứng khuếch tán, vằn và đốm | MIT | [piellardj/reaction-diffusion-webgl](https://github.com/piellardj/reaction-diffusion-webgl) `be78fc4` |
| `mang-song-gpu-io` | WebGL: nấm nhầy, sóng lan, chất lỏng | MIT | [amandaghassaei/gpu-io](https://github.com/amandaghassaei/gpu-io) `14a6081` |
| `luat-hut-day-particle-life` | Đàn chấm hút đẩy nhau, một file HTML | MIT | [hunar4321/particle-life](https://github.com/hunar4321/particle-life) `2562787` |
| `da-muc-chromatophore` | WebGL: tế bào màu của mực nang | MIT | [MaxBittker/chromatophore](https://github.com/MaxBittker/chromatophore) `2dc478a` |
| `sinh-vat-symbiont` | three.js: sinh vật phát sáng có tâm trạng, tua, tiếng kêu | MIT | [devtechedge/symbiont](https://github.com/devtechedge/symbiont) `11f97a7` |
| `bien-dao-atoll` | WebGPU: rạn, vách sâu, cá voi, cá rồng, sứa sáng | MIT | [gianfrancobarone/atoll-outer-reef](https://github.com/gianfrancobarone/atoll-outer-reef) `2e9d805` |
| `tranh-mau-vat-fishdraw` | JavaScript: tự vẽ tranh cá kiểu khắc, có tên Latin giả | MIT | [LingDong-/fishdraw](https://github.com/LingDong-/fishdraw) `a514372` |
| `may-moc-tu-sinh` | Script Blender: khối máy tự sinh | MIT cho code, mô hình sinh ra là CC BY 3.0 | [a1studmuffin/SpaceshipGenerator](https://github.com/a1studmuffin/SpaceshipGenerator) `0fe0149` |
| `nhac-hush-engine` | JavaScript: nhạc nền tự soạn, 8 nhạc cụ | MIT cho code, CC0 cho tiếng | [charlfourie/hush-engine](https://github.com/charlfourie/hush-engine) `a2603a6` |
| `cay-gia-pha-d3` | JavaScript: xếp cây nhiều đời | ISC | [d3/d3-hierarchy](https://github.com/d3/d3-hierarchy) `41f11f8` |
| `chuyen-canh-gl-transitions` | 499 hiệu ứng chuyển cảnh, kèm 480 bản đã đổi sang shader Godot và công cụ đổi | MIT, 2 file BSD, tên tác giả ở đầu từng file | [gl-transitions](https://github.com/gl-transitions/gl-transitions) `938f483` |
| `tieng-nuoc-nereid` | GDScript và shader Godot 4.7: tiếng nước sâu sinh bằng code, máy nghe, màn CRT. Không lấy hình và tiếng của họ | MIT | [geekAmis/NEREID](https://github.com/geekAmis/NEREID) `4c6a471` |
| `mau-bien-smithsonian` | Ba mẫu quét 3D: xương cá voi hóa thạch, con sam, ghẹ xanh | CC0 | [Smithsonian 3D](https://3d.si.edu) |
| `nen-san-ho-polyhaven` | Nền san hô vụn và bùn san hô, bản 2K, đủ màu, normal, độ cao, độ nhám | CC0 | [coral_ground_02](https://polyhaven.com/a/coral_ground_02), [coral_mud_01](https://polyhaven.com/a/coral_mud_01) |
| `khoi-loang-unity-labs` | Khói tan từng khung hình: 2 bộ 64 hình, 1 bộ 16x4 | CC0 | [Unity Labs](https://unity.com/blog/engine-platform/free-vfx-image-sequences-flipbooks) |
| `tieng-that-glacier-bay` | 32 đoạn ghi thật dưới nước: gõ, cá voi, hải cẩu, tàu, mưa, gió | Tài liệu cơ quan Mỹ, nhìn chung là phạm vi công cộng. Ghi NPS / C. Gabriele | [Glacier Bay](https://home.nps.gov/glba/learn/nature/soundclips.htm) |
| `tieng-bien-opengameart` | Sonar, rung trầm, nền biển sâu, bong bóng, ảnh nắng đáy | CC0, tên tác giả trong NGUON.txt | [OpenGameArt](https://opengameart.org) |
| `tieng-sfx-kit` | 9 nhóm tiếng: trầm, dâng, lấp lánh, máy, nút bấm, bong bóng | CC0 | [wyzowl/sfx-kit](https://github.com/wyzowl/sfx-kit) `92780e7` |
| `tieng-freesound` | 11 tiếng: nền biển, rung trầm, băng nứt, sấm, tia điện, thép rên, cá voi | CC0, xem ngày 24/12/2026. Tên tác giả và link trong NGUON.txt | [Freesound](https://freesound.org) |
| `tieng-ran-freesound` | Tiếng rạn lách tách ghi bằng hydrophone ở Croatia, 222,6 MB | CC0 | [Kaleidacoustics](https://freesound.org/people/KaleidacousticsAudio/sounds/630436/) |
| `tieng-bang-code-plinkfx` | JavaScript: 303 tiếng ngắn viết bằng công thức. Đọc công thức rồi viết lại bằng GDScript | MIT cho code, CC0 cho tiếng | [maximilianfeix/plinkfx](https://github.com/maximilianfeix/plinkfx) `0ddad9d` |
| `font-nhat-ky-may` | VT323, IBM Plex Mono, Space Mono, Chakra Petch | OFL 1.1 | [google/fonts](https://github.com/google/fonts) |
| `icon-bien-game-icons` | 220 biểu tượng SVG về biển, xương, độc, sét | CC BY 3.0, vài tác giả CC0 | [game-icons/icons](https://github.com/game-icons/icons) `82d9488` |
| `hieu-ung-2d-isf` | Hơn 200 hiệu ứng hình 2D viết bằng GLSL, chưa đổi sang Godot | MIT | [Vidvox/ISF-Files](https://github.com/Vidvox/ISF-Files) `395072d` |

**Đã thử tới đâu:** 53 shader 2D của `shader-gdquest`, `vfx-godot`, `chuyen-canh-cc0` được nạp trong Godot 4.8 với bộ vẽ Compatibility: 50 cái biên dịch được. Ba cái hỏng vì viết theo Godot cũ là `mirror_y`, `water_sidescroll_2D_full`, `water_sidescroll_2D_simple`. Mới thử biên dịch, chưa ngắm từng cái. Shader 3D và các file cảnh hạt chưa thử. Các script Blender chưa chạy thử. Infinigen ghi Windows ở mức thử nghiệm và cần Python 3.11 với Blender 4.2, nên tính chạy trên Linux hoặc WSL.

Đợt hai thử thêm 12 shader 2D của `set-almios`, `man-hinh-may-crt`, `xuc-tu-godot`, `bong-toi-godot`: cả 12 biên dịch được. Chỉ sét của `set-almios` đã vẽ ra và ngắm tận mắt. Script GDScript, web và Blender của đợt hai chưa chạy.

Đợt ba, ngoài three.js và Blender: 482 trên 501 hiệu ứng của gl-transitions tự đổi được sang Godot 4.8 Compatibility và biên dịch được. Trong gói giữ 480 vì bỏ thêm hai cái mượn mã Shadertoy. Đã vẽ ra và ngắm 12 cái hợp truyện. Bản đổi tự động chỉ mới kiểm là chạy được, tốc độ trên máy yếu chưa đo. Ba mẫu của Smithsonian đã render từ trên bằng Blender 5.3. Bốn shader của NEREID nạp được trong Godot 4.8, phần tiếng chưa chạy. Script hải quỳ và cỏ biển của `ran-blender-reef-tank` đã chạy và ra hình, còn mảng rạn lớn render hơn 8 phút trên máy 4 nhân mà lúc ghi trang này chưa xong. Chưa ai nghe thử file tiếng nào.

## Mười hai file Freesound

Hai gói `tieng-freesound` và `tieng-ran-freesound` không nằm trong zip tài nguyên mang theo. Bản tải gốc ở thư mục `source` của dự án cũ trên laptop. Tổng 12 file dưới đây là 436 MB, khớp với cỡ thư mục đó, nhưng **chưa ai mở ra đối chiếu từng file**. Phiên đầu tiên trên laptop thì so bằng số ở đầu tên file. Thiếu file nào thì tải lại từ link. Tất cả ghi CC0 khi xem ngày 24/12/2026, chưa ai nghe thử, game chưa dùng.

| Số | Tiếng | Nguồn |
|---|---|---|
| 366159 | Nền biển lặp | [DCSFX](https://freesound.org/people/DCSFX/sounds/366159/) |
| 336470 | Rung trầm | [csaszi](https://freesound.org/people/csaszi/sounds/336470/) |
| 484187 | Vật lướt trong nước | [Tim_Verberne](https://freesound.org/people/Tim_Verberne/sounds/484187/) |
| 737896 | Băng hồ nứt | [Vrymaa](https://freesound.org/people/Vrymaa/sounds/737896/) |
| 151854 | Sấm dưới nước | [carroll27](https://freesound.org/people/carroll27/sounds/151854/) |
| 449013 | Tia điện chạy | [parabolix](https://freesound.org/people/parabolix/sounds/449013/) |
| 776446 | Hồ quang | [pryanic](https://freesound.org/people/pryanic/sounds/776446/) |
| 232021 | Thép rên | [Ubehag](https://freesound.org/people/Ubehag/sounds/232021/) |
| 514306 | Khối nặng chạm đáy | [Lewooz](https://freesound.org/people/Lewooz/sounds/514306/) |
| 653612 | Cá voi do người làm | [MPooman](https://freesound.org/people/MPooman/sounds/653612/) |
| 673463 | Cá voi làm từ tiếng cửa | [McDrok](https://freesound.org/people/McDrok_the_RhythmDoc/sounds/673463/) |
| 630436 | Tiếng rạn lách tách, 223 MB | [Kaleidacoustics](https://freesound.org/people/KaleidacousticsAudio/sounds/630436/) |

## Nguồn mở bằng link

Chưa tải về vì nặng hoặc phải tự chọn từng món. Ở tài khoản cũ, môi trường Claude trên mây đã được mở mạng tới Poly Haven, ambientCG, OpenGameArt, Kenney, godotshaders, Smithsonian, Met, Wikimedia, archive.org, NPS, NOAA, Hugging Face, nên cần món nào thì tải thẳng được. **Tài khoản mới phải mở lại**, còn làm thẳng trên laptop thì không bị chặn. Freesound cần đăng nhập, mỗi file người thiết kế tự bấm Lưu. itch.io đang bị kiểm tra chống bot.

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
| [Smithsonian, xương cá voi hóa thạch MPC 675](https://www.si.edu/object/dpo_3d_200020) | Quét 3D bộ xương cá voi ở sa mạc Atacama, cho Đồng Xác và mẻ 5 | CC0. Các bộ khác cùng nơi như MPC 677 phải xem lại từng cái |
| [NOAA Ocean Exploration, kho phim](https://www.ncei.noaa.gov/access/ocean-exploration/video/) | Phim đáy sâu thật: miệng phun, sinh vật vực. Để ngắm và chép dáng | [Phạm vi công cộng](https://oceanexplorer.noaa.gov/media-kit/), ghi nguồn NOAA Ocean Exploration. Ảnh ngoài kho phim có cái giữ bản quyền |
| [Cục Công viên Mỹ, tiếng dưới nước Glacier Bay](https://home.nps.gov/glba/learn/nature/soundclips.htm) | Tiếng gõ, cá voi lưng gù, cá voi sát thủ, hải cẩu, chân vịt tàu, mưa nghe từ dưới nước | [Nhìn chung là phạm vi công cộng](https://www.nps.gov/aboutus/disclaimer.htm), nên ghi nguồn NPS / C. Gabriele. Trang từng clip không ghi riêng |
| [MBARI, tiếng Thái Bình Dương](https://registry.opendata.aws/pacific-sound/) | Hydrophone đáy biển ghi liên tục từ 2015, file rất nặng | CC BY 4.0, phải ghi tên |
| [Met, mặt trống đồng Đông Sơn](https://www.metmuseum.org/art/collection/search/37766) | Hoa văn mặt trời, chim, thuyền cho thần thoại Việt | Phạm vi công cộng |
| [Rắn biển của Gesner](https://pdimagearchive.org/images/a071955e-3191-454d-83fb-043346e80c3d) | Tranh khắc quái biển năm 1558 | Phạm vi công cộng |
| [Danh mục 2.222 shader Godot](https://github.com/Kelpekk/Godot-Shader-Library/blob/main/data/shaders.json) | Tra tên và giấy phép của shader trên godotshaders.com: 1.618 CC0, 476 MIT. Chỉ dùng file danh mục, không cài addon | Mở trang gốc xem lại trước khi lấy |
| [morphogenesis-resources](https://github.com/jasonwebb/morphogenesis-resources) | Danh sách cách sinh vật mọc hình: nhánh, vằn, thảm, vỏ | Danh sách để đọc |
| [naming-language](https://github.com/mewo2/naming-language) | Cách sinh tên cùng một giọng, cho [vòng có tên](features/vong-co-ten/design.md) | MIT |
| [AsemicIllustrationI](https://github.com/jaredstarbell/AsemicIllustrationI) | Bản vẽ kỹ thuật không đọc được, thử cho Phòng Điều Khiển. Chưa xem hình chạy ra | MIT |
| [awesome-threejs](https://github.com/AxiomeCG/awesome-threejs), [awesome-blender](https://github.com/agmmnn/awesome-blender), [awesome-cc0](https://github.com/madjin/awesome-cc0) | Danh sách để tìm tiếp khi kho này thiếu | Xem từng món |
| [Thrive](https://github.com/Revolutionary-Games/Thrive) | Game Godot về tế bào tiến hóa, gần game này nhất. Đọc cách làm màng tế bào, nuốt mồi và cách loài tự tiến hóa (`doc/auto_evo.md`) | Code GPL-3.0, hình CC BY-SA 3.0. **Chỉ đọc, không chép** |
| [Die Cephalopoden, Carl Chun](https://archive.org/details/diecephalopoden181chun) | Tranh mực biển sâu của chuyến Valdivia, in năm 1910. Hợp nghĩ dáng Bầy Mút, Kẻ Nuốt | Trang không ghi, sách in 1910 |
| [Meta-open-sound](https://github.com/facebookincubator/Meta-open-sound) | Nhạc cụ và tiếng giao diện, 158 MB | Nhạc cụ CC0, bộ Oculus CC BY 4.0 |
| [GPU-GEMS-2D-Fluid](https://github.com/Scrawk/GPU-GEMS-2D-Fluid-Simulation), [URP-WaterShaders](https://github.com/aniruddhahar/URP-WaterShaders), [OpenFlowMap](https://github.com/omid3098/OpenFlowMap) | Unity: chất lỏng 2D, nắng đáy, bản đồ dòng chảy. Đọc công thức | MIT |
| [differential-line](https://github.com/inconvergent/differential-line), [dlaf](https://github.com/fogleman/dlaf), [cymatics](https://github.com/evoluteur/cymatics) | Đường mọc như san hô, nhánh kết tụ, hoa văn do tiếng rung | MIT |
| [FluidSound](https://github.com/kangruix/FluidSound), [godot-procedural-synth](https://github.com/YuriiBishchuk/godot-procedural-synth) | Tiếng bong bóng theo vật lý, máy sinh tiếng trong Godot | MIT |
| [Phù du ISIIS](https://huggingface.co/datasets/dronefreak/ISIIS-Plankton-Luo2018) | 42.564 ảnh phù du chụp trong biển, 108 nhóm. Để chép dáng loài nhỏ | CC BY 4.0, bản chép không chính thức |
| [Tiếng rạn san hô MARRS](https://huggingface.co/datasets/bens-bots/marrs-global-coral-reef-soundscapes) | Tiếng rạn thật khắp thế giới, cho Rìa Rạn Nghìn Màu | CC BY 4.0 |
| [GEBCO](https://www.gebco.net) | Độ sâu đáy biển thật, để lấy hình khe và vực làm map | Phạm vi công cộng, ghi nguồn |

## Đã xem và không lấy

| Nguồn | Vì sao |
|---|---|
| Hình và mô hình trong repo của gdquest | CC BY-NC-SA, ràng buộc cả thứ làm ra từ nó. Chỉ lấy code |
| [jasonwebb](https://github.com/jasonwebb/2d-space-colonization-experiments), cách mọc nhánh như san hô | CC BY-NC-SA. Đọc để hiểu thuật toán rồi tự viết, không chép code |
| Shadertoy, trừ bài ghi rõ giấy phép | Mặc định CC BY-NC-SA |
| [gtibo/VFX-sketchbook](https://github.com/gtibo/VFX-sketchbook-Godot-4.x) | Không ghi giấy phép. Chỉ ngắm |
| [Âm thanh biển của NOAA](https://www.pmel.noaa.gov/acoustics/sounds.html) | Tiếng cá voi và băng rất hay, nhưng trang không ghi điều kiện dùng. Hỏi rõ rồi mới lấy |
| [mint.gg](https://github.com/mintdotgg/free-3d-models) | CC0 nhưng đa số do AI tạo, lệch kiểu hình |
| [fish-gen](https://github.com/JacobKulberg/fish-gen), 47 loài cá tự sinh | Hình điểm ảnh, nhìn ngang. Game vẽ mềm, nhìn từ trên |
| Vòng phép của `set-almios` | Sao sáu cánh và chữ rune là phép thuật, truyện này là biển và máy |
| [vietnamese-traditional-colors-patterns](https://github.com/daichunghy/vietnamese-traditional-colors-patterns) | Chim Lạc và mặt trống vẽ quá sơ, tác giả cũng ghi mã màu chưa kiểm. Lấy ảnh trống thật ở Met |
| [Bộ xương cá voi xanh của bảo tàng London](https://sketchfab.com/3d-models/blue-whale-skeleton-8502dbef80ed4aa688c13c90cb14de73) | CC BY-NC-SA. Dùng bộ của Smithsonian |
| [reef-studio](https://github.com/rgourley/reef-studio), [2d-voronoi](https://github.com/jasonwebb/2d-voronoi-experiments), [Koi](https://github.com/jobtalle/Koi) | Hai cái đầu cấm dùng thương mại, cái sau kèm Commons Clause |
| [WHOI, ảnh phù du và tiếng thú biển Watkins](https://darchive.mblwhoilibrary.org/entities/publication/a9f17365-258a-5820-af23-f634f72f2e5d/full) | Chưa đọc được điều kiện dùng: trang phù du không ghi, trang Watkins đang bảo trì |
| [Godot-2D-Super-Lightning](https://github.com/DeanNevan/Godot-2D-Super-Lightning), [flow map shader](https://github.com/JaccomoLorenz/godot-flow-map-shader) | Viết cho Godot 3 trở về trước, đã có gói mới hơn làm cùng việc |
| Gói trả tiền ở CGTrader, Superhive, Motion Array | Chưa cần, đồ miễn phí đã đủ |
| Mặt biển nhìn từ trên trời (FFT ocean) | Game nằm hẳn dưới nước |
| [Departure Mono bản Việt](https://github.com/tinhtute/vietfont) | Nhiều chữ có dấu như ẻ, ệ, ể hiện thành ô đặc |
| Share Tech Mono, Sometype Mono | Thiếu dấu tiếng Việt |
| [slime-sim-webgpu](https://github.com/SuboptimalEng/slime-sim-webgpu) | CC BY-NC-SA. Dùng Physarum của gl-transitions |
| [CyberBiology/Genesis](https://github.com/CyberBiology/Genesis) | GPL, không chép code được |

## Đáng cân nhắc, cần hỏi trước khi cài

| Công cụ | Được gì |
|---|---|
| [Juicee](https://github.com/Kelpekk/Juicee), MIT | 117 hiệu ứng "đã tay" cho Godot 4. Xét ở Bản 3 |
| [brusverk](https://github.com/joakimeriksson/brusverk), Apache-2.0 | Addon sinh tiếng cho Godot viết bằng Rust. Xét ở Bản 4 |
| [Sozai Search](https://github.com/kanaworksai-hue/sozai-search-mcp), MIT | Cho Claude tự tìm mô hình và vật liệu miễn phí. Xét ở Bản 5 |

## Đã lấy ra dùng

Lấy món nào vào game thì ghi ngay ở đây. Bảng này cũng là trang cảm ơn lúc phát hành.

| Ngày | Món | Từ | Giấy phép | Nằm ở đâu trong game |
|---|---|---|---|---|
| 2026-12-24 | Tiếng kalimba, đàn ống, đàn hạc, ly thủy tinh, vibraphone kéo vĩ | [VCSL](https://github.com/sgossner/VCSL) của Versilian Studios, lấy qua gói `nhac-hush-engine` | CC0 | Nhạc từng phái, `game/art/sound/music/` |
| 2026-12-25 | Tiếng piano và chuông tay (hand chimes) | [VCSL](https://github.com/sgossner/VCSL) của Versilian Studios | CC0 | Nhạc Hàm Cát và Hoa Nọc, `game/art/sound/music/` |
| 2026-12-26 | Ảnh gợn cát bãi biển `aerial_beach_01` | [Poly Haven](https://polyhaven.com/a/aerial_beach_01) | CC0 | Cát của Vũng Ấm, `tools/nen_bien/sand_ripple.webp`, gộp vào `game/art/water/dust.png` |
