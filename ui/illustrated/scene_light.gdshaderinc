// 場上的光(v1.4)。全域參數登記在 project.godot 的 [shader_globals]:
// - dk_energy_light / dk_energy_color:大招、頭目與過關的爆發照亮附近的角色(UltimateCinema 每幀設定)。
// - dk_scene_light:小怪與同伴身上「迎光亮一線、背光暗一點」的強度(1 = 開、0 = 關)。
global uniform vec4 dk_energy_light;
global uniform vec4 dk_energy_color : source_color;
global uniform float dk_scene_light;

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
