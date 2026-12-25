shader_type canvas_item;
render_mode unshaded;
// Đáy biển: ảnh render sẵn, thêm đèn của sinh vật, vân nước, bụi trôi theo dòng.

uniform sampler2D floor_light : source_color, filter_linear;
uniform sampler2D floor_color : source_color, filter_linear;
uniform sampler2D floor_shape : filter_linear;
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D caustics_tex : filter_linear, repeat_enable;
uniform sampler2D dust_tex : filter_linear, repeat_enable;
uniform sampler2D flow_tex : filter_linear;
uniform vec2 world = vec2(3840.0, 2160.0);
uniform float skirt = 0.0;    // phần đáy biển vẽ thêm ra ngoài bản đồ
uniform vec4 lamps[14];       // x, y, tầm, độ mạnh
uniform vec3 lamp_tint[14];
uniform int lamp_count = 0;
uniform float clock = 0.0;
uniform float drift = 0.0;    // quãng nước đã chảy, tăng nhanh lúc qua mùa
uniform float rush = 0.0;     // 0 lúc nghỉ, 1 lúc nước đang chảy
uniform vec4 areas[16];       // x, y, bán kính, độ sáng viền
uniform vec3 area_tint[16];
uniform bool lit = false;     // có ô nào đang sáng viền không
uniform float ambient = 1.0;
varying vec2 at;

void vertex() { at = VERTEX - skirt; }

float dust(vec2 p, float size) { return texture(dust_tex, p / size).r; }

void fragment() {
	// Ngoài bản đồ thì soi gương phần trong rồi tối dần, để lia sát mép không thấy một vạch cắt
	vec2 uv = 1.0 - abs(1.0 - mod(at / world, 2.0));
	float past = length(max(max(-at, at - world), 0.0));
	float inside_map = 1.0 - 0.94 * smoothstep(0.0, 300.0, past);
	vec2 wob = texture(noise_tex, at / 1100.0 + vec2(clock * 0.011, clock * -0.008)).rg - 0.5;
	vec2 suv = uv + wob * (7.0 + min(past, 200.0) * 1.6) / world;
	vec3 shape = texture(floor_shape, suv).rgb;
	vec3 normal = vec3(shape.rg * 2.0 - 1.0, 0.0);
	normal.z = sqrt(max(0.05, 1.0 - dot(normal.xy, normal.xy)));
	float high = shape.b;
	vec3 albedo = texture(floor_color, suv).rgb;
	vec3 base = texture(floor_light, suv).rgb;
	float lum = dot(base, vec3(0.3, 0.5, 0.2));

	// Vân nước chỉ rơi ở chỗ sáng và nông
	float beat = mod(clock * 0.42, 3.0);
	vec3 mixer = max(vec3(1.0 - min(beat, 3.0 - beat), 1.0 - abs(beat - 1.0), 1.0 - abs(beat - 2.0)), 0.0);
	float shallow = smoothstep(0.52, 0.72, high) * smoothstep(0.06, 0.36, lum);
	vec3 col = base * ambient * vec3(0.63, 0.87, 1.02);
	if (shallow > 0.0) {
		vec2 c1 = at / 560.0 + vec2(clock * 0.010, clock * 0.007) + wob * 0.16;
		vec2 c2 = vec2(at.x * 0.83 - at.y * 0.55, at.x * 0.55 + at.y * 0.83) / 430.0 - vec2(clock * 0.008, clock * -0.006) + wob.yx * 0.14;
		float web = dot(texture(caustics_tex, c1).rgb, mixer) * 0.62 + dot(texture(caustics_tex, c2).rgb, mixer.gbr) * 0.40;
		col += base * vec3(0.50, 0.92, 1.0) * web * shallow * 1.05 * ambient;
	}

	float room = 1.0 - 0.60 * smoothstep(0.12, 0.55, lum);   // nền đã sáng thì đèn không làm cháy thêm
	for (int i = 0; i < lamp_count; i++) {
		vec2 to = lamps[i].xy - at;
		if (dot(to, to) < lamps[i].z * lamps[i].z) {
			float far = length(to) / lamps[i].z;
			vec3 dir = normalize(vec3(to, lamps[i].z * 0.28));
			float fall = (1.0 - far) * (1.0 - far);
			float hit = max(dot(normal, dir), 0.0) * 1.15 + 0.10;
			col += albedo * lamp_tint[i] * hit * fall * lamps[i].w * room * smoothstep(0.10, 0.55, high);
		}
	}

	// Bụi biển trôi theo dòng: hai pha đổi ca cho nhau nên không bao giờ giật
	vec3 flow = texture(flow_tex, uv).rgb;
	vec2 way = (flow.rg * 2.0 - 1.0) * flow.b;
	float pa = fract(drift * 0.16), pb = fract(pa + 0.5);
	vec2 rest = vec2(clock * 5.0, clock * -3.5);
	float specks = dust(at - way * 330.0 * (pa - 0.5) + rest, 760.0) * (1.0 - abs(pa * 2.0 - 1.0))
		+ dust(at - way * 330.0 * (pb - 0.5) + rest + 371.0, 760.0) * (1.0 - abs(pb * 2.0 - 1.0));
	float fine = dust(at * 1.0 - way * 210.0 * (pa - 0.5) - rest * 0.6, 430.0) * (1.0 - abs(pa * 2.0 - 1.0))
		+ dust(at - way * 210.0 * (pb - 0.5) - rest * 0.6 + 193.0, 430.0) * (1.0 - abs(pb * 2.0 - 1.0));
	col += vec3(0.42, 0.72, 0.78) * specks * (0.16 + 0.55 * flow.b * (0.35 + rush));
	col += vec3(0.30, 0.60, 0.66) * fine * (0.06 + 0.50 * flow.b * (0.25 + rush));

	// Viền ô: ranh giới mềm giữa hai tâm gần nhất, chỉ sáng ở ô được nhắc tới
	if (lit) {
		float near_d = 1e9, next_d = 1e9; int who = 0;
		vec2 bent = at + (texture(noise_tex, at / 700.0).rg - 0.5) * 90.0;
		for (int i = 0; i < 16; i++) {
			float d = length(bent - areas[i].xy) - areas[i].z;
			if (d < near_d) { next_d = near_d; near_d = d; who = i; } else if (d < next_d) { next_d = d; }
		}
		if (areas[who].w > 0.001) {
			float inside = smoothstep(26.0, -30.0, near_d);
			float rim = exp(-abs(near_d - 4.0) / 13.0) * smoothstep(0.0, 26.0, next_d - near_d);
			float dash = 0.55 + 0.45 * sin((atan(at.y - areas[who].y, at.x - areas[who].x) * 26.0) + clock * 1.6);
			col += area_tint[who] * areas[who].w * (inside * 0.045 + rim * 0.42 * dash);
		}
	}
	COLOR = vec4(col * inside_map, 1.0);
}
