extends SceneTree

const Samples=preload("res://tests/brake_samples.gd")
var errors:=0
var checks:=0
var app
var g:GameFlow
var router:InputRouter
func expect(condition:bool,why:String)->void:
	checks+=1
	if not condition:
		push_error(why)
		errors+=1

func event(e:InputEvent)->void:
	root.push_input(e,true)

func mouse(x:float,y:float,down:bool)->void:
	var e:=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=down
	event(e)

func touch(x:float,y:float,finger:int,down:bool)->void:
	var e:=InputEventScreenTouch.new()
	e.index=finger
	e.position=Vector2(x,y)
	e.pressed=down
	event(e)

func key(code:Key,pressed:bool,echo:=false)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=pressed
	e.echo=echo
	event(e)

func frame(count:=1)->void:
	for i in count:
		app._physics_process(1.0/60)
	app.refresh()

func tap(x:float,y:float)->void:
	touch(x,y,0,true)
	touch(x,y,0,false)
	frame()

func check_clear_sky()->void:
	var view:WorldView=app.world
	for i in view.next:
		var sprite:=view.sprites[i]
		if sprite.texture.resource_path.ends_with("/coast/star.png"):expect(false,"Flying collectible")
		if sprite.texture==ArtLayer.texture_for("ui/heart_plate"):
			var bounds:=sprite.transform*sprite.get_rect()
			expect(bounds.size.x>16,"No dotted preview during approach")
	for i in app.hud.next:
		if app.hud.sprites[i].texture==ArtLayer.texture_for("ui/star"):expect(false,"Collectibles counter")

func check_pause(actions:Array)->void:
	expect(g.phase=="PAUSED" and router.items.map(func(item):return item[0])==actions,"Visible pause actions in order")
	var previous_bottom:=140.0
	for item in router.items:
		var bounds:Rect2=item[1]
		expect(bounds.get_center().x==640 and bounds.position.y>=previous_bottom+10 and bounds.end.y<=700,"Pause column "+item[0])
		previous_bottom=bounds.end.y

func launch(n:int)->void:
	Samples.approach(g,n)
	g.advance(true)

func mouse_brake(n:int)->void:
	g.drive()
	var press:=Samples.press_for(g.road.zone,n)
	frame(press)
	mouse(540,370,true)
	frame()
	expect(g.phase=="FLIGHT" and g.road.pressed_at==press and absi(g.sim.n-n)<=1,"Mouse down "+str(n))
	mouse(540,370,false)
	frame(g.freeze_ticks+1)
	expect(g.sim.step_count>0,"Release preserves flight")

func check_result_skip()->void:
	for t in [.10,.49,.77,1.44,2.12,2.55,2.98,3.38,3.58,3.80,4.04]:
		g.prepare("01",true)
		app.refresh()
		launch(100)
		frame(270)
		app._process(t)
		var attempt:=g.attempt_id
		expect(g.phase=="RESULT" and app.hud.revealing_result() and not g.goal_met(),"Miss at "+str(t))
		var before:int=app.audio.next
		tap(201,632)
		expect(g.phase=="RESULT" and g.attempt_id==attempt and not app.hud.revealing_result(),"Reveal only at "+str(t))
		expect(app.audio.receipt.is_empty() and app.audio.voices[before].stream==AudioDirector.Clips.SOUNDS.receipt_click,"Skip clears the remaining sounds")
		var after:int=app.audio.next
		expect(app.hud.labels[1].visible_characters==-1 and app.hud.labels[10].text=="1/5","Complete hint and miss score")
		app._process(.05)
		expect(after==app.audio.next,"No delayed cue after skip")
		expect(router.hit(Vector2(201,632))=="primary","Skipped result stays open")
		tap(201,632)
		expect(g.phase=="DRIVE" and g.attempt_id==attempt+1,"One retry per new press")
	# A fresh result also becomes actionable without any skip.
	launch(150)
	frame(270)
	app._process(DeliveryHUD.RESULT_TIME+.01)
	tap(201,632)
	expect(g.phase=="DRIVE" and g.level.id=="27","Single press on a settled Next")

func receipt_shot(id:String,tick:int)->void:
	g.prepare(id,true)
	app.refresh()
	launch(tick)
	frame(390)
	expect(g.phase=="RESULT" and not app.audio.receipt.is_empty(),"Result audio scheduled")
	var last_voice:int=2+posmod(app.audio.next-3,8)
	var celebrated:bool=app.audio.voices[last_voice].stream==AudioDirector.Clips.SOUNDS.receipt_confetti
	expect(celebrated==g.goal_met(),"Celebrate on the winning frame only")

func sound_frame(at:float,clip:="")->void:
	var director:AudioDirector=app.audio
	var voice:=director.next
	app.age=at
	app.refresh()
	if clip=="":
		expect(voice==director.next,"Unexpected audio at "+str(at))
	else:
		expect(director.next==2+(voice-1)%8 and director.voices[voice].stream==AudioDirector.Clips.SOUNDS["receipt_"+clip],"Expected "+clip+" at "+str(at))

func check_receipt_audio()->void:
	g.session=SessionState.new()
	g.session.coast=true
	app.audio.settings=g.session.settings
	receipt_shot("01",150)
	sound_frame(.59)
	sound_frame(.61,"paper")
	sound_frame(.81,"stamp")
	sound_frame(1.12,"pop")
	for j in 3:sound_frame(2.01+.45*j,"pop")
	sound_frame(3.26,"paper")
	for j in 4:sound_frame(3.51+.15*j,"bead")
	sound_frame(4.11,"spring")
	sound_frame(4.21,"spark")
	sound_frame(4.62,"click")
	app.dirty=true
	sound_frame(4.62)
	sound_frame(5.0)
	expect(app.audio.receipt.is_empty(),"All cues consumed once")

	# A miss earns no stamps even for multi-stage deliveries.
	for sample in [["35",104,["click","click","click"]],["05",150,["click","click","click"]]]:
		receipt_shot(sample[0],sample[1])
		sound_frame(.39)
		expect(app.hud.written==0,"Unobstructed miss before the receipt")
		sound_frame(.41,"paper")
		expect(app.hud.written==1,"Miss appears with the paper cue")
		sound_frame(.86,"keys")
		for j in 3:sound_frame(1.81+.45*j,sample[2][j])

	# On stop 13 the tray settles well before the loose cup.
	g.prepare("08",true)
	app.refresh()
	frame(82)
	g.advance(true)
	frame(132)
	expect(g.phase=="SETTLE" and g.sim.core.resting and not g.sim.bodies[-1].resting and g.result.is_empty(),"Wait for the loose cup")
	frame(120)
	expect(g.phase=="RESULT" and g.sim.bodies[-1].resting,"Cup landed before the verdict")
	sound_frame(.19)
	expect(app.hud.written==0,"Clear view of the cup landing")
	sound_frame(.21,"paper")
	expect(app.hud.written==1,"No second long pause after the cup lands")

	g.prepare("01",true)
	app.refresh()
	frame(280)
	expect(g.result.reason=="crash","Unbraked van crashes")
	sound_frame(.59)
	sound_frame(.61,"paper")

	receipt_shot("01",100)
	sound_frame(1.52) # A dropped frame must not replay old typing.
	app.set_volume(0,true)
	sound_frame(1.81)
	app.set_volume(100,true)
	sound_frame(1.82)
	sound_frame(2.26,"click")
	app.lose_focus()
	var age:float=app.age
	app._process(2)
	expect(age==app.age and app.audio.muted,"Focus loss freezes the receipt")
	app.gain_focus()
	sound_frame(2.71,"click")
	sound_frame(3.31,"spring")
	sound_frame(3.46)
	sound_frame(3.56)
	g.pause()
	app.refresh()
	g.back()
	app.refresh()
	sound_frame(5.0)

func _init()->void:
	call_deferred("test")

func test()->void:
	app=load("res://main/Main.tscn").instantiate()
	root.add_child(app)
	g=app.game
	router=app.input
	router.sample_tick=10.2
	router.sample_usec=1000000
	expect(is_equal_approx(router.brake_time(1010000,2.0),10.68),"Sub-frame brake timestamp")
	router.reset()
	expect(g.on_tour(),"F5 starts the coast tour")
	frame(GameFlow.INTRO_TICKS+260)
	expect(g.result.reason=="crash" and app.audio.since.has_all(["metal","wood","hiss"]),"Idle collision has impact audio")
	expect(not app.world.celebrating and not app.audio.since.has("receipt_confetti"),"No celebration for a crash")
	g.session=SessionState.new()
	g.session.coast=true
	app.audio.settings=g.session.settings
	for id in Coast.STOPS:
		g.prepare(id,true)
		for n in g.road.zone.middle:
			g.advance(false)
			if g.tick!=n+1 or g.road.pressed_at!=-1:
				expect(false,"Free drive at tick %d on %s"%[n,id])
				break
	g.prepare("01")
	app.refresh()
	check_clear_sky()
	tap(1215,57)
	check_pause(["resume","restart","settings","routes","garage"])
	key(KEY_TAB,true)
	key(KEY_DOWN,true)
	expect(router.focus_id()=="restart","Down moves to the next pause action")
	key(KEY_UP,true)
	expect(router.focus_id()=="resume","Up returns to Resume")
	tap(640,200)
	frame(GameFlow.INTRO_TICKS+g.road.zone.middle)
	expect(g.phase=="DRIVE" and g.tick==g.road.zone.middle,"Automatic approach")
	check_clear_sky()
	touch(320,305,0,true)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150 and g.road.perfect,"Touch down launches at the bright spot")
	expect(g.freeze_ticks==3 and g.sim.step_count==0,"Short center accent")
	expect(app.audio.since.has_all(["receipt_stamp","receipt_click","tire_stop"]) and not app.audio.since.has("release"),"Brake transient comes first")
	var at:=g.road.frame
	frame(2)
	expect(g.road.frame==at and g.sim.step_count==0 and g.freeze_ticks==1,"Road waits with the cake")
	g.pause()
	frame(5)
	expect(g.freeze_ticks==1 and g.road.frame==at,"Pause preserves the last frozen tick")
	g.back()
	app.refresh()
	frame()
	expect(g.freeze_ticks==0 and app.audio.since.has_all(["release","metal","whoosh"]),"Rack kicks at 50 ms")
	var index:int=app.audio.next
	frame(2)
	expect(g.sim.step_count==4 and g.road.frame==at+2 and app.audio.next==index,"One release, normal flight speed")
	touch(320,305,0,false)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150 and g.sim.step_count>0,"No second launch on release")
	frame(175)
	expect(g.phase=="RESULT" and g.session.van_skin==0 and g.session.main_count==1,"First delivery counts toward the new van")
	expect(router.hit(Vector2(201,632))=="" and router.items.size()==1,"No invisible Next")
	var award:=g.session.export_data()
	touch(201,632,0,true)
	frame()
	expect(g.phase=="RESULT" and router.hit(Vector2(201,632))=="primary","First press reveals Next")
	touch(201,632,1,true)
	touch(201,632,1,false)
	touch(201,632,0,false)
	frame()
	expect(g.phase=="RESULT" and g.session.export_data()==award,"Release and second finger cannot advance or duplicate rewards")
	tap(201,632)
	expect(g.phase=="DRIVE" and g.level.id=="27","Next stop is the pool")
	mouse_brake(96)
	frame(215)
	expect(g.phase=="RESULT" and g.goal_met() and g.session.main_count==2,"Second stop bounce")
	tap(420,290)
	expect(g.phase=="RESULT" and not app.hud.revealing_result(),"Tap the field to reveal a win")
	tap(420,290)
	expect(g.phase=="DRIVE" and g.level.id=="42","Second field tap advances")
	mouse_brake(94)
	expect(not g.road.perfect and g.sim.step_count==2 and not app.audio.since.has("receipt_stamp"),"Miss leaves without center accent")
	frame(18)
	tap(542,349)
	frame(235)
	var original:=LaunchPlan.throw_at(g.road).run()
	expect(g.phase=="RESULT" and not g.goal_met() and g.result.hash==original.hash,"Airborne taps have no effect")
	key(KEY_SPACE,true)
	frame()
	key(KEY_SPACE,true,true)
	frame(4)
	expect(g.phase=="RESULT" and not app.hud.revealing_result(),"Space reveals a miss, repeat cannot retry")
	key(KEY_SPACE,false)
	key(KEY_SPACE,true)
	frame()
	key(KEY_SPACE,false)
	expect(g.phase=="DRIVE" and g.level.id=="42" and g.tick==0,"Fresh Space retries once")
	mouse_brake(137)
	frame(270)
	expect(g.goal_met() and g.session.main_count==3,"Catch the bus without an extra input")
	g.prepare("27")
	frame()
	expect(g.assisted(),"The pool offers timing help")
	tap(1215,57)
	check_pause(["resume","restart","settings","routes","garage"])
	tap(640,200)
	g.prepare("35")
	g.session.misses["35"]=2
	frame()
	tap(1215,57)
	check_pause(["resume","restart","settings","routes","garage"])
	tap(640,200)
	g.session.misses["35"]=1
	g.prepare("35")
	g.pause()
	frame()
	check_pause(["resume","restart","hint","settings","routes","garage"])
	tap(640,380)
	expect(g.phase=="READY" and g.assisted(),"Enable brake advice from pause")
	g.retry(false)
	expect(g.assisted(),"Hint stays on retry")
	g.session.misses.erase("35")
	g.prepare("05")
	g.prepare("35")
	expect(not g.assisted(),"Timing help expires on a different level")
	g.pause()
	frame()
	tap(640,470)
	expect(g.phase=="SETTINGS","Settings")
	mouse(958,340,true)
	mouse(760,340,false)
	expect(g.session.settings.volume==70,"Can drag the outside half of the 100% thumb")
	mouse(760,340,true)
	var almost_silent:=InputEventMouseMotion.new()
	almost_silent.position=Vector2(346,340)
	event(almost_silent)
	mouse(332,340,false)
	key(KEY_M,true)
	frame()
	expect(g.session.settings.volume==70,"Unmute restores the committed level, not a transient slider value")
	tap(340,340)
	touch(322,340,0,true)
	touch(610,340,0,false)
	expect(g.session.settings.volume==45,"Can drag the outside half of the 0% thumb")
	mouse(400,340,true)
	expect(g.session.settings.volume==10,"Mouse on slider")
	var motion:=InputEventMouseMotion.new()
	motion.position=Vector2(640,400)
	event(motion)
	expect(g.session.settings.volume==50 and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(0)),.5),"Master gain follows drag")
	mouse(640,400,false)
	touch(700,340,0,true)
	var drag:=InputEventScreenDrag.new()
	drag.index=0
	drag.position=Vector2(1070,350)
	event(drag)
	expect(g.session.settings.volume==100,"Touch clamps to track")
	touch(790,370,0,false)
	frame()
	expect(g.session.settings.volume==75,"Touch release")
	key(KEY_TAB,true)
	key(KEY_TAB,true)
	key(KEY_LEFT,true)
	frame()
	expect(g.session.settings.volume==70,"Volume keyboard")
	key(KEY_M,true)
	frame()
	expect(AudioServer.is_bus_mute(0),"One mute for music and effects")
	key(KEY_M,true)
	frame()
	expect(g.session.settings.volume==70 and not AudioServer.is_bus_mute(0),"Restore volume")
	var copy:=SessionState.new()
	copy.import_data(g.session.export_data())
	expect(copy.settings=={"volume":70},"Volume persists")
	copy.import_data(JSON.stringify({"marks":{},"settings":{"sound":false,"music":false,"help":true}}))
	expect(copy.settings=={"volume":0},"Migrate silent profile")
	app.set_volume(100,true)
	g.push("GARAGE")
	frame()
	expect(router.items.size()==2,"Only Back and Classic at the start")
	tap(690,283)
	expect(g.session.van_skin==0 and router.hit(Vector2(690,283))=="","Locked crew has no action")
	g.session.main_count=90
	app.dirty=true
	frame()
	expect(router.items.size()==11,"Only ten pairs and Back")
	for i in range(9,-1,-1):
		tap(531+(i%5)*159,283+222*floori(i/5.0))
		expect(g.session.van_skin==i and app.hud.van_skin==i,"Select crew "+str(i))
		app.dispatch("driver_2")
		expect(g.session.van_skin==i,"No independent courier action")
	g.back()
	router.reset(true)
	g.session=SessionState.new()
	g.prepare("01")
	frame()
	frame(GameFlow.INTRO_TICKS-1+114)
	expect(g.phase=="DRIVE" and g.tick==114,"Automatic start without a button")
	key(KEY_P,true)
	frame()
	expect(g.phase=="PAUSED" and g.tick==114,"Pause wins")
	app.lose_focus()
	app.gain_focus()
	frame(15)
	mouse(640,200,true)
	mouse(640,200,false)
	frame()
	expect(g.phase=="DRIVE" and g.tick==114 and g.sim==null,"No phantom brake after pause")
	frame(36)
	touch(421,218,0,true)
	touch(422,218,1,true)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150,"One launch for two fingers")
	touch(422,218,1,false)
	key(KEY_SPACE,false)
	frame(9)
	touch(421,218,0,false)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150,"Second finger and unrelated Space up ignored")
	app.lose_focus()
	var time:=g.sim.t
	frame(90)
	app.gain_focus()
	expect(g.phase=="PAUSED" and time==g.sim.t,"background")
	app.dispatch("resume")
	frame(120)
	expect(g.phase=="RESULT" and g.result.stars==3,"result")
	mouse(201,632,true)
	frame()
	mouse(201,632,false)
	frame()
	expect(g.phase=="RESULT" and router.items.size()==2,"Mouse reveals without activating the button on release")
	touch(201,632,0,true)
	touch(621,518,0,false)
	frame()
	expect(g.phase=="RESULT","cancel outside")
	expect(g.phase=="RESULT" and router.items.size()==2,"only primary and pause")
	tap(1199,57)
	tap(640,200)
	expect(g.phase=="RESULT","pause and resume keeps the same outcome")
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="DRIVE" and g.level.id=="02","instant next")
	frame(270)
	key(KEY_SPACE,true,true)
	key(KEY_SPACE,false)
	frame()
	expect(g.result.reason=="crash" and app.hud.revealing_result(),"Holding through an automatic miss never skips")
	expect(router.items.size()==1 and router.items[0][0]=="pause","Only pause may receive focus during the reveal")
	key(KEY_TAB,true)
	frame()
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="PAUSED","keyboard selection")
	key(KEY_SPACE,false)
	router.reset(true)
	app.dispatch("resume")
	frame()
	g.choose("01")
	var ss:=g.session
	var baseline:int=app.get_child_count()
	for j in 1000:
		g.prepare(Book.LEVELS.keys()[j%60])
		g.drive()
		g.advance(false)
		g.pause()
		g.back()
		g.advance(false)
		if j%20==0:app.refresh()
		expect(g.tick==2 and app.get_child_count()==baseline,"transition "+str(j))
	expect(ss.best.size()==2 and ss.main_sum==3,"no stale rewards")
	g.choose("01")
	mouse_brake(150)
	frame(270)
	tap(1199,57)
	tap(640,500)
	expect(g.phase=="MAP","Levels from pause")
	tap(640,244)
	expect(g.phase=="MAP" and g.level.id=="01","Locked level has no touch target")
	tap(782,580)
	expect(g.phase=="CHALLENGE","series without codes")
	tap(401,502)
	expect(g.phase=="CHOOSER" and router.items.size()==3,"only two open deliveries")
	tap(340,206)
	tap(640,633)
	expect(g.phase=="READY" and g.mode=="series" and g.level.id=="01","select level for series")
	tap(1215,57)
	check_pause(["resume","series_restart","settings","stop"])
	key(KEY_ESCAPE,true)
	frame()
	expect(g.phase=="READY" and g.mode=="series","Escape resumes the series")
	mouse_brake(150)
	frame(270)
	app._process(1.15)
	expect(g.phase=="RESULT" and router.items.size()==1,"Series controls hidden during the reveal")
	tap(494,632)
	expect(g.phase=="RESULT" and router.hit(Vector2(494,632))=="stop" and g.series.shots[0].size()==1,"Reveal without stopping the series or scoring twice")
	g.end_series()
	expect(g.phase=="CHALLENGE","series returns to its menu")
	g.choose("01")
	frame()
	mouse(0,-1,true)
	frame()
	expect(g.phase=="READY","letterbox")
	mouse(0,-1,false)
	frame()
	mouse(600,380,true)
	touch(600,380,0,true)
	frame()
	frame(12)
	expect(g.phase=="FLIGHT" and g.sim.n==0 and g.road.pressed_at==0,"Mixed pointer press")
	mouse(600,380,false)
	touch(600,380,0,false)
	frame()
	app.lose_focus()
	frame(1800)
	app.gain_focus()
	expect(g.phase=="PAUSED" and g.tick==0,"30s simulated focus gap")
	g.prepare("01",true)
	frame(150)
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150 and g.road.pressed_at==150,"Space down")
	key(KEY_SPACE,true,true)
	frame(36)
	key(KEY_SPACE,false)
	frame(360)
	expect(g.goal_met() and app.hud.revealing_result(),"Held Space delivers once without skipping")
	g.prepare("01",true)
	frame(150)
	touch(450,330,3,true)
	frame(270)
	expect(g.goal_met() and app.hud.revealing_result(),"Finger held through landing")
	touch(450,330,3,false)
	frame()
	expect(g.phase=="RESULT" and app.hud.revealing_result(),"Lifting finger leaves receipt alone")
	g.prepare("01",true)
	frame(150)
	tap(390,400)
	expect(g.phase=="FLIGHT" and g.sim.n==150 and g.sim.core.vy<0,"Tap within one frame")
	g.session=SessionState.new()
	g.session.coast=true
	for i in range(1,11):
		var id:=g.session.address(i)
		g.session.apply({"id":id,"invalid":false,"stars":1,"score":[1,0,0,0],"reply":""},i,[])
	g.prepare("01")
	var before_upgrade:=g.road.zone.right
	g.push("MAP")
	app.refresh()
	tap(1046,668)
	expect(g.session.brake_rank==1 and g.session.coins()==0 and g.road.zone.right>before_upgrade,"Upgrade changes current range")
	tap(1046,668)
	expect(g.session.brake_rank==1,"Cannot overspend")
	g.back()
	g.session=SessionState.new()
	g.session.coast=true
	check_result_skip()
	check_receipt_audio()
	print("Input checks=",checks," errors=",errors)
	# Allow the audio server to mix the last batch of events before stopping it.
	app.set_process(false)
	app.set_physics_process(false)
	for voice in app.audio.voices:
		voice.stream_paused=false
	await create_timer(.35).timeout
	for voice in app.audio.voices:
		voice.stop()
	await create_timer(.25).timeout
	app.free()
	quit(int(errors>0 or checks<1000))
