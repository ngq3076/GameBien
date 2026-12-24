shader_type canvas_item;
render_mode unshaded, blend_mix;
// Máu trong nước: khói mực xoắn thành dải. Chỗ mỏng thì trong, chỗ dày mới sẫm.

uniform sampler2D density_tex : filter_linear;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D smoke_tex : filter_linear, repeat_enable;
uniform vec2 camera_at;
uniform vec2 view_size = vec2(1280.0, 720.0); // phần biển đang thấy
uniform float clock = 0.0;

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
	// Đỏ thuần thì người mù đỏ nhìn thành đen, nên mép và sợi máu phải sáng hơn hẳn nền
	vec3 thin = vec3(0.80, 0.135, 0.130), thick = vec3(0.230, 0.012, 0.024);
	vec3 col = mix(thin, thick, smoothstep(0.22, 1.05, body)) + vec3(0.95, 0.42, 0.34) * lip * 0.80;
	COLOR = vec4(col, clamp(cover * 0.95, 0.0, 0.90));
}
