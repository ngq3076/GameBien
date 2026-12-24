shader_type canvas_item;
// Miệng Kẻ Nuốt nhìn từ trên xuống. Trục x chỉ ra phía trước mõm, mọi số đo tính bằng đơn vị của biển.
// Bốn vòng răng móc quặp vào trong, lùi dần xuống họng. Ngậm lại thì răng vẫn chìa ra, cài vào nhau.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float clock = 0.0;
uniform float gape : hint_range(0.0, 1.0) = 0.0;
uniform vec2 size = vec2(980.0);
uniform vec2 shut = vec2(16.0, 168.0);
uniform vec2 open = vec2(192.0, 236.0);

const vec3 FLESH = vec3(0.30, 0.030, 0.042);
const vec3 HIDE = vec3(0.030, 0.105, 0.130);
const vec3 EDGE = vec3(0.30, 0.68, 0.78);
const vec3 BONE = vec3(0.80, 0.84, 0.72);
const vec3 SWALLOWED = vec3(1.0, 0.70, 0.28);

float hash(float n) {
	return fract(sin(n * 91.345) * 47453.5453);
}

vec4 over(vec4 under, vec3 tint, float a) {
	return vec4(mix(under.rgb, tint, a), a + under.a * (1.0 - a));
}

// Một vòng răng. q là chỗ đang vẽ, đã chia cho bề rộng miệng, nên vành miệng nằm ở độ dài 1.
vec4 teeth(vec4 under, vec2 q, float ring, float count, float at, float reach, float light) {
	float angle = atan(q.y, q.x);
	float turn = angle / TAU * count + ring * 0.37;
	float r = length(q);
	float px = fwidth(r) * 1.3;
	for (float side = -1.0; side <= 1.0; side += 1.0) {
		float id = mod(floor(turn) + side, count);
		float own = hash(id + ring * 31.0);
		float other = hash(id * 3.7 + ring * 17.0);
		// Vài chiếc gãy cụt, vài chiếc dài hẳn ra
		float len = reach * mix(0.60, 1.25, own) * (other > 0.90 ? 0.42 : 1.0);
		float flex = 0.10 * sin(clock * 1.7 + id * 1.9 + ring);
		float t = (at + 0.03 * (other - 0.5) - r) / len;
		if (t < -0.12 || t > 1.0) {
			continue;
		}
		float up = max(t, 0.0);
		float x = fract(turn) - 0.5 - side + (own - 0.5) * 0.30;
		x -= (mix(-0.55, 0.55, other) + flex) * up * up;
		float wide = 0.46 * pow(1.0 - up, 0.72) * (other > 0.90 && up > 0.75 ? 1.6 : 1.0);
		// Vòng răng nhỏ dần thì bề ngang mỗi chiếc tính theo góc phải rộng ra
		wide *= at / max(r, 0.12);
		float soft = max(px * count / TAU / max(r, 0.12), 0.012);
		float body = smoothstep(wide + soft, wide - soft, abs(x));
		float shade = smoothstep(wide * 2.1 + 0.12, wide * 0.7, abs(x + 0.16)) * smoothstep(-0.12, 0.1, t);
		under = over(under, vec3(0.02, 0.0, 0.004), shade * 0.55 * under.a);
		if (body <= 0.0) {
			continue;
		}
		float across = x / max(wide, 0.001);
		float round_ = sqrt(max(0.0, 1.0 - across * across));
		vec3 tint = BONE * (0.22 + 0.78 * round_) * mix(0.80, 1.05, own);
		// Chân răng ngả vàng nâu, dính máu; chót răng trong như thủy tinh
		tint = mix(vec3(0.34, 0.075, 0.050), tint, smoothstep(-0.05, 0.42, up + 0.10 * (own - 0.5)));
		tint = mix(tint, vec3(0.62, 0.90, 0.94), 0.45 * smoothstep(0.55, 1.0, up));
		tint *= 0.86 + 0.14 * sin(up * 42.0 + own * 9.0) * (1.0 - up);
		tint += vec3(0.75, 0.90, 0.95) * pow(max(0.0, 1.0 - abs(across + 0.38) * 3.6), 2.0) * smoothstep(0.08, 0.35, up) * 0.75;
		under = over(under, tint * light, body * smoothstep(-0.12, -0.02, t) * mix(1.0, 0.86, up));
	}
	return under;
}

// Sợi nhớt giăng từ mép này sang mép kia, võng xuống và rung.
float strand(vec2 p, vec2 a, vec2 b, float sag, float thick) {
	vec2 way = b - a;
	float t = clamp(dot(p - a, way) / dot(way, way), 0.0, 1.0);
	vec2 on = a + way * t + normalize(vec2(-way.y, way.x)) * sag * 4.0 * t * (1.0 - t);
	float fat = thick * (0.45 + 1.6 * pow(abs(t - 0.5) * 2.0, 3.0));
	return smoothstep(fat + 1.6, fat - 0.6, length(p - on)) * smoothstep(0.0, 0.06, t) * smoothstep(1.0, 0.94, t) * mix(0.35, 1.0, abs(t - 0.5) * 2.0);
}

void fragment() {
	vec2 p = (UV - 0.5) * size;
	float g = smoothstep(0.0, 1.0, gape);
	float breath = 1.0 + 0.028 * sin(clock * 2.3) * g;
	vec2 half_ = mix(shut, open, vec2(g, pow(g, 0.7))) * breath;
	float n = texture(noise_tex, p * 0.0021 + 0.3).r;
	float fine = texture(noise_tex, p * 0.0080 + vec2(0.0, clock * 0.006)).r;
	vec2 q = p / half_;
	float angle = atan(q.y, q.x);
	// Vành miệng xù xì, không tròn đều
	float rough = 0.055 * sin(angle * 5.0 + 1.3) + 0.035 * sin(angle * 11.0 + clock * 0.6) + 0.10 * (n - 0.5);
	float r = length(q) - rough * g;
	vec4 seen = vec4(0.0);
	// Phần lớn ô vuông là nước trống: ngoài tầm râu, ngoài môi, ngoài cả hàm răng lúc ngậm
	bool shutting = g < 0.42 && abs(p.x) < 135.0 && abs(p.y) < shut.y;
	if (r > 1.26 && !shutting && length(p) - length(p) / max(length(q), 0.001) * 1.10 > 128.0) { discard; }

	// Râu cảm quanh mép, ngoe nguẩy
	float feel = angle / TAU * 26.0;
	float hair = floor(feel);
	float own = hash(hair + 5.0);
	float far = (length(p) - length(p) / max(length(q), 0.001) * 1.10) / mix(46.0, 128.0, own);
	if (far > -0.2 && far < 1.0 && g > 0.02) {
		float x = fract(feel) - 0.5 + 0.30 * far * sin(clock * 2.1 + hair * 2.4 + far * 5.0);
		float w = 0.115 * pow(1.0 - max(far, 0.0), 0.7);
		float line = smoothstep(w + 0.035, w, abs(x)) * smoothstep(1.0, 0.86, far) * g;
		seen = over(seen, mix(HIDE * 1.5, EDGE * 0.85, smoothstep(0.3, 1.0, far)), line * 0.90);
		seen = over(seen, vec3(0.75, 0.96, 1.0), smoothstep(0.20, 0.0, length(vec2(x, (far - 0.84) * 0.9))) * g * 0.75);
	}

	// Môi: thịt dày, nhăn, ngoài lạnh trong đỏ
	float lip = smoothstep(1.24, 1.17, r) * g;
	float fold = 0.5 + 0.5 * sin(angle * 58.0 + 7.0 * n + 2.0 * sin(r * 22.0));
	float swell = clamp((r - 0.96) / 0.26, 0.0, 1.0);
	vec3 skin = mix(FLESH * 1.25, HIDE, smoothstep(0.10, 0.62, swell));
	skin *= 0.45 + 0.75 * sin(swell * PI) + 0.40 * fold * (1.0 - swell);
	skin += EDGE * (0.62 * smoothstep(0.70, 0.97, swell) + 0.10 * fine);
	skin += vec3(0.9, 0.6, 0.6) * pow(fine, 5.0) * 1.6 * (1.0 - swell);
	seen = over(seen, skin, lip);

	// Họng: cơ co bóp từng vòng, sâu dần thì tối đen
	float inside = smoothstep(1.02, 0.97, r) * smoothstep(0.0, 0.12, g);
	vec2 deep = q + vec2(0.20, 0.0) * (1.0 - clamp(r, 0.0, 1.0));
	float d = length(deep);
	float da = atan(deep.y, deep.x);
	float squeeze = sin(log(max(d, 0.02)) * 9.0 + clock * 2.6 + 0.5 * sin(da * 4.0) + 2.0 * n);
	float ridge = 0.5 + 0.5 * sin(da * 34.0 + 3.0 * sin(d * 9.0) + 5.0 * n);
	vec3 gullet = FLESH * (0.30 + 0.55 * smoothstep(-0.2, 1.0, squeeze) + 0.35 * ridge) * smoothstep(0.10, 0.95, d);
	gullet += vec3(1.0, 0.45, 0.42) * pow(clamp(squeeze, 0.0, 1.0), 7.0) * smoothstep(0.55, 0.85, fine) * 0.55 * smoothstep(0.2, 0.7, d);
	// Đèn của những kẻ đã bị nuốt, còn le lói dưới đáy
	for (float i = 0.0; i < 5.0; i += 1.0) {
		vec2 home = vec2(0.10 * sin(i * 2.4 + clock * 0.31), 0.15 * cos(i * 1.7 + clock * 0.23));
		float glow = length((deep - home) * vec2(1.0, 1.15));
		float alive = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(clock * (0.7 + 0.2 * i) + i * 2.0), 2.0);
		gullet += SWALLOWED * alive * (0.0011 / (glow * glow + 0.0016)) * 0.42;
	}
	seen = over(seen, gullet, inside);

	// Răng: vòng trong vẽ trước, vòng ngoài đè lên
	if (g > 0.02 && r < 1.15) {
		float lead = smoothstep(0.02, 0.35, g);
		float gulp = 0.030 * sin(clock * 2.6);
		vec4 with = teeth(seen, q + vec2(0.13, 0.0), 3.0, 13.0, 0.43 + gulp, 0.20, 0.34);
		with = teeth(with, q + vec2(0.085, 0.0), 2.0, 19.0, 0.63 - gulp, 0.24, 0.56);
		with = teeth(with, q + vec2(0.04, 0.0), 1.0, 25.0, 0.82 + gulp * 0.6, 0.27, 0.80);
		with = teeth(with, q, 0.0, 29.0, 1.03 + rough, 0.40, 1.10);
		seen = mix(seen, with, lead);
	}

	// Nhớt
	float wet = 0.0;
	for (float i = 0.0; i < 4.0; i += 1.0) {
		float a = i * 1.62 + 0.5 * hash(i + 40.0);
		float b = a + mix(0.7, 1.15, hash(i + 60.0));
		vec2 from = vec2(cos(a), sin(a)) * half_ * 0.72;
		vec2 to = vec2(cos(b), sin(b)) * half_ * 0.68;
		wet = max(wet, strand(p, from, to, (26.0 + 30.0 * hash(i)) * (1.0 + 0.35 * sin(clock * 1.4 + i)), 1.9));
	}
	seen = over(seen, vec3(0.78, 0.92, 0.90), wet * 0.62 * smoothstep(0.45, 0.9, g));

	// Lúc ngậm: một khe tối cong theo mõm, răng hai hàm cài chéo và thò ra ngoài
	float closed = smoothstep(0.42, 0.10, g);
	if (closed > 0.0) {
		float reach = p.y / shut.y;
		float bow = 34.0 * (1.0 - reach * reach);
		float x = p.x - bow + 6.0 * (n - 0.5);
		float side = smoothstep(1.0, 0.90, abs(reach));
		seen = over(seen, vec3(0.05, 0.004, 0.008), smoothstep(13.0, 7.0, abs(x)) * side * closed);
		seen = over(seen, FLESH * 1.5, smoothstep(5.0, 0.0, abs(abs(x) - 12.0)) * side * closed * 0.8);
		for (float jaw = -1.0; jaw <= 1.0; jaw += 2.0) {
			float place = (p.y + jaw * 7.0) / 27.0;
			float id = floor(place);
			float mine = hash(id + jaw * 13.0 + 70.0);
			float len = mix(26.0, 72.0, mine * mine) * (1.0 - 0.45 * reach * reach);
			float t = (x * jaw + 11.0) / len;
			float s = fract(place) - 0.5 + (mine - 0.5) * 0.35 * t;
			float w = 0.30 * pow(clamp(1.0 - t, 0.0, 1.0), 0.75);
			float tooth = smoothstep(w + 0.05, w - 0.02, abs(s)) * step(0.0, t) * step(t, 1.0) * side * closed;
			vec3 tint = mix(vec3(0.36, 0.12, 0.08), BONE, smoothstep(0.0, 0.35, t)) * (0.45 + 0.65 * sqrt(max(0.0, 1.0 - pow(s / max(w, 0.01), 2.0))));
			seen = over(seen, tint * 0.88, tooth);
		}
	}
	COLOR = vec4(seen.rgb, seen.a * COLOR.a);
}
