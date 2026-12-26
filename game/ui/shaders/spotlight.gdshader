shader_type canvas_item;
render_mode unshaded;
// Tối cả màn hình, chừa lại những chỗ đang được nói tới.
uniform vec4 holes[16];   // x, y, bán kính trên màn hình, rõ tới đâu
uniform float dim = 0.72;
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() {
	float open = 0.0;
	for (int i = 0; i < 16; i++) {
		if (holes[i].w > 0.0) {
			open = max(open, holes[i].w * smoothstep(1.12, 0.86, length(at - holes[i].xy) / holes[i].z));
		}
	}
	COLOR = vec4(0.0, 0.012, 0.022, dim * (1.0 - open));
}
