shader_type canvas_item;
// Vỏ trống của những mẻ trước, đục lỗ như vỏ tảo silic. Mỗi chiếc một dáng, chiếc nào cũng vỡ một góc.
// empty = 1 là chỗ thứ bảy: chỉ có một vòng lõm trên cát, chưa có vỏ.

uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
uniform float clock = 0.0;
uniform float kind = 0.0;
uniform float shown : hint_range(0.0, 1.0) = 0.0;
uniform float empty : hint_range(0.0, 1.0) = 0.0;

const vec3 GLASS = vec3(0.62, 0.86, 0.92);
const vec3 GOLD = vec3(1.0, 0.77, 0.36);

float hash(float n) {
	return fract(sin(n * 78.233) * 43758.5453);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float n = texture(noise_tex, UV * 0.8 + kind * 0.17).r;
	float angle = atan(p.y, p.x) + 0.25 * kind;
	float sides = 3.0 + kind;
	float edge = 0.62 * (1.0 + mix(0.16, 0.06, kind / 5.0) * cos(angle * sides)) + 0.02 * (n - 0.5);
	if (empty > 0.5) {
		edge = 0.62;
	}
	float r = length(p) / edge;
	float px = fwidth(r) * 1.4;
	vec3 tint = vec3(0.0);
	float a = 0.0;
	if (empty > 0.5) {
		float dash = smoothstep(0.30, 0.36, abs(fract(angle / TAU * 18.0) - 0.5) * 1.0 + 0.12);
		float ring = smoothstep(0.045 + px, 0.03, abs(r - 1.0)) * dash;
		float hollow = smoothstep(1.0, 0.72, r);
		float beat = 0.65 + 0.35 * sin(clock * 1.8);
		tint = GOLD * (ring * 1.1 + 0.16 * exp(-4.0 * abs(r - 1.0)) + 0.05 * hollow) * beat;
		a = max(ring, 0.42 * hollow);
	} else {
		// Góc vỡ, mép răng cưa
		float broken = TAU * hash(kind + 3.0);
		float away = abs(atan(sin(angle - broken), cos(angle - broken)));
		float jag = 0.10 * abs(fract(r * 5.0 + kind) - 0.5) + 0.12 * (n - 0.5);
		float open = smoothstep(0.42, 0.47, away + jag + 0.25 * smoothstep(0.55, 0.15, r));
		float rim = smoothstep(0.055 + px, 0.0, abs(r - 0.94));
		float inner = smoothstep(0.022 + px, 0.012, abs(r - 0.80));
		float rib = smoothstep(0.10, 0.02, abs(fract(angle / TAU * sides * 6.0) - 0.5) * r * 0.9) * step(r, 0.95) * smoothstep(0.24, 0.40, r);
		// Lỗ nhỏ xếp thành vòng, càng vào giữa càng thưa
		float row = floor(r * 9.0);
		float holes = max(6.0, floor(row * 5.0));
		vec2 cell = vec2((fract(angle / TAU * holes + 0.5 * mod(row, 2.0)) - 0.5) * TAU * r / holes * 9.0, fract(r * 9.0) - 0.5);
		float pore = smoothstep(0.34, 0.26, length(cell)) * step(r, 0.90) * step(1.0, row);
		float glass = smoothstep(0.99, 0.94, r);
		float dome = sqrt(max(0.0, 1.0 - r * r));
		float light = 0.55 + 0.45 * dot(normalize(p + 0.0001), normalize(vec2(-0.35, 0.95)));
		tint = mix(vec3(0.045, 0.125, 0.150), vec3(0.26, 0.47, 0.50), light * light) * (0.45 + 0.75 * n) * glass;
		tint += GLASS * (rim * (0.30 + 0.95 * light) + inner * 0.30 + rib * 0.22);
		// Ánh ngũ sắc của vỏ cũ, và một vệt bóng
		tint += (0.5 + 0.5 * cos(vec3(0.0, 2.1, 4.2) + 9.0 * r + 3.0 * angle + 4.0 * n)) * vec3(0.10, 0.12, 0.15) * glass;
		tint += vec3(0.8, 0.95, 1.0) * smoothstep(0.30, 0.0, length((p - vec2(-0.22, -0.26)) * vec2(1.0, 1.9))) * 0.30 * dome;
		tint = mix(tint, vec3(0.004, 0.014, 0.020), pore * 0.88 * (1.0 - rim) * (1.0 - 0.8 * rib));
		tint += GOLD * 0.16 * exp(-6.0 * abs(r - 0.95)) * light;
		a = clamp(rim + glass * 0.94, 0.0, 1.0) * open;
	}
	// Hiện ra khi đèn của đàn quét tới
	COLOR = vec4(tint, a * smoothstep(0.0, 1.0, shown));
}
