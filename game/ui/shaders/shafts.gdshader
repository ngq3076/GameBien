shader_type canvas_item;
render_mode unshaded, blend_add;
// Cột nắng xuyên từ mặt nước xuống, tỏa ra từ một chỗ sáng ở phía trên bên trái.
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform float clock = 0.0;
uniform float power = 1.0;
uniform bool rich = false;    // mức rất cao: nhiều lớp tia, lớp nào trôi nhịp nấy, bụi lấp lánh trong nắng
void fragment() {
	vec2 p = UV - vec2(0.24, -0.12);
	float ang = atan(p.x, p.y), far = length(p);
	float beam = texture(noise_tex, vec2(ang * 0.42 + clock * 0.0035, clock * 0.010)).r * 0.55
		+ texture(noise_tex, vec2(ang * 1.10 - clock * 0.0060, 0.37 + clock * 0.013)).b * 0.45;
	beam = smoothstep(0.40, 0.72, beam); beam *= beam;
	vec2 c = (UV - 0.5) * 2.0;
	float body = smoothstep(1.0, 0.25, length(c)) * smoothstep(1.35, 0.20, far);
	float dust_ = 0.80 + 0.40 * texture(noise_tex, UV * 2.4 + vec2(clock * 0.012, clock * -0.02)).b;
	if (rich) {
		float thin = texture(noise_tex, vec2(ang * 2.30 + clock * 0.009, 0.71 - clock * 0.017)).r;
		float wide = texture(noise_tex, vec2(ang * 0.60 - clock * 0.005, 0.15 + clock * 0.008)).g;
		beam += smoothstep(0.50, 0.74, thin) * smoothstep(0.35, 0.60, wide) * 0.55;
		beam *= 1.0 + 0.35 * sin(clock * 0.6 + ang * 9.0);
		vec2 mote = UV * 95.0 + vec2(clock * 0.25, clock * 0.4), cell = floor(mote);
		float die = fract(sin(dot(cell, vec2(41.7, 289.3))) * 4375.8);
		beam += step(0.80, die) * smoothstep(0.22, 0.0, length(fract(mote) - 0.5)) * beam * 1.6 * (0.5 + 0.5 * sin(clock * 1.7 + die * 60.0));
		body = smoothstep(1.0, 0.10, length(c)) * smoothstep(1.45, 0.10, far);
	}
	COLOR = vec4(vec3(0.44, 0.80, 0.86) * beam * body * dust_ * (rich ? 0.52 : 0.50) * power + vec3(0.10, 0.24, 0.28) * body * (rich ? 0.05 : 0.16) * power, 1.0);
}
