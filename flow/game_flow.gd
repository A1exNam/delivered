class_name GameFlow
extends RefCounted

signal attempt_started
signal brake_applied
signal impact(event:Array)
signal result_committed(shot:Dictionary)
signal replay_opened
signal route_finished(route:int)

# Alternate cargo and early/late braking. Completed photos are skipped.
const TRICK_ORDER:=["F01","F11","F07","F16","F17","F08","F03","F15","F05","F09",
	"F02","F18","F12","F13","F04","F06","F14","F10","F19","F20"]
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
var hints:={}
var trick:=""
var return_order:=""
var locked:=false
var event_index:=0
var stack:=[]
var page:=0
var tab:=0
var selection:=0
var receipt:={}
var replay:ShotSim
var play_time:=0.0
var play_rate:=1.0
var playing:=true
var hidden:=0
var after:=false
var clean_key:=""
var last_story:={}
var ending:=""
var backup:={}

func _init()->void:
	prepare("01")

func prepare(id:String,immediate:=false,photo_goal:="")->void:
	run_id+=1
	trick=photo_goal
	if trick.is_empty():return_order=""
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
	guide=hints.get(goal_id(),int(session.settings.help)) if mode!="series" else 0
	hidden=0
	if immediate:drive()

func goal_id()->String:
	return level.id if trick.is_empty() else trick

func goal_met()->bool:
	return result.stars>0 if trick.is_empty() else trick in result.photos

func next_trick()->String:
	if mode=="series":return ""
	var first:=""
	for key in TRICK_ORDER:
		if session.specials.has(key) or not session.can_play(key):continue
		if trick.is_empty() and Book.SPECIAL[key][1]==level.id:return key
		if first.is_empty():first=key
	return first

func start_trick(key:="")->void:
	if key.is_empty():key=next_trick()
	if mode=="series" or key not in Book.SPECIAL or not session.can_play(key):return
	if trick.is_empty():return_order=session.recommended
	prepare(Book.SPECIAL[key][1],false,key)

func retry(immediate:=true)->void:
	if mode=="campaign":hints[goal_id()]=guide
	prepare(level.id,immediate,trick)

func drive()->void:
	if phase!="READY":return
	attempt_id+=1
	tick=0
	phase="DRIVE"
	attempt_started.emit()

func advance(pressed:bool)->void:
	match phase:
		"READY":
			if pressed:drive()
		"DRIVE":
			if pressed or tick>=level.max_brake_tick:
				sim=ShotSim.new(level,tick if pressed else -1,true)
				phase="FLIGHT"
				if pressed:
					trace=[[sim.core.x,sim.core.y]]
					brake_applied.emit()
				else:commit()
			else:tick+=1
		"FLIGHT","SETTLE":
			for i in 2:
				sim.step()
				if sim.step_count%4==0:trace.append([sim.core.x,sim.core.y])
				while event_index<sim.events.size():
					impact.emit(sim.events[event_index])
					event_index+=1
				if sim.settled:phase="SETTLE"
				if not sim.result.is_empty():
					commit()
					break
		"RESULT":
			if pressed:primary()
		"REPLAY":
			if playing:
				play_time+=play_rate/60.0
				if play_time>=replay.t+.5:back()

func commit()->void:
	if locked:return
	locked=true
	result=sim.result
	result.mode=mode
	result.number=attempt_id
	if mode=="campaign":hints[goal_id()]=guide
	result.trick=trick
	result.skins=session.equipped.duplicate()
	result.decor=session.solved.duplicate() if mode!="series" else {}
	result.ending=""
	if result.invalid:
		phase="ERROR"
		return
	if result.facts.has("jam"):result.photo_time=result.facts.jam
	elif "F16" in result.photos:result.photo_time=result.facts.get("note3",result.time)
	elif "F19" in result.photos:result.photo_time=maxf(0,result.facts.get("save",result.time)-.16)
	elif "F11" in result.photos:result.photo_time=maxf(0,result.facts.dock-.22)
	elif "F05" in result.photos:result.photo_time=minf(result.time,result.facts.cup100+.42)
	elif "F06" in result.photos:result.photo_time=result.time
	elif "F08" in result.photos:result.photo_time=result.facts.crack
	elif result.reason=="outside" and "ground" in result.facts:result.photo_time=result.facts.ground
	result.impact_pose=poses_at(sim,result.photo_time)
	if mode=="series":
		series.accept(result,trace)
		if series.finished and series.day>=0:session.record_daily(series.day,series.best(0),series.key)
	else:
		session.apply(result,attempt_id,trace)
		if trick!="":return_order=session.recommended
		if result.has("route_done"):route_finished.emit(level.route)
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
	elif not trick.is_empty():
		if next_trick().is_empty():choose(return_order)
		else:start_trick()
	elif level.order<=50:prepare(next_order(),true)
	elif not last_story.is_empty():restore(last_story)
	else:
		prepare(session.recommended)
		push("MAP",0,1)

func next_order()->String:
	return "%02d"%(level.order+1) if level.order<50 else session.recommended

func push(screen:String,p:=0,category:=0)->void:
	stack.append([phase,page,tab,selection,receipt,after,hidden,clean_key])
	phase=screen
	page=p
	tab=category
	selection=0
	hidden=0
	after=false

func back()->void:
	if stack.is_empty():return
	var prev:Array=stack.pop_back()
	if phase=="SUMMARY" and result:result.ending=""
	if phase=="REPLAY":replay=null
	phase=prev[0]
	page=prev[1]
	tab=prev[2]
	selection=prev[3]
	receipt=prev[4]
	after=prev[5]
	hidden=prev[6]
	clean_key=prev[7]
	if phase=="RECEIPT":reconstruct(receipt)

func pause()->void:
	if phase in ["DRIVE","FLIGHT","SETTLE","READY","RESULT","REPLAY"]:push("PAUSED")

func bookmark()->Dictionary:
	return {"phase":phase,"stack":stack.duplicate(),"level":level,"result":result,"sim":sim,"page":page,"tab":tab,"mode":mode,"receipt":receipt,"key":clean_key,"tick":tick,"previous":previous,"trace":trace,"guide":guide,"after":after,"trick":trick,"return_order":return_order}

func restore(saved:Dictionary)->void:
	if saved.is_empty():
		mode="campaign"
		prepare(session.recommended)
		return
	for k in ["phase","stack","level","result","sim","page","tab","mode","receipt","tick","previous","trace","guide","after","trick","return_order"]:
		set(k,saved[k])
	clean_key=saved.key
	if phase=="RECEIPT":reconstruct(receipt)
	hidden=0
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

func photo_key()->String:
	if clean_key!="":return clean_key
	return receipt.photos[0] if receipt.photos else receipt.id

func open_receipt(r:Dictionary,key:="")->void:
	push("RECEIPT")
	receipt=r
	clean_key=key
	reconstruct(r)

func reconstruct(r:Dictionary)->void:
	replay=ShotSim.new(Book.LEVELS[r.id],r.n,true)
	var outcome:=replay.run()
	if outcome.hash!=r.hash:push_error("Replay diverged "+r.id)

func watch(r:Dictionary)->void:
	push("REPLAY")
	receipt=r
	reconstruct(r)
	play_time=-minf(.6,replay.start)
	play_rate=1.0
	playing=true
	replay_opened.emit()

func goal_bands(perfect:=false)->Array:
	if not trick.is_empty():return Hints.PHOTO_WINDOWS[trick]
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

func guide_ranges()->Array:
	if mode=="series" or phase not in ["READY","DRIVE"]:return []
	var learning:bool=trick.is_empty() and level.id=="01" and session.best.get("01",{}).get("stars",0)==0
	var edges_only:=trick.is_empty() and level.id=="02" and guide==0
	if guide==0 and not learning and not edges_only:return []
	var best:Array=goal_bands()[0].duplicate()
	if not previous.is_empty() and guide!=0:
		best=closest_band(previous[0][0]+19).duplicate()
	if edges_only:best.append(true)
	return [best]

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
