class_name RelayShot
extends ShotSim

# Each impact is located continuously inside the 120 Hz step. No paths,
# target coordinates or grade are consulted to steer an airborne load.
var legs:Array
var index:=0
var prop_hit:=false
var lifting:=false
var loose_tray:=false
var tipped:=0.0
var end_time:=0.0
var slide_speed:=0.0
var spilled:=false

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
		slide_speed=LevelSpec.speed(spec.bus,clock)+LevelSpec.speed(spec.tray,clock)
		core.vx=(core.vx-slide_speed)*.41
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
	# The seal flips the tray. On Last Call only the outer cup tips,
	# spending a little longer in the air than the three on the trolley.
	loose_tray=true
	tipped=t
	if spec.id=="49":
		secured=3
		core.units=3
		loose=1
		var flight:float=legs.back().duration
		var dt:=flight+.28
		var vx:float=(core.vx*flight+96.5)/dt
		var vy:float=(spec.floor_y+32-core.y-core.h*.5)/dt-.5*G*cargo.kg*dt
		var last_cup:=spawn(core,"cup",46.5,core.h*.5-22,24,44,vx,vy)
		last_cup.spin=16
		emit("loose_cup",last_cup)
		return
	secured=0
	core.units=0
	for j in 4:
		var dx:=float(j)-1.5
		var cup:=spawn(core,"cup",dx*31,core.h*.5-23,24,44,core.vx+dx*3,core.vy-6+dx*3)
		cup.spin=dx*11
	loose=4

func step()->void:
	if not result.is_empty():return
	var remain:=H
	var b:=core
	while remain>1e-8:
		if spilled:
			advance_arc(b,remain,G*cargo.kg)
			var edge:=spec.gate_x(start+t)
			if b.x+b.rx()>=edge and b.vx>0:
				b.vx=-b.vx*.36
				emit("wall",b,absf(b.vx))
			if b.y+b.ry()>=612:
				b.y=612-b.ry()
				b.support="ground"
				b.resting=true
				emit("ground",b,b.vy)
			t+=remain
			break
		if settled:
			var end:=move_toward(b.vx,0,530*remain)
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
	for child in bodies:
		if child==core or child.resting or child.lost:continue
		if child.kind=="beach_ball":
			advance_arc(child,H,G)
			if child.y>650:child.lost=true
		else:cup_step(child,minf(H,t-tipped))
	step_count+=1
	if recording and step_count%4==0:frames.append(snapshot())
	closest=minf(closest,absf(b.x-spec.target(start+t)))
	if (b.resting and loose==0) or step_count>=720:
		if not b.resting:invalid=true
		finish()

func cup_step(b:BodyState,dt:float)->void:
	if b.room==0:
		if b.support!="saucer":b.x+=spec.target(start+t)-spec.target(start+t-dt)
		b.angle=move_toward(b.angle,0,140*dt)
		if core.resting:b.resting=true
		return
	advance_arc(b,dt,G*cargo.kg)
	var saucer:=spec.id=="49"
	var floor_y:=spec.floor_y+(32 if saucer else 0)
	if b.vy<=0 or b.y+b.h*.5<floor_y:return
	b.y=floor_y-b.h*.5
	b.vy=0
	b.vx=0
	loose-=1
	var local:=b.x-spec.gate_x(start+t)
	if local< -24 or local>252 or (saucer and absf(local-214)>25):
		b.lost=true
		lost_cups+=1
		return
	b.room=0
	b.support="saucer" if saucer else "cloth"
	b.caught_at=t
	recovered+=1
	emit("save",b)
