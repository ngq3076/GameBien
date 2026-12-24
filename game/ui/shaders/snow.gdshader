shader_type canvas_item;
render_mode unshaded, blend_add;
// Bụi biển bay gần mắt người xem: to, mờ, trôi nhanh hơn đáy, cho thấy nước có chiều sâu.
uniform sampler2D dust_tex : filter_linear, repeat_enable;
uniform vec2 camera_at;
uniform vec2 view_size = vec2(1280.0, 720.0);
uniform float clock = 0.0;
uniform float push = 0.0;
void fragment() {
	vec2 world = camera_at + (SCREEN_UV - 0.5) * view_size;
	vec2 a = (world * 0.55 + camera_at * 0.62 + vec2(clock * 9.0 + push * 60.0, clock * -7.0)) / 1500.0;
	vec2 b = (world * 0.50 + camera_at * 1.05 + vec2(clock * -13.0 + push * 95.0, clock * -11.0)) / 1100.0;
	float near = texture(dust_tex, a).r * 0.50 + pow(texture(dust_tex, b + 0.37).r, 1.5) * 0.60;
	COLOR = vec4(vec3(0.42, 0.72, 0.78) * near * 0.16, 1.0);
}
