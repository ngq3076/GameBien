shader_type canvas_item;
render_mode unshaded, blend_mix;
// Dòng nước: những sợi mờ nằm yên, trên đó có vệt sáng đầu đậm đuôi nhạt chạy theo chiều nước.

const int MOST = 16;
uniform float drift = 0.0;        // quãng nước đã chảy, cùng một số với bụi biển
uniform float clock = 0.0;
uniform float thick = 1.0;        // một điểm màn hình bằng bao nhiêu biển
uniform vec4 tone[MOST];          // màu của nước chảy ra từ từng ô, w là độ đậm
varying vec4 paint;
varying float seed;
varying float fade;

void vertex() {
	// CUSTOM0: hướng sang ngang của sợi, ô nào chảy ra, số riêng của sợi. UV: quãng đã đi, bên nào của sợi. COLOR.a: mờ dần ở hai đầu
	seed = CUSTOM0.w;
	paint = tone[int(CUSTOM0.z + 0.5)];
	fade = COLOR.a;
	float sway = sin(UV.x * 0.008 + clock * 0.5 + seed * 40.0) * 7.0;
	VERTEX += CUSTOM0.xy * (UV.y * max(5.5, 2.7 * thick) + sway);
}

void fragment() {
	float x = fract(UV.x / 520.0 - drift * 0.30 + seed * 7.0);
	// Vệt thuôn dần về đuôi và tròn ở đầu, nên nhìn ảnh đứng yên cũng biết nước đi về phía nào
	float body = smoothstep(0.30, 0.97, x) * sqrt(smoothstep(1.0, 0.975, x));
	float across = max(0.0, 1.0 - abs(UV.y) / max(0.05, body));
	float thread = max(0.0, 1.0 - abs(UV.y) * 3.0);
	across *= across * (3.0 - 2.0 * across);
	COLOR = vec4(paint.rgb, min(1.0, fade * paint.w * (0.17 * thread + across * body * body * 1.25)));
}
