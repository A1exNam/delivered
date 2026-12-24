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

# Distances in road pixels. The tutorial starts with extra room, followed
# by a steady taper through the main route and the neighbour deliveries.
static func stripe_width(spec:LevelSpec)->float:
	var i:=STOPS.find(spec.id)
	if i<0:return 18.0-.5*(spec.order-50)
	return 18.0+.7*(49-i)+116.0*pow(.3,i)

static func stripe(spec:LevelSpec,band:Array)->Vector2:
	var low:=Ballistics.wheel(band[0])
	var high:=Ballistics.wheel(band[1])
	var half:=stripe_width(spec)*.5
	var mid:=(low+high)*.5
	# Within a wide physical interval, favour the star. On a tight trick
	# distribute the extra input tolerance evenly around the actual route.
	if high-low>2*half and spec.order<=50:
		var target_tick:=ideal(spec.id)
		if target_tick>=band[0] and target_tick<=band[1]:
			mid=clampf(Ballistics.wheel(target_tick),low+half,high-half)
	mid=minf(mid,Ballistics.wheel(spec.max_brake_tick)-half)
	return Vector2(mid-half,mid+half)

# Accept edge presses inside the paint. Keep every real route, including
# unmarked alternatives. No score, stamp or contact is awarded here.
static func release_tick(n:int,mark:Vector2,band:Array,routes:Array)->int:
	var x:=Ballistics.wheel(n)
	if x<mark.x or x>mark.y:return n
	for route in routes:
		if n>=route[0] and n<=route[1]:return n
	return clampi(n,band[0],band[1])

# A corrected launch leaves the rack exactly where the button was pressed.
# Ease into the simulated path in free flight, before the first impact.
const BLEND_TIME:=.16
static func launch_offset(n:int,release:int,t:float)->float:
	if n==release or release<0 or t>=BLEND_TIME:return 0.0
	return (Ballistics.van(n)-Ballistics.van(release))*(1-smoothstep(0,BLEND_TIME,t))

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
	# Keep the star clear of the moving vehicle throughout the approach.
	var limit:=715.0 if spec.id=="50" else 750.0
	if not spec.bus.is_empty():limit=minf(limit,spec.x-spec.bus[0]-224)
	while index>3 and path[index].x>limit:index-=1
	return path[index]

static func touches(path:PackedVector2Array,star:Vector2)->bool:
	for p in path:
		if p.distance_squared_to(star)<=RADIUS*RADIUS:return true
	return false

static func paint(total:int)->int:
	return MILESTONES.filter(func(bound):return total>=bound).size()
