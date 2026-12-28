class_name RelayLayout
extends RefCounted

# Design-time inverse ballistics. The duration of each nominal arc and
# the choice of material set the placement of the supports and their
# spring preload. The flight solver only sees geometry and coefficients.
const GRIP:={"roof":.96,"shade":.97,"net":.92,"steel":.98,"belt":1.27,"fan":1.18,
	"turn":-.74,"sling":-1.42,"truck":1.22,"vault":1.3,"lever":1.27,
	"board":1.17,"cart":1.19,"crane":1.18,"keys":1.17,"drum":1.21,"cups":1.11,
	"ball":1.08,"spring":1.23,"switch":1.24,"domino":1.18,"lift":1.21,
	"jet":1.18,"dolphin":1.24,"bubble":1.08,"airship":.98}
const RESTITUTION:={"ball":.86,"drum":.8,"keys":.58,"turn":.64,"cups":.55,"belt":.39,
	"jet":.23,"dolphin":.46,"bubble":.32}
const RESISTANCE:={"glass":.84,"paper":.94,"balloon":.86,"bell":.95,"gate":1.0,"pinwheel":.97}
const PASSIVE:={"roof":.91,"shade":.94,"net":.96,"steel":.92,"airship":.97}
const MIN_VERTICAL:=80.0
const LIFT_RISE:=48.0
const GATE_OPEN_TIME:=.14
const TRAVEL:={"cart":23.0,"truck":23.0,"crane":17.0}
const PROP_HALF:={"glass":Vector2(30,65),"paper":Vector2(47,47),"balloon":Vector2(29,29),
	"bell":Vector2(31,35),"gate":Vector2(26,56),"pinwheel":Vector2(42,42)}

# A target can hang above a surface, but not across its face. Clear
# the moving cable of the crane and the pinwheel post even on high arcs.
static func prop_gap(leg:Dictionary,support:Dictionary)->float:
	var size:Vector2=PROP_HALF[leg.obstacle]
	var extent:float=support.span*.5+TRAVEL.get(support.kind,0.0)
	# Only the spray reaches this height. The hydrant is lower.
	if support.kind=="jet" and leg.obstacle!="pinwheel":extent=35
	if leg.prop_y+size.y+10>support.y:return extent+size.x+10
	if leg.obstacle=="pinwheel":return extent+18
	if support.kind=="crane":return 43+size.x
	return 0.0

# A passive surface cannot supply kinetic energy. Solve from the landing
# back to the rack. Raise the preceding launcher to get enough fall, then
# lengthen the incoming arc if a higher platform would obscure the skyline.
static func balance_arcs(stages:Array,rack_y:float)->void:
	var rebound:=0.0
	for i in range(stages.size()-1,-1,-1):
		var leg:Dictionary=stages[i]
		var g:float=leg.gravity
		var dt:float=leg.duration
		var start:=rack_y
		var limit:=1.65 if leg.kind in ["spring","vault","sling"] else 1.36
		var needed:=rebound/float(PASSIVE.get(leg.kind,limit))
		if i>0:
			var prior:Dictionary=stages[i-1]
			var rise:=LIFT_RISE if prior.kind=="lift" else 0.0
			if needed>0 and prior.kind not in ["turn","sling","vault"]:
				var ceiling:float=leg.y-dt*(needed-.5*g*dt)
				prior.y=minf(prior.y,maxf(275,ceiling)+rise)
			start=prior.y-rise
		var dy:float=leg.y-start
		# Keep both ends of a short hop clear of the apex.
		dt=maxf(dt,(MIN_VERTICAL+sqrt(MIN_VERTICAL*MIN_VERTICAL+2*g*absf(dy)))/g)
		# Incoming speed = dy/dt + g*dt/2. Use the descending root.
		if dy/dt+.5*g*dt<needed-1e-6:
			dt=(needed+sqrt(needed*needed-2*g*dy))/g
		leg.duration=dt
		leg.from=start
		leg.vy=dy/dt-.5*g*dt
		leg.incoming=leg.vy+g*dt
		rebound=-leg.vy

# First fit the horizontal motion to the space taken up by the drawings.
# Each value in GRIP is a maximum transfer, not a mandatory speed-up.
# Work backwards so a launch has room to coast through a passive surface
# and a moving cart cannot sweep through the next station.
static func spread(stages:Array,slot:int,spec:LevelSpec)->float:
	var required:=0.0
	var last_distance:=0.0
	for i in range(stages.size()-1,-1,-1):
		var leg:Dictionary=stages[i]
		var dt:float=leg.split+(leg.duration-leg.split)*leg.resistance
		var distance:float=leg.span*.5+float(TRAVEL.get(leg.kind,0))
		if i==0:
			distance+=BrakeRun.NOSE-BrakeRun.RACK_X+DeliveryRules.width(slot,DeliveryRules.MAX_RANK)*.5+22
		else:
			var prev:Dictionary=stages[i-1]
			distance+=prev.span*.5+float(TRAVEL.get(prev.kind,0))+28
		if leg.kind=="table":
			var sway:=0.0 if spec.bus.is_empty() else absf(spec.bus[0])
			var wall:=spec.x+BrakeRun.window_left(spec)-BrakeRun.margin(spec)-sway
			distance=distance-28-leg.span*.5+spec.tx-18-wall+14
		if leg.obstacle!="":distance+=24
		# A return leg travels left onto the rising sling. Clear the
		# flipper both before the reverse stroke and on the way out.
		if i==2 and stages[0].kind=="turn":
			var back:Dictionary=stages[1]
			var reverse_time:float=back.split+(back.duration-back.split)*back.resistance
			distance*=dt/(dt-reverse_time/absf(back.grip*back.resistance))
		if leg.kind=="turn":distance+=last_distance
		var speed:=maxf(distance/dt,required/absf(leg.grip*leg.resistance))
		if leg.obstacle!="":
			# The leading edge touches the prop before the pivot passes it.
			var after:=prop_gap(leg,leg)
			speed=maxf(speed,(after+leg.lead)/((leg.duration-leg.split)*leg.resistance))
			if i>0:
				var before:=prop_gap(leg,stages[i-1])
				speed=maxf(speed,(before-leg.lead)/leg.split)
		if required>0:leg.grip=signf(leg.grip)*minf(absf(leg.grip),required/(speed*leg.resistance))
		last_distance=speed*dt
		required=speed
	return required

# Keep existing brake locations independent of how many supports are on
# the pier. Retain the timing of the original shorter lessons.
const ORIGINAL_APPROACHES:={6:144,9:153,20:121,49:192}

static func approach(slot:int)->int:
	if slot in ORIGINAL_APPROACHES:return ORIGINAL_APPROACHES[slot]
	if slot==100:return 63
	if slot in [25,29,30,33] or (slot>=40 and slot not in [51,52,53,54,57]):
		return 67+posmod(slot*29,39)
	return 78+posmod(slot*37+floori(slot/5.0)*11,58)

static func plan(spec:LevelSpec,route:PackedStringArray,slot:int)->Dictionary:
	var aim:=approach(slot)
	var rack:=Ballistics.van(aim)+BrakeRun.RACK_X
	var g:=Ballistics.G*spec.cargo.kg
	var stages:=[]
	var last:=""
	for j in route.size()+1:
		var end:=j==route.size()
		var token:="table" if end else route[j]
		var kind:=token.get_slice(":",0)
		var obstacle:=token.get_slice(":",1) if ":" in token else ""
		var h:=float([417,358,446,371,406,465,337][(slot+j*3)%7])
		if route.size()>=5:h=lerpf(392,h,.68)
		if end:h=spec.floor_y
		if kind=="airship":h=321
		if kind=="jet":h=380
		if kind=="dolphin":h=414
		if kind=="turn":h=438
		if kind=="sling":h=288
		if kind=="vault":h=405
		if last=="vault":h=309
		if kind=="cups":h=409
		var duration:=(.47 if route.size()>=5 else .53)+.022*posmod(slot*3+j*5,6)
		if j==0:duration+=.135
		if end:duration=.94 if route.size()>2 else .81
		if kind=="sling":duration=.70
		if kind=="turn":duration=1.11
		if last=="sling":duration=1.04
		if last=="fan":duration+=.10
		if last=="vault":duration=.89
		var gravity:=g*(.64 if last=="fan" else 1.0)
		stages.append({"kind":kind,"y":h,"gravity":gravity,"duration":duration,
			"grip":1.0 if end else float(GRIP[kind]),"obstacle":obstacle,
			"resistance":float(RESISTANCE.get(obstacle,1.0)),
			"span":float(150 if route.size()<3 else 120)})
		last=kind

	# All horizontal gains belong to the material or mechanism. Fit the
	# launch speed to the whole sequence, keeping the final surface ordinary.
	balance_arcs(stages,spec.ramp_y)
	var elapsed:=0.0
	var reach:=0.0
	for j in stages.size():
		var leg:Dictionary=stages[j]
		var split:=.34 if j>0 else .45
		if leg.obstacle=="balloon":split-=.07
		if leg.kind=="turn":split=.32
		# The preceding switch must finish opening before the load crosses.
		if leg.obstacle=="gate":split=.55
		leg.split=leg.duration*split
		var ts:float=leg.split
		leg.prop_y=leg.from+leg.vy*ts+.5*leg.gravity*ts*ts-spec.cargo.h*.5
		leg.lead=0.0 if leg.obstacle=="gate" else spec.cargo.w*.34
		if leg.obstacle=="balloon":leg.lead+=19
		if j>0:
			var prev:Dictionary=stages[j-1]
			if prev.kind in PASSIVE:
				prev.elasticity=-leg.vy/prev.incoming
				prev.preload_speed=0.0
			else:
				prev.elasticity=minf(float(RESTITUTION.get(prev.kind,.64)),-leg.vy/prev.incoming)
				prev.preload_speed=maxf(0,-leg.vy-prev.incoming*prev.elasticity)
		elapsed+=leg.duration
		leg.arrival=elapsed
		if leg.kind=="lift":elapsed+=.42

	var minimum_speed:=spread(stages,slot,spec)
	var gain:=1.0
	for leg in stages:
		leg.gain=gain
		leg.length=gain*(leg.split+(leg.duration-leg.split)*leg.resistance)
		reach+=leg.length
		gain*=leg.resistance*leg.grip

	# A pane attenuates horizontal momentum when it is crossed. Propagate
	# the two derivatives of final x wrt. rack position and launch speed.
	var travel:=spec.tx-18-rack
	var scroll:=maxf(0,minimum_speed*reach-travel)
	spec.x+=scroll
	spec.tx+=scroll
	var speed:=(travel+scroll)/reach
	var x:=rack
	var d_position:=1.0
	var d_speed:=0.0
	for leg in stages:
		var ts:float=leg.split
		leg.prop_x=x+speed*leg.gain*ts
		leg.lead*=signf(leg.gain)
		x+=speed*leg.length
		leg.x=x
		d_position*=leg.resistance
		d_speed=(d_speed+leg.duration*leg.gain)*leg.resistance
	# The point of impact need not be the centre of the platform. Keep
	# its full range of motion outside the opening, even on a passing bus.
	var support:Dictionary=stages[-2]
	var travel_x:float=TRAVEL.get(support.kind,0.0)
	var bus_travel:float=0.0 if spec.bus.is_empty() else absf(spec.bus[0])
	var edge_x:=spec.x+BrakeRun.window_left(spec)-bus_travel-6.0
	support.x=minf(support.x,edge_x-travel_x-support.span*.5)
	return {"stages":stages,"scroll":scroll,"aim":aim,"rack":rack,"speed":speed,"duration":elapsed,
		"d_position":d_position,"d_speed":d_speed}

static func surface_x(stage:Dictionary,clock:float)->float:
	var x:float=stage.x
	if stage.kind in TRAVEL:
		var rate:=3.4 if stage.kind=="crane" else 2.7
		return x+TRAVEL[stage.kind]*sin(clock*rate)
	return x

static func surface_y(stage:Dictionary,clock:float)->float:
	return float(stage.y)-LIFT_RISE*smoothstep(0,.42,clock) if stage.kind=="lift" else float(stage.y)

static func sling_height(stage:Dictionary,turn_age:float)->float:
	return lerpf(526,stage.y,smoothstep(.02,.49,turn_age))

static func launch_speed(spec:LevelSpec,x:float,phase:float,error:float,grade:int)->float:
	var layout:=spec.relay
	if grade==0:
		# Land wide of the first spring, or clip its edge and miss the next.
		var first:Dictionary=layout.stages.front()
		var miss:float=signf(error)*(first.span*.34+spec.cargo.w*.16+absf(error)*36)
		return maxf(86,(first.x-x+miss)/first.length)
	var end_time:float=phase+layout.duration
	var offset:=float([0,47,26,3][grade])*signf(error)+error*7
	if spec.id=="49":offset*=.25
	elif spec.cargo.id=="CF" or not spec.tray.is_empty():offset*=.62
	var dx:float=spec.target(end_time)-spec.tx+offset
	return layout.speed+(dx-(x-layout.rack)*layout.d_position)/layout.d_speed
