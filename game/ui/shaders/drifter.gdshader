shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Hạt Trôi: con sứa nhỏ nhìn từ trên, bốn cánh như lá chua me, ánh xanh bạc hà.
// Màu bạc hà chỉ dùng cho thứ ăn được.
uniform float clock = 0.0;
varying flat float seed;
void vertex() { seed = COLOR.r * 50.0; }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float len = length(p);
	if (len >= 1.0) { discard; }
	float ang = atan(p.y, p.x);
	float beat = pow(0.5 + 0.5 * sin(clock * 2.2 + seed), 1.6);
	float r = mix(0.345, 0.275, beat);
	float d = len - r * (1.0 + 0.030 * cos(ang * 16.0));
	float inside = smoothstep(0.016, -0.016, d), out_ = max(d, 0.0), deep = clamp(-d / r, 0.0, 1.0);
	vec3 mint = vec3(0.30, 1.0, 0.62), pale = vec3(0.80, 1.0, 0.92);
	vec3 col = mint * inside * (0.10 + 0.42 * pow(1.0 - deep, 2.4));
	col += pale * exp(-abs(d) * 62.0) * 0.72;
	col += mint * pow(0.5 + 0.5 * cos(ang * 16.0), 10.0) * inside * smoothstep(0.10, 0.26, len) * 0.34;
	float slice = mod(ang + seed + 0.7854, 1.5708) - 0.7854;
	float leaf = abs(length((len * vec2(cos(slice), sin(slice)) - vec2(0.112, 0.0)) * vec2(1.0, 1.2)) - 0.050);
	col += pale * exp(-leaf * 95.0) * inside * 0.95 + mint * exp(-leaf * 22.0) * inside * 0.42;
	col += mint * exp(-len * len * 16.0) * (0.36 + 0.24 * beat);
	for (int i = 0; i < 10; i++) {
		float k = float(i) * 0.62832 + seed; vec2 u = vec2(cos(k), sin(k));
		float x = dot(p, u), y = dot(p, vec2(-u.y, u.x)); float t = (x - r) / 0.58;
		if (t > -0.06) {
			float off = sin(x * 11.0 - clock * 2.6 + float(i) * 2.1) * 0.052 * t;
			col += mint * exp(-abs(y - off) * mix(70.0, 130.0, clamp(t, 0.0, 1.0))) * smoothstep(1.0, 0.0, t) * smoothstep(-0.06, 0.04, t) * 0.58;
		}
	}
	col += mint * (exp(-out_ * 6.0) * 0.20 + exp(-out_ * 2.6) * 0.07) * (1.0 - inside);
	float a = inside * 0.50 + exp(-out_ * 13.0) * (1.0 - inside) * 0.34;
	COLOR = vec4(col, a) * smoothstep(1.0, 0.74, len) * COLOR.a;
}
