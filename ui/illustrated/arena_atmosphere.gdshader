shader_type canvas_item;
render_mode unshaded;

// Plan B Ultra-HD Storybook Arena Atmosphere Shader (gl_compatibility / mobile ES 3.0 safe).
// Enhances painted brushwork tonal depth and casts subtle biome-tuned volumetric sunbeams
// along the upper canopy & outer edges while keeping the central combat floor clear.

uniform vec3 ray_color : source_color = vec3(1.0, 0.90, 0.60);
uniform float ray_strength : hint_range(0.0, 0.35) = 0.14;
uniform float vibrance : hint_range(0.9, 1.3) = 1.07;
uniform vec3 glow_color : source_color = vec3(1.0, 0.85, 0.45);
uniform float combat_glow : hint_range(0.0, 0.4) = 0.0;
uniform float reduce_motion : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 rgb = tex.rgb * COLOR.rgb;

	// Subtle storybook tonal depth & watercolor saturation without crushing shadows.
	float luma = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
	rgb = mix(vec3(luma), rgb, vibrance);

	// Diagonal volumetric sunbeams / moonbeams streaming from upper canopy.
	float t = TIME * (1.0 - reduce_motion);
	float diag = SCREEN_UV.x * 1.18 - SCREEN_UV.y * 0.52;
	float beam_a = pow(0.5 + 0.5 * sin(diag * 10.5 + t * 0.26), 3.0);
	float beam_b = pow(0.5 + 0.5 * sin(diag * 18.0 - t * 0.18 + 1.9), 4.0);
	float beams = beam_a * 0.65 + beam_b * 0.35;

	// Fade rays cleanly out of the middle combat zone so enemy telegraphs stay crisp.
	float canopy_fade = smoothstep(0.84, 0.04, SCREEN_UV.y);
	float center_dist = length((SCREEN_UV - vec2(0.5, 0.56)) * vec2(1.15, 0.95));
	float combat_clear = mix(0.32, 1.0, smoothstep(0.16, 0.56, center_dist));
	float ray_mask = beams * canopy_fade * combat_clear * ray_strength;

	// Screen-like soft light blend keeps highlights luminous without clipping.
	rgb = rgb + ray_color * ray_mask * (1.0 - rgb * 0.45);

	// Dynamic combat / boss phase rim illumination.
	if (combat_glow > 0.001) {
		float rim = smoothstep(0.24, 0.78, center_dist);
		rgb = rgb + glow_color * (rim * combat_glow * 0.55 + combat_glow * 0.08) * (1.0 - rgb * 0.35);
	}

	COLOR = vec4(clamp(rgb, 0.0, 1.0), tex.a * COLOR.a);
}
