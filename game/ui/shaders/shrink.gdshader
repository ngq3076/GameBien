shader_type canvas_item;
render_mode unshaded, blend_disabled;
// Thu nhỏ một khung hình: lấy trung bình cả vùng nằm dưới mỗi điểm ảnh mới, để đốm sáng nhỏ không nhấp nháy.
uniform sampler2D from : filter_linear, repeat_disable;
void fragment() {
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 16; i++) {
		vec2 step_ = (vec2(float(i % 4), float(i / 4)) - 1.5) * 0.25;
		sum += texture(from, SCREEN_UV + step_ * SCREEN_PIXEL_SIZE).rgb;
	}
	COLOR = vec4(sum / 16.0, 1.0);
}
