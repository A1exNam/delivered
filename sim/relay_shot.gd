class_name RelayShot
extends ShotSim

# Each impact is located continuously inside the 120 Hz step. No paths,
# target coordinates or grade are consulted to steer an airborne load.
var legs:Array
var index:=0
var prop_hit:=false
var lifting:=false
var tipped:=0.0
var end_time:=0.0
var spilled:=false
const FRICTION:=530.0
const CUP_SIZE:=Vector2(30,48)
const CUP_Y:=-10.0
const CUP_SPACING:=31.0
const TRAY_DEPTH:=20.0
const LAST_SAUCER_X:=214.0
const SAUCER_DROP:=32.0

func _init(road:BrakeRun)->void:
	super(road.level,road.launch_tick)
	start=road.course(road.pressed_at)/BrakeZone.HZ
	legs=spec.relay.stages
	core.x=road.center(road.pressed_at)+BrakeRun.RACK_X+BrakeRun.road_offset(spec)
	var error:=road.zone.offset(road.pressed_at)
	core.vx=RelayLayout.launch_speed(spec,core.x,start,error,road.grade)
	core.vy=legs.front().vy
	core.spin=error*18
	# Rotation is around the contact foot. The support footprint remains
	# stable even for a tall load like the refrigerator.
	core.angle=0

func advance_arc(b:BodyState,dt:float,g:float)->void:
	b.x+=b.vx*dt
	b.y=Ballistics.position(b.y,b.vy,g,dt)
	b.vy+=g*dt
	b.angle+=b.spin*dt

func strike_prop(leg:Dictionary)->void:
	prop_hit=true
	var kind:String=leg.obstacle
	var radius:=58.0 if kind=="glass" else 28.0
	if kind!="gate" and absf(core.y-leg.prop_y)>core.h*.5+radius:
		return
	if kind=="gate":
		var active:=facts.has("switch") or facts.has("domino") or facts.has("lever")
		if not active:
			spilled=true
			return
	var force:=absf(core.vx)
	core.vx*=leg.resistance
	facts["prop"+str(index)]=t
	emit(kind,core,force)
	if kind=="balloon":
		var ball:=spawn(core,"beach_ball",leg.lead,leg.prop_y-core.y,58,58,force*1.36,-224.0)
		ball.spin=330

func slide_velocity(at:float)->float:
	return (core.vx-LevelSpec.speed(spec.bus,at)-LevelSpec.speed(spec.tray,at))*.41

func land(leg:Dictionary)->void:
	var clock:float=start+t
	var x:=RelayLayout.surface_x(leg,clock)
	var kind:String=leg.kind
	if kind=="table":
		var gate:=spec.gate_x(clock)
		if core.x<gate or core.x>gate+242 or not core.touched.has("entry"):
			spilled=true
			return
		core.room=0
		core.caught_at=t
		core.support=spec.surface if spec.tray.is_empty() else "tray"
		core.vy=0
		core.vx=slide_velocity(clock)
		core.spin=0
		settled=true
		emit(core.support,core,absf(core.vx))
		end_time=t
		return
	if absf(core.x-x)>leg.span*.5+core.w*.23:
		spilled=true
		return
	var approach:=core.vy
	core.vy=-approach*leg.elasticity-leg.preload_speed
	core.vx*=leg.grip
	core.spin=-core.spin*.62
	if kind=="sling" or kind=="turn":core.spin=-core.angle/float(legs[index+1].duration)
	emit(kind,core,approach)
	emit("stage"+str(index),core)
	if kind in ["keys","drum"]:emit("note"+str(mini(3,index+1)),core)
	if kind=="lift":lifting=true
	if spec.id=="24" and index==legs.size()-2:hatch(core)
	if kind=="cups":release_tray()
	index+=1
	prop_hit=false

func release_tray()->void:
	# Launch from the four visible slots. The seal flicks one end first,
	# so the cups fan out above the tray and come down one at a time.
	tipped=t
	var saucer:=spec.id=="49"
	secured=3 if saucer else 0
	core.units=secured
	loose=4-secured
	var flight:float=legs.back().duration
	var arrival:=start+t+flight
	var skid_speed:=slide_velocity(arrival)
	for j in range(secured,4):
		var slot:=float(j)-1.5
		var dx:=slot*CUP_SPACING
		var delay:=.28 if saucer else .22-.04*j
		var dt:=flight+delay
		# Account for the tray's short skid at launch. In flight each
		# cup is a free body, including the late one on Last Call.
		var skid:=minf(delay,absf(skid_speed)/FRICTION)
		var drift:=(skid_speed+move_toward(skid_speed,0,FRICTION*skid))*.5*skid
		drift+=spec.target(arrival+delay)-spec.target(arrival)
		var reach:=spec.x+LAST_SAUCER_X-core.x-dx if saucer else core.vx*flight+drift
		var drop:=cup_floor()-core.y-CUP_Y-CUP_SIZE.y*.5
		var vy:=drop/dt-.5*G*cargo.kg*dt
		var cup:=spawn(core,"cup",dx,CUP_Y,CUP_SIZE.x,CUP_SIZE.y,reach/dt,vy)
		cup.spin=slot*10
		if saucer:emit("loose_cup",cup)

func step()->void:
	if not result.is_empty():return
	# After a missed chain hits the street the load and any loose parts
	# must finish sliding and settling just like an ordinary short throw.
	if spilled and core.support=="ground":
		super.step()
		return
	var remain:=H
	var b:=core
	# The blower fills the pool upwards, keeping its underside on the
	# same ballistic arc through the next target and into the window.
	if b.kind=="PO" and b.stage<4 and facts.has("fan") and t-facts.fan>=b.stage*.10:
		inflate_ring(b,true)
	while remain>1e-8:
		if spilled:
			advance_arc(b,remain,G*cargo.kg)
			var edge:=spec.gate_x(start+t)
			if b.x+b.rx()>=edge and b.vx>0:
				b.vx=-b.vx*.36
				emit("wall",b,absf(b.vx))
			t+=remain
			break
		if settled:
			var end:=move_toward(b.vx,0,FRICTION*remain)
			b.x+=(b.vx+end)*.5*remain+spec.target(start+t+remain)-spec.target(start+t)
			b.angle=move_toward(b.angle,0,85*remain)
			b.vx=end
			t+=remain
			if end==0 and t-end_time>=.29:b.resting=true
			break
		if lifting:
			var support:Dictionary=legs[index-1]
			var age:float=t-facts.lift
			var ride:=minf(.42-age,remain)
			b.y=RelayLayout.surface_y(support,age+ride)-b.h*.5
			t+=ride
			remain-=ride
			if age+ride>=.42-1e-8:
				lifting=false
				emit("dock",b)
			continue
		var leg:Dictionary=legs[index]
		var g:float=leg.gravity
		var dt:=remain
		var event:=""
		var plane:float=leg.y
		if leg.kind=="sling":plane=RelayLayout.sling_height(leg,t-facts.turn)
		var hit:=Ballistics.crossing(plane-b.h*.5-b.y,b.vy,g)
		if hit>=0 and hit<=dt:
			dt=hit
			event="land"
		if not prop_hit and leg.obstacle!="":
			var cross:float=(leg.prop_x-b.x)/b.vx
			if cross>=0 and cross<dt:
				dt=cross
				event="prop"
		if leg.kind=="table" and not b.touched.has("entry"):
			var at:=start+t
			var before:=spec.gate_x(at)-b.x
			var after:=spec.gate_x(at+dt)-b.x-b.vx*dt
			if after<=0:
				dt*=clampf(before/maxf(.00001,before-after),0,1)
				event="entry"
		advance_arc(b,dt,g)
		t+=dt
		remain-=dt
		match event:
			"prop":strike_prop(leg)
			"land":land(leg)
			"entry":
				b.touched.entry=true
				if Ballistics.fits(b.y,b.h*.5,spec.edges(start+t)):emit("entry0",b)
				else:
					b.vx=-absf(b.vx)*.31
					spilled=true
					emit("wall",b)
	var ready:=b.resting
	for child in bodies:
		if child==core or child.resting or child.lost:continue
		if child.kind=="beach_ball":
			advance_arc(child,H,G)
			if child.y>650:child.lost=true
		else:
			cup_step(child,minf(H,t-tipped))
			if not child.lost and not child.resting:ready=false
	# The impact can release a door, cushion or cup. Let the street
	# solver take those bodies on the next step, outside the tray logic.
	if spilled and b.y+b.ry()>=612:
		b.y=612-b.ry()
		stop_on(b,"ground",612,0)
	step_count+=1
	if recording and step_count%4==0:frames.append(snapshot())
	closest=minf(closest,absf(b.x-spec.target(start+t)))
	if ready or step_count>=720:
		if not ready or loose!=0:invalid=true
		finish()

func cup_floor()->float:
	return spec.floor_y+(SAUCER_DROP if spec.id=="49" else -TRAY_DEPTH)

func cup_step(b:BodyState,dt:float)->void:
	if b.room==0:
		if b.support=="tray":b.x=core.x+b.local
		b.angle=move_toward(b.angle,0,180*dt)
		b.resting=core.resting and b.angle==0
		return
	var saucer:=spec.id=="49"
	var floor_y:=cup_floor()
	var hit:=Ballistics.crossing(floor_y-b.y-b.h*.5,b.vy,G*cargo.kg)
	advance_arc(b,minf(dt,hit),G*cargo.kg)
	if hit>dt:return
	b.y=floor_y-b.h*.5
	b.vy=0
	b.vx=0
	b.spin=0
	loose-=1
	var local:=b.x-spec.gate_x(start+t)
	b.local=b.x-core.x
	var missed:=absf(local-LAST_SAUCER_X)>25 if saucer else absf(b.local)>core.w*.5
	if local< -24 or local>252 or missed:
		b.lost=true
		lost_cups+=1
		return
	b.room=0
	b.support="saucer" if saucer else "tray"
	b.caught_at=t-dt+hit
	recovered+=1
	emit("save",b)
