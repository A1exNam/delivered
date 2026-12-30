extends SceneTree

const Samples=preload("res://tests/brake_samples.gd")
var f:=GameFlow.new()
var checks:=0
var failures:=0
var cases:={}

func require(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

func shoot(tick:int)->Dictionary:
	f.drive()
	require(f.phase=="DRIVE","Start")
	if tick>=0:
		Samples.approach(f,tick)
		f.advance(true)
	for i in 500:
		if f.phase=="RESULT":break
		f.advance(false)
	require(f.phase=="RESULT" and (tick<0 or absi(f.result.n-tick)<=2),"Completion "+f.level.id+" "+str(tick))
	return f.result

func unlock_through(last:int)->void:
	for i in range(1,last+1):
		var id:="%02d"%i
		f.choose(id)
		require(f.level.id==id and f.session.recommended==id,"Current level "+id)
		var tick:=-1
		for band in Hints.WINDOWS[id][0]:
			for n in range(band[0],band[1]+1):
				if ShotSim.simulate(id,n).photos.is_empty():
					tick=n
					break
			if tick>=0:break
		# Every Last Cup delivery now either loses a cup or catches it.
		if tick<0 and id=="07":tick=Coast.ideal(id)
		var r:=shoot(tick)
		require(r.stars>0,"Delivery "+id)

func check_ratings()->void:
	for sample in [["01",0,1],["02",100,2],["01",120,3],["03",150,4],["06",150,5]]:
		var r:=ShotSim.simulate(sample[0],sample[1])
		for attempt in [1,2]:
			r.number=attempt
			require(English.comment(r)[1]==sample[2],"Stable review "+r.id)

func check_special_orders()->void:
	f=GameFlow.new()
	f.special_orders=true
	unlock_through(2)
	f.choose("03")
	require(f.goal_bands()[0]==[101,113] and f.goal_bands(true)==[[111,113]],"Show the cafe approach")
	var direct:=shoot(150)
	require(direct.reason=="no_bounce" and not f.goal_met() and not f.session.can_play("04"),"Must hit awning")
	require(f.sim.result.stars==2 and f.sim.result.score[0]==2 and direct.score[0]==0,"Separate physical grade")
	f.primary()
	var bounce:=shoot(112)
	require(bounce.stars==3 and f.session.can_play("04"),"Awning opens 04")
	f.primary()
	shoot(150)
	f.primary()
	require(f.level.id=="05" and f.goal_bands()==[[127,137]],"Three servings")
	var cake:=shoot(132)
	require(cake.stars==3 and f.sim.result.stars==1 and f.session.can_play("06"),"Serve three floors")
	f.primary()
	shoot(150)
	f.primary()
	require(f.level.id=="07" and f.goal_bands()==[[146,156]],"Late cup")
	var coffee:=shoot(152)
	require(coffee.stars==3 and coffee.score[0]==3 and f.session.can_play("08"),"Catch cup")
	f.choose("07")
	var missed_cup:=shoot(141)
	require(missed_cup.count==3 and not f.goal_met() and missed_cup.reason=="saucer","Three cups cannot clear Last Cup")
	for item in [["03",83,1],["05",170,1],["05",150,2]]:
		f.choose(item[0])
		var delivered:=shoot(item[1])
		require(delivered.stars==item[2] and f.goal_met(),"Alternative "+str(item))
		require(f.session.best[item[0]].stars==3,"Retain best")
	# Check every possible brake tick against the visible delivery and precision requirements.
	for id in GameFlow.ORDER_EVENTS:
		f.choose(id)
		f.guide=0
		var delivery:=f.goal_bands()
		var precision:=f.goal_bands(true)
		for tick in range(f.level.max_brake_tick+1):
			var raw:=ShotSim.simulate(id,tick)
			var original:int=raw.score[0]
			var outcome:=f.grade_order(raw)
			var accepted:=delivery.any(func(b):return tick>=b[0] and tick<=b[1])
			var perfect:=precision.any(func(b):return tick>=b[0] and tick<=b[1])
			var bands_match:bool=(outcome.stars>0)==accepted and (outcome.stars==3)==perfect
			var scores_match:bool=outcome.score[0]==outcome.stars and raw.score[0]==original
			require(bands_match and scores_match,"Order bands %s/%d"%[id,tick])
	f.challenge("03",false)
	require(not f.special_order() and shoot(150).stars==2,"Standard scoring in series")
	f.end_series()
	f=GameFlow.new()

func check_locks()->void:
	f=GameFlow.new()
	for key in Book.LEVELS.keys()+Book.SPECIAL.keys():
		require(f.session.can_play(key)==(key=="01"),"Initial access "+key)
	f.choose("50")
	f.choose("R01")
	f.challenge("F11",true)
	f.challenge("05",false,19)
	require(f.level.id=="01" and f.mode=="campaign","No jump via menus or codes")
	shoot(100)
	require(f.session.can_play("R01") and not f.session.can_play("02"),"Fish unlocks only neighbor")
	f.primary()
	shoot(120)
	require(f.session.can_play("02") and not f.session.can_play("F02") and not f.session.can_play("03"),"One stamp unlocks one level")
	f.choose("01")
	shoot(150)
	require(f.session.recommended=="02" and not f.session.can_play("03"),"Replay preserves progression")

func check_bounces(s:LevelSpec)->void:
	if s.relay.is_empty():return
	var stages:Array=s.relay.stages
	var ranges:=[]
	var props:=[]
	for i in stages.size()-1:
		var leg:Dictionary=stages[i]
		var next_arc:Dictionary=stages[i+1]
		var label:="%s/%s on %s"%[leg.kind,i,s.id]
		var outgoing:float=leg.incoming*leg.elasticity+leg.preload_speed
		var radius:float=leg.span*.5+RelayLayout.TRAVEL.get(leg.kind,0.0)
		for other in ranges:
			require(absf(leg.x-other.x)>=radius+other.y+12,"Overlapping supports "+label)
		ranges.append(Vector2(leg.x,radius))
		if leg.obstacle!="":
			var px:float=leg.prop_x+leg.lead
			var size:Vector2=RelayLayout.PROP_HALF[leg.obstacle]
			for other in props:
				require(absf(px-other.x)>=size.x+other.y+6,"Overlapping targets "+label)
			props.append(Vector2(px,size.x))
			for stand in stages:
				if stand.kind=="table":continue
				# The opening target breaks before the sling rises.
				if leg.kind=="turn" and stand.kind=="sling":continue
				require(absf(px-stand.x)+.01>=RelayLayout.prop_gap(leg,stand),"Blocked target "+label)
		var nose:float=s.relay.rack+BrakeRun.NOSE-BrakeRun.RACK_X+DeliveryRules.width(s.difficulty,DeliveryRules.MAX_RANK)*.5
		require(leg.x-radius>=nose+8,"Station behind the van "+label)
		require(leg.incoming>0 and outgoing>0 and is_equal_approx(outgoing,-next_arc.vy),"Broken arc "+label)
		require(absf(leg.grip)<=(1.42 if leg.kind=="sling" else 1.3),"Excess horizontal boost "+label)
		if leg.kind in RelayLayout.PASSIVE:
			require(leg.grip<=1 and outgoing<=leg.incoming and leg.preload_speed==0,"Passive boost "+label)
	# Leave room between the last platform and the window, including a moving bus.
	var last:Dictionary=stages[-2]
	var travel:float=0.0 if s.bus.is_empty() else absf(s.bus[0])
	var furthest:float=last.x+last.span*.5+RelayLayout.TRAVEL.get(last.kind,0.0)
	require(furthest<s.x-travel+BrakeRun.window_left(s)-BrakeRun.margin(s),"Platform covers facade "+s.id)

func check_routes()->void:
	var seen:={}
	var supports:={}
	var obstacles:={}
	for i in Coast.STOPS.size():
		var s:=Book.campaign(Coast.STOPS[i])
		if i>=10 or i in [5,8]:
			require(not s.relay.is_empty(),"Missing route on "+s.id)
		if s.relay.is_empty():continue
		var steps:=PackedStringArray()
		var interactions:=0
		for leg in s.relay.stages:
			if leg.kind=="table":continue
			supports[leg.kind]=true
			if leg.obstacle!="":obstacles[leg.obstacle]=true
			steps.append(leg.kind+":"+leg.obstacle)
			interactions+=1+int(leg.obstacle!="")
		var signature:=" ".join(steps)
		require(not seen.has(signature),"Repeated route "+signature)
		seen[signature]=true
		var chapter:=floori(i/10.0)
		require(steps.size()>=[1,2,3,3,4,4,4,5,5,6][chapter],"Few bounces on "+s.id)
		require(interactions>=[2,2,4,5,6,6,7,8,8,10][chapter],"Short route on "+s.id)
		if i==99:
			require(steps.size()==7 and interactions==12,"Finale chain")
	for kind in RelayLayout.GRIP:
		require(supports.has(kind),"Unused support "+kind)
	for kind in RelayLayout.RESISTANCE:
		require(obstacles.has(kind),"Unused obstacle "+kind)

func check_zones()->void:
	var last:={}
	var totals:={}
	var most:=0
	var longest:=0
	var width:=INF
	for id in Coast.STOPS:
		check_bounces(Book.campaign(id))
		var z:=BrakeZone.tour(Book.campaign(id))
		var wide:=BrakeZone.tour(Book.campaign(id),8)
		var streaks:={}
		require(z.right-z.left<width,"Width "+id)
		width=z.right-z.left
		require(z.initial>0 and z.initial<z.cruise and z.entry>15,"Readable run-up "+id)
		for t in range(z.middle+ceili(z.half_time)+1):
			require(is_equal_approx(z.center(t),wide.center(t)) and z.center(t+1)>z.center(t),"Unchanged approach "+id)
			if not z.stars(t):continue
			streaks[t]=last.get(t,0)+1
			totals[t]=totals.get(t,0)+1
			longest=maxi(longest,streaks[t])
			most=maxi(most,totals[t])
		last=streaks
	print("Tap timing: fixed consecutive=",longest," total=",most)
	require(longest<=3 and most<=19,"One rhythm should not clear the route")

func neighbors()->Array:
	return Book.LEVELS.keys().filter(func(id):return id.begins_with("R"))

func check_brake_inputs()->void:
	var tour:=GameFlow.new()
	tour.session.coast=true
	# A missed load must not ride an elevator through the right window.
	for key in ["34","R08"]:
		# Keep covering the original lift even after its map stop was remixed.
		var scene:LevelSpec=Book.LEVELS[key]
		var zone:=BrakeZone.tour(scene)
		for frame in range(zone.middle+ceili(zone.half_time)+1,260):
			var road:=BrakeRun.new(scene,zone)
			if road.advance_to(frame+.23):break
			road.brake(frame+.23)
			var miss:=LaunchPlan.throw_at(road).run()
			require(not miss.invalid and miss.stars==0 and not miss.facts.has("entry0"),"Lift rescued miss on %s at %d"%[key,frame])
	for id in Coast.STOPS+neighbors():
		for offset in [-.50001,-.5,-.35,-.15,0.0,.151,.351,.5,.50001]:
			tour.prepare(id)
			tour.drive()
			var z:=tour.road.zone
			var press:float=z.middle+2*z.half_time*offset
			for i in floori(press):tour.advance(false)
			var x:=tour.road.center(press)+BrakeRun.RACK_X+BrakeRun.road_offset(tour.level)
			tour.advance(true,press)
			require(tour.phase=="FLIGHT" and tour.road.pressed_at==press,"Immediate brake "+id)
			require(is_equal_approx(tour.sim.core.x,x),"Rack continuity "+id)
			for i in 460:
				if tour.phase=="RESULT":break
				tour.advance(i==12)
			var shot:=tour.result
			var grade:=DeliveryRules.grade(offset)
			var tag:="%s @%.5f"%[id,offset]
			require(tour.phase=="RESULT" and not shot.invalid and shot.stars==grade and shot.score[0]==grade,"Colour "+tag)
			require((tour.sim.result.stars>0)==(grade>0),"Physical arrival "+tag)
			require(is_equal_approx(tour.road.center(press),tour.road.center(press+12)),"Axle stays put "+tag)
			require(tour.road.perfect==(grade==3),"Green only "+tag)
		tour.prepare(id)
		tour.drive()
		for i in 500:
			if tour.phase=="RESULT":break
			tour.advance(false)
		require(tour.result.reason=="crash" and tour.road.crashed() and not tour.goal_met(),"Unbraked crash "+id)

func check_crashes()->void:
	for mode in ["campaign","tour","series"]:
		f=GameFlow.new()
		f.session.coast=mode=="tour"
		if mode=="series":f.challenge("01",false)
		f.prepare("01")
		f.drive()
		while f.road.center(f.tick+1)+BrakeRun.NOSE<f.road.wall_x(f.tick+1):f.advance(false)
		f.advance(true)
		for j in 470:
			if f.phase=="RESULT":break
			f.advance(false)
		var r:=f.result
		if mode=="tour":require(not f.road.crashed() and r.reason=="outside","Stopped outside strip")
		else:require(f.road.hit_at>r.brake_tick and r.reason=="crash","Crash after launch")
		require(not f.goal_met() and r.score[0]==0 and f.receipt_checks()==[false,false,false],"Crash overrides delivery "+mode)
		require(r.photos.is_empty() and r.reply=="" and f.session.replies.is_empty() and f.session.main_sum==0,"No rewards for crash")
		if mode=="series":require(f.series.shots[0].size()==1 and f.series.best(0).stars==0,"Crash costs exactly one turn")
		f.retry()
		require(shoot(150).stars==3 and not f.road.crashed(),"Clean restart")
	f=GameFlow.new()

func check_tour_goals()->void:
	f=GameFlow.new()
	f.session.coast=true
	for id in ["01","27","42"]:
		f.prepare(id)
		shoot(Coast.ideal(id))
	f.primary()
	require(not f.assisted(),"First melody has no timing cue")
	for n in [94,167]:
		var failed:=shoot(n)
		require(failed.reason=="outside" and not f.goal_met() and not f.session.can_play("05"),"Outside strip")
		f.primary()
		require(f.assisted()==(n==167),"Escalating timing assistance")
	require(shoot(81).stars==3,"Pad, awning, window")
	f.primary()
	require(not f.assisted(),"The next stop has no extra help")
	require(shoot(132).stars==3 and f.session.can_play("36"),"Only the strip unlocks next level")
	for id in ["35","05","07","20","24","49","50"]:
		f.prepare(id)
		f.drive()
		var z:=f.road.zone
		f.advance(true,z.middle+.92*z.half_time)
		var no_contacts:=f.grade_order({"score":[0,0,0,0],"stars":0,"facts":{},"photos":[]})
		require(no_contacts.stars==1 and no_contacts.score[0]==1,"No event veto "+id)

func check_tour_guidance()->void:
	var tour:=GameFlow.new()
	tour.session.coast=true
	for id in Coast.STOPS:
		tour.prepare(id)
		tour.drive()
		tour.guide=1
		var cues:=0
		for i in tour.road.zone.middle+1:
			if tour.brake_cue():cues+=1
			tour.advance(false)
		require(cues>0 and tour.road.pressed_at==-1 and tour.sim==null,"Hint never applies the brake "+id)
	tour.challenge("01",false)
	require(not tour.assisted() and not tour.brake_cue(),"Competitive rounds have no timing hints")

func check_coast()->void:
	require(not SessionState.should_persist(true, PackedStringArray()),"Editor playtest starts clean")
	require(SessionState.should_persist(true, PackedStringArray(["--keep-progress"])),"Editor can test a saved profile")
	require(SessionState.should_persist(false, PackedStringArray()),"Exports keep progress by default")
	require(not SessionState.should_persist(false, PackedStringArray(["--fresh"])),"Isolated export")
	require(not SessionState.should_persist(true, PackedStringArray(["--keep-progress","--fresh"])),"Fresh launch takes precedence")
	check_routes()
	check_zones()
	check_brake_inputs()
	check_crashes()
	check_tour_goals()
	check_tour_guidance()
	f=GameFlow.new()
	f.session.coast=true
	f.prepare("01")
	for slot in range(1,101):
		var id:=f.level.id
		var n:=f.road.zone.aim
		require(f.session.number(id)=="%02d"%slot and f.session.recommended==id,"Stop "+id)
		# Wait longer than the entire approach, then tap outside the Start button.
		for i in 600:f.advance(false)
		f.advance(true)
		require(f.phase=="READY" and f.attempt_id==slot-1 and f.tick==0 and f.road.frame==0 and f.road.pressed_at<0 and f.sim==null,"Parked before stop "+id)
		var r:=shoot(n)
		var expected:=mini(9,floori(slot/10.0))
		require(r.stars>0 and f.session.main_count==slot,"Clear stop "+id+" "+str(n))
		require(f.session.van_skin==0,"Unlock never changes crew on "+id)
		require(r.new_skin==(SessionState.SKINS[expected] if slot%10==0 and slot<100 else ""),"Reward once "+id)
		for i in 10:
			require(f.session.skin_available(i)==(i<=expected),"Unlock on reaching level "+str(1+10*i))
		f.session.choose_skin(expected+1)
		require(f.session.van_skin==0,"Locked selection ignored")
		if slot<100:f.primary()
	require(f.session.completed.size()==20 and f.session.skin_available(9) and not f.session.skin_available(10),"Tour rewards")
	var restored:=SessionState.new()
	restored.coast=true
	f.session.choose_skin(9)
	restored.import_data(f.session.export_data())
	require(restored.main_sum==f.session.main_sum and restored.main_count==100 and restored.van_skin==9,"Local progress")
	require(f.session.main_sum==300 and f.result.ending=="campaign","300 stars in the main game")
	for id in neighbors():
		f.prepare(id)
		shoot(f.road.zone.aim)
	require(f.session.reply_sum==30 and f.result.ending=="perfect" and f.session.coins()==1400,"All 330 stars, no side income")
	var old:Dictionary=JSON.parse_string(f.session.export_data())
	require(not old.has("stars") and not old.has("paint"),"Retire flight collectibles")
	require(not old.has("skin") and not old.has("driver") and old.crew==9,"One saved selection")
	old.erase("crew")
	old.merge({"stars":["01"],"paint":8,"pinned_paint":true,"skin":2,"driver":3,"pinned_skin":true})
	for paint_id in [8,0]:
		var migrated:=SessionState.new()
		migrated.coast=true
		old.paint=paint_id
		migrated.import_data(JSON.stringify(old))
		require(migrated.main_count==100 and migrated.skin_available(9) and migrated.van_skin==0,"Legacy progress unlocks only")
		old.erase("skin")
	for invalid in [9,1.5,-1,10,"3"]:
		var locked:=SessionState.new()
		locked.coast=true
		locked.import_data(JSON.stringify({"marks":{},"crew":invalid}))
		require(locked.van_skin==0,"Invalid or locked crew ignored")
	f=GameFlow.new()
	f.session.coast=true
	for id in Coast.STOPS.slice(0,20):
		f.prepare(id)
		require(shoot(f.road.zone.aim).stars==3,"Clear before manual selection "+id)
		if f.session.main_count==10:f.session.choose_skin(1)
	require(f.session.main_count==20 and f.session.skin_available(2) and f.session.van_skin==1,"Selected crew stays on new unlock")
	f.choose("03")
	shoot(f.road.zone.aim)
	require(f.result.new_skin=="" and f.session.main_count==20 and f.session.van_skin==1,"No duplicate on replay")
	f=GameFlow.new()

func _init()->void:
	preload("res://tests/economy.gd").run(require)
	check_coast()
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://reports/regression_cases.json"))
	for z in data.cases:
		if z.middle and z.reason.begins_with("F") or z.middle and z.reason.begins_with("R"):
			cases[z.reason]=z
	require(cases.size()==30,"Missing events")
	check_locks()
	check_ratings()
	check_special_orders()
	f=GameFlow.new()
	unlock_through(50)
	require(f.session.skin_available(4) and not f.session.skin_available(5),"Classic stops cannot unlock level 51")
	f=GameFlow.new()
	for id in Book.LEVELS:
		var pair:Array=Hints.WINDOWS[id][1][0]
		f.choose(id)
		var r:=shoot((pair[0]+pair[1])>>1)
		require(r.stars==3,id+" perfect")
		var before:=f.attempt_id
		f.commit()
		require(ShotSim.simulate(id,r.n).hash==r.hash and before==f.attempt_id,id+" deterministic shot")
		require(f.phase=="RESULT",id+" return")
	require(f.session.main_count==50 and f.session.main_sum==150 and f.session.reply_sum==30,"Stamps")
	require(f.session.completed.size()==10 and f.session.replies.size()==10 and f.session.solved.size()==10,"Routes")
	for k in cases:
		var z:Dictionary=cases[k]
		f.choose(z.level)
		var r:=shoot(z.tick)
		require(r.hash==z.hash,k+" original")
		f.choose(z.level)
		require(shoot(z.tick).hash==z.hash,k+" duplicate")
	require(f.session.main_sum==150 and f.session.reply_sum==30 and f.session.skin_available(4) and f.session.endings.size()==2,"Finals")
	var active:=f.session
	f=GameFlow.new()
	for key in cases:
		if not key.begins_with("R"):continue
		f.prepare(cases[key].level)
		shoot(cases[key].tick)
		f.choose(key)
		var window:Array=Hints.WINDOWS[key][1][0]
		shoot((window[0]+window[1])>>1)
	require(f.session.replies.size()==10 and f.session.solved.size()==10,"Complaints first")
	for day in 30:require(Challenges.daily(day) in Book.LEVELS,"Daily is a delivery")
	f=GameFlow.new()
	f.challenge("01",true)
	for p in 2:
		for n in [150,-1,198]:
			f.prepare("01")
			shoot(n)
		f.primary()
		if p==0:require(f.phase=="PASS" and f.series.previous.is_empty(),"Handoff")
	require(f.phase=="SCORE" and f.series.winner()==-1 and f.session.best.is_empty(),"Draw")
	f.challenge("01",true,-1,true)
	require(f.series.player==1,"Rematch")
	f.end_series()
	require(f.phase=="READY","Return")
	f.challenge("01",false,20)
	for n in [150,98,1]:
		f.prepare("01")
		shoot(n)
	require(f.series.best(0).n==150 and f.session.day_records.has(20) and f.session.best.is_empty(),"Daily scoring")
	print("Campaign checks=",checks," errors=",failures," stamps=",active.main_sum+active.reply_sum," crews=",SessionState.SKINS.size())
	quit(int(failures>0 or checks<300))
