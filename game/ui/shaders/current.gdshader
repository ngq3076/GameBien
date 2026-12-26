shader_type canvas_item;
render_mode unshaded, blend_mix;
// Dòng nước: một đường mảnh hiện dần theo chiều nước chảy, rồi tan dần từ phía đầu nguồn.
// Về cuối dòng thì đậm và rộng hơn một chút, để ảnh đứng yên cũng đoán được chiều.
// Không có đầu sáng, không có đuôi: thứ gì có đầu có đuôi mà chạy thì trông như con vật đang bơi.

const int MOST = 16;
const int PER_AREA = 7;         // bằng PER_AREA trong current_view.gd
uniform float clock = 0.0;
uniform float thick = 1.0;        // một điểm màn hình bằng bao nhiêu biển
uniform vec4 tone[MOST];          // màu của nước chảy ra từ từng ô, w là độ đậm
uniform vec4 now[MOST];           // mỗi ô: x đường nào đang hiện, y đã sống mấy phần, z độ rõ
varying vec4 paint;
varying float seed;
varying float fade;
varying float life;
varying float along;
varying float stout;

void vertex() {
	// CUSTOM0: hướng sang ngang, đường thứ mấy tính cả bản đồ, số riêng của đường. UV: quãng đã đi, bên nào. COLOR: r đi được mấy phần, a mờ dần ở hai đầu
	int line = int(CUSTOM0.z + 0.5);
	int area = line / PER_AREA;
	vec4 mine = now[area];
	seed = CUSTOM0.w;
	paint = tone[area];
	life = clamp((mine.y - COLOR.g) / (1.0 - 0.5 * COLOR.g), 0.0, 1.0);
	stout = COLOR.b * 12.0;
	along = COLOR.r;
	fade = COLOR.a * mine.z;
	float wide = 0.8 + 0.35 * sin(UV.x * 0.011 + seed * 30.0);
	float sway = sin(UV.x * 0.006 + clock * 0.35 + seed * 40.0) * 9.0;
	VERTEX += CUSTOM0.xy * (UV.y * max(8.0, 5.5 * thick) * wide * stout + sway);
	if (int(mine.x + 0.5) != line - area * PER_AREA || mine.z <= 0.0) {
		VERTEX = vec2(0.0);
	}
}

void fragment() {
	float front = mix(0.0, 1.5, smoothstep(0.0, 0.62, life));
	float back = mix(-0.6, 0.9, smoothstep(0.35, 1.0, life));
	float body = smoothstep(front, front - 0.5, along) * smoothstep(back, back + 0.6, along);
	// Lõi mảnh, quanh lõi là quầng rất nhạt, nên đường tan vào nước chứ không như nét bút
	float core = stout > 2.0 ? 3.5 : mix(26.0, 13.0, along);
	float across = (0.72 * exp(-UV.y * UV.y * core) + 0.28 * exp(-UV.y * UV.y * 3.0)) * (1.0 - UV.y * UV.y);
	float uneven = 0.78 + 0.22 * sin(UV.x * 0.019 + seed * 60.0);
	COLOR = vec4(paint.rgb, fade * paint.w * body * across * uneven * mix(0.45, 1.0, along));
}
