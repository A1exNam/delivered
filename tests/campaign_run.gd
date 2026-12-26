extends SceneTree

var f:=GameFlow.new()
var checks:=0
var failures:=0
var cases:={}

func require(ok:bool,what:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(what)

# The reference tick is a release, not a brake press. Exercise the same
# two input edges as the player, with a fully compressed spring.
func shoot(tick:int,held:=BrakeRun.PEAK)->Dictionary:
	f.drive()
	require(f.phase=="DRIVE","Start")
	if tick>=0:
		var press:=maxi(0,tick-held)
		for i in tick:f.advance(i==press)
		f.advance(false,true)
	for i in 500:
		if f.phase=="RESULT":break
		f.advance(false)
	require(f.phase=="RESULT" and f.result.release_tick==tick,"Completion "+f.level.id+" "+str(tick))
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

# Sweep real input frames rather than assuming a reference tick always takes
# 1/60 s. Additional routes (for example a direct duck shot) still count.
func check_zones()->void:
	var last:={}
	var total:={}
	var longest:=0
	var most:=0
	var width:=INF
	var duration:=INF
	var previous_id:=""
	var neighbors:Array=Book.LEVELS.keys().filter(func(id):return id.begins_with("R"))
	neighbors.sort()
	for id in Coast.STOPS+neighbors:
		var z:=BrakeZone.tour(Book.LEVELS[id])
		var streaks:={}
		var marked:=0
		var aim:=TourGoals.grade(Book.LEVELS[id],ShotSim.simulate(id,z.aim))
		require(aim.stars==3,"Center reaches 5/5 "+id)
		require(z.right-z.left<width and z.half_time<duration,"Tighter than "+previous_id+" on "+id)
		previous_id=id
		duration=z.half_time
		width=z.right-z.left
		require(z.initial>0 and z.initial<z.cruise and z.entry>40,"Readable run-up "+id)
		require(is_equal_approx(z.center(z.middle)+BrakeZone.AXLE,z.focus),"Wheel alignment "+id)
		require(is_equal_approx(z.center(z.entry-.00001)+BrakeZone.AXLE,z.left),"Continuous approach "+id)
		var prev_x:=z.origin-1
		var prev_n:=-1.0
		var bands:Array=TourWindows.BANDS[id] if id in Coast.STOPS else Hints.WINDOWS[id]
		for t in 265:
			var x:=z.center(t)
			var n:=z.course(t)
			require(x>prev_x and n>prev_n and z.speed(t)>0,"Forward motion "+id)
			prev_x=x
			prev_n=n
			var tick:=roundi(n)
			var hit:bool=bands[0].any(func(b):return tick>=b[0] and tick<=b[1])
			if z.strength(t)>0:
				marked+=1
				require(hit,"Strip outside delivery interval "+id+" / "+str(t))
			if z.bullseye(t):
				require(bands[1].any(func(b):return tick>=b[0] and tick<=b[1]),"Center precision "+id)
			if not hit or not id in Coast.STOPS:continue
			streaks[t]=last.get(t,0)+1
			total[t]=total.get(t,0)+1
			longest=maxi(longest,streaks[t])
			most=maxi(most,total[t])
		require(marked>=7 and absf(marked-2*z.half_time)<=1,"Visible time "+id)
		last=streaks
	print("Tap timing: fixed consecutive=",longest," total=",most)
	require(longest<=3 and most<=19,"One rhythm should not clear the route")

# At full charge the reference bands still apply. Count only those with
# sufficient braking distance, keyed by when the player starts braking.
func check_tempo()->void:
	var last:={}
	var total:={}
	var longest:=0
	var most:=0
	var widths:=[]
	for id in Coast.STOPS:
		var streaks:={}
		var road:=BrakeRun.new(Book.LEVELS[id])
		for band in TourWindows.BANDS[id][0]:
			for n in range(maxi(BrakeRun.PEAK,band[0]),band[1]+1):
				var press:=n-BrakeRun.PEAK
				road.pressed_at=press
				var stop:=press+BrakeRun.STOP
				if road.center(stop)+BrakeRun.NOSE>=road.wall_x(stop):continue
				streaks[press]=last.get(press,0)+1
				total[press]=total.get(press,0)+1
				longest=maxi(longest,streaks[press])
				most=maxi(most,total[press])
		require(streaks.has(Coast.ideal(id)-BrakeRun.PEAK),"Reachable approach "+id)
		widths.append(streaks.size())
		if widths.size() in [4,5,6,7]:
			require(streaks.size()>=11 and streaks.size()<=26,"First contracts have readable timing "+id)
			require(absi(Coast.ideal(id)-Coast.ideal(Coast.STOPS[widths.size()-2]))>=6,"Re-aim for the next stop "+id)
		last=streaks
	print("Coast fixed delay: consecutive=",longest," total=",most)
	require(longest<=3 and most<=19,"One fixed delay bypasses too many orders")
	var first:=widths.slice(3,10)
	var last_ten:=widths.slice(40)
	first.sort()
	last_ten.sort()
	require(first[3]>=20 and last_ten[5]<=16,"Narrower median release window at the end")

func check_brake_inputs()->void:
	var tour:=GameFlow.new()
	tour.session.coast=true
	for id in Book.LEVELS:
		var tick:=Coast.ideal(id)
		for delta in [-11,0,9]:
			tour.prepare(id,true)
			var press:=tick-BrakeRun.PEAK
			for i in tick+delta:tour.advance(i==press)
			require(tour.phase=="DRIVE" and tour.sim==null,"No auto launch "+id)
			var x:=tour.road.rack_x(tour.tick)
			tour.advance(false,true)
			require(tour.sim.n==tick+delta and tour.sim.start==(tick+delta)/60.0,"Unmodified release tick "+id)
			require(tour.sim.core.x==x and tour.trace[0][0]==x,"Rack continuity "+id)
			var initial:=tour.road.impulse(tick+delta)
			require(tour.sim.core.vx==initial[0] and tour.sim.core.vy==initial[1],"Unmodified launch impulse "+id)
			for i in 460:
				if tour.phase=="RESULT":break
				tour.advance(false)
			require(tour.phase=="RESULT" and not tour.result.invalid,"Stable delivery "+id)
			if delta==0:require(tour.goal_met(),"Reachable at peak "+id)
		tour.prepare(id,true)
		for i in 280:
			if tour.phase=="RESULT":break
			tour.advance(false)
		require(tour.result.reason=="crash" and tour.road.crashed() and not tour.goal_met(),"Unbraked crash "+id)

func check_crashes()->void:
	for mode in ["campaign","tour","series"]:
		f=GameFlow.new()
		f.session.coast=mode=="tour"
		if mode=="series":f.challenge("01",false)
		# After a short late brake, the cake will actually land in the room.
		var r:=shoot(200,12)
		require(f.sim.result.stars>0 and f.road.hit_at>r.release_tick,"Crash after launch")
		require(r.reason=="crash" and not f.goal_met() and r.score[0]==0 and f.receipt_checks()==[false,false,false],"Crash overrides delivery "+mode)
		require(r.photos.is_empty() and r.reply=="" and f.session.replies.is_empty() and f.session.main_sum==0 and not f.session.can_play("02"),"No rewards for crash")
		if mode=="series":require(f.series.shots[0].size()==1 and f.series.best(0).stars==0,"Crash costs exactly one turn")
		f.retry()
		for i in 280:
			if f.phase=="RESULT":break
			f.advance(i==203)
		require(f.road.pressed_at==203 and f.result.reason=="crash" and f.result.release_tick<0,"Collision while holding")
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
		require(failed.reason=="melody" and not f.goal_met() and not f.session.can_play("05"),"Bypassing a note must not unlock #05")
		require(f.sim.result.stars==3 and failed.stars==0 and failed.score[0]==0,"Keep physical score separate")
		f.primary()
		require(f.assisted()==(n==167),"Escalating timing assistance")
	require(shoot(81).stars==3,"Pad, awning, window")
	f.primary()
	require(not f.assisted(),"The next stop has no extra help")
	require(shoot(150).reason=="tiers" and not f.session.can_play("36"),"Partial cake blocks #06")
	f.primary()
	require(shoot(132).stars==3 and f.session.can_play("36"),"All three floors open #06")
	for sample in [["36",120,"off_target"],["07",163,"saucer"],["20",155,"lift"],["24",195,"hatch"],["49",170,"late_cup"],["50",160,"finale"]]:
		f.prepare(sample[0])
		var failed:=shoot(sample[1])
		require(f.sim.result.stars>0 and failed.reason==sample[2] and not f.goal_met(),"Wrong delivery "+sample[0])
		f.retry()
		require(shoot(Coast.ideal(sample[0])).stars>0,"Complete contract "+sample[0])

func check_tour_guidance()->void:
	var tour:=GameFlow.new()
	tour.session.coast=true
	for id in Coast.STOPS:
		tour.prepare(id,true)
		tour.guide=1
		var cues:=0
		for i in Coast.ideal(id):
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
	check_zones()
	check_tempo()
	check_brake_inputs()
	check_crashes()
	check_tour_goals()
	check_tour_guidance()
	f=GameFlow.new()
	f.session.coast=true
	f.prepare("01")
	for slot in range(1,51):
		var id:=f.level.id
		var n:=Coast.ideal(id)
		require(f.session.number(id)=="%02d"%slot and f.session.recommended==id,"Stop "+id)
		var r:=shoot(n)
		var expected:=int(slot>=5)+int(slot>=15)+int(slot>=30)
		require(r.stars>0 and f.session.main_count==slot,"Clear stop "+id+" "+str(n))
		require(f.session.van_skin==expected,"Earned van on "+id)
		require(r.new_skin==(SessionState.SKINS[expected] if slot in [5,15,30] else ""),"Reward once "+id)
		f.session.choose_skin(expected+1)
		require(not f.session.pinned_skin,"Locked selection ignored")
		if slot<50:f.primary()
	require(f.session.completed.size()==10 and f.session.main_count>=SessionState.DRIVER_LEVELS[-1] and f.session.van_skin==3,"Tour rewards")
	var restored:=SessionState.new()
	restored.coast=true
	f.session.choose_driver(4)
	f.session.choose_skin(2)
	restored.import_data(f.session.export_data())
	require(restored.main_sum==f.session.main_sum and restored.main_count==50 and restored.driver==4 and restored.van_skin==2 and restored.pinned_skin,"Local progress")
	var old:Dictionary=JSON.parse_string(f.session.export_data())
	require(not old.has("stars") and not old.has("paint"),"Retire flight collectibles")
	old.erase("skin")
	old.erase("pinned_skin")
	old.merge({"stars":["01"],"paint":8,"pinned_paint":true})
	for paint_id in [8,0]:
		var migrated:=SessionState.new()
		migrated.coast=true
		old.paint=paint_id
		migrated.import_data(JSON.stringify(old))
		require(migrated.main_count==50 and migrated.driver==4 and migrated.van_skin==(3 if paint_id else 0),"Migrate old van")
	f=GameFlow.new()
	f.session.coast=true
	f.session.choose_skin(0)
	for id in ["01","27","42","35","05","05"]:
		f.prepare(id)
		shoot(Coast.ideal(id))
	require(f.session.main_count==5 and f.result.new_skin=="" and f.session.skin_available(1) and f.session.van_skin==0,"No duplicate or forced switch")
	f=GameFlow.new()

func _init()->void:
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
	require(f.session.main_count>=SessionState.DRIVER_LEVELS[-1],"All rewards through deliveries alone")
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
	require(f.session.main_sum==150 and f.session.reply_sum==30 and f.session.main_count>=SessionState.DRIVER_LEVELS[-1] and f.session.endings.size()==2,"Finals")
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
	print("Campaign checks=",checks," errors=",failures," stamps=",active.main_sum+active.reply_sum," drivers=",SessionState.DRIVER_LEVELS.filter(func(n):return active.main_count>=n).size())
	quit(int(failures>0 or checks<300))
