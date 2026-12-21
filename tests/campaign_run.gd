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
		require(r.stars>0,"Ordinary delivery "+id)

func check_ratings()->void:
	for sample in [["01",0,1],["02",100,2],["01",120,3],["03",150,4],["06",150,5]]:
		var r:=ShotSim.simulate(sample[0],sample[1])
		for attempt in [1,2]:
			r.number=attempt
			require(English.comment(r)[1]==sample[2],"Stable review "+r.id)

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

func _init()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://reports/regression_cases.json"))
	for z in data.cases:
		if z.middle and z.reason.begins_with("F") or z.middle and z.reason.begins_with("R"):
			cases[z.reason]=z
	require(cases.size()==30,"Missing events")
	check_locks()
	check_ratings()
	f=GameFlow.new()
	unlock_through(50)
	require(f.session.unlocked.size()==14,"All rewards through deliveries alone")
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
	require(f.session.main_sum==150 and f.session.reply_sum==30 and f.session.unlocked.size()==14 and f.session.endings.size()==2,"Finals")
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
	print("Campaign checks=",checks," errors=",failures," stamps=",active.main_sum+active.reply_sum," rewards=",active.unlocked.size())
	quit(int(failures>0 or checks<300))
