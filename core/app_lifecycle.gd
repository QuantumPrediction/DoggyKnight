extends Node
## 手機生命週期(Autoload 名稱:AppLifecycle)。DEV_PLAN 4.8。
##
## 把作業系統的通知轉成 EventBus 的三個訊號:
## - app_backgrounded:切到背景、來電、鎖螢幕、拉下通知欄
## - app_foregrounded:回到遊戲
## - back_requested:Android 返回鍵或返回手勢;桌面測試時按 Esc(輸入動作 "back")
##
## 重要:收到 app_backgrounded 的程式要「立即」完成存檔,不要用 await。
## iOS 與 Android 在 App 進入背景後,只給很短的時間就可能把它停掉。
##
## 測試或沙盒場景要模擬這些事件時,呼叫 simulate_background()、
## simulate_foreground()、simulate_back()。

## A suspended or unavailable audio driver must never prevent closing the game.
const AUDIO_DRAIN_LIMIT_USEC: int = 500_000

var _in_background: bool = false
var _quitting: bool = false


func _ready() -> void:
	# 遊戲暫停時仍要收到系統通知與返回鍵。
	process_mode = Node.PROCESS_MODE_ALWAYS
	# FlowMain still receives the close notification and saves synchronously.
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(request_quit)
	DisplayProfile.apply_refresh_preference()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_set_background(true)
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_set_background(false)
		NOTIFICATION_WM_GO_BACK_REQUEST:
			EventBus.back_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"back"):
		get_viewport().set_input_as_handled()
		EventBus.back_requested.emit()


func is_in_background() -> bool:
	return _in_background


func is_quitting() -> bool:
	return _quitting


## Only for a final exit. Focus loss, suspension and Android Back remain resumable.
func request_quit(exit_code: int = 0) -> void:
	if _quitting:
		return
	_quitting = true
	var tree := get_tree()
	var pending := _stop_audio(tree.root)
	var stopped := Time.get_ticks_usec()
	# stop() detaches players immediately. The mixer retires their playbacks in
	# its next block, then AudioServer drops its references on the main thread.
	# Include already stopped/replaced voices that no longer have a player.
	while Time.get_ticks_usec() - stopped < AUDIO_DRAIN_LIMIT_USEC:
		await tree.process_frame
		var elapsed := Time.get_ticks_usec() - stopped
		if elapsed > AudioServer.get_time_since_last_mix() * 1_000_000.0 \
				and not pending.any(_playback_alive):
			break
	await tree.process_frame
	if pending.any(_playback_alive):
		push_warning("Audio playback still referenced at shutdown after mixer drain")
	tree.quit(exit_code)


func _playback_alive(playback: WeakRef) -> bool:
	return playback.get_ref() != null


func _stop_audio(root: Window) -> Array[WeakRef]:
	var pending: Array[WeakRef] = []
	# Include the guide preview, ad-hoc paw/voice players and both music decks.
	for player: AudioStreamPlayer in root.find_children("*", "AudioStreamPlayer", true, false):
		if player.has_stream_playback():
			pending.append(weakref(player.get_stream_playback()))
		player.stop()
		player.stream = null
	Music.stop(0.0)
	return pending


func simulate_background() -> void:
	_set_background(true)


func simulate_foreground() -> void:
	_set_background(false)


func simulate_back() -> void:
	EventBus.back_requested.emit()


# 手機切到背景時,系統常會連續送出「失去焦點」與「暫停」兩個通知;
# 這裡只在狀態真的改變時發一次訊號。
func _set_background(value: bool) -> void:
	if value == _in_background:
		return
	_in_background = value
	if value:
		EventBus.app_backgrounded.emit()
	else:
		DisplayProfile.apply_refresh_preference()
		EventBus.app_foregrounded.emit()
