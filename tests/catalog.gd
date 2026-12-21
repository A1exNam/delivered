extends SceneTree

func _init() -> void:
	var cargo := {}
	for key in Book.LEVELS:
		var s: LevelSpec = Book.LEVELS[key]
		if s == null or s.id != key or s.goal != s.rooms[0][0] or s.cargo == null or s.floor_y <= 0 or s.reaction.is_empty():
			push_error("Bad entry " + key)
			quit(1)
			return
		cargo[s.cargo.id] = true
	for item in Book.DAILY:
		if item not in Book.LEVELS and item not in Book.SPECIAL:
			quit(1)
			return
	if cargo.size()!=12 or Book.SPECIAL.size()!=20 or Book.LEVELS.size()!=60:
		quit(1)
		return
	print("PASS catalog 60 / 12 / 20")
	quit()
