class_name CargoRules
extends RefCounted

var spec: LevelSpec
var cargo: CargoSpec
var n: int
var start: float
var t := 0.0
var step_count := 0
var core: BodyState
var bodies: Array[BodyState] = []
var events: Array = []
var facts := {}
var frames: Array = []
var recording := false
var closest := INF
var closest_angle := 180.0
var result := {}
var invalid := false
var settled := false
var contact_cap := 0
var note_times := []
var notes := []
var lift_ride := false
var loose := 0
var recovered := 0
var lost_cups := 0
var secured := 100
var max_slide := 0.0

func snapshot() -> Array:
	var poses := []
	for b in bodies: poses.append(b.pose())
	return [t,poses]

func emit(id: String, b: BodyState, strength := 0.0) -> void:
	facts[id] = t
	events.append([t,id,b.x,b.y,strength,b.kind])
	if recording: frames.append(snapshot())

func spawn(b: BodyState, kind: String, dx: float, dy: float, w: float, h: float, vx: float, vy: float, count := 1) -> BodyState:
	var child := BodyState.new(kind,b.x+dx,b.y+dy,w,h,vx,vy)
	child.room=b.room
	child.units=count
	child.touched=b.touched.duplicate()
	bodies.append(child)
	emit("detach",child)
	return child

func split_cake(b: BodyState, impulse: float, edge: bool) -> void:
	if b.units < 2: return
	var first := b.units==3
	var height := 36.0 if first else 34.0
	var width := 112.0 if first else 86.0
	var deflect := 0.20 if first else 0.34
	var tier := spawn(b,"bottom" if first else "middle",0,(b.h-height)*0.5,width,height,b.vx*deflect,b.vy*0.68)
	if edge:
		tier.vx=-absf(b.vx)*(.09 if first else .04)
		tier.protected=true
	b.units-=1
	b.y-=height*.5
	b.h-=height
	b.w=86 if first else 60
	b.vy-=minf(125,impulse*.26)
	b.vx*=.93
	if not edge and first and impulse>=365: split_cake(b,impulse*.9,false)

func release_cup(b: BodyState, j: float) -> void:
	if facts.has("cup100"):return
	secured-=1
	loose+=1
	var cup := spawn(b,"cup",43,-21,16,24,b.vx*.57,-clampf(j*.39,104,235))
	cup.spin=85
	emit("cup100",cup)
	if j>=285:
		var count:=mini(secured,10*(1+int((j-285)/45)))
		secured-=count
		loose+=count
		spawn(b,"group",-44,-14,29,24,-86,-124,count)

func detach_door(b: BodyState) -> void:
	if b.units==1: return
	b.units=1
	b.joint=0
	var door:=spawn(b,"door",-16,0,16,111,-95,b.vy*.5)
	door.spin=-146
	emit("door",door)

func pop(b: BodyState) -> void:
	if b.units>0:
		b.units-=1
		emit("pop",b)

func hatch(b: BodyState) -> void:
	if b.stage>0:return
	b.stage=1
	b.damage=2
	b.y+=(b.h-45)*.5
	b.w=43
	b.h=45
	b.spin=36
	emit("hatch",b)

func impact(b: BodyState, surface: String, j: float, side:=false) -> void:
	emit(surface,b,j)
	if b!=core: return
	if b.kind=="PN" and not notes.has(surface):
		notes.append(surface)
		note_times.append(t)
		emit("note"+str(mini(3,notes.size())),b)
	match b.kind:
		"CA":
			if side and j>=275: split_cake(b,j,false)
		"CF":
			if j>=225: release_cup(b,j)
		"TV":
			if j>=300:
				b.damage=1
				emit("crack",b)
			if j>=410 and b.units==2:
				b.units=1
				spawn(b,"stand",0,32,51,10,-55,-64)
		"FR":
			if j>=435 and b.joint>=45:detach_door(b)
			elif j>=270 and b.units>1:
				b.joint=95
				emit("swing",b)
			elif b.joint>0 and side and j<155:b.joint=0
		"AQ":
			if side and j>=345:
				b.damage=1
				emit("crack",b)
		"PN":
			if j>=410 and side and b.units==4:
				b.units-=1
				spawn(b,"lid",0,-36,122,17,-52,-44)
			if j>=165 or b.room>=0:
				if b.h>72:b.y+=(b.h-72)*.5
				b.h=72
				b.stage=1
		"SO":
			for i in [3,2]:
				if b.units==i and j>=(255 if i==3 else 340):
					b.units-=1
					spawn(b,"cushion",-30 if i==3 else 30,-15,49,39,-126 if i==3 else 71,-162)
		"BA":
			if j>=300:pop(b)
		"PZ":
			b.offset+=j*(.135 if side else .021)
			max_slide=maxf(max_slide,b.offset)
			if b.offset>38.5 and b.units>=20:
				spawn(b,"bundle",0,-b.h*.4,110,21,-45,60,10)
				b.units-=10
				b.offset=0
				b.h-=21
				b.y+=10.5
		"EG":
			if j>=245:
				b.damage=maxi(b.damage,1)
				emit("crack",b)
			if j>=355:hatch(b)
		"DU":
			if j>=425 and b.units>1:
				b.units=1
				spawn(b,"crown",15,-33,34,19,88,-126)
		"PO":
			if j>=370:b.damage=1

func update_shape(b: BodyState) -> void:
	if b.kind!="PO" or b.stage==4:return
	if t+0.00001 < spec.timer + b.stage*.045:return
	b.stage+=1
	if b.stage==1:emit("hiss",b)
	b.w+=17
	b.h+=11.5
	if b.support!="": b.y-=5.75
	b.quiet=0
	b.resting=false
	var x := spec.gate_x(start+t)
	var edge:=spec.edges(start+t)
	if absf(b.x-x)<b.w*.5 and (b.y-b.ry()<edge.x or b.y+b.ry()>edge.y):
		b.damage=1
		if b.room<0:
			b.vx=minf(-48,b.vx)
			emit("jam",b)
	if b.room==0:
		b.x=minf(b.x,x+spec.backstop-b.rx())
