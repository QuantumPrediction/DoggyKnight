shader_type canvas_item;
render_mode unshaded;

// Resolve the miniature painting at four subpixel positions, preserving the
// original tint, equipment opacity and the incoming recovery crossfade.
varying vec4 ink_tint;
uniform vec4 cloth : source_color = vec4(0.0);

void vertex() {
	ink_tint = COLOR;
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
	paint.rgb = mix(paint.rgb, vec3(1.0, 0.86, 0.52), 0.44 * max(0.0, paint.a - above));
	float edge = 0.82 * max(above, below) * (1.0 - paint.a);
	float alpha = paint.a + edge;
	vec3 color = (paint.rgb * paint.a + vec3(0.13, 0.075, 0.09) * edge) / max(0.001, alpha);
	COLOR = vec4(color, alpha) * ink_tint;
}
