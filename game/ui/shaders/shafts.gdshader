shader_type canvas_item;
render_mode unshaded, blend_add;
// Cột nắng xuyên từ mặt nước xuống, tỏa ra từ một chỗ sáng ở phía trên bên trái.
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float clock = 0.0;
uniform float power = 1.0;
void fragment() {
	vec2 p = UV - vec2(0.24, -0.12);
	float ang = atan(p.x, p.y), far = length(p);
	float beam = texture(noise_tex, vec2(ang * 0.42 + clock * 0.0035, clock * 0.010)).r * 0.55
		+ texture(noise_tex, vec2(ang * 1.10 - clock * 0.0060, 0.37 + clock * 0.013)).b * 0.45;
	beam = smoothstep(0.40, 0.72, beam); beam *= beam;
	vec2 c = (UV - 0.5) * 2.0;
	float body = smoothstep(1.0, 0.25, length(c)) * smoothstep(1.35, 0.20, far);
	float dust_ = 0.80 + 0.40 * texture(noise_tex, UV * 2.4 + vec2(clock * 0.012, clock * -0.02)).b;
	COLOR = vec4(vec3(0.44, 0.80, 0.86) * beam * body * dust_ * 0.50 * power + vec3(0.10, 0.24, 0.28) * body * 0.16 * power, 1.0);
}
