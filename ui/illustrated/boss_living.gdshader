shader_type canvas_item;
render_mode unshaded;

// 頭目「活畫」:同一張畫,讓披風、翅膀、尾巴、觸手自己擺動,身體會呼吸,
// 再用場上的光把牠「放進」戰場(迎光的邊緣亮一線、背光的邊緣暗一點、腳邊吃進地面的顏色)。
// 部位資料在 data/bosses/living_paint.json;這裡只負責畫。受擊閃白沿用 hit_flash 的算法。

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// 這一格在整張圖上的位置(UV 的 x, y, 寬, 高)與寬高比。格子以外一律透明,不會畫到隔壁的姿勢。
uniform vec4 cell = vec4(0.0, 0.0, 1.0, 1.0);
uniform float aspect = 1.0;
uniform float clock = 0.0;
uniform float feet = 0.97;
uniform float breath = 0.0;
uniform float breath_speed = 0.3;
// 軟骨:從根部(不動)到末端(擺動最大)的一段。span = 根 xy、末端 xy;feel = 半徑、幅度、每秒幾次、相位。
uniform int bone_count = 0;
uniform vec4 bone_span[6];
uniform vec4 bone_feel[6];
// 原畫被圖邊切掉的地方(例如噴出去的火),在這一側淡出:左、上、右、下。
uniform vec4 fade = vec4(0.0);
uniform vec4 rim : source_color = vec4(1.0, 0.93, 0.76, 0.0);
uniform float shade = 0.0;
uniform vec4 ground : source_color = vec4(0.62, 0.66, 0.52, 0.0);
// 發光點(護目鏡、法杖水晶、魔劍):xy、半徑、每秒幾次;顏色的 a 是強度。
uniform int glint_count = 0;
uniform vec4 glint_at[3];
uniform vec4 glint_color[3];

#include "res://ui/illustrated/scene_light.gdshaderinc"

varying vec4 ink_tint;
varying vec2 world_at;

void vertex() {
	ink_tint = COLOR;
	world_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float inside(vec2 uv) {
	vec2 c = (uv - cell.xy) / cell.zw;
	return step(0.0, c.x) * step(c.x, 1.0) * step(0.0, c.y) * step(c.y, 1.0);
}

void fragment() {
	vec2 wide = vec2(aspect, 1.0);
	vec2 q = (UV - cell.xy) / cell.zw;
	// 呼吸:腳底不動,越高的地方起伏越大;吸氣時胸口同時微微變寬。
	float rise = max(0.0, feet - q.y);
	float swell = breath * sin(clock * 6.2832 * breath_speed);
	q.y += rise * swell;
	q.x -= (q.x - 0.5) * swell * 0.4 * smoothstep(0.0, 0.5, rise);
	for (int i = 0; i < bone_count; i++) {
		vec2 root = bone_span[i].xy;
		vec2 along = (bone_span[i].zw - root) * wide;
		vec2 rel = (q - root) * wide;
		float t = clamp(dot(rel, along) / max(dot(along, along), 0.00001), 0.0, 1.0);
		float reach = bone_feel[i].x * mix(0.8, 1.2, t);
		float weight = (1.0 - smoothstep(reach * 0.5, reach, length(rel - along * t))) * t * sqrt(t);
		float turn = clock * 6.2832 * bone_feel[i].z;
		float wave = sin(turn - t * 2.6 + bone_feel[i].w) + 0.4 * sin(turn * 2.17 - t * 4.4 + bone_feel[i].w * 1.9);
		vec2 across = normalize(vec2(-along.y, along.x));
		q -= across * (bone_feel[i].y * weight * wave) / wide;
	}
	vec2 uv = cell.xy + q * cell.zw;
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	vec2 a = (dx + dy) * 0.28;
	vec2 b = (dx - dy) * 0.28;
	vec4 s0 = texture(TEXTURE, uv + a);
	vec4 s1 = texture(TEXTURE, uv - a);
	vec4 s2 = texture(TEXTURE, uv + b);
	vec4 s3 = texture(TEXTURE, uv - b);
	s0.a *= inside(uv + a);
	s1.a *= inside(uv - a);
	s2.a *= inside(uv + b);
	s3.a *= inside(uv - b);
	float alpha = 0.25 * (s0.a + s1.a + s2.a + s3.a);
	vec3 color = (s0.rgb * s0.a + s1.rgb * s1.a + s2.rgb * s2.a + s3.rgb * s3.a) / max(0.0001, alpha * 4.0);
	// 被圖邊切掉的筆觸淡出,不留一條直線。
	if (fade.x > 0.0) { alpha *= smoothstep(0.0, fade.x, q.x); }
	if (fade.y > 0.0) { alpha *= smoothstep(0.0, fade.y, q.y); }
	if (fade.z > 0.0) { alpha *= smoothstep(0.0, fade.z, 1.0 - q.x); }
	if (fade.w > 0.0) { alpha *= smoothstep(0.0, fade.w, 1.0 - q.y); }
	// 場上的光從左上方來:往光的方向看出去是空的,就是迎光的邊緣;反方向是背光的邊緣。
	vec2 toward = (dx * -0.6 + dy * -0.8) * 2.6;
	float lit_uv = inside(uv + toward);
	float open = 1.0 - texture(TEXTURE, uv + toward).a * lit_uv;
	float closed = 1.0 - texture(TEXTURE, uv - toward).a * inside(uv - toward);
	float light = dot(color, vec3(0.2126, 0.7152, 0.0722));
	// 有受光圖的頭目由受光圖打光;沒有的沿用描邊式的迎光與背光。
	vec2 facing = form_facing(texture(NORMAL_TEXTURE, uv).rgb, dx, dy) * inside(uv);
	float edge_only = 1.0 - form_weight(facing);
	color += rim.rgb * (rim.a * open * edge_only * (0.35 + 0.65 * light));
	color *= 1.0 - shade * closed * edge_only;
	color = form_lit(color, facing);
	// v1.4:大招、階段轉換與倒下的爆發照在身上。
	vec4 reach = energy_reach(world_at);
	vec2 to_energy = energy_probe(reach, dx, dy);
	vec4 edge_reach = vec4(reach.xy, reach.z * edge_only, reach.w);
	color = form_energy(energy_lit(color, edge_reach, 1.0 - texture(TEXTURE, uv + to_energy).a * inside(uv + to_energy)), facing, reach);
	// 腳邊吃進地面的顏色,角色才像站在地上,而不是貼在畫面上。
	float sit = smoothstep(feet - 0.22, feet, q.y);
	color *= mix(vec3(1.0), ground.rgb, ground.a * sit * sit);
	// 發光點:畫在身上會提亮,超出身體的部分是一圈柔光。
	vec3 glow = vec3(0.0);
	for (int i = 0; i < glint_count; i++) {
		vec2 away = (q - glint_at[i].xy) * wide;
		float r = max(glint_at[i].z, 0.001);
		float pulse = 0.7 + 0.3 * sin(clock * 6.2832 * glint_at[i].w + float(i) * 2.1);
		glow += glint_color[i].rgb * (glint_color[i].a * pulse * exp(-dot(away, away) / (r * r)));
	}
	float halo = clamp(max(glow.r, max(glow.g, glow.b)), 0.0, 1.0) * 0.6 * (1.0 - alpha);
	float cover = alpha + halo;
	color = (color * alpha + glow * (0.6 * (1.0 - alpha))) / max(0.0001, cover) + glow * alpha * 0.7;
	vec4 paint = vec4(color, cover) * ink_tint;
	float glaze = mix(0.16, 0.72, smoothstep(0.02, 0.72, dot(paint.rgb, vec3(0.2126, 0.7152, 0.0722))));
	float white_hit = step(0.99, min(flash_color.r, min(flash_color.g, flash_color.b)));
	paint.rgb = mix(paint.rgb, flash_color.rgb, flash * mix(1.0, glaze, white_hit));
	COLOR = paint;
}
