class_name RelayLayout
extends RefCounted

# Design-time inverse ballistics. The duration of each nominal arc and
# the choice of material set the placement of the supports and their
# spring preload. The flight solver only sees geometry and coefficients.
const GRIP:={"roof":.96,"shade":.97,"net":.92,"belt":1.17,"steel":.98,"fan":1.03,
	"turn":-.74,"sling":-1.42,"truck":1.08,"vault":1.3,"lever":1.12}
const RESTITUTION:={"ball":.86,"net":.52,"steel":.72,"drum":.8,"keys":.58,
	"roof":.51,"shade":.69,"turn":.64,"cups":.55,"belt":.39}
const RESISTANCE:={"glass":.84,"paper":.94,"balloon":.86,"bell":.95,"gate":1.0}

static func plan(spec:LevelSpec,route:PackedStringArray,slot:int)->Dictionary:
	var aim:=78+posmod(slot*37+floori(slot/5.0)*11,58)
	if route.size()>=3:aim=67+posmod(slot*29,39)
	if slot==100:aim=63
	var rack:=Ballistics.van(aim)+BrakeRun.RACK_X
	var y:=spec.ramp_y
	var g:=Ballistics.G*spec.cargo.kg
	var stages:=[]
	var elapsed:=0.0
	var gain:=1.0
	var reach:=0.0
	var last:=""
	for j in route.size()+1:
		var end:=j==route.size()
		var token:="table" if end else route[j]
		var kind:=token.get_slice(":",0)
		var obstacle:=token.get_slice(":",1) if ":" in token else ""
		var h:=float([417,358,446,371,406,465,337][(slot+j*3)%7])
		if end:h=spec.floor_y
		if kind=="turn":h=438
		if kind=="sling":h=288
		if kind=="vault":h=405
		if last=="vault":h=309
		if kind=="cups":h=409
		var duration:=.68+.043*posmod(slot*3+j*5,6)
		if j==0:duration+=.18
		if end:duration=.78
		if kind=="sling":duration=.83
		if last=="sling":duration=.95
		if last=="fan":duration+=.18
		if last=="vault":duration=1.16
		var gravity:=g*(.64 if last=="fan" else 1.0)
		var vy:=(h-y)/duration-.5*gravity*duration
		var incoming:=vy+gravity*duration
		var hit_ratio:=float(RESISTANCE.get(obstacle,1.0))
		var split:=.48 if j>0 else .60
		var length:=gain*duration*(split+(1-split)*hit_ratio)
		if j>0:
			var prev:Dictionary=stages.back()
			var restitution:=minf(float(RESTITUTION.get(last,.64)),-vy/prev.incoming)
			prev.elasticity=restitution
			prev.preload_speed=maxf(0,-vy-prev.incoming*restitution)
		var stage:={"kind":kind,"y":h,"gravity":gravity,"incoming":incoming,"vy":vy,
			"grip":float(GRIP.get(kind,.97)),"obstacle":obstacle,"resistance":hit_ratio,
			"length":length,"span":float(162 if route.size()<3 else 120),"arrival":elapsed+duration,
			"split":duration*split,"gain":gain,"duration":duration,"from":y}
		stages.append(stage)
		gain*=hit_ratio*stage.grip
		elapsed+=duration
		reach+=length
		y=h
		if kind=="lift":
			elapsed+=.42
			y-=48
		last=kind

	# A pane attenuates horizontal momentum when it is crossed. Propagate
	# the two derivatives of final x wrt. rack position and launch speed.
	# Keep the last launcher clear of the masonry, including moving buses.
	# Tune the exit roller once here, never in the live trajectory.
	var finale:Dictionary=stages.back()
	var travel:=spec.tx-18-rack
	var clearance:=249.0 if spec.bus.is_empty() else 266.0
	if travel*finale.length/reach<clearance:
		var before:float=reach-finale.length
		var required:=clearance*before/(travel-clearance)
		var ratio:float=required/finale.length
		stages[-2].grip*=ratio
		finale.gain*=ratio
		finale.length=required
		reach=before+required
	var speed:=travel/reach
	var x:=rack
	var d_position:=1.0
	var d_speed:=0.0
	for leg in stages:
		var ts:float=leg.split
		leg.prop_x=x+speed*leg.gain*ts
		# Contact is at the leading side of the silhouette, not the pivot.
		var edge:=0.0 if leg.obstacle=="gate" else spec.cargo.w*.34
		if leg.obstacle=="balloon":edge+=19
		leg.lead=signf(leg.gain)*edge
		leg.prop_y=leg.from+leg.vy*ts+.5*leg.gravity*ts*ts-spec.cargo.h*.5
		x+=speed*leg.length
		leg.x=x
		d_position*=leg.resistance
		d_speed=(d_speed+leg.duration*leg.gain)*leg.resistance
	return {"stages":stages,"aim":aim,"rack":rack,"speed":speed,"duration":elapsed,
		"d_position":d_position,"d_speed":d_speed}

static func surface_x(stage:Dictionary,clock:float)->float:
	var x:float=stage.x
	match stage.kind:
		"cart","truck":return x+23.0*sin(clock*2.7)
		"crane":return x+17.0*sin(clock*3.4)
	return x

static func surface_y(stage:Dictionary,clock:float)->float:
	return float(stage.y)-48.0*smoothstep(0,.42,clock) if stage.kind=="lift" else float(stage.y)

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
	if spec.cargo.id=="CF" or not spec.tray.is_empty():offset*=.62
	var dx:float=spec.target(end_time)-spec.tx+offset
	return layout.speed+(dx-(x-layout.rack)*layout.d_position)/layout.d_speed
