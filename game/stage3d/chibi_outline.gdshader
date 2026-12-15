shader_type spatial;
// 描邊:把模型沿法線外擴一點、只畫背面。寬度以鏡頭座標計,所以每個零件的線一樣粗。
render_mode unshaded, cull_front;

uniform vec3 ink : source_color = vec3(0.15, 0.1, 0.12);
uniform float width = 0.012;

void vertex() {
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 p = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	p.xyz += n * width;
	POSITION = PROJECTION_MATRIX * p;
}

void fragment() {
	ALBEDO = ink;
}
