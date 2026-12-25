class_name GameFlow
extends RefCounted

signal attempt_started
signal rescued
signal brake_applied
signal launched(power:float)
signal crashed(speed:float)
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
const INTRO_TICKS:=60
var intro:=0
var tick:=0
var road:BrakeRun
var regrip:=false
var sim:ShotSim
var result:={}
var previous:=[]
var trace:=[]
var guide:=0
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
	road=BrakeRun.new(level)
	intro=0
	regrip=false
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
	var teach_order:bool=not on_tour() and special_order() and session.best.get(id,{}).get("stars",0)==0
	guide=int(teach_order and mode!="series")
	if immediate:drive()

func on_tour()->bool:
	return session.coast and mode=="campaign" and level.order<=50

func assisted()->bool:
	if mode=="series":return false
	var tutorial:=TourGoals.task(level.id)=="learn" if on_tour() else level.id=="01"
	return guide>0 or tutorial or session.misses.get(level.id,0)>=2

# Advice only. These reference intervals never feed the launch calculation.
func brake_cue()->bool:
	if not assisted() or road.pressed_at>=0:return false
	var target:=Coast.ideal(level.id) if on_tour() else int((goal_bands()[0][0]+goal_bands()[0][1])*.5)
	var remaining:=target-BrakeRun.PEAK-tick
	return remaining>=-3 and remaining<=11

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
	if result.reason=="crash":return [false,false,false]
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

func advance(pressed:bool,released:=false)->void:
	match phase:
		"READY":
			intro+=1
			if pressed or intro>=INTRO_TICKS:
				drive()
				if pressed:approach(true,released)
		"DRIVE":approach(pressed,released)
		"FLIGHT","SETTLE":fly(pressed)
		"RESULT":
			if pressed:primary()

func approach(pressed:bool,released:bool)->void:
	if regrip:
		if not pressed:return
		regrip=false
	if pressed and road.pressed_at<0:
		road.pressed_at=tick
		brake_applied.emit()
	if released and road.pressed_at>=0:
		road.released_at=tick
		sim=ShotSim.new(level,tick,false,road)
		phase="FLIGHT"
		trace=[[sim.core.x,sim.core.y]]
		var power:=BrakeRun.power(road.hold(tick))
		if on_tour() and assisted() and power>.98:impulse=AirMail.power(level.id,tick)
		launched.emit(power)
		return
	tick+=1
	if road.advance_to(tick):
		crashed.emit(road.impact_speed)
		sim=ShotSim.new(level,tick,false,road)
		commit()

func fly(pressed:bool)->void:
	if can_rescue() and pressed:armed=true
	var slow:=can_rescue() and not armed and sim.step_count>=AirMail.START
	for i in 1 if slow else 2:
		# The brake stays on after launch. A delivery cannot be decided
		# until the van has stopped, even if the parcel settles first.
		if road.advance_to(road.frame+.5):
			crashed.emit(road.impact_speed)
			impulse=0
		if sim.result.is_empty():
			if armed and impulse!=0 and sim.step_count==AirMail.FIRE:
				kick=Vector2(sim.core.x,sim.core.y)
				AirMail.launch(sim,impulse)
				rescued.emit()
			sim.step()
			if sim.step_count%4==0:trace.append([sim.core.x,sim.core.y])
			while event_index<sim.events.size():
				impact.emit(sim.events[event_index])
				event_index+=1
			if sim.settled:phase="SETTLE"
		if not sim.result.is_empty() and road.stopped():
			commit()
			break

# Keep the landing for the animation, but a crash takes precedence over
# every contract, including photo rewards, letters and competitive scores.
func crash_result()->Dictionary:
	var miss:=sim.result.duplicate()
	miss.reason="crash"
	miss.stars=0
	miss.count=0
	miss.score=[0,0,-9999,-360]
	miss.room=-1
	miss.reply=""
	miss.photos=[]
	return miss

func commit()->void:
	if locked:return
	locked=true
	result=crash_result() if road.crashed() else grade_order(sim.result)
	result.brake_tick=road.pressed_at
	result.release_tick=road.released_at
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
	if phase=="DRIVE" and road.pressed_at>=0:regrip=true
	if phase in ["DRIVE","FLIGHT","SETTLE","READY","RESULT"]:push("PAUSED")

const SAVED_FIELDS:=["road","intro","regrip","impulse","armed","kick","phase","level","result","sim","page","tab","mode","tick","previous","trace","guide"]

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
