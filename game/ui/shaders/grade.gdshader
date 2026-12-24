shader_type canvas_item;
render_mode unshaded;
// Lớp cuối: chỗ sáng loang ra như nhìn qua nước, tối dần ra góc, hạt phim, và màn đen.
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float clock = 0.0;
uniform float dark = 0.0;     // 1 là đen hẳn
uniform vec3 hurt = vec3(0.0);

vec3 soft(vec2 uv, float lod, vec2 px) {
	vec2 o = px * exp2(lod) * 0.75;
	return (textureLod(screen, uv + vec2(o.x, o.y), lod).rgb + textureLod(screen, uv + vec2(-o.x, o.y), lod).rgb
		+ textureLod(screen, uv + vec2(o.x, -o.y), lod).rgb + textureLod(screen, uv + vec2(-o.x, -o.y), lod).rgb) * 0.25;
}

void fragment() {
	vec2 c = SCREEN_UV - 0.5; float r2 = dot(c, c);
	vec2 off = c * r2 * 0.007;
	vec3 col = vec3(textureLod(screen, SCREEN_UV - off, 0.0).r, textureLod(screen, SCREEN_UV, 0.0).g, textureLod(screen, SCREEN_UV + off, 0.0).b);
	vec3 glow = max(soft(SCREEN_UV, 2.0, SCREEN_PIXEL_SIZE) - 0.42, 0.0) * 0.55
		+ max(soft(SCREEN_UV, 3.6, SCREEN_PIXEL_SIZE) - 0.30, 0.0) * 0.60
		+ max(soft(SCREEN_UV, 5.0, SCREEN_PIXEL_SIZE) - 0.20, 0.0) * 0.45;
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
