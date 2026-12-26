shader_type canvas_item;
render_mode unshaded;
// Lớp kính của mức rất cao. Cùng tông với grade.gdshader, thêm: nước lay nhẹ, rìa khung nhòe như nhìn qua lớp nước dày,
// quầng sáng lan rộng, chỗ tối ngả lam chàm còn chỗ sáng giữ màu ấm.
uniform sampler2D sea : filter_linear, repeat_disable;
uniform sampler2D glow_1 : filter_linear, repeat_disable;
uniform sampler2D glow_2 : filter_linear, repeat_disable;
uniform sampler2D glow_3 : filter_linear, repeat_disable;
uniform float clock = 0.0;
uniform float dark = 0.0;
uniform vec3 hurt = vec3(0.0);

vec3 soft(sampler2D small, vec2 uv) {
	vec2 o = 0.75 / vec2(textureSize(small, 0));
	return (texture(small, uv + o).rgb + texture(small, uv - o).rgb
		+ texture(small, uv + vec2(o.x, -o.y)).rgb + texture(small, uv + vec2(-o.x, o.y)).rgb) * 0.25;
}

void fragment() {
	vec2 c = SCREEN_UV - 0.5; float r2 = dot(c, c);
	float rim = smoothstep(0.17, 0.50, r2);
	vec2 uv = SCREEN_UV + vec2(sin(SCREEN_UV.y * 31.0 + clock * 0.9), cos(SCREEN_UV.x * 27.0 - clock * 0.7)) * (0.0004 + 0.0016 * rim);
	vec2 off = c * r2 * 0.009;
	vec3 col = vec3(texture(sea, uv - off).r, texture(sea, uv).g, texture(sea, uv + off).b);
	if (rim > 0.0) {
		vec3 far = vec3(0.0);
		for (int i = 0; i < 12; i++) {
			float a = float(i) * 2.39996, d = sqrt((float(i) + 0.5) / 12.0);
			far += texture(sea, uv + vec2(cos(a) * 0.5625, sin(a)) * d * 0.0050 * rim).rgb;
		}
		col = mix(col, far / 12.0, min(rim * 3.0, 1.0));
	}
	vec3 near = soft(glow_1, uv), middle = soft(glow_2, uv), wide = soft(glow_3, uv);
	vec3 glow = max(near - 0.48, 0.0) * 0.40 + max(middle - 0.32, 0.0) * 0.55 + max(wide - 0.17, 0.0) * 0.48;
	col = 1.0 - (1.0 - min(col, 1.0)) * (1.0 - min(glow, 1.0));
	// Nét hơn một chút ở chỗ có hình, để khối đá nổi lên khỏi nền
	col = max(col + (col - near) * 0.16, 0.0);
	col = min(col, 1.0);
	col = mix(col, col * col * (3.0 - 2.0 * col), 0.50);
	float lum = dot(col, vec3(0.3, 0.55, 0.15));
	col += mix(vec3(-0.004, 0.005, 0.022), vec3(0.018, 0.004, -0.010), smoothstep(0.05, 0.55, lum)) * (1.0 - smoothstep(0.55, 0.95, lum));
	float vig = smoothstep(0.64, 0.10, r2 * 1.35);
	col *= mix(0.34, 1.0, vig);
	col += hurt * (1.0 - vig);
	float g = fract(sin(dot(floor(SCREEN_UV * vec2(960.0, 540.0)) + floor(clock * 14.0) * 7.0, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	col += g * 0.012;
	COLOR = vec4(max(col, 0.0) * (1.0 - dark), 1.0);
}
