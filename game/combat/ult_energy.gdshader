shader_type canvas_item;
render_mode blend_add, unshaded;
// 大招的能量光效(全部用算的,沒有貼圖):蓄力時光往中心聚、斬下時白熱核心、放射光芒與衝擊環。
// style:0 騎士(環繞一圈的弧形劍光)、1 法師(光球)、2 弓箭手(朝面向散開的光扇)、3 素的(頭目與過關)。

uniform vec4 tint : source_color = vec4(1.0, 0.76, 0.28, 1.0);
uniform vec4 fringe : source_color = vec4(1.0, 0.42, 0.16, 1.0);
uniform float charge = 0.0;
uniform float burst = -1.0;
uniform float style = 0.0;
uniform vec2 facing = vec2(1.0, 0.0);
uniform float seed = 0.0;
uniform float clock = 0.0;
uniform float power = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float gain = 0.5;
	for (int i = 0; i < 4; i++) {
		value += gain * noise(p);
		p *= 2.03;
		gain *= 0.5;
	}
	return value;
}

// 沿著角度的雜訊(在圓上取樣,所以 0 度與 360 度接得起來)。
float ring_noise(float angle, float density, float offset) {
	return noise(vec2(cos(angle), sin(angle)) * density + vec2(offset + seed, seed * 1.7));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.y, p.x);
	float glow = 0.0;
	float edge = 0.0;
	float hot = 0.0;
	float face = atan(facing.y, facing.x);
	float turn = abs(mod(a - face + PI, TAU) - PI);
	float cone = (style > 1.5 && style < 2.5) ? smoothstep(1.0, 0.25, turn) : 1.0;

	if (burst < 0.0 && charge > 0.0) {
		float c = charge;
		// 往中心聚的光絲。
		float strand = pow(ring_noise(a, 7.0, 0.0), 4.0) * 2.4 + pow(ring_noise(a, 19.0, 3.0), 7.0) * 3.0;
		float travel = fract(r * 1.3 + clock * 2.6 + ring_noise(a, 3.0, 5.0));
		float dash = smoothstep(0.0, 0.12, travel) * smoothstep(0.7, 0.12, travel);
		glow += strand * dash * smoothstep(1.0, 0.3, r) * smoothstep(0.04, 0.22, r) * c;
		// 身邊往上竄的氣焰。
		float flame = fbm(vec2(p.x * 4.0, p.y * 3.0 + clock * 3.2) + seed);
		float body = length(p * vec2(1.0, 0.72) + vec2(0.0, 0.06));
		glow += smoothstep(0.36 * c + 0.05, 0.0, body - flame * 0.2) * c * 0.8;
		edge += smoothstep(0.42 * c + 0.05, 0.1, body - flame * 0.2) * c * 0.35;
		// 收攏的光環與核心。
		float closing = mix(0.95, 0.2, c * c);
		glow += exp(-pow((r - closing) / 0.018, 2.0)) * c * 0.9;
		hot += exp(-r * r * 70.0) * c * 1.3;
		if (style > 0.5 && style < 1.5) {
			// 法師:中心先聚成一顆轉動的光球。
			float orb = 0.2 * c;
			float cells = 0.5 + 0.5 * sin(fbm(p * 5.0 + vec2(clock * 1.5, -clock)) * 16.0);
			glow += smoothstep(orb, orb - 0.05, r) * (0.5 + cells * 0.8) * c;
			edge += exp(-pow((r - orb) / 0.02, 2.0)) * c * 1.4;
		}
	}

	if (burst >= 0.0) {
		float b = burst;
		float fade = 1.0 - b;
		float front = 1.0 - pow(1.0 - b, 3.0);
		// 白熱核心。
		float core = style < 0.5 ? 1.4 : (style < 1.5 ? 0.75 : 0.9);
		float tight = style < 0.5 ? 26.0 : 48.0;
		hot += exp(-r * r * (tight + 90.0 * b)) * fade * fade * core;
		// 放射光芒。
		float rays = pow(ring_noise(a, 11.0, 1.0), 3.0) * 1.7 + pow(ring_noise(a, 34.0, 2.0), 6.0) * 2.4;
		float reach = smoothstep(front * 1.02, front * 0.35, r) * smoothstep(0.0, 0.08, r);
		glow += rays * reach * fade * 1.15 * cone;
		// 衝擊環:內側主色、外側邊緣色。
		float width = 0.022 + 0.06 * b;
		float ring_at = front * 0.9;
		float ring_cone = mix(0.2, 1.0, cone);
		glow += exp(-pow((r - ring_at) / width, 2.0)) * fade * 1.7 * ring_cone;
		edge += exp(-pow((r - ring_at - width * 1.3) / (width * 1.2), 2.0)) * fade * 1.3 * ring_cone;
		// 第二道較慢的環。
		float second = front * 0.55;
		glow += exp(-pow((r - second) / 0.03, 2.0)) * fade * fade * 0.8 * ring_cone;
		if (style < 0.5) {
			// 騎士:一道弧形劍光繞身一圈,前緣最亮、後面拖尾。
			float sweep = min(b / 0.4, 1.0) * TAU * 1.12;
			float from = mod(a - face + PI * 0.6, TAU);
			// 月牙:尾巴從零慢慢變粗,刀尖收尖;不留硬邊。
			float tail = smoothstep(max(sweep - 2.6, 0.0), sweep, from);
			float tip = smoothstep(sweep + 0.03, sweep - 0.32, from);
			float lead = tail * tip;
			float vanish = 1.0 - smoothstep(0.38, 0.85, b);
			float track = 0.5 + 0.08 * from / TAU;
			float thick = 0.012 + 0.06 * lead;
			float blade = exp(-pow((r - track) / thick, 2.0)) * lead * vanish;
			glow += blade * 1.8;
			hot += exp(-pow((r - track) / (thick * 0.4), 2.0)) * pow(lead, 3.0) * vanish * 1.1;
			edge += exp(-pow((r - track - thick * 1.25) / (thick * 0.6), 2.0)) * lead * vanish * 1.5;
		} else if (style < 1.5) {
			// 法師:光球炸開成一團轉動的光。
			float orb = mix(0.2, 0.78, front);
			float cells = 0.5 + 0.5 * sin(fbm(p * 4.0 + vec2(clock * 2.0, -clock * 1.3)) * 18.0);
			float shell = 0.3 + 0.7 * smoothstep(orb * 0.25, orb * 0.95, r);
			glow += smoothstep(orb, orb - 0.12, r) * (0.25 + cells * 0.75) * shell * fade * fade;
			edge += exp(-pow((r - orb) / 0.035, 2.0)) * fade * 1.2;
			float stars = step(0.985, hash(floor(p * 46.0) + seed)) * smoothstep(orb + 0.25, orb - 0.1, r);
			hot += stars * fade * 1.6;
		} else if (style < 2.5) {
			// 弓箭手:朝面向散開的長光絲。
			float fan = pow(ring_noise(a, 26.0, 4.0), 5.0) * 3.2;
			glow += fan * cone * smoothstep(front * 1.15, 0.1, r) * smoothstep(0.03, 0.2, r) * fade * 1.6;
		}
	}

	vec3 colour = tint.rgb * glow + fringe.rgb * edge + vec3(1.0) * (hot + max(glow - 1.1, 0.0) * 0.35);
	// 壓住過曝:很亮的地方仍留得住主色,不會整片死白。
	float level = max(colour.r, max(colour.g, colour.b));
	colour *= 1.0 / (1.0 + max(level - 0.75, 0.0) * 0.8);
	float border = smoothstep(1.0, 0.82, r);
	COLOR = vec4(colour * border * power, 1.0);
}
