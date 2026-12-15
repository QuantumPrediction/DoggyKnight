shader_type spatial;
// 立體公仔的卡通光影:兩階明暗 + 金屬高光 + 一圈背光。光的方向固定在鏡頭座標裡,
// 所以公仔轉身時亮面不會跟著轉走,看起來像畫出來的。
render_mode unshaded;

uniform vec3 tint : source_color = vec3(1.0);
uniform vec3 shade : source_color = vec3(0.5);
uniform float gloss = 0.0;
uniform float glow = 0.0;
uniform vec3 light_dir = vec3(-0.42, 0.62, 0.66);

varying vec3 view_normal;

void vertex() {
	view_normal = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(view_normal);
	vec3 l = normalize(light_dir);
	float ndl = dot(n, l);
	float lit = smoothstep(-0.02, 0.05, ndl - 0.08);
	vec3 colour = mix(shade, tint, lit);
	// 第二階:最亮的一小塊再提一點,讓圓的東西看起來更圓
	float top = smoothstep(0.74, 0.80, ndl);
	colour = mix(colour, min(colour * 1.10 + 0.035, vec3(1.0)), top * 0.7);
	// 金屬:一道硬邊高光
	vec3 h = normalize(l + vec3(0.0, 0.0, 1.0));
	float spec = smoothstep(0.93, 0.955, dot(n, h)) * gloss;
	colour = mix(colour, vec3(1.0), spec * 0.75);
	// 背光:暗面的邊緣提一點冷色,輪廓才不會糊成一團
	float rim = smoothstep(0.55, 0.75, 1.0 - n.z) * (1.0 - lit) * 0.22;
	colour += vec3(0.35, 0.5, 0.75) * rim;
	ALBEDO = mix(colour, tint, glow);
}
