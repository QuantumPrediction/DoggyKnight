extends Node
## Run with --headless --fixed-fps 60 --audio-driver Dummy. Measure wall time, not simulated delta.
const WARMUP := 240
const FRAMES := 1200

func _ready() -> void:
	run.call_deferred()

func run() -> void:
	seed(66)
	var stress: Node = load("res://tests/line_d/boss_stress_test.tscn").instantiate()
	stress.load_mult = 2
	stress.bench_seconds = 10000.0
	add_child(stress)
	for i in WARMUP:
		await get_tree().process_frame
	var samples := PackedInt64Array()
	var start := Time.get_ticks_usec()
	var previous := start
	for i in FRAMES:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		samples.append(now - previous)
		previous = now
	samples.sort()
	print("BENCH boss frames=%d elapsed_us=%d p95_us=%d p99_us=%d shots=%d hits=%d" % [
		FRAMES, previous - start, samples[ceili(FRAMES * 0.95) - 1], samples[ceili(FRAMES * 0.99) - 1],
		stress.shots_spawned, stress.shot_hits])
	stress.queue_free()
	await get_tree().process_frame
	await bench_actor_art()
	# FlowMain holds the training catalog for a whole play session.
	var training := MetaUpgradeTable.load_default()
	assert(training != null)
	var inventory := EquipmentInventory.defaults()
	for entry in EquipmentInventory.RULES.items:
		inventory.owned[entry.id] = EquipmentInventory.cap(entry)
	for hero in EquipmentInventory.HEROES:
		for entry in EquipmentInventory.RULES.items:
			var slot: String = "treasure_a" if entry.slot == "treasure" else entry.slot
			if EquipmentInventory.fits(entry, hero, slot):
				EquipmentInventory.transact(inventory, "equip", entry.id, hero, slot)
	inventory.owned["training_sword"] = 3
	var checksum := 0.0
	var reference := EquipmentPreview.compare(inventory, "knight", "training_sword", "weapon", true)
	assert(reference.after.attack_interval < reference.before.attack_interval)
	for pass_index in 2:
		start = Time.get_ticks_usec()
		for i in 300:
			var preview := EquipmentPreview.compare(inventory, "knight", "training_sword", "weapon", true)
			checksum += preview.after.attack_interval + preview.before.attack_damage
		if pass_index == 1:
			print("BENCH armory comparisons=300 elapsed_us=%d checksum=%.4f" % [Time.get_ticks_usec() - start, checksum])
	get_tree().quit()

## The same production art callback, sampled on 24 animated enemies. Advance the
## original frames at their authored rate, then time only pose preparation. The
## checksum includes displayed atlas regions, geometry and facing on every tick.
func bench_actor_art() -> void:
	var sprites: Array[AnimatedSprite2D] = []
	var skins: Array[Node] = []
	var ids := ["gargoyle", "foxfire", "shadow_wolf"]
	for i in 24:
		var sprite := AnimatedSprite2D.new()
		var id: String = ids[i % ids.size()]
		sprite.sprite_frames = load("res://assets/sprites/%s/%s_frames.tres" % [id, id])
		sprite.animation = &"run"
		add_child(sprite)
		sprites.append(sprite)
	await get_tree().process_frame
	for sprite in sprites:
		var skin := sprite.get_node("IllustratedActor")
		skin.set_process(false)
		skins.append(skin)
	var elapsed := 0
	var digest := 5381
	for tick in FRAMES:
		for i in sprites.size():
			var sprite := sprites[i]
			var frames := sprite.sprite_frames
			sprite.frame = floori((tick + i) * frames.get_animation_speed(&"run") / 60.0) % frames.get_frame_count(&"run")
			sprite.flip_h = ((tick + i) / 37) % 2 == 1
		var start := Time.get_ticks_usec()
		for skin in skins:
			skin.call(&"_process", 1.0 / 60.0)
		elapsed += Time.get_ticks_usec() - start
		for skin in skins:
			var tex: AtlasTexture = skin.get("_tex")
			digest = (digest * 33 + hash([tex.region, skin.get("_rect"), skin.get("scale")])) & 0x7fffffff
	print("BENCH actor_art updates=%d elapsed_us=%d checksum=%d" % [FRAMES * skins.size(), elapsed, digest])
	for sprite in sprites:
		sprite.queue_free()
