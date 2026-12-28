class_name LevelSpec
extends Resource

var relay:Dictionary={}
@export var id: String
@export var order: int
@export var route: int
@export var district: int
@export var title: String
@export var cargo: CargoSpec
@export var goal: String
@export var x: float = 980
@export var y: float
@export var h: float
@export var tx: float
@export var tolerance: float
@export var floor_y: float
@export var surface: String
@export var start_x := 150.0
@export var ramp_y := 450.0
@export var max_brake_tick := 198
@export var rooms: Array
@export var fixtures: Array
@export var slide := 0.64
@export var shutter: Array
@export var bus: Array
@export var tray: Array
@export var belt: float
@export var timer: float
@export var open: bool
@export var letter: String
@export var reply: String
@export var reaction: String
@export var hint: String
@export var difficulty: int
@export var backstop := 254.0

# Extra world space beyond the original street, including on missed throws.
func pier_extension() -> float:
	return float(relay.get("scroll",0.0))

func gate_x(t: float) -> float:
	return x + offset(bus, t)

func target(t: float) -> float:
	return gate_x(t) + tx - x + offset(tray, t)

func edges(t: float, room: int = 0) -> Vector2:
	var s: Array = rooms[room]
	var top: float = s[1] - s[2] * 0.5
	var bottom: float = s[1] + s[2] * 0.5
	if room == 0 and not shutter.is_empty():
		var depth: float = (shutter[0] + offset(shutter, t)) / 2.0
		if shutter[3]: top += depth
		else: bottom -= depth
	return Vector2(top, bottom)

static func offset(motion: Array, t: float) -> float:
	if motion.is_empty(): return 0.0
	return motion[0] * sin(TAU*t/motion[1] + motion[2])

static func speed(motion: Array, t: float) -> float:
	if motion.is_empty(): return 0.0
	return motion[0] * TAU / motion[1] * cos(TAU*t/motion[1] + motion[2])
