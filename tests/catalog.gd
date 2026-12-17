extends SceneTree

func _init() -> void:
	var seen := {}
	var index := 0
	for key in Book.CODES:
		var p := (137 * index + 611) % 32768
		var a := p >> 10
		var b := (p >> 5) & 31
		var c := p & 31
		var expected := ""
		for digit in [a,b,c,(7*a+11*b+13*c+5)%32]:
			expected += Book.ALPHABET[digit]
		if expected != Book.CODES[key] or seen.has(expected):
			quit(1)
			return
		seen[expected] = true
		index += 1
	var cargo := {}
	for key in Book.LEVELS:
		var s: LevelSpec = Book.LEVELS[key]
		if s == null or s.id != key or s.goal != s.rooms[0][0] or s.cargo == null or s.floor_y <= 0 or s.reaction.is_empty():
			push_error("Bad entry " + key)
			quit(1)
			return
		cargo[s.cargo.id] = true
	for item in Book.DAILY:
		if not Book.CODES.has(item):
			quit(1)
			return
	if [Book.CODES["01"],Book.CODES["05"],Book.CODES["50"],Book.CODES.R01,Book.CODES.R10,Book.CODES.F01,Book.CODES.F20] != ["2M5X","369M","96WG","9B7U","AHQ2","AMZ3","D7CD"] or cargo.size()!=12 or seen.size()!=80 or Book.SPECIAL.size()!=20 or Book.LEVELS.size()!=60:
		quit(1)
		return
	print("PASS catalog 60 / 12 / 20 / 80")
	quit()
