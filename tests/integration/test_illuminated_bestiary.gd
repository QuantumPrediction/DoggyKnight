extends TestCase

func test_every_trick_and_route_uses_its_own_production_art() -> void:
	var seen := {}
	for name in StoryArt.TRICKS:
		var trick := TrickDeck.load_trick(StringName(name))
		assert_not_null(trick)
		assert_true(trick.display_icon().resource_path.ends_with("/%s.webp" % name))
		assert_eq(EvolutionInfo.icon_of(trick.id), trick.display_icon())
		seen[trick.display_icon()] = true
	assert_eq(seen.size(), 16)
	for role: StringName in [&"knight", &"archer", &"mage"]:
		for option in BuildRoutes.event_for(role).options:
			var route := BuildRoutes.get_route(StringName(option.effects.route))
			assert_eq(option.icon, TrickDeck.load_trick(route.starter).display_icon().resource_path)

func test_shipping_missiles_have_distinct_readable_sprites_and_keep_custom_fx() -> void:
	var regions := {}
	for name in ResourceLoader.list_directory("res://data/enemies/projectiles"):
		if not name.ends_with(".tres"):
			continue
		var data := load("res://data/enemies/projectiles/".path_join(name)) as ProjectileData
		var missile := BestiaryArt.missile_sprite(data, self)
		assert_true(missile is Sprite2D, name)
		var sprite := missile as Sprite2D
		if sprite != null:
			var plate := sprite.texture as AtlasTexture
			regions[plate.region.position] = true
			assert_true(sprite.scale.x * plate.get_width() >= 10.0)
		missile.free()
	assert_eq(regions.size(), 12)
	var custom := ProjectileData.new()
	custom.id = &"training_arrow"
	custom.fx = &"arrow"
	var legacy := BestiaryArt.missile_sprite(custom, self)
	assert_true(legacy is AnimatedSprite2D)
	legacy.free()

func test_zero_delay_lob_starts_at_the_thrower_preserves_the_target_and_tracks_the_arc() -> void:
	var host := Node2D.new()
	add_child(host)
	var origin := Vector2(47,121)
	var target := Vector2(132,170)
	var shot := LobbedShot.lob(host, preload("res://data/enemies/projectiles/fireball.tres"), origin,target,2,0.0,1.0,1.0,40.0)
	shot.set_physics_process(false)
	assert_eq(shot._ball.global_position, origin)
	assert_eq(shot.global_position, target)
	shot._physics_process(shot.flight_time*0.2)
	assert_true(shot._ball.rotation < 0.0)
	shot._physics_process(shot.flight_time*0.6)
	assert_true(shot._ball.rotation > 0.0)
	shot.fizzle()
	host.free()
	await wait_frames(1)

func test_pickups_update_the_art_with_value_and_award_only_once() -> void:
	var xp := watch_signal(EventBus.exp_collected)
	var treats := watch_signal(EventBus.snack_collected)
	var tree_art := {}
	for scene: PackedScene in [preload("res://game/combat/exp_orb.tscn"), preload("res://game/combat/snack.tscn")]:
		var orb := scene.instantiate() as ExpOrb
		add_child(orb)
		orb.set_physics_process(false)
		for value: int in [1,2,5]:
			orb.value = value
			tree_art[orb._sprite.texture] = true
		orb.collect()
		orb.collect()
	assert_eq(tree_art.size(), 6)
	assert_eq(xp.count, 1)
	assert_eq(treats.count, 1)
	assert_eq(xp.last_args(), [5])
	assert_eq(treats.last_args(), [5])
	for node in get_tree().get_nodes_in_group(&"pickup_impression"):
		node.free()
	await wait_frames(1)

func test_collection_burst_remains_bounded_and_releases_every_mark() -> void:
	var host := Node2D.new()
	add_child(host)
	for i in 36:
		PickupImpression.leave(host, i%2 == 0)
	var marks := get_tree().get_nodes_in_group(&"pickup_impression")
	assert_eq(marks.size(), PickupImpression.LIMIT)
	for mark: PickupImpression in marks:
		mark._process(PickupImpression.LIFE+0.1)
	await wait_frames(2)
	assert_eq(get_tree().get_node_count_in_group(&"pickup_impression"), 0)
	host.free()

func test_recovery_paint_and_exact_budget_follow_the_frozen_run() -> void:
	var rest := preload("res://ui/screens/failure.tscn").instantiate()
	add_child(rest)
	var wallet_before := GameState.snacks
	for entry: Array in [[7,false,false,&"resting"],[13,true,false,&"revive_available"],[13,false,true,&"revive_spent"]]:
		rest.setup({"snacks":entry[0],"revive_cost":10,"revive_used":entry[2],"can_revive":entry[1]})
		assert_eq(rest._cover_art.texture, BestiaryArt.subject("recovery",entry[3]))
		assert_eq(rest._wallet_meter.visible, not entry[2])
		assert_almost_eq(rest._wallet_meter.value, mini(10,entry[0]))
		assert_eq(rest.revive_button.visible, entry[1])
	rest.setup({"mode":"endless","endless_wave":3})
	assert_false(rest._cover.visible)
	assert_false(rest._wallet_meter.visible)
	assert_eq(GameState.snacks,wallet_before)
	rest.free()

func test_choice_heading_allows_text_space_and_evolution_materials_stay_bounded() -> void:
	var menu := preload("res://ui/trick_choice/trick_choice.tscn").instantiate() as TrickChoiceMenu
	add_child(menu)
	menu.show_options([TrickDeck.load_trick(&"meteor_pounce"),TrickDeck.load_trick(&"tornado_tail")])
	await wait_frames(4)
	for card in menu.cards:
		var title := card.get_node("Name") as Label
		var badge := card.get_node("Badge") as Control
		var desc := card.get_node("Description") as Label
		assert_true(title.position.x + title.size.x <= badge.position.x)
		assert_true(title.position.y + title.size.y <= desc.position.y)
		for child in card.get_node("Parents").get_children():
			if child is TextureRect:
				assert_true(child.size.x <= 16.0)
	menu.free()
