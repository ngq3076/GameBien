shader_type canvas_item;
render_mode unshaded, blend_mix;
// Vết trong nước: khói mực xoắn thành dải. Chỗ mỏng thì trong, chỗ dày mới sẫm. Máu và nọc dùng chung, khác màu.

uniform sampler2D density_tex : filter_linear;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D smoke_tex : filter_linear, repeat_enable;
uniform vec2 camera_at;
uniform vec2 view_size = vec2(1280.0, 720.0); // phần biển đang thấy
uniform float clock = 0.0;
// Đỏ thuần thì người mù đỏ nhìn thành đen, nên mép và sợi máu phải sáng hơn hẳn nền
uniform vec3 thin = vec3(0.80, 0.135, 0.130);
uniform vec3 thick = vec3(0.230, 0.012, 0.024);
uniform vec3 edge = vec3(1.10, 0.55, 0.462);
uniform float sting = 0.0; // 1 là nọc: có những mũi gai li ti lấp lánh trong khói

void fragment() {
	vec2 world = camera_at + (SCREEN_UV - 0.5) * view_size;
	vec2 slow = texture(noise_tex, world / 1500.0 + vec2(clock * 0.006, clock * -0.004)).rg - 0.5;
	vec2 at = world / 430.0 + slow * 0.55 + vec2(clock * 0.007, clock * 0.004);
	vec2 near = texture(smoke_tex, at).rg;
	vec2 far = texture(smoke_tex, at.yx * 0.57 + vec2(0.31, 0.77) - vec2(clock * 0.005, 0.0)).rg;
	vec2 bend = (vec2(near.r, far.r) - 0.5) * 128.0 / view_size;
	float d = texture(density_tex, SCREEN_UV + bend).r * 0.65 + texture(density_tex, SCREEN_UV + bend * 0.4).r * 0.35;
	float smoke = near.r * 0.50 + far.r * 0.32 + near.g * 0.30;
	float body = max(d * (0.05 + 1.55 * smoothstep(0.22, 0.86, smoke)) - 0.022, 0.0);
	float cover = 1.0 - exp(-body * 2.3);
	float lip = smoothstep(0.02, 0.20, body) * (1.0 - smoothstep(0.20, 0.62, body)) * near.g;
	vec3 col = mix(thin, thick, smoothstep(0.22, 1.05, body)) + edge * lip;
	if (sting > 0.0) {
		vec2 grid = (world + slow * 90.0) / 27.0, spot = fract(grid) - 0.5;
		float luck = fract(sin(dot(floor(grid), vec2(12.9898, 78.233))) * 43758.5453);
		float spin = luck * 3.14159;
		vec2 needle = vec2(cos(spin), sin(spin));
		float glint = smoothstep(0.055, 0.015, abs(dot(spot, vec2(-needle.y, needle.x)))) * smoothstep(0.42, 0.25, abs(dot(spot, needle)));
		col += vec3(0.95, 0.90, 1.0) * glint * step(0.62, luck) * (0.45 + 0.55 * sin(clock * 2.0 + luck * 40.0)) * smoothstep(0.04, 0.22, body) * sting;
	}
	COLOR = vec4(col, clamp(cover * 0.95, 0.0, 0.90));
}
