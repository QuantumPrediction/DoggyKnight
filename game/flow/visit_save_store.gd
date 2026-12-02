extends SaveStore
## All writes during a playable short visit belong only to the current session.
var session: Dictionary

func read() -> Dictionary:
	return session.duplicate(true)

func write_data(data: Dictionary) -> bool:
	session = SaveStore.sanitize(data)
	return true
