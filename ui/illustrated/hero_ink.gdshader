shader_type canvas_item;
render_mode unshaded;

// Resolve the miniature painting at four subpixel positions, preserving the
// original tint, equipment opacity and the incoming recovery crossfade.
varying vec4 ink_tint;
varying vec2 world_at;
uniform vec4 cloth : source_color = vec4(0.0);

#include "res://ui/illustrated/scene_light.gdshaderinc"

void vertex() {
	ink_tint = COLOR;
	world_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	vec2 a = (dx + dy) * 0.28;
	vec2 b = (dx - dy) * 0.28;
	vec4 paint = 0.25 * (texture(TEXTURE, UV + a) + texture(TEXTURE, UV - a)
		+ texture(TEXTURE, UV + b) + texture(TEXTURE, UV - b));
	float above = texture(TEXTURE, UV - dy * 1.35 - dx * 0.55).a;
	float below = texture(TEXTURE, UV + dy * 1.35 + dx * 0.55).a;
	float light = dot(paint.rgb, vec3(0.21, 0.72, 0.07));
	paint.rgb = mix(vec3(light), paint.rgb, 1.22);
	if (cloth.a > 0.0) {
		// Blue, teal and violet fabric on the original sheets. Keep warm fur,
		// the brass buckle and neutral highlights in the source palette.
		float chroma = max(paint.b, paint.g) - paint.r;
		float mask = smoothstep(0.015, 0.106, chroma) * smoothstep(0.04, 0.15, light);
		vec3 dye = mix(cloth.rgb * (0.28 + light * 1.7), vec3(1.0,0.96,0.86), smoothstep(0.52,0.92,light));
		paint.rgb = mix(paint.rgb, dye, mask * 0.96);
	}
	paint.rgb = mix(paint.rgb, vec3(1.0, 0.90, 0.58), 0.52 * max(0.0, paint.a - above));
	// v1.4:大招的光照在身上(迎著光源的邊緣最亮)。
	// 有受光圖時,主光、輪廓光與大招的光都順著身體的形狀打上去。
	vec2 facing = form_facing(texture(NORMAL_TEXTURE, UV).rgb, dx, dy);
	paint.rgb = form_lit(paint.rgb, facing);
	vec4 reach = energy_reach(world_at);
	vec2 to_energy = energy_probe(reach, dx, dy);
	vec4 edge_reach = vec4(reach.xy, reach.z * (1.0 - form_weight(facing)), reach.w);
	paint.rgb = form_energy(energy_lit(paint.rgb, edge_reach, 1.0 - texture(TEXTURE, UV + to_energy).a), facing, reach);
	float edge = 0.86 * max(above, below) * (1.0 - paint.a);
	float alpha = paint.a + edge;
	vec3 color = (paint.rgb * paint.a + vec3(0.11, 0.065, 0.08) * edge) / max(0.001, alpha);
	COLOR = vec4(color, alpha) * ink_tint;
}
