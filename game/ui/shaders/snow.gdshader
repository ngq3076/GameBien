shader_type canvas_item;
render_mode unshaded, blend_add;
// Bụi biển bay gần mắt người xem: to, mờ, trôi nhanh hơn đáy, cho thấy nước có chiều sâu.
uniform sampler2D dust_tex : filter_linear, repeat_enable;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform bool rich = false;    // mức rất cao: thêm màn sương trôi và những hạt gần mắt tới mức nhòe thành đốm tròn
uniform vec2 camera_at;
uniform vec2 view_size = vec2(1280.0, 720.0);
uniform float clock = 0.0;
uniform float push = 0.0;
void fragment() {
	vec2 world = camera_at + (SCREEN_UV - 0.5) * view_size;
	vec2 a = (world * 0.55 + camera_at * 0.62 + vec2(clock * 9.0 + push * 60.0, clock * -7.0)) / 1500.0;
	vec2 b = (world * 0.50 + camera_at * 1.05 + vec2(clock * -13.0 + push * 95.0, clock * -11.0)) / 1100.0;
	float near = texture(dust_tex, a).r * 0.50 + pow(texture(dust_tex, b + 0.37).r, 1.5) * 0.60;
	vec3 col = vec3(0.42, 0.72, 0.78) * near * 0.16;
	if (rich) {
		float haze = texture(noise_tex, (world + camera_at * 0.25 + vec2(clock * 11.0 + push * 40.0, clock * -6.0)) / 1900.0).r
			* texture(noise_tex, (world + camera_at * 0.4 - vec2(clock * 7.0, clock * 9.0)) / 1300.0 + 0.5).g;
		col += vec3(0.011, 0.036, 0.047) * smoothstep(0.24, 0.50, haze);
		// Mỗi ô lưới một hạt, chỗ có chỗ không
		vec2 p = (world * 0.42 + camera_at * 1.35 + vec2(clock * -16.0 + push * 120.0, clock * -13.0)) / 210.0;
		vec2 cell = floor(p);
		vec4 die = fract(sin(vec4(dot(cell, vec2(12.99, 78.23)), dot(cell, vec2(39.35, 11.14)), dot(cell, vec2(73.16, 52.24)), dot(cell, vec2(9.15, 83.16)))) * 4375.85);
		if (die.x > 0.62) {
			float wide = mix(0.035, 0.105, die.y);
			float far = length(p - cell - mix(vec2(wide + 0.02), vec2(0.98 - wide), die.zw));
			float disc = smoothstep(wide, wide * 0.72, far) * (0.55 + 0.45 * smoothstep(wide * 0.45, wide * 0.95, far));
			col += vec3(0.30, 0.62, 0.70) * disc * 0.055 * (0.6 + 0.4 * sin(clock * 0.7 + die.x * 40.0));
		}
	}
	COLOR = vec4(col, 1.0);
}
