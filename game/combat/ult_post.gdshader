shader_type canvas_item;
render_mode unshaded;
// 大招的整個畫面效果:衝擊波把畫面推開、朝爆發點的徑向模糊、色散、提亮、邊緣壓暗與速度線。
// 只在大招的一秒左右顯示;其餘時間這個節點是隱藏的,不佔效能。

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 center = vec2(0.5, 0.5);
uniform float aspect = 0.46;
uniform float wave = 0.0;
uniform float wave_power = 0.0;
uniform float blur = 0.0;
uniform float chroma = 0.0;
uniform float flash = 0.0;
uniform float vignette = 0.0;
uniform float lines = 0.0;
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.4, 1.0);
uniform float seed = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 away = uv - center;
	vec2 metric = vec2(away.x * aspect, away.y);
	float r = length(metric);
	vec2 dir = r > 0.0001 ? metric / r : vec2(0.0);
	vec2 dir_uv = vec2(dir.x / aspect, dir.y);
	// 衝擊波:環上的畫面被往外推。
	float crest = exp(-pow((r - wave) / 0.04, 2.0)) * wave_power;
	uv -= dir_uv * crest;
	// 徑向模糊加色散。
	vec3 colour = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		float step_at = float(i) / 5.0;
		vec2 at = mix(uv, center, blur * step_at);
		vec2 split = dir_uv * chroma * (0.4 + r * 2.0);
		colour.r += texture(screen, at + split).r;
		colour.g += texture(screen, at).g;
		colour.b += texture(screen, at - split).b;
	}
	colour /= 6.0;
	// 速度線:畫面外圈朝中心的細亮線。
	float angle = atan(metric.y, metric.x);
	float streak = pow(noise(vec2(cos(angle), sin(angle)) * 38.0 + seed), 9.0) * smoothstep(0.22, 0.6, r);
	colour += tint.rgb * streak * lines * 1.6 + vec3(streak * lines * 0.8);
	// 衝擊環本身帶一點光。
	colour += tint.rgb * crest * 5.0;
	// 提亮(中心最亮)與邊緣壓暗。
	colour += (tint.rgb * 0.6 + vec3(0.4)) * flash * (0.35 + 0.65 * smoothstep(0.7, 0.0, r));
	colour *= 1.0 - vignette * smoothstep(0.18, 0.75, r);
	COLOR = vec4(colour, 1.0);
}
