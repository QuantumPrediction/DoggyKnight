shader_type canvas_item;
// Keep the painted ink contours visible through a bright hit.

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

// v1.4 場上的光:迎光(左上)的邊緣亮一線、背光的邊緣暗一點,與頭目的畫法一致;大招的光會照亮附近的角色。
uniform vec4 scene_rim : source_color = vec4(1.0, 0.94, 0.78, 0.26);
uniform float scene_shade = 0.13;

#include "res://ui/illustrated/scene_light.gdshaderinc"

varying vec4 ink_tint;
varying vec2 world_at;

void vertex() {
	ink_tint = COLOR;
	world_at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Average the fine painted hatching before applying the existing hit flash.
	vec2 px = dFdx(UV);
	vec2 py = dFdy(UV);
	vec2 dx = px * 0.28;
	vec2 dy = py * 0.28;
	vec4 paint = 0.25 * (texture(TEXTURE, UV + dx + dy) + texture(TEXTURE, UV + dx - dy)
		+ texture(TEXTURE, UV - dx + dy) + texture(TEXTURE, UV - dx - dy));
	vec2 toward = (px * -0.6 + py * -0.8) * 2.4;
	float open = 1.0 - texture(TEXTURE, UV + toward).a;
	float closed = 1.0 - texture(TEXTURE, UV - toward).a;
	float tone = dot(paint.rgb, vec3(0.2126, 0.7152, 0.0722));
	// 有受光圖的角色由受光圖打光;沒有的沿用描邊式的迎光與背光。
	vec2 facing = form_facing(texture(NORMAL_TEXTURE, UV).rgb, px, py);
	float edge_only = 1.0 - form_weight(facing);
	paint.rgb += scene_rim.rgb * (scene_rim.a * dk_scene_light * open * edge_only * (0.35 + 0.65 * tone)) * paint.a;
	paint.rgb *= 1.0 - scene_shade * dk_scene_light * closed * edge_only;
	vec3 shaped = form_lit(paint.rgb, facing);
	vec4 reach = energy_reach(world_at);
	vec2 to_energy = energy_probe(reach, px, py);
	vec4 edge_reach = vec4(reach.xy, reach.z * edge_only, reach.w);
	shaped = form_energy(energy_lit(shaped, edge_reach, 1.0 - texture(TEXTURE, UV + to_energy).a), facing, reach);
	paint.rgb = mix(paint.rgb, shaped, paint.a);
	COLOR = ink_tint * paint;
	float light = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	float glaze = mix(0.16, 0.72, smoothstep(0.02, 0.72, light));
	float white_hit = step(0.99, min(flash_color.r, min(flash_color.g, flash_color.b)));
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash * mix(1.0, glaze, white_hit));
}
