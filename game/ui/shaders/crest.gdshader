shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// Dáng mới của đầu đàn đã hạ Kẻ Nuốt: những dải vây dài mang đèn, xòe ra quanh thân. Vẽ sau lưng tế bào.

uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float clock = 0.0;
uniform float grown = 0.0;      // 0 chưa có gì, 1 xòe hết
uniform float flare = 0.0;      // lóe lên lúc vừa hóa hình
uniform vec2 heading = vec2(1.0, 0.0);
uniform int form = 1;           // cùng số với dáng của đầu đàn: 1 hai cánh, 2 ba quạt, 3 bảy tia

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	vec2 q = vec2(dot(p, heading), dot(p, vec2(-heading.y, heading.x)));
	vec3 col = vec3(0.0); float a = 0.0;
	int count = form == 1 ? 4 : (form == 2 ? 3 : 7);
	float wide = form == 1 ? 0.105 : (form == 2 ? 0.200 : 0.062);
	float reach = (form == 2 ? 0.60 : 0.72) * grown;
	for (int i = 0; i < count; i++) {
		float k = float(i), way;
		if (form == 1) { way = (i < 2 ? 1.75 : 2.45) * (i % 2 == 0 ? 1.0 : -1.0); }
		else { way = 6.28319 * k / float(count) + (form == 2 ? 3.14159 : 0.0); }
		vec2 out_dir = vec2(cos(way), sin(way));
		float along = (dot(q, out_dir) - 0.12) / max(reach, 0.001);
		if (along < 0.0 || along > 1.0) { continue; }
		// Dải uốn về phía sau, chót vẫy chậm
		float bend = 0.10 * along * along * (form == 1 ? -sign(way) : 0.6) + 0.035 * along * sin(along * 5.0 - clock * 1.6 + k * 1.7);
		float off = dot(q, vec2(-out_dir.y, out_dir.x)) - bend;
		float half_ = wide * sin(3.14159 * pow(along, 0.62) * 0.94 + 0.10) * (0.35 + 0.65 * grown);
		float v = off / max(half_, 0.0001);
		float skin = smoothstep(1.0, 0.86, abs(v));
		if (skin <= 0.0) { continue; }
		float rays = pow(0.5 + 0.5 * sin(v * 9.0 + along * 2.0), 3.0);
		float grain = texture(noise_tex, vec2(along * 0.9 + k * 0.3, v * 0.2)).b;
		vec3 web = vec3(0.010, 0.060, 0.080) + vec3(0.05, 0.24, 0.28) * rays * grain;
		web += vec3(1.0, 0.68, 0.30) * smoothstep(0.70, 0.98, abs(v)) * 0.85;
		// Đèn lấy từ thân Kẻ Nuốt, sáng lần lượt từ trong ra
		vec2 cell = vec2((fract(along * 6.0) - 0.5) * reach / 6.0, off);
		float beat = 0.55 + 0.45 * sin(clock * 2.0 - along * 7.0 + k);
		web += vec3(1.0, 0.86, 0.58) * exp(-dot(cell, cell) * 5200.0) * (0.7 + 0.8 * beat);
		web += vec3(1.0, 0.70, 0.32) * exp(-dot(cell, cell) * 900.0) * 0.45 * beat;
		col = mix(col, web * (1.0 + 1.6 * flare), skin); a = max(a, skin * 0.88);
	}
	float far = length(p);
	col += vec3(1.0, 0.72, 0.36) * exp(-far * far * 9.0) * grown * (0.22 + 0.9 * flare) * (1.0 - a * 0.6);
	float fade = smoothstep(1.0, 0.86, far);
	COLOR = vec4(col, a) * fade * COLOR.a;
}
