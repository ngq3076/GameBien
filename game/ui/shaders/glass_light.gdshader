shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Lớp kính cho máy yếu: cùng tông với grade.gdshader, bỏ quầng sáng, viền màu và hạt phim.
// Mỗi điểm chỉ đọc ảnh một lần. Lớp này vẽ đủ cỡ màn hình nên nhẹ ở đây là nhẹ nhất.
uniform sampler2D sea : filter_linear, repeat_disable;
uniform float dark = 0.0;
uniform vec3 hurt = vec3(0.0);

void fragment() {
	vec2 c = SCREEN_UV - 0.5;
	vec3 col = texture(sea, SCREEN_UV).rgb;
	// Bù phần sáng mà quầng sáng vẫn góp vào
	col += col * col * 0.22;
	col = min(col, 1.0);
	col = mix(col, col * col * (3.0 - 2.0 * col), 0.42);
	float vig = smoothstep(0.64, 0.10, dot(c, c) * 1.35);
	col = col * mix(0.40, 1.0, vig) + hurt * (1.0 - vig);
	COLOR = vec4(col * (1.0 - dark), 1.0);
}
