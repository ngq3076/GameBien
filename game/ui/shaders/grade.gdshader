shader_type canvas_item;
render_mode unshaded;
// Lớp cuối: chỗ sáng loang ra như nhìn qua nước, tối dần ra góc, hạt phim, và màn đen.
uniform sampler2D sea : filter_linear, repeat_disable;
// Cùng khung hình đó, thu nhỏ dần
uniform sampler2D glow_1 : filter_linear, repeat_disable;
uniform sampler2D glow_2 : filter_linear, repeat_disable;
uniform sampler2D glow_3 : filter_linear, repeat_disable;
uniform float clock = 0.0;
uniform float dark = 0.0;     // 1 là đen hẳn
uniform vec3 hurt = vec3(0.0);

vec3 soft(sampler2D small, vec2 uv) {
	vec2 o = 0.75 / vec2(textureSize(small, 0));
	return (texture(small, uv + o).rgb + texture(small, uv - o).rgb
		+ texture(small, uv + vec2(o.x, -o.y)).rgb + texture(small, uv + vec2(-o.x, o.y)).rgb) * 0.25;
}

void fragment() {
	vec2 c = SCREEN_UV - 0.5; float r2 = dot(c, c);
	vec2 off = c * r2 * 0.007;
	vec3 col = vec3(texture(sea, SCREEN_UV - off).r, texture(sea, SCREEN_UV).g, texture(sea, SCREEN_UV + off).b);
	vec3 glow = max(soft(glow_1, SCREEN_UV) - 0.42, 0.0) * 0.55
		+ max(soft(glow_2, SCREEN_UV) - 0.30, 0.0) * 0.60
		+ max(soft(glow_3, SCREEN_UV) - 0.20, 0.0) * 0.45;
	col = 1.0 - (1.0 - min(col, 1.0)) * (1.0 - min(glow, 1.0));
	col = mix(col, col * col * (3.0 - 2.0 * col), 0.42);
	float lum = dot(col, vec3(0.3, 0.55, 0.15));
	col += vec3(-0.004, 0.006, 0.012) * (1.0 - smoothstep(0.0, 0.35, lum));
	float vig = smoothstep(0.64, 0.10, r2 * 1.35);
	col *= mix(0.40, 1.0, vig);
	col += hurt * (1.0 - vig);
	float g = fract(sin(dot(floor(SCREEN_UV * vec2(960.0, 540.0)) + floor(clock * 14.0) * 7.0, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	col += g * 0.016;
	COLOR = vec4(col * (1.0 - dark), 1.0);
}
