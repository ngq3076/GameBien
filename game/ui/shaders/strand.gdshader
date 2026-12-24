shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Thân dài bơi uốn: bầy mút, cá, và Kẻ Nuốt. UV.x chạy từ đầu tới đuôi, UV.y chạy ngang thân.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform int look = 0;          // 0 bầy mút, 1 cá, 2 khổng lồ, 3 vây khổng lồ
uniform float clock = 0.0;
uniform float rim_light = 0.0;   // con đứng gần thì viền thân sáng hơn, để tách khỏi nền tối
uniform vec2 body = vec2(260.0, 16.0);   // dài và nửa bề ngang, để đốm sáng luôn tròn
varying flat float seed;
varying flat float alert;

void vertex() { seed = COLOR.g * 40.0; alert = COLOR.r; }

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
	} else if (look == 1) {
		float scale_ = texture(noise_tex, vec2(u * 2.2, v * 0.6 + seed)).a;
		vec3 back = vec3(0.045, 0.10, 0.125), belly = vec3(0.62, 0.80, 0.82);
		col = mix(back, belly, smoothstep(0.20, 1.0, abs(v)) * (0.45 + 0.55 * scale_) * (0.45 + 0.55 * sun));
		col += vec3(0.55, 0.85, 0.95) * pow(1.0 - round_, 2.0) * 0.55;
		col *= mix(1.0, 0.72, smoothstep(0.55, 0.45, abs(fract(u * 9.0) - 0.5)) * 0.5);
		vec2 eye = vec2((u - 0.120) * body.x, (abs(v) - 0.66) * body.y);
		col = mix(col, vec3(0.012, 0.018, 0.020), smoothstep(4.6, 3.2, length(eye)));
		col += vec3(0.75, 0.95, 1.0) * exp(-dot(eye - vec2(1.0, -1.0), eye - vec2(1.0, -1.0)) / 1.6) * 0.8;
		vec2 cut = vec2((u - 0.45) * body.x, (v - 0.22) * body.y); cut.y += (texture(noise_tex, vec2(u * 3.0, 0.4)).a - 0.5) * 15.0;
		float wound = smoothstep(1.0, 0.35, length(cut / vec2(25.0, 6.0)));
		col = mix(col, mix(vec3(0.62, 0.03, 0.045), vec3(0.16, 0.0, 0.01), smoothstep(0.55, 0.15, length(cut / vec2(25.0, 6.0)))), wound * alert);
		a = mix(1.0, 0.45, smoothstep(0.80, 1.0, u));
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
