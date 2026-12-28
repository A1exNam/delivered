class_name LaunchPlan
extends RefCounted

# A moving fixture keeps the same phase across release. The reference
# contact is centred on the run-up. The van can brake between fixed ticks.
static func throw_at(road:BrakeRun)->ShotSim:
	var spec:=road.level
	var z:=road.zone
	var at:=road.pressed_at
	var x:=z.center(at)+BrakeRun.RACK_X+BrakeRun.road_offset(spec)
	if not spec.relay.is_empty():
		if road.grade>0:return RelayShot.new(road)
		# A narrow miss can still reach a prop or a spring. Reject any toss
		# that would cross the window, separate cups or run a long sequence.
		if absf(z.offset(at))<.95:
			var candidate:=RelayShot.new(road)
			var miss:=candidate.run()
			# Limit time to the first landing, not the subsequent slide or
			# the time a loose part needs to come to rest.
			var quick_drop:=candidate.core.support=="ground" and candidate.core.caught_at<2.6
			if (quick_drop and miss.stars==0 and not miss.invalid and not miss.facts.has("timeout")
					and not miss.facts.has("cups") and not miss.facts.has("entry0")):
				return RelayShot.new(road)
	var model:=ShotSim.new(spec,z.aim)
	model.start=road.course(at)/BrakeZone.HZ
	model.n=road.launch_tick
	var b:=model.core
	var dx:=x-b.x
	b.x=x
	if road.grade==0:
		# The short, low arc drops on the street before the entrance.
		b.vx=minf(340.0,maxf(30,(spec.x-x-135)*.62))
		b.vy=-minf(305,100+absf(z.offset(at))*85)
		b.spin=85 if at<z.middle else -106
		# A low shot can still be rescued by a moving lift. Simulate all
		# interactive scenes before release, including out-of-band presses.
		if not spec.fixtures.is_empty():plan_miss(model)
		return model
	var anchor:float=ANCHORS.get(spec.id,spec.x+60)
	var error:=z.offset(at)
	# Compress the central band and separate edge landings without
	# changing the materials, gravity, or any ongoing contact.
	error*=float([1.0,1.15,1.0,.62][road.grade])
	if spec.id.begins_with("R"):error*=.4
	b.vx*=1.0-dx/(anchor-x+dx)
	b.vx+=error*float(SPREAD.get(spec.id,75))
	b.spin+=error*4
	# Check the actual release point, including moving surfaces. Only
	# initial conditions are sampled. The displayed shot runs the same
	# fixed-step solver from an untouched copy of the chosen state.
	var vx:=b.vx
	var vy:=b.vy
	var fallback:ShotSim=null
	for delta in OFFSETS:
		b.vx=vx+delta.x
		b.vy=vy+delta.y
		var shot:=copy_launch(model).run()
		if shot.stars==0 or shot.invalid:continue
		if b.kind=="CF" and shot.count!=4:continue
		if spec.id not in SCENES or shot.facts.has_all(SCENES[spec.id]):return model
		if fallback==null:fallback=copy_launch(model)
	if fallback!=null:return fallback
	push_error("No feasible launch for %s at %.5f"%[spec.id,at])
	return model

static func copy_launch(model:ShotSim)->ShotSim:
	var copy:=ShotSim.new(model.spec,model.n)
	copy.start=model.start
	copy.core.x=model.core.x
	copy.core.vx=model.core.vx
	copy.core.vy=model.core.vy
	copy.core.spin=model.core.spin
	return copy

static func plan_miss(model:ShotSim)->void:
	var b:=model.core
	var wall:=model.spec.gate_x(model.start)-b.x
	# Try the low arc, a glancing strike below the sill, then a short
	# tumble at the nose. All three are ordinary free flights.
	for velocity in [Vector2(b.vx,b.vy),Vector2(wall*2.15,-102),Vector2(127,-65),Vector2(62,-32)]:
		b.vx=velocity.x
		b.vy=velocity.y
		var shot:=copy_launch(model).run()
		if not shot.invalid and shot.stars==0 and not shot.facts.has("entry0"):return
	# With no forward clearance the load tips back off the rack.
	b.vx=-55
	b.vy=-110

const SCENES:={"35":["pad","awning"],"05":["split","split2"],"27":["pad"],"07":["save"],
	"20":["dock"],"03":["awning"],"30":["pad"],"24":["hatch"],"21":["awning"],
	"18":["dock"],"47":["awning"],"32":["awning"],"15":["awning"],"34":["dock"],
	"48":["dock"],"40":["dock"],"49":["save"]}
const OFFSETS:=[Vector2.ZERO,Vector2(5,0),Vector2(-5,0),Vector2(0,-5),Vector2(0,5),
	Vector2(12,0),Vector2(-12,0),Vector2(0,-14),Vector2(0,14),Vector2(19,0),Vector2(-19,0),
	Vector2(30,0),Vector2(-30,0),Vector2(16,-12),Vector2(-16,12),Vector2(-32,22),Vector2(32,-22),
	Vector2(0,31),Vector2(0,-31),Vector2(0,56),Vector2(0,-56),Vector2(-48,0),Vector2(48,0)]

const ANCHORS:={"27":852,"35":811,"05":916,"03":901,"20":905,"24":958,"30":864,"21":879,"47":853,"32":889,"15":834,"18":905,"34":906,"48":804,"40":903}
const SPREAD:={"38":22,"07":35,"27":10,"35":10,"05":5,"03":22,"20":12,"24":6,"30":12,"21":11,"47":11,"32":8,"15":12,"18":8,"34":9,"48":6,"40":8}
