shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Thân dài bơi uốn: bầy mút, cá, và Kẻ Nuốt. UV.x chạy từ đầu tới đuôi, UV.y chạy ngang thân.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform int look = 0;          // 0 bầy mút, 1 cá, 2 khổng lồ, 3 vây khổng lồ
uniform float clock = 0.0;
uniform float eaten = 0.0;     // cá: thịt đã bị xé mất bao nhiêu, 1 là trơ xương
uniform float roll = 1.0;      // cá: 0 là nhìn từ trên xuống thấy lưng, 1 là đã lật ngang, thấy cả một bên sườn
uniform float rim_light = 0.0;   // con đứng gần thì viền thân sáng hơn, để tách khỏi nền tối
uniform vec2 body = vec2(260.0, 16.0);   // dài và nửa bề ngang, để đốm sáng luôn tròn
varying flat float seed;
varying flat float alert;
varying flat float fin;

void vertex() { seed = COLOR.g * 40.0; alert = COLOR.r; fin = COLOR.b; }

// Lưng cá nhìn từ trên xuống. across chạy từ mép này qua sống lưng (0) tới mép kia.
vec3 back(float u, float across, vec2 size) {
	vec2 p = vec2(u * size.x, across * size.y * 0.72);
	float grain = texture(noise_tex, vec2(u * 1.3 + 0.2, across * 0.25 + 0.4)).a;
	float mottle = texture(noise_tex, vec2(u * 0.75, across * 0.16 + 0.7)).b;
	float side = abs(across);
	vec3 col = mix(vec3(0.050, 0.120, 0.135), vec3(0.30, 0.42, 0.40), smoothstep(0.15, 1.0, side + (grain - 0.5) * 0.30));
	// Đốm loang màu rỉ hai bên sống lưng
	col = mix(col, vec3(0.46, 0.27, 0.13), smoothstep(0.52, 0.66, mottle + 0.10 * side) * 0.62);
	float on = smoothstep(0.25, 0.31, u) * smoothstep(0.98, 0.88, u);
	vec2 cell = vec2(p.x / 7.0, p.y / 5.6); cell.x += 0.5 * mod(floor(cell.y), 2.0);
	vec2 q = fract(cell) - vec2(0.30, 0.5);
	float lap = smoothstep(0.32, 0.58, length(q * vec2(0.85, 1.0)));
	float shine = fract(sin(dot(floor(cell), vec2(12.9, 78.2))) * 43758.5);
	col *= 1.0 - 0.48 * lap * on;
	col += vec3(0.55, 0.82, 0.80) * pow(shine, 5.0) * (1.0 - lap) * on * 0.50;
	// Sống lưng sẫm, hai bên hắt sáng
	col *= 1.0 - 0.55 * exp(-p.y * p.y / 5.0) * smoothstep(0.16, 0.30, u);
	col += vec3(0.20, 0.34, 0.34) * exp(-pow(side - 0.30, 2.0) * 34.0) * 0.55;
	// Đầu: tấm sọ trơn loang lổ, hai nắp mang cong ra hai bên, hai lỗ mũi
	float face = smoothstep(0.255, 0.215, u - 0.035 * side * side);
	vec3 plate = mix(vec3(0.050, 0.100, 0.105), vec3(0.27, 0.33, 0.29), smoothstep(0.25, 0.80, grain * 0.7 + 0.35 * side));
	plate = mix(plate, vec3(0.40, 0.24, 0.12), smoothstep(0.50, 0.68, mottle + 0.08 * side) * 0.55);
	plate += vec3(0.16, 0.26, 0.26) * exp(-pow(side - 0.42, 2.0) * 26.0) * 0.5;
	col = mix(col, plate, face);
	float lid = p.x - 45.0 - 7.0 * side * side;
	col *= 1.0 - 0.70 * smoothstep(2.6, 0.0, abs(lid)) * smoothstep(0.10, 0.45, side);
	col += vec3(0.42, 0.05, 0.04) * smoothstep(3.0, 0.5, abs(lid - 2.4)) * smoothstep(0.45, 0.9, side) * 0.55;
	col *= 1.0 - 0.45 * face * exp(-p.y * p.y / 9.0) * smoothstep(14.0, 34.0, p.x);
	col *= 1.0 - 0.80 * smoothstep(1.6, 0.8, length(vec2(p.x - 8.0, abs(p.y) - 5.0)));
	return col;
}

// Hàng đèn dọc thân. size là bán kính đốm tính bằng điểm ảnh của biển.
float lights(vec2 p, float count, float row, float size) {
	float along = (fract(p.x * count) - 0.5) * body.x / count;
	return smoothstep(size, size * 0.15, length(vec2(along, (p.y - row) * body.y)));
}

void fragment() {
	float u = UV.x, v = UV.y * 2.0 - 1.0;
	float round_ = sqrt(max(0.0, 1.0 - v * v));
	float edge = smoothstep(1.0, 0.88, abs(v));
	float sun = 0.5 - 0.5 * v;
	vec3 col = vec3(0.0); float a = 0.0;
	if (look == 0) {
		float skin = texture(noise_tex, vec2(u * 2.6 + seed, v * 0.30)).b;
		float rings = 0.70 + 0.30 * sin(u * 150.0);
		vec3 flesh = mix(vec3(0.070, 0.020, 0.030), vec3(0.450, 0.150, 0.155), round_ * (0.30 + 0.80 * skin) * rings);
		float rim = pow(1.0 - round_, 2.0);
		float wave = 0.5 + 0.5 * sin(u * 9.0 - clock * mix(1.1, 7.5, alert) + seed);
		float lamps = max(lights(vec2(u, v), 13.0, 0.52, 4.6), lights(vec2(u, v), 13.0, -0.52, 4.6));
		float vein = exp(-v * v * 30.0) * smoothstep(1.0, 0.1, u);
		col = flesh + vec3(0.88, 0.36, 0.33) * rim * (0.34 + 0.66 * sun);
		col += vec3(1.0, 0.44, 0.36) * lamps * mix(0.45, 1.45, alert) * (0.35 + 0.65 * wave * wave) * smoothstep(0.06, 0.13, u) * smoothstep(1.0, 0.82, u);
		col += vec3(1.0, 0.26, 0.23) * vein * (0.06 + 0.55 * alert * wave);
		// Đầu tù, không mắt: chỉ có hố ngửi ở chót mũi, đỏ lên khi bắt được mùi
		float nose = length(vec2((u - 0.022) * body.x, v * body.y * 0.8));
		col += vec3(1.0, 0.36, 0.30) * exp(-nose * nose / 26.0) * (0.25 + 1.2 * alert);
		col *= mix(1.0, 0.45, smoothstep(9.0, 6.0, abs(nose - 12.0)) * 0.6);
		a = 0.97 * mix(1.0, 0.45, smoothstep(0.72, 1.0, u));
	} else if (look == 1 && fin > 0.25 && fin < 0.75) {
		// Mắt cá lồi ra hai bên đầu khi nhìn từ trên
		vec2 e = vec2(UV.x, UV.y) * 2.0 - 1.0;
		float far = length(e);
		col = mix(vec3(0.10, 0.14, 0.13), vec3(0.86, 0.68, 0.28), smoothstep(0.86, 0.72, far));
		col = mix(col, vec3(0.008, 0.012, 0.016), smoothstep(0.52, 0.42, far));
		col += vec3(0.95) * smoothstep(0.24, 0.10, length(e - vec2(-0.18, -0.24)));
		a = smoothstep(1.0, 0.86, far); col *= a; edge = 1.0;
	} else if (look == 1 && fin > 0.75) {
		// Vây cá: màng trong, tia cứng tỏa ra, mép xơ
		float ray = pow(0.5 + 0.5 * cos(UV.y * 44.0), 2.5);
		float hem = smoothstep(1.02, 0.86, u + (texture(noise_tex, vec2(UV.y * 1.7, u * 0.4 + 0.2)).a - 0.5) * 0.30);
		col = mix(vec3(0.16, 0.25, 0.26), vec3(0.62, 0.66, 0.56), ray) * (1.0 - 0.35 * u) + vec3(0.44, 0.13, 0.07) * (1.0 - u) * 0.55 + vec3(0.30, 0.12, 0.05) * smoothstep(0.7, 0.95, u);
		a = mix(0.95, 0.62, u) * (0.72 + 0.28 * ray) * hem * (1.0 - smoothstep(0.35, 0.8, eaten));
		col *= a; edge = 1.0;
	} else if (look == 1) {
		// Thân cá là một ống tròn quay quanh trục dài. turn là góc từ sống lưng, nên v tính lại thành chỗ trên sườn:
		// âm là sống lưng, dương là bụng. Lật ngang hẳn (roll = 1) thì v giữ nguyên.
		float across = v;
		float turn = asin(clamp(v, -1.0, 1.0)) + roll * PI * 0.5;
		v = -cos(turn);
		vec2 p = vec2(u * body.x, v * body.y);
		float py = p.y * pow(clamp(u / 0.30, 0.0, 1.0), 0.42);
		float grain = texture(noise_tex, vec2(u * 2.0, v * 0.35 + 0.1)).a;
		float pale = smoothstep(-0.75, 0.55, v + (grain - 0.5) * 0.25);
		col = mix(vec3(0.030, 0.085, 0.110), vec3(0.50, 0.62, 0.62), pale);
		col = mix(col, vec3(0.86, 0.86, 0.76), smoothstep(0.35, 0.95, v) * 0.7);
		// Vảy xếp lợp, hàng nọ lệch hàng kia
		vec2 cell = vec2(p.x / 6.4, p.y / 5.2); cell.x += 0.5 * mod(floor(cell.y), 2.0);
		vec2 q = fract(cell) - vec2(0.30, 0.5);
		float lap = smoothstep(0.34, 0.60, length(q * vec2(0.85, 1.0)));
		float on = smoothstep(0.23, 0.29, u) * smoothstep(0.97, 0.88, u);
		float shine = fract(sin(dot(floor(cell), vec2(12.9, 78.2))) * 43758.5);
		col *= 1.0 - 0.50 * lap * on;
		col += vec3(0.50, 0.78, 0.80) * pow(shine, 6.0) * (1.0 - lap) * on * 0.55 * smoothstep(-0.6, 0.1, v);
		col *= 1.0 - 0.42 * smoothstep(0.25, 0.75, sin(u * 40.0 + grain * 3.0)) * smoothstep(0.35, -0.5, v) * on;
		col += vec3(0.75, 0.34, 0.26) * exp(-pow((v + 0.10 + 0.10 * sin(u * 3.0)) * 9.0, 2.0)) * on * 0.30;
		// Nắp mang, miệng, mắt
		float gill = u - (0.245 - 0.075 * v * v);
		col *= 1.0 - 0.75 * smoothstep(0.014, 0.0, abs(gill));
		col += vec3(0.55, 0.06, 0.05) * smoothstep(0.030, 0.006, gill) * smoothstep(-0.002, 0.004, gill) * smoothstep(0.9, 0.5, abs(v));
		col += vec3(0.40, 0.55, 0.55) * smoothstep(0.016, 0.004, abs(gill + 0.022)) * 0.35;
		// Xương nắp mang và má: tấm gồ ghề, lốm đốm
		float face = smoothstep(0.24, 0.20, u + 0.075 * v * v);
		col = mix(col, col * (0.45 + 1.0 * grain) * vec3(1.0, 0.94, 0.84), face);
		col *= 1.0 - 0.45 * face * smoothstep(1.6, 0.4, abs(length(vec2((u - 0.10) * body.x, py + 1.0)) - 15.0));
		col *= 1.0 - 0.55 * face * smoothstep(-2.0, -15.0, py);
		float slit = abs(py - 4.0 - 0.05 * p.x * p.x * 0.6);
		col *= 1.0 - 0.92 * smoothstep(1.9, 0.7, slit) * smoothstep(12.5, 10.5, p.x);
		col += vec3(0.42, 0.30, 0.26) * smoothstep(1.4, 0.4, abs(slit - 2.4)) * smoothstep(12.0, 9.0, p.x) * 0.5;
		vec2 eye = vec2((u - 0.118) * body.x, py + 6.0);
		float far = length(eye);
		col = mix(col, vec3(0.80, 0.66, 0.30), smoothstep(6.6, 5.6, far));
		col = mix(col, vec3(0.010, 0.014, 0.018), smoothstep(4.0, 3.0, far) + 0.8 * smoothstep(1.0, 0.0, abs(far - 6.4)));
		col += vec3(0.95) * smoothstep(1.7, 0.7, length(eye - vec2(1.2, -1.4)));
		col += vec3(0.45, 0.70, 0.75) * pow(1.0 - round_, 3.0) * 0.40 * sun;
		// Vết cắn ở sườn: mép xơ, thịt đỏ, lộ ba cái xương sườn
		vec2 cut = vec2((u - 0.54) * body.x, (v - 0.34) * body.y);
		float rag = (texture(noise_tex, p * 0.035).a - 0.45) * 15.0;
		float gash = length(cut * vec2(0.62, 1.0)) + rag;
		float raw = smoothstep(14.5, 12.0, gash) * alert;
		float rib = smoothstep(2.0, 0.9, abs(mod(p.x + v * 5.0, 8.0) - 4.0));
		vec3 meat = mix(vec3(0.46, 0.036, 0.040), vec3(0.10, 0.004, 0.010), smoothstep(10.0, 3.0, gash));
		meat = mix(meat, vec3(0.88, 0.74, 0.62), rib * smoothstep(10.0, 6.0, gash) * 0.85);
		col = mix(mix(col, vec3(0.30, 0.020, 0.028), smoothstep(26.0, 13.0, gash) * 0.65 * alert), meat, raw);
		// Còn chưa lật thì thấy lưng
		float seen = (1.0 - smoothstep(0.35, 0.95, roll)) * smoothstep(1.50, 1.25, abs(turn));
		vec3 top = back(u, sin(turn), body) * (0.45 + 0.75 * round_) + vec3(0.42, 0.66, 0.68) * pow(1.0 - round_, 2.4) * (0.35 + 0.40 * sun);
		vec2 bite = vec2((u - 0.55) * body.x, (sin(turn) - 0.66) * body.y * 0.72);
		float torn = length(bite * vec2(0.50, 1.0)) + rag * 0.55;
		top = mix(top, vec3(0.26, 0.020, 0.028), smoothstep(17.0, 8.0, torn) * 0.72 * alert);
		top = mix(top, mix(vec3(0.50, 0.050, 0.045), vec3(0.10, 0.004, 0.010), smoothstep(7.5, 3.0, torn)), smoothstep(9.0, 7.4, torn) * alert);
		col = mix(col, top, seen);
		a = 1.0;
		// Bị xé: thịt mất dần từ vết cắn ra hai đầu, còn lại bộ xương
		float tear = texture(noise_tex, p * 0.016 + 0.3).a * 0.55 + texture(noise_tex, p * 0.05).a * 0.25 + 0.55 * length((vec2(u, v * 0.3) - vec2(0.54, 0.05)) * vec2(1.7, 1.0));
		float gone = smoothstep(0.015, -0.015, tear - eaten * 1.35 + 0.02) * step(0.001, eaten) * smoothstep(0.15, 0.27, u);
		float lip = smoothstep(0.16, 0.0, tear - eaten * 1.35) * step(0.001, eaten) * smoothstep(0.20, 0.27, u);
		col = mix(col, vec3(0.55, 0.035, 0.04), lip);
		// Đầu trơ thành sọ, hốc mắt đen
		float skull = smoothstep(0.55, 1.0, eaten) * smoothstep(0.27, 0.22, u);
		vec3 dry = mix(vec3(0.34, 0.22, 0.17), vec3(0.80, 0.72, 0.58), smoothstep(0.25, 0.7, grain)) * (0.45 + 0.55 * round_);
		dry *= 1.0 - 0.95 * smoothstep(7.2, 5.6, far);
		dry *= 1.0 - 0.9 * smoothstep(2.2, 0.8, slit) * smoothstep(15.0, 11.0, p.x);
		col = mix(col, dry, skull);
		float spine = smoothstep(3.0, 1.8, abs(p.y + 2.0) - 0.9 * step(0.5, fract(p.x / 7.0)));
		float ribs = smoothstep(1.9, 0.8, abs(mod(p.x + abs(v) * 11.0, 8.5) - 4.25)) * smoothstep(0.92, 0.80, abs(v)) * smoothstep(0.90, 0.62, u);
		float bone = max(spine, ribs);
		col = mix(col, mix(vec3(0.84, 0.76, 0.62), vec3(0.50, 0.06, 0.05), 0.45 * grain) * bone, gone);
		a = mix(a, bone, gone);
	} else if (look == 2) {
		vec2 at = vec2(u * body.x / 900.0, v * body.y / 900.0);
		float skin = texture(noise_tex, at + 0.3).b * 0.6 + texture(noise_tex, at * 3.6).a * 0.4;
		float ridge = exp(-v * v * 260.0) * (0.5 + 0.5 * sin(u * body.x / 9.0));
		col = mix(vec3(0.006, 0.016, 0.024), vec3(0.125, 0.270, 0.325), round_ * smoothstep(0.28, 0.82, skin) * (0.30 + 0.70 * sun));
		col += vec3(0.10, 0.30, 0.37) * pow(1.0 - round_, 2.2) * (0.22 + 0.95 * sun * sun) + vec3(0.05, 0.13, 0.16) * ridge;
		col += vec3(0.16, 0.44, 0.52) * smoothstep(0.80, 0.97, abs(v)) * rim_light + vec3(0.030, 0.070, 0.085) * round_ * rim_light;
		float beat = 0.45 + 0.55 * sin(clock * 0.9 - u * 16.0);
		float rows = max(lights(vec2(u, v), 34.0, 0.60, 10.5), lights(vec2(u, v), 34.0, -0.60, 10.5));
		rows = max(rows, max(lights(vec2(u + 0.0147, v), 34.0, 0.34, 5.5), lights(vec2(u + 0.0147, v), 34.0, -0.34, 5.5)) * 0.75);
		float halo = max(lights(vec2(u, v), 34.0, 0.60, 46.0), lights(vec2(u, v), 34.0, -0.60, 46.0));
		float where = smoothstep(0.075, 0.11, u) * smoothstep(1.0, 0.75, u);
		col += (vec3(0.62, 0.92, 1.0) * rows * 1.15 + vec3(0.10, 0.34, 0.44) * halo * 0.50) * max(beat, 0.08) * where;
		float cut = sin((u * body.x - abs(v) * 62.0) / 7.6);
		float gill = smoothstep(0.62, 1.0, cut) * smoothstep(0.112, 0.124, u) * smoothstep(0.196, 0.184, u) * smoothstep(0.22, 0.38, abs(v)) * smoothstep(0.96, 0.80, abs(v));
		col += vec3(1.0, 0.16, 0.13) * gill * 0.75 * (0.55 + 0.45 * sin(clock * 0.9));
		float jaw = smoothstep(5.0, 0.0, abs((u - 0.013 - 0.016 * (1.0 - v * v)) * body.x)) * smoothstep(0.92, 0.70, abs(v));
		col += vec3(0.16, 0.36, 0.42) * jaw * 0.55;
		a = 1.0;
	} else {
		// Vây: màng mỏng, gân tỏa, mép rách
		float ray = pow(0.5 + 0.5 * sin(v * 26.0 + sin(u * 3.0) * 1.2), 3.0);
		float tear = texture(noise_tex, vec2(v * 0.9 + seed, u * 0.35)).b;
		float hem = smoothstep(1.0, 0.80, u + (tear - 0.5) * 0.36);
		col = vec3(0.012, 0.034, 0.045) + vec3(0.05, 0.15, 0.18) * ray * (1.0 - u * 0.6) + vec3(0.12, 0.42, 0.50) * smoothstep(0.55, 1.0, u) * hem * 0.24;
		a = mix(0.92, 0.42, u) * hem; col *= hem;
	}
	COLOR = vec4(col * edge, a * edge) * COLOR.a;
}
