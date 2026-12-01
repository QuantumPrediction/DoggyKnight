extends SceneTree
## External read-only viewport probe for the permanent-training screen.
## A real FlowMain loads a fresh on-disk save for each case. Navigation, purchases
## and dismissal are driven with player input; actions/signals are never emitted by the probe.

const IDS := ["vitality","strength","agility","loyalty","luck"]
const SAFE := preload("res://core/safe_area.gd")
const KEYS := {"tab": KEY_TAB, "shift_tab": KEY_TAB, "down": KEY_DOWN, "up": KEY_UP, "enter": KEY_ENTER, "space": KEY_SPACE, "escape": KEY_ESCAPE}
const PADS := {"pad_a": JOY_BUTTON_A, "pad_b": JOY_BUTTON_B, "pad_down": JOY_BUTTON_DPAD_DOWN, "pad_up": JOY_BUTTON_DPAD_UP}
const BALANCES := {"empty":0, "affordable":100, "near_cap":380, "max":200, "routing":125, "inspection":100, "presses":500, "double_exact":10, "write_failure":25, "strength_25":25}
var entry: String
var width: int
var output: String
var report: Dictionary
var case: Dictionary
var state: Node
var bus: Node
var host: Node
var camp: Node
var launcher: Button
var panel: Control
var writes: Array
var upgrades: Array
var closures: int
var entry_state: int
var file_path: String
var failures: Array
var track_background := false
var last_background: Array = []

func _initialize() -> void:
    run.call_deferred()

func frames(count: int) -> void:
    for i in count:
        await process_frame

func pack_rect(rect: Rect2) -> Array:
    return [snappedf(rect.position.x,0.001),snappedf(rect.position.y,0.001),snappedf(rect.size.x,0.001),snappedf(rect.size.y,0.001)]

func serialized_levels(raw: Dictionary) -> Dictionary:
    var result := {}
    for id: String in IDS:
        result[id] = int(raw.get(id,0))
    return result

func disk() -> Dictionary:
    var data = JSON.parse_string(FileAccess.get_file_as_string(file_path))
    if not data is Dictionary:
        return {"error":"no valid primary save"}
    return {"wallet":int(data.get("snacks",-1)), "levels":serialized_levels(data.get("meta_upgrades",{})), "camp_pending":data.get("camp_pending",false), "level_index":int(data.get("level_index",-1)), "hero_class":data.get("hero_class",""), "best_stars":data.get("best_stars",{}), "difficulty":data.get("difficulty",""), "guard_lesson_done":data.get("guard_lesson_done",false)}

func ledger() -> Dictionary:
    return {"wallet":state.snacks,"levels":serialized_levels(state.meta_upgrades),"disk":disk(),"wallet_events":writes.duplicate(true),"upgrades":upgrades.duplicate(true),"closures":closures}

func is_open() -> bool:
    return is_instance_valid(panel) and not panel.is_closed and panel.is_visible_in_tree()

func focus() -> String:
    var current := root.gui_get_focus_owner()
    if current == null: return ""
    if is_instance_valid(launcher) and current == launcher: return "launcher"
    if is_instance_valid(panel):
        for id: String in IDS:
            var button: Button = panel.get_buy_button(id)
            if current == button or current == button.get_parent(): return id
        if current == panel.get_close_button(): return "return"
        if panel.is_ancestor_of(current): return "other:"+str(current.name)
    return "outside:"+str(current.name)

func background() -> Array:
    var active: Array = []
    if host.state != entry_state and not (host.state == 6 and is_instance_valid(panel) and panel.is_closed): active.append("flow_state_"+str(host.state))
    if is_instance_valid(host.get_credits()): active.append("credits")
    if is_instance_valid(host.get_quit_dialog()): active.append("quit")
    if is_instance_valid(host.get("_equipment_screen")): active.append("equipment")
    if entry == "title" and is_instance_valid(host.get_screen()):
        var title: Node = host.get_screen()
        if is_instance_valid(title.get("_journal")): active.append("journal")
        if is_instance_valid(title.get_class_select()): active.append("class")
        if title.is_difficulty_open(): active.append("difficulty")
    if entry == "camp" and is_instance_valid(camp):
        if is_instance_valid(camp.get_minigame()): active.append("minigame")
        if is_instance_valid(camp.get("_company")): active.append("company")
        if camp.has_left: active.append("left_camp")
    return active

func observe_context(step: String) -> void:
    if not track_background: return
    var now := background()
    if now != last_background:
        case.background_changes.append({"step":step,"active":now})
        last_background = now

func send(kind: String, pressed: bool, at := Vector2.ZERO, echo := false) -> void:
    var event: InputEvent
    if kind == "mouse":
        var mouse := InputEventMouseButton.new()
        mouse.button_index = MOUSE_BUTTON_LEFT
        mouse.pressed = pressed
        mouse.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
        mouse.position = at
        mouse.global_position = at
        event = mouse
    elif kind == "touch":
        # Real Input -> display -> viewport route applies the project touch/mouse
        # emulation exactly once; Window.push_input(raw touch) bypasses that route.
        var finger := InputEventScreenTouch.new()
        finger.index = 0
        finger.pressed = pressed
        finger.position = root.get_final_transform() * at
        Input.parse_input_event(finger)
        Input.flush_buffered_events()
        observe_context(kind + ("_down" if pressed else "_up"))
        return
    elif PADS.has(kind):
        var pad := InputEventJoypadButton.new()
        pad.button_index = PADS[kind]
        pad.pressed = pressed
        event = pad
    else:
        var key := InputEventKey.new()
        key.keycode = KEYS[kind]
        key.physical_keycode = key.keycode
        key.shift_pressed = kind == "shift_tab"
        key.pressed = pressed
        key.echo = echo
        event = key
    root.push_input(event,true)
    observe_context(kind+("_down" if pressed else "_up"))

func stroke(kind: String, at := Vector2.ZERO) -> void:
    send(kind,true,at)
    await frames(1)
    send(kind,false,at)
    await frames(2)

func center(button: Control) -> Vector2:
    return button.get_global_transform_with_canvas() * (button.size / 2.0)

func current_panel() -> Control:
    return host.get_training() if entry == "title" else camp.get_training()

func snapshot(tag: String) -> void:
    if DisplayServer.get_name() == "headless": return
    RenderingServer.force_draw(false)
    var image := root.get_texture().get_image()
    var filename := "%s-%d-%s.png"%[entry,width,tag]
    if image == null or image.get_size() != root.size or image.save_png(output.path_join(filename)) != OK:
        failures.append("capture "+filename)
        return
    case.captures.append({"file":filename,"sha256":FileAccess.get_sha256(output.path_join(filename))})

func row_view() -> Dictionary:
    var result := {}
    var labels: Array = []
    for label: Label in panel.find_children("*","Label",true,false):
        if not label.is_visible_in_tree() or label.text.is_empty(): continue
        var font := label.get_theme_font(&"font")
        var size_px := label.get_theme_font_size(&"font_size")
        var ink := 0.0
        for line in label.text.split("\n"):
            ink=maxf(ink,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x)
        labels.append({"node":String(panel.get_path_to(label)),"text":label.text,"rect":pack_rect(label.get_global_rect()),"ink":ink,"wrap":label.autowrap_mode,"font":size_px,"lines":label.get_line_count(),"clip":label.clip_text})
    for id: String in IDS:
        var button: Button = panel.get_buy_button(id)
        result[id]={"level":panel.level_of(id),"price":panel.get_price_text(id),"effect":panel.get_effect_text(id),"disabled":button.disabled,"focus_mode":button.focus_mode,"row_focus_mode":button.get_parent().focus_mode,"rect":pack_rect(button.get_global_rect())}
    var close: Button = panel.get_close_button()
    return {"rows":result,"close":pack_rect(close.get_global_rect()),"labels":labels,"safe":pack_rect(SAFE.get_safe_rect()),"viewport":pack_rect(root.get_visible_rect()),"visible_balance":panel.find_child("Snacks",true,false).text}

func start_case(name: String) -> bool:
    seed(4801)
    case={"id":name,"captures":[],"background_changes":[],"transactions":[]}
    last_background=[]
    track_background=false
    writes=[]
    upgrades=[]
    closures=0
    file_path="user://training-"+name+".json"
    var levels := {}
    if name in ["near_cap","max"]:
        for id: String in IDS: levels[id] = 4 if name=="near_cap" else 5
    var fixture := {"version":11,"chapter":1,"level_index":2,"hero_class":"knight","snacks":BALANCES[name],"meta_upgrades":levels,"difficulty":"normal","camp_pending":entry=="camp","tutorial_done":true,"guard_lesson_done":true,"best_stars":{"1-1":2},"story_seen":{"prologue":true,"camp1":true,"camp2":true,"c1_camp1":true},"sound_on":false,"music_on":false,"haptics_on":false}
    var handle := FileAccess.open(file_path,FileAccess.WRITE)
    handle.store_line(JSON.stringify(fixture))
    handle.close()
    case["fixture"]=fixture
    host=load("res://game/flow/main.tscn").instantiate()
    host.save_path=file_path
    host.rng_seed=4801
    root.add_child(host)
    await frames(75)
    camp=null
    var title: Node=host.get_screen()
    if not is_instance_valid(title): return false
    if entry=="camp":
        await stroke("mouse",center(title.get("continue_button")))
        await frames(100)
        camp=host.get_camp()
        if not is_instance_valid(camp): return false
        if camp.is_story_playing(): camp.skip_story()
        await frames(90)
        launcher=camp.find_child("TrainingButton",true,false)
    else:
        launcher=title.get("training_button")
    entry_state=host.state
    case["flow_state"]=host.state
    case["launcher_path"]=str(launcher.get_path())
    var method := "mouse"
    if name=="routing":
        var path := [focus()]
        for i in 16:
            if focus()=="launcher": break
            await stroke("tab")
            path.append(focus())
        case["launcher_tab_path"]=path
        if focus()=="launcher": method="enter"
    elif name=="near_cap":
        method="touch"
    case["opened_with"]=method
    await stroke(method,center(launcher))
    await frames(72)
    panel=current_panel()
    if not is_open(): return false
    track_background=true
    case["focus_on_open"]=focus()
    case["before"]=ledger()
    case["view"]=row_view()
    bus.snacks_changed.connect(on_wallet)
    panel.upgraded.connect(on_upgrade)
    panel.closed.connect(on_close)
    return true

func on_wallet(total: int) -> void:
    writes.append(total)
func on_upgrade(id: StringName,level: int) -> void:
    upgrades.append([str(id),level])
func on_close() -> void:
    closures+=1

func transaction(id: String, is_touch: bool) -> void:
    var mode := "touch" if is_touch else "mouse"
    var button: Button=panel.get_buy_button(id)
    var before:=ledger()
    await stroke(mode,center(button))
    await frames(65)
    case.transactions.append({"row":id,"mode":mode,"before":before,"after":ledger(),"view_after":{"price":panel.get_price_text(id),"effect":panel.get_effect_text(id),"visible_balance":panel.find_child("Snacks",true,false).text},"focus":focus()})

func route() -> void:
    case["steps"]=[]
    for key in ["tab","enter","up","down","pad_up","pad_down","shift_tab","tab","tab","tab","tab","tab","tab","shift_tab","shift_tab","shift_tab","shift_tab","shift_tab","shift_tab","down","down","down","down","down","down","pad_up","pad_up","pad_up","pad_up","pad_up","pad_up"]:
        if not is_open(): break
        var before:=focus()
        await stroke(key)
        case.steps.append({"key":key,"from":before,"to":focus(),"background":background(),"open":is_open(),"wallet":state.snacks})
        observe_context(key+" settled")

func goto_row(id: String) -> bool:
    var visited: Array=[]
    for i in 9:
        var here:=focus()
        if here==id: return true
        if here in visited: break
        visited.append(here)
        await stroke("tab")
    return false

func check_presses() -> void:
    case["presses"]=[]
    for pair in [["vitality","enter"],["strength","space"],["agility","pad_a"]]:
        var id: String=pair[0]
        var kind: String=pair[1]
        var test := {"row":id,"method":kind,"selected":await goto_row(id),"before":ledger()}
        if test.selected:
            send(kind,true)
            await frames(12)
            test["at_down"]=ledger()
            for i in 3:
                if kind!="pad_a": send(kind,true,Vector2.ZERO,true)
                await frames(12)
            test["after_hold"]=ledger()
            send(kind,false)
            await frames(65)
        test["after"]=ledger()
        case.presses.append(test)
    var button: Button=panel.get_buy_button("luck")
    var before:=ledger()
    # Two distinct complete pointer gestures in the same input-pump frame.
    for i in 2:
        send("mouse",true,center(button))
        send("mouse",false,center(button))
    await frames(65)
    case["quick_double"]={"row":"luck","mode":"mouse","before":before,"after":ledger()}

func teardown(name: String) -> void:
    report.cases[name]=case
    track_background=false
    if bus.snacks_changed.is_connected(on_wallet): bus.snacks_changed.disconnect(on_wallet)
    if is_instance_valid(host): host.queue_free()
    await frames(6)
    root.gui_release_focus()
    panel=null
    launcher=null
    camp=null

func sample(name: String) -> void:
    if not await start_case(name):
        failures.append("%s: could not reach training through %s %s; flow %s"%[name,entry,case.get("opened_with","continue"),str(host.state)])
        await teardown(name)
        return
    if name in ["empty","affordable","near_cap","max"]:
        snapshot(name)
        for index in IDS.size():
            await transaction(IDS[index],index%2==1)
        if name=="affordable":
            case["end_view"]=row_view()
        if name in ["empty","max"]:
            case["blocked_keys"]=[]
            var confirmations:=["enter","space","pad_a","enter","space"]
            for index in IDS.size():
                var id: String=IDS[index]
                var step: Dictionary={"row":id,"method":confirmations[index],"selected":await goto_row(id),"before":ledger()}
                if step.selected:
                    await stroke(confirmations[index])
                step["after"]=ledger()
                case.blocked_keys.append(step)
    elif name=="inspection":
        case["selected"]=[]
        for i in IDS.size():
            if i > 0: await stroke("down")
            await frames(6)
            case.selected.append({"requested":IDS[i],"observed":focus()})
            snapshot("inspect-"+IDS[i])
    elif name=="routing":
        await route()
    elif name=="presses":
        await check_presses()
    elif name=="double_exact":
        var b: Button=panel.get_buy_button("strength")
        var before:=ledger()
        for i in 2:
            send("touch",true,center(b))
            send("touch",false,center(b))
        await frames(65)
        case["quick_double"]={"row":"strength","mode":"touch","before":before,"after":ledger()}
    elif name=="strength_25":
        snapshot("strength-25-before")
        await transaction("strength",false)
        snapshot("strength-15-after")
    elif name=="write_failure":
        var hint: Label=panel.find_child("Hint",true,false)
        case["hint_initial"]=hint.text
        host.save_store.simulate_crash_during_write=true
        await transaction("strength",false)
        case["partial_temp_present"]=FileAccess.file_exists(file_path+".tmp")
        case["hint_after_interrupt"]={"visible":hint.is_visible_in_tree(),"text":hint.text}
        host.save_store.simulate_crash_during_write=false
        await transaction("strength",false)
        case["temp_after_retry"]=FileAccess.file_exists(file_path+".tmp")
        case["hint_after_retry"]={"visible":hint.is_visible_in_tree(),"text":hint.text}
    case["at_end"]=ledger()
    if is_open():
        var dismiss := "mouse"
        if name=="max": dismiss="touch"
        elif name=="near_cap": dismiss="escape"
        elif name=="inspection": dismiss="pad_b"
        elif name=="empty" and focus()=="return": dismiss="pad_a"
        elif name=="presses" and await goto_row("return"): dismiss="space"
        case["dismiss"]=dismiss
        await stroke(dismiss,center(panel.get_close_button()))
        await frames(80)
    case["return"]={"closed":not is_instance_valid(current_panel()),"launcher":focus()=="launcher","focus":focus(),"state":host.state,"active_background":background(),"count":closures}
    await teardown(name)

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
    report={"entry":entry,"width":width,"height":root.size.y,"simulated_notch":width==390,"engine":Engine.get_version_info().string,"driver":DisplayServer.get_name(),"cases":{}}
    for name: String in BALANCES:
        await sample(name)
    report["harness_faults"]=failures
    var final:=FileAccess.open(output.path_join("%s-%s.json"%[entry,width]),FileAccess.WRITE)
    final.store_line(JSON.stringify(report,"",true,true))
    final.close()
    print("TRAINING_EVIDENCE ",entry," ",width," ",report.cases.size()," cases, harness faults ",failures)
    quit(0 if failures.is_empty() else 2)
