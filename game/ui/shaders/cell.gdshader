shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Một tế bào sống: thân trong và tối, mép bắt sáng, nhân ấm phát sáng, lông rung quanh thân.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform vec2 heading = vec2(1.0, 0.0);
uniform float speed = 0.0;      // 0 đứng yên, 1 bơi hết sức
uniform float pinch = 0.0;      // 0 một con, 1 vừa tách xong
uniform float pulse = 0.0;      // chớp sáng khi ăn
uniform float fear = 0.0;       // co lại khi có kẻ săn kề bên
uniform float leader = 0.0;
uniform float lance = 0.0;      // phái Mũi Lao: ngọn lao dài trước đầu
uniform float root = 0.0;       // phái Rễ Xương: chùm rễ trắng ngà sau thân
uniform int form = 0;           // dáng của đầu đàn: 1 con thoi có đuôi, 2 ba thùy, 3 sao gai

float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	vec2 side = vec2(-heading.y, heading.x);
	vec2 q = vec2(dot(p, heading), dot(p, side));
	q.x /= 1.0 + 0.26 * speed; q.y *= 1.0 + 0.20 * speed;
	q *= 1.0 + 0.14 * fear;
	float thoi = form == 1 ? leader : 0.0, thuy = form == 2 ? leader : 0.0, gai = form == 3 ? leader : 0.0;
	vec2 tail = q;
	q *= mix(vec2(1.0), vec2(0.80, 1.55), thoi);
	float ang = atan(q.y, q.x);
	vec2 dir = vec2(cos(ang), sin(ang));
	float lump = (texture(noise_tex, dir * 0.10 + vec2(seed * 0.31, clock * 0.021)).r - 0.5) * 0.20 + 0.007 * sin(ang * 3.0 + clock * 1.3 + seed);
	float r = 0.40 + lump + 0.008 * sin(clock * 2.1 + seed);
	r += thuy * (0.105 * cos(ang * 3.0) - 0.02);
	r += gai * (0.30 * pow(0.5 + 0.5 * cos(ang * 7.0 + 0.10 * sin(clock * 1.7 + seed)), 7.0) - 0.075);
	float gap = 0.30 * pinch, rr = r * mix(1.0, 0.80, pinch);
	float d = smin(length(q - vec2(gap, 0.0)) - rr, length(q + vec2(gap, 0.0)) - rr, 0.10 * (1.0 - pinch) + 0.012);
	vec2 local = q - vec2(q.x > 0.0 ? gap : -gap, 0.0);
	float inside = smoothstep(0.012, -0.012, d);
	float deep = clamp(-d / r, 0.0, 1.0);
	float out_ = max(d, 0.0) ;
	float sun = clamp(0.5 + 0.5 * dot(normalize(p + 1e-4), normalize(vec2(-0.6, -0.8))), 0.0, 1.0);
	vec3 gold = vec3(1.0, 0.68, 0.28), pale = vec3(0.70, 0.95, 1.0), teal = vec3(0.06, 0.36, 0.44);

	// Thân trong: nước bên trong tối hơn ngoài, nên cả con nổi lên khỏi nền
	vec3 col = vec3(0.004, 0.030, 0.042) * inside;
	float a = inside * 0.70 + exp(-out_ * 15.0) * (1.0 - inside) * 0.42;
	float shell = pow(1.0 - deep, 3.2) * inside;
	col += mix(teal, vec3(0.22, 0.72, 0.84), sun) * shell * 0.75;
	vec2 swirl = local * 1.1 + vec2(cos(clock * 0.21 + seed), sin(clock * 0.17 + seed)) * 0.30;
	float grain = texture(noise_tex, swirl * 0.62 + seed * 0.137).b * 0.62 + texture(noise_tex, swirl * 1.9 - clock * 0.010).a * 0.46;
	col += vec3(0.16, 0.42, 0.42) * smoothstep(0.46, 0.80, grain) * inside * (0.25 + 0.75 * deep) * 0.55;

	// Không bào: vài bong bóng có mép sáng
	for (int i = 0; i < 5; i++) {
		float k = float(i) * 1.2566 + seed * 1.7; float orbit = 0.215 + 0.045 * sin(k * 3.1 + seed);
		vec2 o = vec2(cos(k + clock * 0.07), sin(k + clock * 0.07)) * orbit;
		float b = length(local - o) - (0.030 + 0.022 * (0.5 + 0.5 * sin(k * 5.0)));
		col += (vec3(0.45, 0.82, 0.86) * exp(-abs(b) * 120.0) * 0.42 + vec3(0.02, 0.09, 0.10) * smoothstep(0.01, -0.01, b)) * inside;
	}
	// Hạt dự trữ, vàng và nhỏ
	for (int i = 0; i < 7; i++) {
		float k = float(i) * 2.399 + seed * 2.9; float orbit = 0.13 + 0.17 * fract(k * 0.618);
		vec2 o = vec2(cos(k - clock * 0.13), sin(k - clock * 0.11)) * orbit;
		col += gold * inside * exp(-length(local - o) * 88.0) * (0.75 + 0.6 * pulse);
	}

	// Nhân ấm: thứ người chơi nhận ra mình
	vec2 core = vec2(0.040 * sin(clock * 0.7 + seed), 0.034 * cos(clock * 0.6 + seed));
	vec2 seat = local - core;
	seat *= mix(vec2(1.0), vec2(0.62, 1.05), thoi);
	float n = length(seat);
	if (thuy > 0.0) {
		// Ba nhân, mỗi thùy một nhân
		float third = 6.28319 / 3.0, near = floor(atan(seat.y, seat.x) / third + 0.5) * third;
		n = mix(n, length(seat - vec2(cos(near), sin(near)) * 0.19) * 1.25, thuy);
	}
	// Nhân hình vòng
	n = mix(n, abs(length(seat) - 0.135) * 2.1, gai);
	float beat = 0.5 + 0.5 * sin(clock * 2.4 + seed);
	float ball = smoothstep(0.128, 0.108, n);
	float skin_n = texture(noise_tex, (local - core) * 1.7 + seed).b;
	col = mix(col, vec3(0.62, 0.27, 0.06) + vec3(0.55, 0.38, 0.17) * smoothstep(0.13, 0.0, n) + vec3(0.22, 0.13, 0.05) * (skin_n - 0.4), ball * inside);
	col += gold * inside * exp(-abs(n - 0.118) * 95.0) * 0.55;
	col += vec3(1.0, 0.90, 0.66) * inside * exp(-dot(local - core - vec2(-0.022, -0.026), local - core - vec2(-0.022, -0.026)) * 900.0) * (0.95 + 0.55 * leader) * (1.0 - thuy - gai);
	col += gold * inside * exp(-n * n * 26.0) * (0.30 + 0.12 * beat + 1.25 * pulse);

	// Màng: một nét mảnh sáng về phía nắng, một nét mờ bên trong, một đốm bóng
	col += mix(vec3(0.16, 0.55, 0.64), vec3(0.86, 1.0, 1.0), sun * sun) * smoothstep(0.020, 0.0, abs(d + 0.002)) * (0.50 + 0.62 * sun);
	col += pale * smoothstep(0.016, 0.0, abs(d + 0.042)) * 0.16 * (0.3 + sun);
	col += vec3(0.9, 1.0, 1.0) * inside * smoothstep(0.075, 0.0, length((local - vec2(-0.19, -0.24) * r / 0.40) * mat2(vec2(0.80, 0.60), vec2(-0.96, 1.28)))) * 0.42;

	// Lông rung: 60 sợi, sóng chạy vòng quanh thân
	float turn = ang / 6.28319 * 60.0; float id = floor(turn), f = fract(turn) - 0.5;
	float reach = (0.105 + 0.022 * sin(id * 2.4 + seed)) * (1.0 + 0.35 * speed);
	f += 0.34 * sin(id * 0.63 - clock * (5.0 + 8.0 * speed)) * out_ / reach;
	float hair = smoothstep(0.20, 0.02, abs(f)) * smoothstep(reach, 0.0, out_) * smoothstep(-0.006, 0.004, d) * (1.0 - pinch * 0.6);
	col += mix(vec3(0.35, 0.72, 0.78), vec3(0.85, 1.0, 1.0), sun) * hair * 0.62;

	// Hai đuôi dài của con thoi, quẫy sau thân
	if (thoi > 0.0) {
		float back = clamp((-tail.x - 0.42) / 0.50, 0.0, 1.0);
		float sway = 0.085 * back * sin(back * 7.0 - clock * (3.4 + 5.0 * speed) + seed);
		float strand = min(abs(tail.y - sway - 0.15 * back), abs(tail.y - sway + 0.15 * back));
		float lash = smoothstep(0.030 * (1.15 - back), 0.004, strand) * smoothstep(0.46, 0.50, -tail.x) * smoothstep(1.0, 0.86, back) * thoi;
		col += mix(vec3(0.22, 0.62, 0.70), pale, sun) * lash * 0.95;
		a = max(a, lash * 0.6);
	}

	// Ngọn lao, nhọn dần, có một sống sáng ở giữa
	if (lance > 0.0) {
		float along = (tail.x - 0.36) / (0.54 * lance);
		float wide = 0.062 * (1.0 - clamp(along, 0.0, 1.0));
		float blade = smoothstep(wide + 0.010, wide - 0.006, abs(tail.y)) * step(0.0, along) * step(along, 1.0);
		vec3 steel = mix(vec3(0.55, 0.86, 0.92), vec3(1.0, 0.94, 0.78), smoothstep(wide, 0.0, abs(tail.y)));
		col = mix(col, steel, blade * 0.92);
		a = max(a, blade * 0.9);
	}
	// Chùm rễ: sáu sợi xòe ra phía sau, uốn chậm
	if (root > 0.0) {
		for (int i = 0; i < 6; i++) {
			float way = 3.14159 + (float(i) - 2.5) * 0.43;
			vec2 out_dir = vec2(cos(way), sin(way));
			float along = (dot(tail, out_dir) - 0.34) / (0.52 * root);
			float bend = 0.060 * along * sin(along * 6.0 - clock * 1.5 + float(i) * 1.9);
			float off = abs(dot(tail, vec2(-out_dir.y, out_dir.x)) - bend);
			float strand = smoothstep(0.034 * (1.12 - clamp(along, 0.0, 1.0)), 0.004, off) * step(0.0, along) * step(along, 1.0);
			col = mix(col, vec3(0.98, 0.93, 0.80), strand * 0.85);
			a = max(a, strand * 0.85);
		}
	}

	// Quầng sáng ra nước
	col += gold * (exp(-out_ * 8.5) * 0.150 + exp(-out_ * 3.2) * 0.075) * (1.0 - inside) * (0.8 + 0.9 * pulse + 0.35 * leader);
	float fade = smoothstep(1.0, 0.70, length(p));
	COLOR = vec4(col, clamp(a, 0.0, 0.9)) * fade * COLOR.a;
}
