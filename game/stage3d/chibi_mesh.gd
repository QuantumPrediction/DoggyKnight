class_name ChibiMesh
extends RefCounted
## 立體公仔用的程序化網格。全部都是封閉、法線平滑的形狀,這樣「外擴描邊」才不會裂開。
## 不讀任何外部模型檔;形狀由數字決定,同樣的參數共用同一個 Mesh。

static var _cache: Dictionary[String, ArrayMesh] = {}


static func clear_cache() -> void:
	_cache.clear()


## 橢球。r 是三個方向的半徑。
static func ellipsoid(r: Vector3, rings: int = 10, segs: int = 16) -> ArrayMesh:
	var key := "e:%s:%d:%d" % [r, rings, segs]
	if _cache.has(key):
		return _cache[key]
	var profile := PackedVector2Array()
	for i in rings + 1:
		var a := PI * float(i) / float(rings)
		profile.append(Vector2(sin(a), -cos(a)))
	var mesh := _revolve(profile, segs, r, Vector3.ZERO, true)
	_cache[key] = mesh
	return mesh


## 圓角方塊(超橢球)。squareness 0 = 橢球,1 = 接近方塊。
static func block(r: Vector3, squareness: float = 0.6, rings: int = 10, segs: int = 16) -> ArrayMesh:
	var key := "b:%s:%.2f:%d:%d" % [r, squareness, rings, segs]
	if _cache.has(key):
		return _cache[key]
	var e := lerpf(1.0, 0.28, clampf(squareness, 0.0, 1.0))
	var verts := PackedVector3Array()
	var cols := segs
	verts.append(Vector3(0, -r.y, 0))
	for i in range(1, rings):
		var v := -PI * 0.5 + PI * float(i) / float(rings)
		for j in cols:
			var u := TAU * float(j) / float(cols)
			verts.append(Vector3(
				r.x * _spow(cos(v), e) * _spow(sin(u), e),
				r.y * _spow(sin(v), e),
				r.z * _spow(cos(v), e) * _spow(cos(u), e)))
	verts.append(Vector3(0, r.y, 0))
	var mesh := _finish(verts, _grid_indices(rings, cols))
	_cache[key] = mesh
	return mesh


## 旋轉體。profile 的每一點是 (半徑, 高度),由下往上;頭尾自動收口。
## stretch 可以把圓截面壓成橢圓(例如扁的披肩、寬的裙襬)。
static func lathe(profile: PackedVector2Array, segs: int = 16, stretch: Vector2 = Vector2.ONE) -> ArrayMesh:
	var key := "l:%s:%d:%s" % [profile, segs, stretch]
	if _cache.has(key):
		return _cache[key]
	var full := PackedVector2Array()
	full.append(Vector2(0.0, profile[0].y))
	full.append_array(profile)
	full.append(Vector2(0.0, profile[profile.size() - 1].y))
	var mesh := _revolve(full, segs, Vector3(stretch.x, 1.0, stretch.y), Vector3.ZERO, false)
	_cache[key] = mesh
	return mesh


## 膠囊:沿 Y 軸,總高 height,半徑由 r0(下)漸變到 r1(上)。
static func capsule(r0: float, r1: float, height: float, segs: int = 12) -> ArrayMesh:
	var key := "c:%.4f:%.4f:%.4f:%d" % [r0, r1, height, segs]
	if _cache.has(key):
		return _cache[key]
	var profile := PackedVector2Array()
	var body := maxf(0.0, height - r0 - r1)
	for i in 5:
		var a := PI * 0.5 * float(i) / 4.0
		profile.append(Vector2(r0 * sin(a), r0 - r0 * cos(a)))
	for i in 5:
		var a := PI * 0.5 * float(i) / 4.0
		profile.append(Vector2(r1 * cos(a), r0 + body + r1 * sin(a)))
	var mesh := _revolve(profile, segs, Vector3.ONE, Vector3.ZERO, true)
	_cache[key] = mesh
	return mesh


## 圓環(皮帶、項圈、戒環)。ring 是環的半徑,tube 是粗細;stretch 壓成橢圓環。
static func torus(ring: float, tube: float, stretch: Vector2 = Vector2.ONE, segs: int = 18, sides: int = 8) -> ArrayMesh:
	var key := "t:%.4f:%.4f:%s:%d:%d" % [ring, tube, stretch, segs, sides]
	if _cache.has(key):
		return _cache[key]
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	for i in segs:
		var u := TAU * float(i) / float(segs)
		for j in sides:
			var v := TAU * float(j) / float(sides)
			var radial := ring + tube * cos(v)
			verts.append(Vector3(radial * cos(u) * stretch.x, tube * sin(v), radial * sin(u) * stretch.y))
	for i in segs:
		var ni := (i + 1) % segs
		for j in sides:
			var nj := (j + 1) % sides
			var a := i * sides + j
			var b := ni * sides + j
			var c := ni * sides + nj
			var d := i * sides + nj
			indices.append_array([a, c, b, a, d, c])
	var mesh := _finish(verts, indices)
	_cache[key] = mesh
	return mesh


## 披風/布片:從 (0,0,0) 往下垂。top/bottom 是上下寬度,length 是長度,
## wrap 讓布往前包住身體(弧度),flare 讓下襬往後飄,thick 是厚度。
static func cloth(top: float, bottom: float, length: float, wrap: float = 0.6, flare: float = 0.12,
		thick: float = 0.012, rows: int = 7, cols: int = 8) -> ArrayMesh:
	var key := "k:%.4f:%.4f:%.4f:%.3f:%.3f:%.4f:%d:%d" % [top, bottom, length, wrap, flare, thick, rows, cols]
	if _cache.has(key):
		return _cache[key]
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	var per_row := (cols + 1) * 2
	for i in rows + 1:
		var t := float(i) / float(rows)
		var width := lerpf(top, bottom, t)
		for layer in 2:
			for j in cols + 1:
				var s := float(j) / float(cols) - 0.5
				var angle := s * wrap * PI
				var radius := width / maxf(0.001, wrap * PI)
				var p := Vector3(sin(angle) * radius, -t * length, -cos(angle) * radius + radius)
				p.z -= flare * t * t + 0.02 * sin(t * PI * 2.0 + s * 3.0) * t
				var normal := Vector3(sin(angle), 0.25, -cos(angle)).normalized()
				p -= normal * thick * (0.5 if layer == 0 else -0.5)
				# 邊緣收薄,描邊才圓順
				verts.append(p)
	for i in rows:
		for j in cols:
			var o0 := i * per_row + j
			var o1 := (i + 1) * per_row + j
			# 外層(背面朝外)
			indices.append_array([o0, o1, o1 + 1, o0, o1 + 1, o0 + 1])
			# 內層
			var q0 := o0 + cols + 1
			var q1 := o1 + cols + 1
			indices.append_array([q0, q1 + 1, q1, q0, q0 + 1, q1 + 1])
	# 四邊封口
	for i in rows:
		var l0 := i * per_row
		var l1 := (i + 1) * per_row
		indices.append_array([l0, l0 + cols + 1, l1 + cols + 1, l0, l1 + cols + 1, l1])
		var r0 := l0 + cols
		var r1 := l1 + cols
		indices.append_array([r0, r1 + cols + 1, r0 + cols + 1, r0, r1, r1 + cols + 1])
	for j in cols:
		var t0 := j
		indices.append_array([t0, t0 + 1, t0 + cols + 2, t0, t0 + cols + 2, t0 + cols + 1])
		var b0 := rows * per_row + j
		indices.append_array([b0, b0 + cols + 2, b0 + 1, b0, b0 + cols + 1, b0 + cols + 2])
	var mesh := _finish(verts, indices)
	_cache[key] = mesh
	return mesh


## 扁平的葉片/羽毛/翅膀:在 XY 平面上由 outline(逆時針)圍成,沿 Z 鼓起 thick。
static func leaf(outline: PackedVector2Array, thick: float = 0.03) -> ArrayMesh:
	var key := "f:%s:%.4f" % [outline, thick]
	if _cache.has(key):
		return _cache[key]
	var centre := Vector2.ZERO
	for p in outline:
		centre += p
	centre /= float(outline.size())
	var n := outline.size()
	var verts := PackedVector3Array()
	var indices := PackedInt32Array()
	verts.append(Vector3(centre.x, centre.y, thick))
	verts.append(Vector3(centre.x, centre.y, -thick))
	for p in outline:
		var mid := centre.lerp(p, 0.62)
		verts.append(Vector3(mid.x, mid.y, thick * 0.8))
	for p in outline:
		var mid := centre.lerp(p, 0.62)
		verts.append(Vector3(mid.x, mid.y, -thick * 0.8))
	for p in outline:
		verts.append(Vector3(p.x, p.y, 0.0))
	for i in n:
		var j := (i + 1) % n
		var f0 := 2 + i
		var f1 := 2 + j
		var b0 := 2 + n + i
		var b1 := 2 + n + j
		var e0 := 2 + n * 2 + i
		var e1 := 2 + n * 2 + j
		indices.append_array([0, f0, f1, f0, e0, e1, f0, e1, f1])
		indices.append_array([1, b1, b0, b0, e1, e0, b0, b1, e1])
	var mesh := _finish(verts, indices)
	_cache[key] = mesh
	return mesh


# ---------------------------------------------------------------------------------------------

static func _spow(value: float, exponent: float) -> float:
	return signf(value) * pow(absf(value), exponent)


## 把 profile(半徑, 高度)繞 Y 軸轉一圈。profile 的頭尾半徑若是 0 就合成一個頂點。
static func _revolve(profile: PackedVector2Array, segs: int, scale: Vector3, offset: Vector3, _closed: bool) -> ArrayMesh:
	var verts := PackedVector3Array()
	var last := profile.size() - 1
	verts.append(Vector3(0.0, profile[0].y * scale.y, 0.0) + offset)
	for i in range(1, last):
		for j in segs:
			var u := TAU * float(j) / float(segs)
			verts.append(Vector3(profile[i].x * sin(u) * scale.x, profile[i].y * scale.y, profile[i].x * cos(u) * scale.z) + offset)
	verts.append(Vector3(0.0, profile[last].y * scale.y, 0.0) + offset)
	return _finish(verts, _grid_indices(last, segs))


## 「南極一點、中間 rings-1 圈、北極一點」這種排列的三角形索引。
static func _grid_indices(rings: int, cols: int) -> PackedInt32Array:
	var indices := PackedInt32Array()
	var top := 1 + (rings - 1) * cols
	for j in cols:
		var nj := (j + 1) % cols
		indices.append_array([0, 1 + nj, 1 + j])
		var base := 1 + (rings - 2) * cols
		indices.append_array([top, base + j, base + nj])
	for i in rings - 2:
		for j in cols:
			var nj := (j + 1) % cols
			var a := 1 + i * cols + j
			var b := 1 + i * cols + nj
			var c := 1 + (i + 1) * cols + nj
			var d := 1 + (i + 1) * cols + j
			indices.append_array([a, b, c, a, c, d])
	return indices


## 以面積加權算出平滑法線,並確保三角形朝外。
static func _finish(verts: PackedVector3Array, indices: PackedInt32Array) -> ArrayMesh:
	var centre := Vector3.ZERO
	for v in verts:
		centre += v
	centre /= float(maxi(1, verts.size()))
	# 整體朝向:用帶號體積判斷,反了就整個翻面。
	var volume := 0.0
	for i in range(0, indices.size(), 3):
		var a := verts[indices[i]] - centre
		var b := verts[indices[i + 1]] - centre
		var c := verts[indices[i + 2]] - centre
		volume += a.dot(b.cross(c))
	# Godot 的正面是順時針;帶號體積為正代表逆時針朝外,要翻。
	if volume > 0.0:
		for i in range(0, indices.size(), 3):
			var keep := indices[i + 1]
			indices[i + 1] = indices[i + 2]
			indices[i + 2] = keep
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	for i in range(0, indices.size(), 3):
		var a := verts[indices[i]]
		var b := verts[indices[i + 1]]
		var c := verts[indices[i + 2]]
		var face := (c - a).cross(b - a)
		normals[indices[i]] += face
		normals[indices[i + 1]] += face
		normals[indices[i + 2]] += face
	for i in normals.size():
		var n := normals[i]
		normals[i] = n.normalized() if n.length_squared() > 1e-12 else (verts[i] - centre).normalized()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
