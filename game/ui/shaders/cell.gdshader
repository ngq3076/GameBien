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
uniform float crawler = 0.0;    // thân Trườn: dẹt, dài, có chân
uniform float dome = 0.0;       // thân Vòm: mũ dù phía trước, tua phía sau
uniform float glider = 0.0;     // thân Lướt: hai cánh vây hai bên
uniform float carapace = 0.0;     // phái Mai Đá: mũ hóa thành mai nhiều tấm
uniform float maw = 0.0;        // phái Hàm Cát: cặp hàm cong có răng cưa trước đầu, thêm râu dò
uniform float bloom = 0.0;      // phái Hoa Nọc: vòng tua hải quỳ quanh thân, đầu tua sáng tím
uniform int form = 0;           // dáng của đầu đàn: 1 con thoi có đuôi, 2 ba thùy, 3 sao gai

float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	if (dot(p, p) >= 1.0) { discard; }
	vec2 side = vec2(-heading.y, heading.x);
	vec2 q = vec2(dot(p, heading), dot(p, side));
	q.x /= 1.0 + 0.26 * speed; q.y *= 1.0 + 0.20 * speed;
	q *= 1.0 + 0.14 * fear;
	float thoi = form == 1 ? leader : 0.0, thuy = form == 2 ? leader : 0.0, gai = form == 3 ? leader : 0.0;
	vec2 tail = q;
	q *= mix(vec2(1.0), vec2(0.80, 1.55), thoi);
	q *= mix(vec2(1.0), vec2(0.86, 1.22), crawler);
	q *= mix(vec2(1.0), vec2(1.16, 0.98), dome);
	q *= mix(vec2(1.0), vec2(0.90, 1.30), glider);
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
	// Ruột chỉ tính ở trong thân. Phần lớn ô vuông là nước quanh thân, tính cả ở đó thì phí
	if (inside > 0.0) {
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

	}

	// Màng: một nét mảnh sáng về phía nắng, một nét mờ bên trong, một đốm bóng
	col += mix(vec3(0.16, 0.55, 0.64), vec3(0.86, 1.0, 1.0), sun * sun) * smoothstep(0.020, 0.0, abs(d + 0.002)) * (0.50 + 0.62 * sun);
	col += pale * smoothstep(0.016, 0.0, abs(d + 0.042)) * 0.16 * (0.3 + sun);
	col += vec3(0.9, 1.0, 1.0) * inside * smoothstep(0.075, 0.0, length((local - vec2(-0.19, -0.24) * r / 0.40) * mat2(vec2(0.80, 0.60), vec2(-0.96, 1.28)))) * 0.42;

	// Lông rung: 60 sợi, sóng chạy vòng quanh thân
	if (d > -0.006 && out_ < 0.18) {
		float turn = ang / 6.28319 * 60.0; float id = floor(turn), f = fract(turn) - 0.5;
		float reach = (0.105 + 0.022 * sin(id * 2.4 + seed)) * (1.0 + 0.35 * speed);
		f += 0.34 * sin(id * 0.63 - clock * (5.0 + 8.0 * speed)) * out_ / reach;
		float hair = smoothstep(0.20, 0.02, abs(f)) * smoothstep(reach, 0.0, out_) * smoothstep(-0.006, 0.004, d) * (1.0 - pinch * 0.6);
		col += mix(vec3(0.35, 0.72, 0.78), vec3(0.85, 1.0, 1.0), sun) * hair * 0.62;
	}

	// Hai đuôi dài của con thoi, quẫy sau thân
	if (thoi > 0.0) {
		float back = clamp((-tail.x - 0.42) / 0.50, 0.0, 1.0);
		float sway = 0.085 * back * sin(back * 7.0 - clock * (3.4 + 5.0 * speed) + seed);
		float strand = min(abs(tail.y - sway - 0.15 * back), abs(tail.y - sway + 0.15 * back));
		float lash = smoothstep(0.030 * (1.15 - back), 0.004, strand) * smoothstep(0.46, 0.50, -tail.x) * smoothstep(1.0, 0.86, back) * thoi;
		col += mix(vec3(0.22, 0.62, 0.70), pale, sun) * lash * 0.95;
		a = max(a, lash * 0.6);
	}

	// Chân của Trườn: năm đôi, bước so le, khớp gập về phía sau
	if (crawler > 0.0) {
		for (int i = 0; i < 5; i++) {
			float x = 0.24 - 0.13 * float(i);
			float s = sign(tail.y);
			float step_ = sin(clock * (2.2 + 7.0 * speed) + float(i) * 1.9 + (s > 0.0 ? 0.0 : 3.14159));
			vec2 hip = vec2(x, s * 0.25), knee = hip + vec2(0.05 * step_ + 0.02, s * 0.17) * crawler, foot = knee + vec2(0.05 * step_ - 0.07, s * 0.13) * crawler;
			vec2 e1 = knee - hip, w1 = tail - hip, e2 = foot - knee, w2 = tail - knee;
			float t1 = clamp(dot(w1, e1) / dot(e1, e1), 0.0, 1.0), t2 = clamp(dot(w2, e2) / dot(e2, e2), 0.0, 1.0);
			float limb = max(smoothstep(0.030 - 0.007 * t1, 0.010, length(w1 - e1 * t1)), smoothstep(0.022 - 0.012 * t2, 0.006, length(w2 - e2 * t2)));
			limb *= crawler * (1.0 - inside * 0.75);
			col = mix(col, mix(vec3(0.16, 0.46, 0.50), vec3(0.78, 0.96, 0.94), sun), limb * 0.88);
			a = max(a, limb * 0.85);
		}
		// Đốt lưng
		float ribs = smoothstep(0.55, 1.0, sin(tail.x * 34.0 + 0.8)) * smoothstep(0.26, 0.05, abs(tail.y)) * inside * crawler;
		col += vec3(0.30, 0.55, 0.52) * ribs * 0.35;
	}
	// Mũ dù của Vòm: vành dày phía trước, mép lượn sóng, tua mềm phía sau
	if (dome > 0.0) {
		float way = atan(tail.y, tail.x), far = length(tail);
		float hood = 0.52 + 0.018 * sin(way * 14.0 + clock * 1.6) + 0.02 * sin(clock * 1.9 + seed);
		float arc = smoothstep(1.95, 1.55, abs(way));
		float cap = smoothstep(hood + 0.008, hood - 0.008, far) * smoothstep(0.36, 0.42, far) * arc * dome;
		vec3 silk = mix(vec3(0.10, 0.40, 0.46), vec3(0.62, 0.94, 0.95), pow(clamp((far - 0.38) / 0.15, 0.0, 1.0), 2.0)) + vec3(0.18, 0.22, 0.20) * smoothstep(0.7, 1.0, sin(way * 22.0));
		col = mix(col, silk * (0.55 + 0.6 * sun), cap * 0.80);
		a = max(a, cap * 0.78);
		for (int i = 0; i < 5; i++) {
			float along = clamp((-tail.x - 0.30) / 0.55, 0.0, 1.0);
			float lane = (float(i) - 2.0) * 0.125 * (1.0 - 0.25 * along) + 0.045 * along * sin(along * 7.0 - clock * 2.2 + float(i) * 1.4);
			float frond = smoothstep(0.006 + 0.016 * (1.0 - along), 0.002, abs(tail.y - lane)) * step(0.30, -tail.x) * smoothstep(1.0, 0.80, along) * dome * (1.0 - inside);
			col = mix(col, vec3(0.45, 0.82, 0.86), frond * 0.75);
			a = max(a, frond * 0.7);
		}
	}
	// Cánh của Lướt: hai vây tam giác quét ra sau, vỗ chậm, có gân
	if (glider > 0.0) {
		float up = abs(tail.y), flap = 1.0 + 0.10 * sin(clock * (2.0 + 4.0 * speed) + seed);
		float span = clamp((up - 0.20) / (0.54 * flap * glider), 0.0, 1.0);
		float lead = 0.20 - 0.46 * span * span, trail_ = -0.16 - 0.11 * span - 0.24 * span * (1.0 - span);
		float wing = smoothstep(lead + 0.010, lead - 0.010, tail.x) * smoothstep(trail_ - 0.010, trail_ + 0.012, tail.x) * step(0.20, up) * step(up, 0.20 + 0.54 * flap * glider) * (1.0 - inside * 0.8);
		float vein = smoothstep(0.75, 1.0, sin((tail.x - lead) * 46.0));
		col = mix(col, mix(vec3(0.05, 0.30, 0.40), vec3(0.42, 0.86, 0.94), sun * 0.7 + 0.3 * span) + vec3(0.25, 0.35, 0.35) * vein, wing * 0.78);
		col += pale * smoothstep(0.030, 0.0, abs(tail.x - lead)) * wing * 0.7;
		a = max(a, wing * 0.74);
	}
	// Mai Đá: các tấm xám úp lên lưng, khe giữa các tấm ánh vàng của nhân
	if (carapace > 0.0) {
		float far = length(tail * vec2(0.96, 1.0)), way = atan(tail.y, tail.x);
		float ring = floor(clamp(far / 0.185, 0.0, 2.99));
		float parts = ring < 0.5 ? 1.0 : (ring < 1.5 ? 6.0 : 11.0);
		float cut = abs(fract(way / 6.28319 * parts + ring * 0.5) - 0.5) * 6.28319 / parts * far;
		float seam = min(ring < 0.5 ? 1.0 : (3.14159 / parts * far - cut), min(abs(far - 0.185), min(abs(far - 0.37), abs(far - 0.555))));
		float mai = smoothstep(0.560, 0.545, far + 0.012 * cos(way * 11.0)) * carapace;
		float cell_id = ring * 13.0 + floor(way / 6.28319 * parts + ring * 0.5);
		float stone_n = texture(noise_tex, tail * 1.3 + cell_id * 0.37).b;
		vec3 stone = mix(vec3(0.13, 0.17, 0.19), vec3(0.56, 0.62, 0.62), clamp(0.20 + 0.55 * sun + 0.55 * (stone_n - 0.5) + 0.12 * sin(cell_id * 5.1), 0.0, 1.0));
		stone += vec3(0.75, 0.85, 0.85) * smoothstep(0.030, 0.012, seam) * smoothstep(0.004, 0.014, seam) * sun * 0.45;
		stone = mix(gold * (0.85 + 0.7 * pulse), stone, smoothstep(0.003, 0.016, seam));
		col = mix(col, stone, mai * mix(0.90, 0.62, smoothstep(0.17, 0.05, far)));
		a = max(a, mai * 0.92);
	}

	// Ngọn lao, nhọn dần, có một sống sáng ở giữa
	if (lance > 0.0) {
		float along = (tail.x - 0.36) / (0.54 * lance);
		float wide = 0.062 * (1.0 - clamp(along, 0.0, 1.0)) * smoothstep(-0.02, 0.20, along);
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

	// Hàm Cát: cặp hàm há rồi khép rất chậm, răng cưa ở mép trong. Năm sợi râu có khoang thò ra dò
	if (maw > 0.0) {
		for (int i = 0; i < 5; i++) {
			float way = (float(i) - 2.0) * 0.40;
			vec2 out_dir = vec2(cos(way), sin(way));
			float along = (dot(tail, out_dir) - 0.36) / (0.46 * maw);
			float bend = 0.050 * along * sin(along * 5.0 - clock * 1.9 + float(i) * 2.3);
			float off = abs(dot(tail, vec2(-out_dir.y, out_dir.x)) - bend);
			float feeler = smoothstep(0.017 * (1.2 - clamp(along, 0.0, 1.0)), 0.003, off) * step(along, 1.0) * smoothstep(0.0, 0.12, along) * (1.0 - inside * 0.9);
			col = mix(col, mix(vec3(0.34, 0.17, 0.12), vec3(1.0, 0.86, 0.66), step(0.5, fract(along * 4.0))), feeler * 0.85);
			a = max(a, feeler * 0.8);
		}
		float t = clamp((tail.x - 0.30) / (0.56 * maw), 0.0, 1.0), open = 0.80 + 0.20 * sin(clock * 0.9 + seed);
		float arc = 0.07 + 0.27 * open * sin(2.9 * t);
		float slope = 0.27 * open * 2.9 * cos(2.9 * t) / 0.56;
		float off = (abs(tail.y) - arc) / sqrt(1.0 + slope * slope);
		float wide = 0.060 * (1.0 - t * t) + 0.004;
		float saw = 0.030 * abs(fract(t * 6.5) - 0.5) * 2.0 * smoothstep(0.12, 0.30, t);
		float jaw = smoothstep(wide + 0.008, wide - 0.006, off) * smoothstep(-wide - saw - 0.008, -wide - saw + 0.006, off) * smoothstep(0.30, 0.42, tail.x) * step(tail.x, 0.30 + 0.56 * maw);
		vec3 horn = mix(vec3(0.20, 0.09, 0.07), vec3(1.0, 0.83, 0.58), clamp(0.25 + 0.50 * sun + 0.55 * off / wide, 0.0, 1.0));
		horn += vec3(1.0, 0.95, 0.85) * smoothstep(0.012, 0.0, abs(off - wide * 0.45)) * 0.35;
		col = mix(col, horn, jaw * 0.95);
		a = max(a, jaw * 0.94);
	}
	// Hoa Nọc: mười tám tua vòng quanh thân, vẫy so le theo nước, đầu tua phình và sáng
	if (bloom > 0.0) {
		float way = atan(tail.y, tail.x) / 6.28319 * 18.0, far = length(tail);
		float id = floor(way), along = clamp((far - 0.40) / ((0.40 + 0.07 * sin(id * 2.7)) * bloom), 0.0, 1.2);
		float sway = 0.30 * along * sin(along * 3.2 - clock * 1.7 + id * 1.3);
		float off = abs(fract(way) - 0.5 + sway) * 6.28319 / 18.0 * far;
		float wide = 0.030 * (1.0 - 0.62 * along) + 0.020 * exp(-(along - 0.90) * (along - 0.90) * 160.0);
		float arm = smoothstep(wide + 0.007, wide - 0.006, off) * step(0.40, far) * smoothstep(0.0, 0.16, along) * step(along, 1.0) * (1.0 - inside * 0.85);
		float tip = smoothstep(0.62, 0.95, along);
		vec3 flesh = mix(vec3(0.16, 0.30, 0.42), vec3(0.62, 0.42, 0.86), along) * (0.65 + 0.6 * sun);
		flesh = mix(flesh, vec3(0.97, 0.86, 1.0), tip) + vec3(0.30, 0.22, 0.40) * smoothstep(wide, 0.0, off) * 0.5;
		col = mix(col, flesh, arm * 0.92);
		a = max(a, arm * 0.88);
		col += vec3(0.62, 0.40, 0.95) * exp(-(along - 0.90) * (along - 0.90) * 60.0) * exp(-off * 26.0) * bloom * 0.30 * step(0.40, far) * step(along, 1.19);
	}

	// Quầng sáng ra nước
	col += gold * (exp(-out_ * 8.5) * 0.150 + exp(-out_ * 3.2) * 0.075) * (1.0 - inside) * (0.8 + 0.9 * pulse + 0.35 * leader);
	float fade = smoothstep(1.0, 0.70, length(p));
	COLOR = vec4(col, clamp(a, 0.0, 0.9)) * fade * COLOR.a;
}
