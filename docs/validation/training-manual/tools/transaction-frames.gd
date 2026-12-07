extends "training.gd"
## A 65-frame single-purchase trace, using the frozen real-flow setup/input helpers.
## First post-release frame is the completed game update immediately after mouse-up.
var samples: Array = []
var photographs: Dictionary = {}
var regions: Dictionary = {}

func physical_rect(control: Control, local: Rect2) -> Array:
    return pack_rect(root.get_final_transform() * (control.get_global_transform_with_canvas() * local))

func mark_region(key: String, control: Control) -> void:
    regions[key]=physical_rect(control,Rect2(Vector2.ZERO,control.size))

func take(name_: String) -> void:
    if DisplayServer.get_name()=="headless": return
    RenderingServer.force_draw(false)
    var picture:=root.get_texture().get_image()
    var dest:=output.path_join(name_+".png")
    if picture==null or picture.get_size()!=root.size or picture.save_png(dest)!=OK:
        failures.append("Cannot capture "+name_)
        return
    photographs[name_]=FileAccess.get_sha256(dest)

func read_frame(tick: int) -> Dictionary:
    var save:=disk()
    var button: Button=panel.get_buy_button("strength")
    return {"t":tick,"shown":panel.find_child("Snacks",true,false).text,"wallet":int(state.snacks),"disk_wallet":save.wallet,
        "strength":panel.level_of(&"strength"),"disk_strength":save.levels.strength,"wallet_events":writes.duplicate(),"upgrade_events":upgrades.duplicate(true),
        "price":panel.get_price_text(&"strength"),"shortage":button.get_parent().get_node("Reason").text,
        "effect":panel.get_effect_text(&"strength"),"hint":panel.find_child("Hint",true,false).text,"focus":focus(),"background":background()}

func visible_particle_instances() -> Array:
    var particles: Array=[]
    for p: CPUParticles2D in panel.find_children("*","CPUParticles2D",true,false):
        var clips: Array=[]
        var parent:=p.get_parent()
        while parent!=panel and parent!=null:
            if parent is Control and parent.clip_contents:
                clips.append(physical_rect(parent,Rect2(Vector2.ZERO,parent.size)))
            parent=parent.get_parent()
        particles.append({"resource":p.scene_file_path,"clip_control_rects":clips,"z_index":p.z_index})
    return particles

func run() -> void:
    var args:=OS.get_cmdline_user_args()
    if args.size()!=3: quit(2);return
    entry=args[0]
    width=int(args[1])
    output=args[2]
    var profile:=OS.get_environment("XDG_DATA_HOME")
    if entry not in ["title","camp"] or width not in [360,390] or not profile.is_absolute_path() or not OS.get_user_data_dir().begins_with(profile+"/"):
        quit(2);return
    TranslationServer.set_locale("zh_TW")
    root.size=Vector2i(360,640) if width==360 else Vector2i(390,844)
    SAFE.simulate_notch=width==390
    await frames(4)
    state=root.get_node("GameState")
    bus=root.get_node("EventBus")
    report={"cases":{}}
    if not await start_case("strength_25"):
        push_error("Could not open the real "+entry+" training through the button");quit(2);return
    var button: Button=panel.get_buy_button("strength")
    var row:=button.get_parent() as Control
    # Fixed visual evidence boundary from the published 29 x 29 logical insignia.
    regions["allowed_strength_badge"]=physical_rect(row,Rect2(4,1,29,29))
    for id: String in IDS:
        mark_region("row_"+id,panel.get_buy_button(id))
    for name_: String in ["Title","Snacks","Hint"]:
        mark_region(name_,panel.find_child(name_,true,false))
    for name_: String in ["Name","Effect","Price","Reason"]:
        mark_region("strength_"+name_,row.get_node(name_))
    mark_region("return",panel.get_close_button())
    # Observe undisturbed background at two points before input. No clocks,
    # animation players, particle systems or FlowMain callbacks are paused.
    await frames(75)
    take("idle-early")
    await frames(15)
    var before:=read_frame(-1)
    take("before")
    send("mouse",true,center(button))
    await frames(1)
    var while_down:=read_frame(-1)
    send("mouse",false,center(button))
    var immediate:=read_frame(0)
    var on_accept:=visible_particle_instances()
    for tick in range(1,66):
        await frames(1)
        samples.append(read_frame(tick))
        take("frame-%03d"%tick)
    await frames(85)
    var at_rest:=read_frame(150)
    take("settled-150")
    await frames(15)
    take("settled-165")
    var data: Dictionary={"entry":entry,"width":width,"height":root.size.y,"engine":Engine.get_version_info().string,"driver":DisplayServer.get_name(),
        "regions_physical_px":regions,"before":before,"mouse_held_before_release":while_down,"immediate_after_release":immediate,
        "on_accept_particles":on_accept,"frames":samples,"settled":at_rest,"photo_sha256":photographs,"harness_faults":failures}
    var file:=FileAccess.open(output.path_join("trace.json"),FileAccess.WRITE)
    file.store_line(JSON.stringify(data,"",true,true))
    file.close()
    await teardown("strength_25")
    print("TRAINING_TRANSACTION_FRAMES ",entry," ",width," 65 frames accepted wallet ",immediate.wallet," shown ",immediate.shown,"; ",photographs.size()," images")
    quit(0 if failures.is_empty() else 2)
