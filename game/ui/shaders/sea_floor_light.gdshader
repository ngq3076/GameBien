shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Đáy biển cho máy yếu. Nền đã vẽ sẵn thành một ảnh (sea_floor_bake), ở đây chỉ còn đèn, bụi, xoáy và viền ô:
// những thứ phải đổi theo từng hình, hoặc người chơi cần nhìn để tính đường.
uniform sampler2D baked : filter_linear;
uniform sampler2D ground_tex : filter_linear;   // phần trên cùng là dòng nước
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D dust_tex : filter_linear, repeat_enable;
uniform float dusty = 1.0;    // 0 thì bỏ bụi
uniform vec4 whirl;
uniform vec2 world = vec2(3840.0, 2160.0);
uniform float skirt = 0.0;
uniform vec4 lamps[14];
uniform vec3 lamp_tint[14];
uniform int lamp_count = 0;
uniform float clock = 0.0;
uniform float drift = 0.0;
uniform float rush = 0.0;
uniform vec4 areas[16];
uniform vec3 area_tint[16];
uniform bool lit = false;
uniform float ambient = 1.0;
varying vec2 at;

void vertex() { at = VERTEX - skirt; }

void fragment() {
	vec2 uv = 1.0 - abs(1.0 - mod(at / world, 2.0));
	float past = length(max(max(-at, at - world), 0.0));
	vec3 base = texture(baked, uv).rgb;
	base *= base;
	vec3 col = base * ambient * vec3(0.66, 0.92, 1.08);
	float room = 1.0 - 0.60 * smoothstep(0.12, 0.55, dot(base, vec3(0.3, 0.5, 0.2)));
	vec3 under = base * 1.25 + 0.035;
	for (int i = 0; i < lamp_count; i++) {
		vec2 to = lamps[i].xy - at;
		float far = max(1.0 - length(to) / lamps[i].z, 0.0);
		col += under * lamp_tint[i] * (far * far * lamps[i].w * room * 0.85);
	}
	if (dusty > 0.0) {
		vec3 flow = texture(ground_tex, vec2(uv.x, clamp(uv.y, 0.001, 0.999) * 0.25)).rgb;
		vec2 way = (flow.rg * 2.0 - 1.0) * flow.b;
		float pa = fract(drift * 0.16), pb = fract(pa + 0.5);
		vec2 rest = at + vec2(clock * 5.0, clock * -3.5);
		float specks = texture(dust_tex, (rest - way * 330.0 * (pa - 0.5)) / 760.0).r * (1.0 - abs(pa * 2.0 - 1.0))
			+ texture(dust_tex, (rest - way * 330.0 * (pb - 0.5) + 371.0) / 760.0).r * (1.0 - abs(pb * 2.0 - 1.0));
		col += vec3(0.42, 0.72, 0.78) * specks * (0.18 + 0.60 * flow.b * (0.35 + rush));
	}
	// Xoáy phải thấy quay, vì chiều quay là luật chứ không phải để đẹp
	vec2 out_of = at - whirl.xy;
	float r = length(out_of) / max(whirl.z, 1.0);
	if (r < 1.25) {
		float wind = atan(out_of.y, out_of.x) / 6.2831853 + 0.42 * log(r + 0.10) - clock * 0.022;
		float arm = texture(noise_tex, vec2(wind * 2.0, r * 0.16 + 0.3)).r;
		col = mix(col, col * 0.45, smoothstep(0.42, 0.0, r));
		col += vec3(0.16, 0.34, 0.40) * smoothstep(0.50, 0.70, arm) * smoothstep(1.22, 0.62, r) * smoothstep(0.05, 0.30, r) * 0.55;
	}
	if (lit) {
		float near_d = 1e9, next_d = 1e9; int who = 0;
		for (int i = 0; i < 16; i++) {
			float d = length(at - areas[i].xy) - areas[i].z;
			if (d < near_d) { next_d = near_d; near_d = d; who = i; } else if (d < next_d) { next_d = d; }
		}
		if (areas[who].w > 0.001) {
			float inside = smoothstep(26.0, -30.0, near_d);
			float rim = exp(-abs(near_d - 4.0) / 13.0) * smoothstep(0.0, 26.0, next_d - near_d);
			float dash = 0.55 + 0.45 * sin(atan(at.y - areas[who].y, at.x - areas[who].x) * 26.0 + clock * 1.6);
			col += area_tint[who] * areas[who].w * (inside * 0.045 + rim * 0.36 * dash);
		}
	}
	COLOR = vec4(col * (1.0 - 0.94 * smoothstep(0.0, 300.0, past)), 1.0);
}
