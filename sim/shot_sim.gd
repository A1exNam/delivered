class_name ShotSim
extends Sweep

func _init(level: LevelSpec, tick:int, capture:=false, drive:BrakeRun=null) -> void:
	spec=level
	cargo=spec.cargo
	recording=capture
	n=tick
	var actual:=tick if tick>=0 else spec.max_brake_tick
	start=actual/60.0
	# Reference trajectories use a fully loaded spring. Live shots always
	# supply the actual brake run and the exact frame of the release.
	var v:=Ballistics.velocity(actual)
	var velocity:Array[float]=[v*cargo.kx,-.96*v*cargo.ky]
	var x:=Ballistics.van(actual,spec.start_x)+BrakeRun.RACK_X
	if drive!=null:
		x=drive.rack_x(actual)
		velocity=drive.impulse(actual)
		if drive.crashed():velocity.fill(0.0)
	core=BodyState.new(cargo.id,x,spec.ramp_y-cargo.h*.5,cargo.w,cargo.h,velocity[0],velocity[1])
	core.spin=clampf(cargo.spin*(actual-cargo.neutral),-75,75)
	core.units=cargo.units
	if cargo.id=="CF":secured=cargo.units
	bodies.append(core)
	if capture: frames.append(snapshot())
	if drive!=null and drive.crashed():
		emit("crash",core,drive.impact_speed)
		finish()
	elif tick<0:
		emit("no_brake",core)
		finish()

func step() -> void:
	if not result.is_empty():return
	var base:=step_count*H
	var done:=true
	for b in bodies:
		t=base
		if b.lost:continue
		update_shape(b)
		if b.support!="":slide(b,H)
		else:fly(b,H)
		if not b.finite():
			invalid=true
			break
		if not b.lost and not b.resting:done=false
	step_count+=1
	t=step_count*H
	if cargo.id=="CF":
		loose=0
		lost_cups=0
		recovered=0
		for b in bodies:
			if b==core:continue
			if b.lost or (b.resting and b.room!=0):lost_cups+=b.units
			elif b.room==0 and b.resting:recovered+=b.units
			else:loose+=b.units
		core.units=secured
	var d:=Vector2(core.x-spec.target(start+t),core.y+core.ry()-spec.floor_y).length()
	if d<closest:
		closest=d
		closest_angle=absf(wrapf(core.angle,-180,180))
	if recording and step_count%4==0: frames.append(snapshot())
	if done or invalid or step_count>=720:
		if not done and not invalid:emit("timeout",core)
		finish()

func run() -> Dictionary:
	while result.is_empty():step()
	return result

func finish() -> void:
	if recording:frames.append(snapshot())
	result=OutcomeResolver.resolve(self)

static func simulate(level_id:String,tick:int) -> Dictionary:
	return ShotSim.new(Book.LEVELS[level_id],tick).run()
