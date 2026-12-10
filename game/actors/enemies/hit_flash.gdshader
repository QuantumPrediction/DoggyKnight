shader_type canvas_item;
// Keep the painted ink contours visible through a bright hit.

uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);

varying vec4 ink_tint;

void vertex() {
	ink_tint = COLOR;
}

void fragment() {
	// Average the fine painted hatching before applying the existing hit flash.
	vec2 dx = dFdx(UV) * 0.28;
	vec2 dy = dFdy(UV) * 0.28;
	COLOR = ink_tint * 0.25 * (texture(TEXTURE, UV + dx + dy) + texture(TEXTURE, UV + dx - dy)
		+ texture(TEXTURE, UV - dx + dy) + texture(TEXTURE, UV - dx - dy));
	float light = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	float glaze = mix(0.16, 0.72, smoothstep(0.02, 0.72, light));
	float white_hit = step(0.99, min(flash_color.r, min(flash_color.g, flash_color.b)));
	COLOR.rgb = mix(COLOR.rgb, flash_color.rgb, flash * mix(1.0, glaze, white_hit));
}
