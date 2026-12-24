class_name GameFlow
extends RefCounted

signal attempt_started
signal star_collected
signal rescued
signal brake_applied
signal impact(event:Array)
signal result_committed(shot:Dictionary)
signal route_finished(route:int)

# Export-only experiment. Local competitive play uses the original scoring.
const ORDER_EVENTS:={"03":"F03","05":"F04","07":"F06"}
var special_orders:=OS.has_feature("special_orders")
var session_id:=Time.get_ticks_usec()
var run_id:=0
var attempt_id:=0
var mode:="campaign"
var phase:="BOOT"
var session:=SessionState.new()
var series:=Challenges.new()
var level:LevelSpec
var tick:=0
var sim:ShotSim
var result:={}
var previous:=[]
var trace:=[]
var guide:=0
var preview:=PackedVector2Array()
var preview_tick:=-1
var preview_id:=""
var star:=Vector2.ZERO
var picked_at:=-1.0
var impulse:=0
var armed:=false
var kick:=Vector2.ZERO
var locked:=false
var event_index:=0
var stack:=[]
var page:=0
var tab:=0
var selection:=0
var last_story:={}
var ending:=""
var backup:={}

func _init()->void:
	prepare("01")

func prepare(id:String,immediate:=false)->void:
	run_id+=1
	phase="READY"
	stack.clear()
	level=Book.LEVELS[id]
	sim=null
	result={}
	locked=false
	event_index=0
	tick=0
	page=0
	trace=[]
	previous=series.previous if mode=="series" else session.ghosts.get(id,[])
	impulse=0
	armed=false
	kick=Vector2.ZERO
	picked_at=-1.0
	star=Coast.target(level) if on_tour() else Vector2.ZERO
	var teach_order:bool=not on_tour() and special_order() and session.best.get(id,{}).get("stars",0)==0
	guide=int(teach_order and mode!="series")
	if immediate:drive()

func on_tour()->bool:
	return session.coast and mode=="campaign" and level.order<=50

func predicted()->PackedVector2Array:
	if preview_tick!=tick or preview_id!=level.id:
		preview_tick=tick
		preview_id=level.id
		preview=Coast.arc(level,tick)
	return preview

# The road mark is always visible in campaign play. The exact timing
# cue and midair rescue are extra help for tutorials and retries.
func assisted()->bool:
	if mode=="series":return false
	var tutorial:=TourGoals.task(level.id)=="learn" if on_tour() else level.id=="01"
	return guide>0 or tutorial or session.misses.get(level.id,0)>=2

func lined_up()->bool:
	if not assisted():return false
	return goal_bands().any(func(b):return tick>=b[0] and tick<=b[1]) and Coast.touches(predicted(),star)

# The advice, road marks and launch cue must refer to the same approach.
# The trace starts at the payload, 19 px behind the front wheel.
func tour_band()->Array:
	var wheel_x:=Ballistics.wheel(Coast.ideal(level.id)) if previous.is_empty() else float(previous[0][0])+19.0
	return closest_band(wheel_x)

func road_mark()->Vector2:
	var ranges:=guide_ranges()
	if ranges.is_empty():return Vector2.ZERO
	var band:Array=ranges[0]
	if session.coast:return Coast.stripe(level,band)
	return Vector2(Ballistics.wheel(band[0]),Ballistics.wheel(band[1]))

func launch_tick()->int:
	if not on_tour():return tick
	var band:=tour_band()
	return Coast.release_tick(tick,Coast.stripe(level,band),band,goal_bands())

func launch_cue()->bool:
	if not assisted():return false
	var band:=tour_band()
	if tick<band[0] or tick>band[1]:return false
	var mark:=Coast.stripe(level,band)
	if Ballistics.wheel(tick)<mark.x or Ballistics.wheel(tick)>mark.y:return false
	# An alternate route can deliver without passing through the gold star.
	# Keep the star highlight tied to the actual trajectory.
	var ideal:=Coast.ideal(level.id)
	return ideal<band[0] or ideal>band[1] or lined_up()

func special_order()->bool:
	return (special_orders or on_tour()) and mode=="campaign" and level.id in ORDER_EVENTS

# Keep the physics result and replay hash intact. Session progression, sound,
# review, and best attempts must all see the same campaign score.
func grade_order(shot:Dictionary)->Dictionary:
	if on_tour() or (special_order() and level.id=="07"):return TourGoals.grade(level,shot)
	if not special_order() or shot.stars==0:return shot
	var graded:=shot.duplicate()
	graded.score=shot.score.duplicate()
	var fulfilled:bool=ORDER_EVENTS[level.id] in shot.photos
	match level.id:
		"03":
			if not fulfilled:
				graded.stars=0
				graded.reason="no_bounce"
		"05":
			graded.stars=3 if fulfilled else (2 if shot.parts[0][8]<3 else 1)
	graded.score[0]=graded.stars
	return graded

func goal_met()->bool:
	return result.stars>0

# A failed melody or split cake can still have successful individual steps.
# The result sounds and the visible checks must use the same three flags.
func receipt_checks()->Array:
	if on_tour() and not goal_met():
		var partial:=TourGoals.progress(result)
		if not partial.is_empty():return partial
	return [result.stars>0,result.stars>1,result.stars>2]

func retry(immediate:=true)->void:
	var assistance:=guide
	prepare(level.id,immediate)
	if mode=="campaign":guide=assistance

func drive()->void:
	if phase!="READY":return
	attempt_id+=1
	tick=0
	phase="DRIVE"
	attempt_started.emit()

func can_rescue()->bool:
	return phase=="FLIGHT" and impulse!=0 and sim.step_count<AirMail.FIRE

func advance(pressed:bool)->void:
	match phase:
		"READY":
			if pressed:drive()
		"DRIVE":
			if pressed or tick>=level.max_brake_tick:
				sim=ShotSim.new(level,launch_tick() if pressed else -1)
				phase="FLIGHT"
				if pressed:
					trace=[[sim.core.x+Coast.launch_offset(tick,sim.n,0),sim.core.y]]
					if on_tour() and assisted():impulse=AirMail.power(level.id,sim.n)
					brake_applied.emit()
				else:commit()
			else:tick+=1
		"FLIGHT","SETTLE":
			if can_rescue() and pressed:armed=true
			var slow:=can_rescue() and not armed and sim.step_count>=AirMail.START
			for i in 1 if slow else 2:
				if armed and sim.step_count==AirMail.FIRE:
					kick=Coast.point(sim)
					AirMail.launch(sim,impulse)
					rescued.emit()
				sim.step()
				if on_tour() and picked_at<0 and not sim.core.lost and Coast.point(sim).distance_squared_to(star)<=Coast.RADIUS*Coast.RADIUS:
					picked_at=sim.t
					star_collected.emit()
				if sim.step_count%4==0:trace.append([sim.core.x+Coast.launch_offset(tick,sim.n,sim.t),sim.core.y])
				while event_index<sim.events.size():
					impact.emit(sim.events[event_index])
					event_index+=1
				if sim.settled:phase="SETTLE"
				if not sim.result.is_empty():
					commit()
					break
		"RESULT":
			if pressed:primary()

func commit()->void:
	if locked:return
	locked=true
	result=grade_order(sim.result)
	result.mode=mode
	result.number=attempt_id
	result.decor=session.solved.duplicate() if mode!="series" else {}
	result.ending=""
	if result.invalid:
		phase="ERROR"
		return
	if mode=="series":
		series.accept(result,trace)
		if series.finished and series.day>=0:session.record_daily(series.day,series.best(0))
	else:
		if on_tour() and result.stars>0 and picked_at>=0:
			result.new_star=session.secure(level.id)
			result.new_paint=result.new_star and session.stars.size() in Coast.MILESTONES
		session.apply(result,attempt_id,trace)
		if result.has("route_done"):route_finished.emit(session.block(level))
	phase="RESULT"
	result_committed.emit(result)

func primary()->void:
	if phase!="RESULT":return
	if mode=="series":
		if series.finished:push("SCORE")
		elif series.shots[series.player].size()==3:
			series.pass_device()
			phase="PASS"
		else:prepare(level.id,true)
	elif result.ending!="":
		ending=result.ending
		push("SUMMARY",session.endings.keys().find(ending))
	elif not goal_met():retry()
	elif level.order<=50:prepare(next_order(),true)
	elif not last_story.is_empty():restore(last_story)
	else:
		prepare(session.recommended)
		push("MAP",0,1)

func next_order()->String:
	var slot:=int(session.number(level.id))
	return session.address(slot+1) if slot<50 else session.recommended

func push(screen:String,p:=0,category:=0)->void:
	stack.append([phase,page,tab,selection])
	phase=screen
	page=p
	tab=category
	selection=0

func back()->void:
	if stack.is_empty():return
	var prev:Array=stack.pop_back()
	if phase=="SUMMARY" and result:result.ending=""
	phase=prev[0]
	page=prev[1]
	tab=prev[2]
	selection=prev[3]

func pause()->void:
	if phase in ["DRIVE","FLIGHT","SETTLE","READY","RESULT"]:push("PAUSED")

const SAVED_FIELDS:=["impulse","armed","kick","star","picked_at","phase","level","result","sim","page","tab","mode","tick","previous","trace","guide"]

func bookmark()->Dictionary:
	var saved:={"stack":stack.duplicate()}
	for field in SAVED_FIELDS:saved[field]=get(field)
	return saved

func restore(saved:Dictionary)->void:
	if saved.is_empty():
		mode="campaign"
		prepare(session.recommended)
		return
	stack=saved.stack
	for field in SAVED_FIELDS:set(field,saved[field])
	locked=not result.is_empty()
	if sim!=null:event_index=sim.events.size()
	if phase in ["MAP","PAUSED"] and stack.is_empty():phase="READY"

func choose(id:String)->void:
	if id not in Book.LEVELS or not session.can_play(id):return
	last_story=bookmark() if id.begins_with("R") else {}
	mode="campaign"
	prepare(id)

func challenge(key:String,pair:bool,day:=-1,rematch:=false)->void:
	if not session.can_play(key):return
	if not rematch and mode!="series":backup=bookmark()
	var lead:=1-series.first if pair and rematch else 0
	series.reset(key,pair,day,lead)
	mode="series"
	prepare(series.address())

func end_series()->void:
	restore(backup)
	series=Challenges.new()
	backup={}

func goal_bands(perfect:=false)->Array:
	if on_tour():return TourWindows.BANDS[level.id][1 if perfect or guide==2 else 0]
	if special_order():
		var event_bands:Array=Hints.PHOTO_WINDOWS[ORDER_EVENTS[level.id]]
		if level.id=="03":
			if perfect or guide==2:
				var matches:=[]
				for goal in Hints.WINDOWS[level.id][1]:
					for band in event_bands:
						var low:=maxi(goal[0],band[0])
						var high:=mini(goal[1],band[1])
						if low<=high:matches.append([low,high])
				return matches
			return event_bands
		if level.id=="07" or perfect or guide>0:return event_bands
	return Hints.WINDOWS[level.id][1 if perfect or guide==2 else 0]

# Bands are widest first. A tie in wheel distance keeps the wider one.
func closest_band(x:float,perfect:=false)->Array:
	var nearest:=[]
	var distance:=INF
	for band in goal_bands(perfect):
		var d:=absf(x-clampf(x,Ballistics.wheel(band[0]),Ballistics.wheel(band[1])))
		if d<distance:
			nearest=band
			distance=d
	return nearest

func can_request_hint()->bool:
	return mode=="campaign" and not stack.is_empty() and stack.back()[0] in ["READY","DRIVE"] and not assisted()

func guide_ranges()->Array:
	if mode=="series" or phase not in ["READY","DRIVE"]:return []
	if on_tour():return [tour_band()]
	if previous.is_empty():return [goal_bands()[0]]
	return [closest_band(previous[0][0]+19.0)]

static func poses_at(model:ShotSim, moment:float)->Array:
	var list:=model.frames
	if list.is_empty() or moment<0:return []
	if moment>=model.t:return list[-1][1]
	var lo:=0
	var hi:=list.size()-1
	while lo+1<hi:
		var mid:=(lo+hi)>>1
		if list[mid][0]<=moment:lo=mid
		else:hi=mid
	var poses:Array=list[lo][1].duplicate(true)
	var a:float=list[lo][0]
	var b:float=list[hi][0]
	var alpha:=clampf((moment-a)/maxf(.00001,b-a),0,1)
	for i in poses.size():
		if i>=list[hi][1].size():break
		for j in [1,2,5]:poses[i][j]=lerpf(poses[i][j],list[hi][1][i][j],alpha)
	return poses
