class_name SaveService
extends RefCounted
## A transaction changes a candidate full save; callers adopt only committed data.
var store: SaveStore
func _init(backend: SaveStore) -> void:
	store = backend

func commit(snapshot: Dictionary, change: Callable) -> Dictionary:
	var candidate := SaveStore.sanitize(snapshot)
	var result: Dictionary = change.call(candidate)
	if not result.get("ok", false):
		return result
	if not store.write_data(candidate):
		return {"ok": false, "reason": "save_failed"}
	result["saved"] = candidate
	return result
