// 場上的光(v1.4)。全域參數登記在 project.godot 的 [shader_globals]:
// - dk_energy_light / dk_energy_color:大招、頭目與過關的爆發照亮附近的角色(UltimateCinema 每幀設定)。
// - dk_scene_light:小怪與同伴身上「迎光亮一線、背光暗一點」的強度(1 = 開、0 = 關)。
global uniform vec4 dk_energy_light;
global uniform vec4 dk_energy_color : source_color;
global uniform float dk_scene_light;
// 立體受光(v1.4):角色帶著受光圖(NORMAL_TEXTURE:R、G = 表面朝向,B = 厚度)時,光順著形狀打上去。
// - dk_form_key:xy = 主光來的方向(畫面座標,y 向下),z = 背光面壓暗的份量,w = 迎光面提亮的份量。
// - dk_form_shadow:背光面的色調。dk_form_rim:從另一側後方打來的輪廓光(a = 強度),每一章不同。
global uniform vec4 dk_form_key;
global uniform vec4 dk_form_shadow : source_color;
global uniform vec4 dk_form_rim : source_color;

// 傳回 xy = 朝向光源的方向(場地座標)、z = 這個位置受光的強度、w = 是不是就站在光源上(0 至 1)。
vec4 energy_reach(vec2 world) {
	vec2 away = dk_energy_light.xy - world;
	float span = max(dk_energy_light.z, 0.001);
	float d = length(away);
	float falloff = 1.0 - smoothstep(span * 0.3, span, d);
	return vec4(d > 0.001 ? away / d : vec2(0.0, -1.0), dk_energy_light.w * falloff, 1.0 - smoothstep(6.0, 16.0, d));
}

// 要往哪裡看一眼來判斷「這裡是不是受光的邊緣」(UV 位移)。px、py 是 dFdx(UV)、dFdy(UV)。
// 站在光源上的角色(放大招的主角)是被背後的光勾出輪廓,所以改看外側。
vec2 energy_probe(vec4 reach, vec2 px, vec2 py) {
	return (px * reach.x + py * reach.y) * (reach.w > 0.5 ? -3.0 : 3.0);
}

// open:往那裡看出去是不是空的(1 = 是,這裡就是受光的邊緣)。
vec3 energy_lit(vec3 color, vec4 reach, float open) {
	float light = dot(color, vec3(0.2126, 0.7152, 0.0722));
	return color + dk_energy_color.rgb * reach.z * (open * 0.9 + 0.07) * (0.45 + 0.55 * light);
}

// 把受光圖裡的朝向轉到畫面上(角色左右翻轉或旋轉時跟著轉)。px、py 是 dFdx(UV)、dFdy(UV)。
// 沒有受光圖的東西讀到的是正對鏡頭(0, 0),下面的算式自然全部歸零。
vec2 form_facing(vec3 map, vec2 px, vec2 py) {
	vec2 n = map.xy * 2.0 - 1.0;
	n *= step(0.035, length(n));
	vec2 u_axis = vec2(px.x, py.x);
	vec2 v_axis = vec2(px.y, py.y);
	return n.x * u_axis / max(length(u_axis), 1e-7) + n.y * v_axis / max(length(v_axis), 1e-7);
}

// 這個像素有多少是靠受光圖在打光(0 = 沒有受光圖或正對鏡頭,1 = 明顯有斜度)。舊的描邊式受光用它來讓位。
float form_weight(vec2 facing) {
	return smoothstep(0.06, 0.3, length(facing));
}

// 主光的明暗交界、迎光面的提亮、另一側後方的輪廓光。
vec3 form_lit(vec3 color, vec2 facing) {
	float tilt = min(length(facing), 1.0);
	vec3 n = vec3(facing, sqrt(1.0 - tilt * tilt));
	vec3 key = normalize(vec3(dk_form_key.xy, 0.72));
	float lambert = dot(n, key);
	float tone = dot(color, vec3(0.2126, 0.7152, 0.0722));
	float dim = 1.0 - smoothstep(key.z - 0.5, key.z - 0.1, lambert);
	color *= mix(vec3(1.0), dk_form_shadow.rgb, dim * dk_form_key.z * dk_scene_light);
	float bright = smoothstep(key.z + 0.1, key.z + 0.4, lambert);
	color += vec3(1.0, 0.92, 0.74) * (bright * dk_form_key.w * dk_scene_light * (0.3 + 0.7 * tone));
	vec2 back = normalize(vec2(-dk_form_key.x, dk_form_key.y * 0.6));
	float side = max(0.0, dot(facing, back)) / max(tilt, 0.001);
	float outline = smoothstep(0.42, 0.86, tilt) * smoothstep(0.1, 0.7, side);
	return color + dk_form_rim.rgb * (outline * dk_form_rim.a * dk_scene_light);
}

// 大招等爆發的光,順著形狀照亮朝向光源的那一面;站在光源上的角色被背後的光勾出一圈輪廓。
vec3 form_energy(vec3 color, vec2 facing, vec4 reach) {
	float tilt = min(length(facing), 1.0);
	float toward = smoothstep(0.05, 0.75, dot(facing, reach.xy));
	float around = smoothstep(0.45, 0.92, tilt);
	float tone = dot(color, vec3(0.2126, 0.7152, 0.0722));
	return color + dk_energy_color.rgb * reach.z * (mix(toward, around * 0.38, reach.w) * 0.95) * (0.45 + 0.55 * tone);
}
