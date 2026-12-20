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

func shoot(tick:int)->Dictionary:
	if f.phase=="READY":f.advance(true)
	if f.phase!="DRIVE":
		require(false,"Start")
		return {}
	for i in tick if tick>=0 else 199:f.advance(false)
	if tick>=0:f.advance(true)
	for i in 362:
		if f.phase=="RESULT":break
		f.advance(false)
	require(f.phase=="RESULT" and f.result.n==tick,"Completion "+f.level.id)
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
		var r:=shoot(tick)
		require(r.stars>0 and f.session.specials.is_empty(),"Ordinary delivery "+id)

func check_locks()->void:
	f=GameFlow.new()
	for key in Book.CODES:
		require(f.session.can_play(key)==(key in ["01","F01"]),"Initial access "+key)
	f.choose("50")
	f.choose("R01")
	f.start_trick("F11")
	f.challenge("F11",true)
	f.challenge("05",false,19)
	require(f.level.id=="01" and f.mode=="campaign" and f.trick=="","No jump via menus or codes")
	shoot(100)
	require(f.session.can_play("R01") and not f.session.can_play("02"),"Fish unlocks only neighbor")
	f.primary()
	shoot(120)
	require(f.session.can_play("02") and f.session.can_play("F02") and not f.session.can_play("03"),"One stamp unlocks one level")
	f.choose("01")
	shoot(150)
	require(f.session.recommended=="02" and not f.session.can_play("03"),"Replay preserves progression")

func check_tricks()->void:
	f=GameFlow.new()
	shoot(150)
	require(f.next_trick()=="F01" and f.session.route_progress(0)==1,"Fish offered after first delivery")
	f.start_trick()
	require(f.trick=="F01" and f.return_order=="02" and f.guide_ranges().is_empty(),"Choose new target")
	for i in 2:
		var cake:=shoot(150)
		require(cake.stars==3 and not f.goal_met(),"Delivery alone does not earn a trick")
		f.primary()
		require(f.phase=="DRIVE" and f.trick=="F01","Instant trick retry")
	require(f.session.misses.F01==2 and f.session.misses["01"]==0,"Separate counters")
	f.guide=1
	require(f.guide_ranges()==[[88,113]],"Trick hint uses fish window")
	shoot(100)
	require(f.next_trick()=="F02","Skip locked bonus photos")
	f=GameFlow.new()
	unlock_through(50)
	f.choose("01")
	f.start_trick()
	for key in GameFlow.TRICK_ORDER:
		var z:Dictionary=cases[key]
		require(f.trick==key and f.level.id==z.level and f.return_order=="01","Trick order "+key)
		require(f.closest_band(Ballistics.wheel(z.tick)).size()==2,"Known timing "+key)
		var r:=shoot(z.tick)
		require(r.hash==z.hash and f.goal_met() and f.session.specials.has(key),"Actual photo "+key)
		if key=="F01":
			require(r.stars==0 and f.session.best["01"].stars>0 and f.session.main_count==50,"Fish counts only as a photo")
			f.watch(r)
			f.back()
			require(f.trick==key and f.session.specials.size()==1,"Replay does not earn another photo")
		if r.ending!="":
			f.primary()
			require(f.phase=="SUMMARY","Show earned ending")
			f.back()
		f.primary()
	require(f.phase=="READY" and f.trick=="" and f.level.id=="01","Return after album")
	require(f.session.specials.size()==20 and f.session.unlocked.has(13),"All photo rewards")
	f.choose("01")
	require(f.guide==0 and f.next_trick().is_empty(),"No hint leak or repeated photos")
	f=GameFlow.new()
	unlock_through(3)
	f.choose("03")
	require(f.next_trick()=="F03","Prefer trick on current street")
	f.start_trick()
	require(f.closest_band(Ballistics.wheel(85))==[80,86],"Closer of two photo windows")
	f.challenge("F01",false)
	require(f.trick=="" and f.guide_ranges().is_empty() and f.next_trick()=="","No tricks during series")
	f.end_series()
	require(f.trick=="F03" and f.return_order=="04","Restore trick after series")

func _init()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://reports/regression_cases.json"))
	for z in data.cases:
		if z.middle and z.reason.begins_with("F") or z.middle and z.reason.begins_with("R"):
			cases[z.reason]=z
	require(cases.size()==30,"Missing events")
	check_locks()
	check_tricks()
	f=GameFlow.new()
	for id in Book.LEVELS:
		var pair:Array=Hints.WINDOWS[id][1][0]
		f.choose(id)
		var r:=shoot((pair[0]+pair[1])>>1)
		require(r.stars==3,id+" perfect")
		var before:=f.attempt_id
		f.commit()
		f.watch(r)
		require(f.replay.result.hash==r.hash and before==f.attempt_id,id+" replay")
		f.back()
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
	require(f.session.main_sum==150 and f.session.reply_sum==30 and f.session.unlocked.size()==14 and f.session.specials.size()==20 and f.session.endings.size()==3,"Finals")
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
	for id in Book.CODES:
		require(Challenges.decode(Book.CODES[id].to_lower().insert(2," -"))==id,"Code "+id)
	for bad in ["","AAAA","0XYZ","2M5X3","2M5Z","1234"]:require(Challenges.decode(bad)=="","Invalid code")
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
	f.challenge("F01",false,20)
	for n in [150,98,1]:
		f.prepare("01")
		shoot(n)
	require(f.series.best(0).n==98 and f.session.day_records.has(20) and not f.session.specials,"Photo scoring")
	print("Campaign checks=",checks," errors=",failures," stamps=",active.main_sum+active.reply_sum," photos=",active.specials.size()," rewards=",active.unlocked.size())
	quit(int(failures>0 or checks<300))
