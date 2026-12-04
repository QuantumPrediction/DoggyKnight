shader_type canvas_item;
render_mode unshaded;

// Trace the silhouette in fine parchment so feathering and thin points survive grass and ice.
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec2 step_uv = TEXTURE_PIXEL_SIZE * 2.7;
	float edge = max(max(texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).a,
						 texture(TEXTURE, UV - vec2(step_uv.x, 0.0)).a),
					 max(texture(TEXTURE, UV + vec2(0.0, step_uv.y)).a,
						 texture(TEXTURE, UV - vec2(0.0, step_uv.y)).a));
	float rim = max(0.0, edge - base.a) * 0.82;
	float combined = base.a + rim;
	vec3 ink = (base.rgb * base.a + vec3(1.0, 0.87, 0.66) * rim) / max(combined, 0.001);
	COLOR = vec4(ink, combined) * tint;
}
