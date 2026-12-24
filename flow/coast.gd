class_name Coast
extends RefCounted

# Public numbers are stops on the journey. Physics, replays and challenges use
# stable level IDs. Each stop has one optional gold star, never a gate.
const STOPS:=[
	"01","27","42","35","05", "36","07","20","23","03",
	"11","31","08","16","30", "38","02","19","41","24",
	"26","09","21","13","47", "04","37","25","18","12",
	"28","06","32","15","43", "33","22","10","14","46",
	"17","39","34","44","29", "45","48","40","49","50"]
const NAMES:=["Postcard Bay","Market Street","Marina Club","Golden Mile","Sunset Strip",
	"Rooftop Gardens","Boardwalk","The Heights","Night Market","Grand Tour"]
# Aim *through* the trampoline, lift etc., even where a direct shot works too.
const TRICK:={"27":96,"42":136,"35":81,"05":132,"07":152,"20":91,"03":107,"30":125,"47":108,
	"24":121,"21":116,"18":86,"32":111,"15":97,"34":116,"40":92,"49":193,"48":61}
const RADIUS:=24.0
const MILESTONES:=[1,3,6,10,15,25,35,50]
const PAINTS:=["Sunbeam","Seafoam","Berry","Lemon","Lagoon","Violet","Midnight","Aurora"]
const COLORS:=["f04e38","ffad2a","25b7a7","e34472","ffdc54","297bc9","8d6acb","2a4262","e55687"]

# The street and the text above it must agree on sky contrast, including
# letter deliveries and the alternative order of the original levels.
static func hour(id:String)->int:
	return [0,1,2,0,1,0,2,1,0,2][maxi(0,STOPS.find(id))%10]

static func ideal(id:String)->int:
	var band:Array=Hints.WINDOWS[id][1][0]
	return TRICK.get(id,(band[0]+band[1])>>1)

static func point(model:ShotSim)->Vector2:
	return Vector2(model.core.x,model.core.y)

# Same integrator as play, including gusts and early collisions. A fixed
# number of samples costs at most 72 substeps per changed launch position.
static func arc(spec:LevelSpec,tick:int)->PackedVector2Array:
	var model:=ShotSim.new(spec,tick)
	var path:=PackedVector2Array([point(model)])
	for i in 12:
		for step in 6:
			model.step()
		path.append(point(model))
		if not model.result.is_empty():break
	return path

static func target(spec:LevelSpec)->Vector2:
	var path:=arc(spec,ideal(spec.id))
	# Keep the star in the sky beside the wider three-storey building.
	var index:=5 if spec.id=="05" else 8
	# Reserve space for the full travel of each moving number plate.
	var limit:=715.0 if spec.id=="50" else 750.0
	if not spec.bus.is_empty():limit=minf(limit,spec.x-spec.bus[0]-224)
	while index>3 and path[index].x>limit:index-=1
	return path[index]

static func touches(path:PackedVector2Array,star:Vector2)->bool:
	for p in path:
		if p.distance_squared_to(star)<=RADIUS*RADIUS:return true
	return false

# Let moving buses cross the street at natural speed. Selected tall or
# fragile loads and the finale also get the full approach. Never change
# the pace between retries or skip a viable brake point.
const FULL_APPROACH:=["35","05","23","08","02","09","13","25","06","22","17","50"]

# Get to the interesting part faster. Approach each launch window at normal
# speed (half speed near narrow tricks). Keep every winning tick reachable.
static func pace(spec:LevelSpec,tick:int)->int:
	if not spec.bus.is_empty() or spec.id in FULL_APPROACH:return 1
	var low:=spec.max_brake_tick
	for b in Hints.WINDOWS[spec.id][0]:low=mini(low,b[0])
	if spec.id=="27" and tick<low-20:return 2
	if tick<low-20:return 2+STOPS.find(spec.id)%3
	return 1

static func focus_time(id:String,tick:int)->bool:
	if absi(tick-ideal(id))>11:return false
	if id in ["27","42","35","05","07"]:return true
	# Keep short windows playable on a touch screen. Wide tricks like
	# the lift and awning no longer give a second automatic cue.
	var band:Array=TourWindows.BANDS[id][0][0]
	return band[1]-band[0]<10

static func paint(total:int)->int:
	return MILESTONES.filter(func(bound):return total>=bound).size()
