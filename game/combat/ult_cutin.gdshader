shader_type canvas_item;
render_mode unshaded;
// 大招特寫:一條斜切的橫帶,裡面是角色的高清畫作,帶一道掃光與速度線。
// 畫作只取角色所在的一側,寬高比跟著螢幕算,不會拉伸變形。

uniform sampler2D art : source_color, filter_linear_mipmap, repeat_disable;
uniform float art_aspect = 3.0;
uniform float band_aspect = 1.9;
uniform float open = 0.0;
uniform float wipe = 0.0;
uniform float pan = 0.0;
uniform float sweep = -1.0;
uniform float lines = 0.0;
uniform float slant = -0.1;
uniform float clock = 0.0;
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.4, 1.0);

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
	float room = max(1.0 - abs(slant), 0.001);
	float mid = 0.5 + slant * (UV.x - 0.5);
	float half_open = 0.5 * room * open;
	float off = abs(UV.y - mid);
	float inside = smoothstep(half_open, half_open - 0.008, off);
	// 從左往右揭開,前緣也是斜的。
	float lead = wipe * 1.25 - 0.1 - (UV.y - 0.5) * 0.35;
	float shown = smoothstep(lead, lead - 0.02, UV.x);
	float front = exp(-pow((UV.x - lead) / 0.02, 2.0)) * step(wipe, 0.999);
	// 取畫作:高度填滿橫帶,寬度依比例取角色那一側。
	float v = (UV.y - mid) / room + 0.5;
	float span = clamp(band_aspect / (room * art_aspect), 0.1, 1.0);
	float u = UV.x * span + pan * (1.0 - span);
	vec3 paint = texture(art, vec2(u, clamp(v, 0.0, 1.0))).rgb;
	paint = mix(vec3(dot(paint, vec3(0.21, 0.72, 0.07))), paint, 1.12) * 1.04;
	// 速度線。
	float streak = pow(noise(vec2(UV.x * 2.4 - clock * 11.0, v * 46.0)), 8.0) * lines * smoothstep(0.25, 0.9, UV.x);
	paint += tint.rgb * streak * 1.1 + vec3(streak * 0.5);
	// 掃光。
	float bar = exp(-pow((UV.x + (v - 0.5) * 0.3 - sweep) / 0.06, 2.0)) * step(0.0, sweep);
	paint += vec3(1.0, 0.97, 0.9) * bar * 0.42;
	// 右端淡進主色,上下邊緣壓暗一點,像鑲在畫框裡。
	paint = mix(paint, tint.rgb * 0.22, smoothstep(0.78, 1.0, UV.x) * 0.6);
	paint *= 1.0 - 0.4 * smoothstep(half_open - 0.07, half_open, off);
	float rim = exp(-pow((off - half_open) / 0.011, 2.0)) * smoothstep(0.0, 0.2, open);
	vec3 colour = paint * inside + (tint.rgb * 1.2 + vec3(0.35)) * (rim + front * inside);
	float alpha = max(inside, rim) * shown;
	COLOR = vec4(colour, alpha);
}
