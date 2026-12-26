// Đáy biển: ảnh render sẵn, thêm đèn của sinh vật, vân nước, bụi trôi theo dòng.
// Ba file dùng chung phần này: sea_floor (mức cao và vừa), sea_floor_rich (RICH, mức rất cao),
// sea_floor_bake (BAKE, vẽ nền đúng một lần cho mức nhẹ, sea_floor_light đọc lại).

uniform sampler2D floor_light : source_color, filter_linear;
uniform sampler2D floor_color : source_color, filter_linear;
uniform sampler2D floor_shape : filter_linear;
uniform sampler2D ground_tex : filter_linear;   // bốn bản đồ xếp chồng: dòng nước; cát, rạn, rừng tảo; hang, nước mở, máng nước; vũng và lối đi
uniform float terrain = 1.0;                   // 0 là như bản cũ
uniform vec4 whirl;                            // chỗ nước xoáy: x, y, tầm
uniform vec4 streams[4];                       // máng nước: x, y, hướng chảy
uniform sampler2D noise_tex : filter_linear, repeat_enable;
uniform sampler2D caustics_tex : filter_linear, repeat_enable;
uniform sampler2D dust_tex : filter_linear, repeat_enable;   // đỏ là bụi, lục là gợn cát thật quét từ bãi biển (Poly Haven, CC0)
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
uniform float sand_light = 0.80;   // cát sáng chừng nào so với bản vẽ đầu
uniform float deep = 1.0;          // 0 là sáng đều như bản cũ, 1 là vũng nhỏ giữa đáy sâu
varying vec2 over;            // chỗ đang nhìn, tính theo mặt bằng của bản đồ
#ifdef RICH
uniform vec2 eye;             // máy quay đứng trên chỗ nào
const float GROUND = 0.655;   // đáy vũng cao chừng này trong floor_shape
const float LEAN = 0.16;
#endif

void vertex() { over = VERTEX - skirt; }

// Nước xoáy: nhiều cánh cuộn vào giữa, cùng chiều kim đồng hồ như các chùm sợi. Càng vào trong càng quay nhanh.
vec2 swirl(vec2 from_middle, float reach) {
	float r = length(from_middle) / reach;
	float turn = atan(from_middle.y, from_middle.x) / 6.2831853;
	float wind = turn + 0.42 * log(r + 0.10) - clock * 0.022;
	// Lấy nhiễu theo góc và bán kính: số nguyên lần quanh vòng thì không có vết nối
	float broad = texture(noise_tex, vec2(wind * 2.0, r * 0.16 + 0.3)).r;
	float thin = texture(noise_tex, vec2(wind * 5.0 + 0.37, r * 0.10)).g;
	return vec2(broad, thin);
}


float dust(vec2 p, float size) { return texture(dust_tex, p / size).r; }

vec3 ground(vec2 uv, float which) { return texture(ground_tex, vec2(uv.x, (which + clamp(uv.y, 0.001, 0.999)) / 4.0)).rgb; }

#ifdef RICH
float height_at(vec2 p) { return texture(floor_shape, 1.0 - abs(1.0 - mod(p / world, 2.0))).b; }

// Đá cao hơn đáy vũng nên ở gần mắt hơn: càng xa giữa khung càng ngả ra ngoài, lia máy thì trôi nhanh hơn nền
vec2 lean_over(vec2 p) {
	vec2 slide = clamp(p - eye, vec2(-1100.0), vec2(1100.0)) * LEAN;
	vec2 q = p;
	// Bề cao đã làm mượt, để cả tảng đá cùng ngả chứ không xé theo từng cành
	for (int i = 0; i < 4; i++) q = p - slide * (ground(1.0 - abs(1.0 - mod(q / world, 2.0)), 3.0).b - GROUND);
	return q;
}

// Bóng đổ từ một ngọn đèn: đi từ chỗ này về phía đèn, gặp gì cao hơn tia sáng thì tối dần
float shade_from(vec2 p, float high, vec2 to) {
	float block = 0.0;
	for (int i = 1; i <= 9; i++) {
		float t = float(i) / 10.0; t *= t;
		block = max(block, (height_at(p + to * t) - mix(high + 0.015, 1.02, t)) / (0.35 + t));
	}
	return 1.0 - 0.88 * smoothstep(0.0, 0.10, block);
}

// Phù du phát sáng: đốm nhỏ, mỗi đốm một nhịp, trôi theo nước
float plankton(vec2 p, float size) {
	vec2 cell = floor(p / size);
	vec4 die = fract(sin(vec4(dot(cell, vec2(12.99, 78.23)), dot(cell, vec2(39.35, 11.14)), dot(cell, vec2(73.16, 52.24)), dot(cell, vec2(9.15, 83.16)))) * 4375.85);
	float far = length(p / size - cell - 0.2 - 0.6 * die.xy) * size;
	float wink = pow(0.5 + 0.5 * sin(clock * (0.7 + 1.6 * die.z) + die.w * 6.283), 4.0);
	return (smoothstep(2.6, 0.4, far) + 0.16 * smoothstep(9.0, 0.0, far)) * wink * step(0.45, die.w);
}
#endif

void fragment() {
	vec2 at = over;
#ifdef RICH
	at = lean_over(over);
	// Tảo và cỏ đáy lay theo nước
	float kelp = ground(1.0 - abs(1.0 - mod(at / world, 2.0)), 1.0).b;
	float bend = texture(noise_tex, over / 900.0 + vec2(clock * 0.030, clock * 0.012)).r - 0.5;
	at += vec2(sin(clock * 1.1 + over.x * 0.013 + over.y * 0.021), 0.5 * cos(clock * 0.9 + over.x * 0.019)) * (0.35 + 1.6 * abs(bend)) * 7.0 * kelp + bend * 26.0 * kelp;
#endif
	// Ngoài bản đồ thì soi gương phần trong rồi tối dần, để lia sát mép không thấy một vạch cắt
	vec2 uv = 1.0 - abs(1.0 - mod(at / world, 2.0));
	float past = length(max(max(-over, over - world), 0.0));
	float inside_map = 1.0 - 0.94 * smoothstep(0.0, 300.0, past);
	vec2 wob = texture(noise_tex, at / 1100.0 + vec2(clock * 0.011, clock * -0.008)).rg - 0.5;
	vec2 suv = uv + wob * (7.0 + min(past, 200.0) * 1.6) / world;
	vec3 shape = texture(floor_shape, suv).rgb;
	vec3 normal = vec3(shape.rg * 2.0 - 1.0, 0.0);
	normal.z = sqrt(max(0.05, 1.0 - dot(normal.xy, normal.xy)));
	float high = shape.b;
	vec3 albedo = texture(floor_color, suv).rgb;
	vec3 base = texture(floor_light, suv).rgb;
	vec3 ta = ground(uv, 1.0) * terrain;
	vec3 tb = ground(uv, 2.0) * terrain;
	// Chỗ nào trong ảnh là cát trần: sáng, hơi vàng, không phải cỏ
	float bare = smoothstep(0.36, 0.52, albedo.r) * smoothstep(0.0, 0.025, albedo.r - albedo.g) * smoothstep(0.03, 0.07, albedo.r - albedo.b) * (1.0 - smoothstep(0.08, 0.13, albedo.r - albedo.g)) * (1.0 - smoothstep(0.20, 0.30, albedo.r - albedo.b));
	float gray = dot(base, vec3(0.3, 0.5, 0.2));
	if (terrain > 0.0) {
		// Cát chỉ được vàng ở đồng cát. Nơi khác cũng có cát lót đáy thì ngả xanh lạnh, kẻo nhìn đâu cũng tưởng là cát
		base = mix(base, gray * vec3(0.86, 1.02, 1.12), bare * (1.0 - ta.r) * 0.75 * terrain);
		if (ta.r > 0.0) {
			// Cát: gợn thật ở hai cỡ, sống gợn trắng kem, rãnh nâu ấm. Màu nhạt chứ không vàng gắt, để không ngả bùn
			vec2 bendy = vec2(0.035 * sin(at.y / 170.0 + 1.3), 0.030 * sin(at.x / 210.0) + 0.018 * sin(at.x / 83.0 + at.y / 140.0));
			vec2 lie = vec2(at.x * 0.94 + at.y * 0.34, at.y * 0.94 - at.x * 0.34);
			float small = texture(dust_tex, (lie / 1700.0 + bendy) * 0.5).g;
			float fine_ = texture(dust_tex, (lie / 520.0 + bendy + 0.4) * 0.5).g;
			float broad = texture(noise_tex, at / 1500.0 + 0.15).r;
			float glint = pow(texture(noise_tex, at / 60.0).r, 12.0) * 9.0;
			// Giữa vũng sáng ấm, ra mép tối dần
			float heart = smoothstep(0.15, 1.0, ta.r);
			float lit_ = (mix(0.34, clamp(gray, 0.16, 0.44), 0.35) + 0.10 * (broad - 0.5)) * (0.16 + 1.18 * small + 0.20 * fine_) * mix(0.60, 1.06, heart);
			vec3 warm = mix(vec3(0.115, 0.135, 0.155), vec3(0.560, 0.505, 0.405), smoothstep(0.08, 0.30, lit_));
			warm = mix(warm, vec3(0.96, 0.92, 0.83), smoothstep(0.24, 0.50, lit_));
			warm += vec3(0.30, 0.27, 0.21) * glint * smoothstep(0.30, 0.45, lit_);
			float on = ta.r * mix(0.90, 1.0, bare);
			warm = mix(vec3(dot(warm, vec3(0.3, 0.5, 0.2))) * vec3(0.92, 1.0, 1.06), warm, 0.68);
			base = mix(base, warm * 0.54 * sand_light / vec3(0.63, 0.87, 1.02), on);
			albedo = mix(albedo, vec3(0.36, 0.42, 0.46) * (0.45 + 0.75 * small), on * 0.92);
		}
		if (ta.g > 0.0) {
			// Rạn: san hô rõ màu hơn, và những chùm nhỏ mọc bám trên đáy
			// Rạn: nhiều nắng nên sáng hơn chỗ khác. San hô thật phát quang, mỗi đốm một màu, lấp lánh lệch nhịp nhau
			vec3 own = albedo - dot(albedo, vec3(0.333));
			base = base * (1.0 + 0.50 * ta.g) + own * 0.05 * ta.g * (1.0 - bare);
			vec2 cell = floor(at / 15.0);
			vec4 die = texture(noise_tex, cell * vec2(0.1371, 0.0933));
			float roll = fract(die.r * 91.7 + die.g * 37.3);
			if (roll > 0.72) {
				vec2 spot = (cell + 0.5 + (vec2(fract(roll * 57.0), fract(roll * 131.0)) - 0.5) * 0.7) * 15.0;
				float near_ = length(at - spot);
				float hue = fract(roll * 23.0);
				vec3 glow = hue < 0.25 ? vec3(1.0, 0.42, 0.72) : hue < 0.5 ? vec3(0.62, 0.48, 1.0) : hue < 0.75 ? vec3(0.30, 0.82, 1.0) : vec3(1.0, 0.70, 0.50);
				float wink = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(clock * (0.8 + hue) + roll * 80.0), 3.0);
				base += glow * wink * ta.g * (smoothstep(3.8, 0.5, near_) * 1.0 + smoothstep(12.0, 0.0, near_) * 0.10);
			}
		}
		if (ta.b > 0.0) {
			float sway = texture(noise_tex, vec2(at.x / 150.0 + 0.10 * sin(clock * 0.5 + at.y * 0.006), at.y / 700.0)).r;
			base = mix(base, base * vec3(0.66, 1.12, 0.66) + vec3(0.004, 0.040, 0.012) * smoothstep(0.4, 0.75, sway), ta.b * 0.85);
		}
		if (tb.r > 0.0) {
			// Hang: tối và ngả tím, mép đá đổ bóng vào
			float brink = 4.0 * tb.r * (1.0 - tb.r);
			base = mix(base, clamp(gray, 0.13, 0.40) * vec3(0.70, 0.48, 0.92) + vec3(0.010, 0.0, 0.014), tb.r * 0.92) * (1.0 - 0.50 * brink);
		}
		if (tb.g > 0.0) base = mix(base, min(gray, 0.5) * vec3(0.56, 0.82, 0.86) + vec3(0.0, 0.012, 0.018), tb.g * 0.75);
		if (tb.b > 0.0) base = mix(base, gray * vec3(0.60, 1.0, 1.05) + vec3(0.0, 0.018, 0.024), tb.b * 0.65);
	}
	float lum = gray;
	if (deep > 0.0) {
		// Vũng nhỏ giữa đáy sâu: vũng và lối đi giữ nguyên ánh sáng, vách đá quanh đó chìm dần vào nước xanh đen.
		// Nước sâu nuốt màu đỏ trước rồi tới lục, nên chỗ tối còn lại toàn lam.
		float glade = smoothstep(0.10, 0.62, ground(uv, 3.0).r);
		float sunk = (1.0 - glade) * deep;
		base = mix(base, vec3(gray), 0.35 * sunk) * mix(vec3(1.0), vec3(0.34, 0.44, 0.56), sunk);
		// Chỗ sáng nhất dịu xuống, để không chỗ nào chói giữa vùng tối
		float now = dot(base, vec3(0.3, 0.5, 0.2));
		base /= 1.0 + 0.9 * deep * max(now - 0.26, 0.0);
	}

#ifdef RICH
	// Khối và bóng: ánh sáng từ phía trên bên trái, cùng phía với cột nắng. Mỗi mỏm đá đổ bóng mềm xuống chỗ thấp cạnh nó
	const vec2 SUN = vec2(-0.62, -0.78);
	float hide = 0.0;
	for (int i = 1; i <= 7; i++) {
		float reach = float(i) * 9.0;
		hide = max(hide, texture(floor_shape, suv + SUN * reach / world).b - high - reach * 0.0016);
	}
	float slope = dot(normal.xy, SUN);
	float form = clamp(1.0 + slope * 0.85, 0.50, 2.1) * (1.0 - 0.58 * smoothstep(0.02, 0.16, hide));
	// Khe thấp hơn xung quanh thì ít sáng lọt vào
	float around = 0.25 * (texture(floor_shape, suv + vec2(26.0, 0.0) / world).b + texture(floor_shape, suv - vec2(26.0, 0.0) / world).b
		+ texture(floor_shape, suv + vec2(0.0, 26.0) / world).b + texture(floor_shape, suv - vec2(0.0, 26.0) / world).b);
	form *= 1.0 - 0.75 * clamp((around - high) * 3.0, 0.0, 0.7);
	// Cát và rừng tảo có gợn riêng, thêm bóng nhiều thì thành bẩn
	form = mix(form, 1.0 + 0.35 * (form - 1.0), max(ta.r, ta.b));
	base *= form * 1.16;
	// Sườn đón sáng ánh lên lam, như có nước ở giữa
	base += vec3(0.030, 0.095, 0.120) * smoothstep(0.18, 0.60, slope) * smoothstep(0.08, 0.40, gray) * (1.0 - max(ta.r, ta.b));
#endif

#ifdef BAKE
	// Căn bậc hai: chỗ tối được nhiều nấc màu hơn, kẻo loang thành vệt
	COLOR = vec4(sqrt(clamp(base, 0.0, 1.0)), 1.0);
#else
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
#ifdef RICH
	// Vân nắng tách màu ở mép, phủ khắp chỗ sáng chứ không riêng chỗ nông
	float open_ = smoothstep(0.05, 0.30, lum) * (0.35 + 0.65 * smoothstep(0.35, 0.60, high));
	if (open_ > 0.0) {
		vec2 c3 = at / 340.0 + vec2(clock * -0.012, clock * 0.009) + wob * 0.22;
		vec3 split = vec3(dot(texture(caustics_tex, c3 - 0.0035).rgb, mixer.brg), dot(texture(caustics_tex, c3).rgb, mixer.brg), dot(texture(caustics_tex, c3 + 0.0035).rgb, mixer.brg));
		// Cát đã sáng sẵn: chỉ thoáng một lớp vân mờ, kẻo thành vệt trắng gắt
		col += base * split * split * vec3(0.72, 0.95, 1.02) * open_ * ambient * mix(1.0, 0.22, ta.r) * (1.0 - 0.6 * smoothstep(0.20, 0.50, lum));
	}
	// Sương sâu trôi trong những chỗ tối quanh vũng
	float deep_haze = texture(noise_tex, (at + vec2(clock * 9.0, clock * -5.0)) / 1700.0).r * 0.65 + texture(noise_tex, (at - vec2(clock * 6.0, clock * 8.0)) / 640.0).g * 0.35;
	col += vec3(0.004, 0.021, 0.031) * smoothstep(0.50, 0.78, deep_haze) * (1.0 - smoothstep(0.05, 0.30, lum)) * ambient;
#endif

	float room = 1.0 - 0.60 * smoothstep(0.12, 0.55, lum);   // nền đã sáng thì đèn không làm cháy thêm
#ifdef RICH
	float near_life = 0.0;
#endif
	for (int i = 0; i < lamp_count; i++) {
		vec2 to = lamps[i].xy - at;
		if (dot(to, to) < lamps[i].z * lamps[i].z) {
			float far = length(to) / lamps[i].z;
			vec3 dir = normalize(vec3(to, lamps[i].z * 0.28));
			float fall = (1.0 - far) * (1.0 - far);
			float hit = max(dot(normal, dir), 0.0) * 1.15 + 0.10;
#ifdef RICH
			// Đèn của sinh vật đứng thấp, nên đá quanh nó đổ bóng dài và mặt đá ướt ánh lên
			// Đồng cát thì phẳng: sỏi vùi dưới cát không đổ bóng, không ánh ướt
			float rocky = 1.0 - 0.92 * ta.r;
			float open_way = mix(1.0, shade_from(at, high, to), rocky);
			vec3 half_way = normalize(dir + vec3(0.0, 0.0, 1.0));
			float wet = pow(max(dot(normal, half_way), 0.0), 26.0) * smoothstep(0.02, 0.25, far);
			float grow = (1.0 - far) * lamps[i].w * open_way * rocky;
			col += albedo * lamp_tint[i] * max(dot(normal, dir), 0.0) * grow * 0.85 * room;
			col += lamp_tint[i] * wet * grow * 0.20;
			near_life += (1.0 - far) * lamps[i].w * fall;
			hit *= open_way;
#endif
			col += albedo * lamp_tint[i] * hit * fall * lamps[i].w * room * smoothstep(0.10, 0.55, high);
		}
	}

#ifdef RICH
	// Phù du thưa khắp đáy, dày và sáng hẳn lên quanh sinh vật
	vec2 float_ = over - (over - eye) * 0.05 + vec2(clock * 5.0 + drift * 14.0, clock * -4.0 + sin(clock * 0.4) * 8.0);
	float sparks = plankton(float_, 46.0) + plankton(float_ * 1.31 + 517.0, 71.0);
	col += mix(vec3(0.16, 0.85, 0.95), vec3(0.45, 1.0, 0.72), plankton(float_ * 0.21, 90.0)) * sparks * (0.20 + 2.4 * min(near_life, 0.8));
#endif

	// Bụi biển trôi theo dòng: hai pha đổi ca cho nhau nên không bao giờ giật
	vec3 flow = ground(uv, 0.0);
	vec2 way = (flow.rg * 2.0 - 1.0) * flow.b;
	float pa = fract(drift * 0.16), pb = fract(pa + 0.5);
	vec2 rest = vec2(clock * 5.0, clock * -3.5);
	float specks = dust(at - way * 330.0 * (pa - 0.5) + rest, 760.0) * (1.0 - abs(pa * 2.0 - 1.0))
		+ dust(at - way * 330.0 * (pb - 0.5) + rest + 371.0, 760.0) * (1.0 - abs(pb * 2.0 - 1.0));
	float fine = dust(at * 1.0 - way * 210.0 * (pa - 0.5) - rest * 0.6, 430.0) * (1.0 - abs(pa * 2.0 - 1.0))
		+ dust(at - way * 210.0 * (pb - 0.5) - rest * 0.6 + 193.0, 430.0) * (1.0 - abs(pb * 2.0 - 1.0));
	col += vec3(0.42, 0.72, 0.78) * specks * (0.16 + 0.55 * flow.b * (0.35 + rush));
	col += vec3(0.30, 0.60, 0.66) * fine * (0.06 + 0.50 * flow.b * (0.25 + rush));

	if (terrain > 0.0) {
		vec2 out_of = over - whirl.xy;
		float r = length(out_of) / whirl.z;
		if (r < 1.25) {
			vec2 arms = swirl(out_of + wob * 60.0, whirl.z);
			float ring = smoothstep(1.22, 0.62, r) * smoothstep(0.05, 0.30, r);
			float line = smoothstep(0.50, 0.70, arms.x) * 0.55 + smoothstep(0.56, 0.72, arms.y) * 0.75;
			col = mix(col, col * 0.45, smoothstep(0.42, 0.0, r) * terrain);
			col += vec3(0.16, 0.34, 0.40) * line * ring * 0.62 * terrain;
		}
		if (tb.b > 0.0) for (int i = 0; i < 4; i++) {
			vec2 far = over - streams[i].xy;
			if (dot(far, far) > 90000.0) continue;
			vec2 dir = streams[i].zw;
			vec2 p = vec2(dot(far, dir), dot(far, vec2(-dir.y, dir.x)) + wob.x * 90.0);
			float a = texture(noise_tex, vec2((p.x - clock * 46.0) / 1500.0, p.y / 190.0 + 0.1)).r;
			float b = texture(noise_tex, vec2((p.x - clock * 70.0) / 1100.0, p.y / 110.0 + 0.6)).g;
			col += vec3(0.15, 0.33, 0.38) * (smoothstep(0.52, 0.72, a) * 0.6 + smoothstep(0.58, 0.74, b) * 0.6) * tb.b * 0.55;
		}
	}

	// Viền ô: ranh giới mềm giữa hai tâm gần nhất, chỉ sáng ở ô được nhắc tới
	if (lit) {
		float near_d = 1e9, next_d = 1e9; int who = 0;
		vec2 bent = over + (texture(noise_tex, over / 700.0).rg - 0.5) * 90.0;
		for (int i = 0; i < 16; i++) {
			float d = length(bent - areas[i].xy) - areas[i].z;
			if (d < near_d) { next_d = near_d; near_d = d; who = i; } else if (d < next_d) { next_d = d; }
		}
		if (areas[who].w > 0.001) {
			float inside = smoothstep(26.0, -30.0, near_d);
			float rim = exp(-abs(near_d - 4.0) / 13.0) * smoothstep(0.0, 26.0, next_d - near_d);
			float dash = 0.55 + 0.45 * sin((atan(over.y - areas[who].y, over.x - areas[who].x) * 26.0) + clock * 1.6);
			col += area_tint[who] * areas[who].w * (inside * 0.045 + rim * 0.42 * dash);
		}
	}
	COLOR = vec4(col * inside_map, 1.0);
#endif
}
