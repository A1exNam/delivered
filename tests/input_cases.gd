extends SceneTree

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

func _init()->void:
	call_deferred("test")

func test()->void:
	app=load("res://main/Main.tscn").instantiate()
	root.add_child(app)
	g=app.game
	router=app.input
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="DRIVE" and g.tick==0,"start")
	key(KEY_SPACE,true,true)
	frame(100)
	expect(g.tick==100,"hold and repeat")
	key(KEY_SPACE,false)
	mouse(802,268,true)
	key(KEY_P,true)
	frame()
	expect(g.phase=="PAUSED" and g.tick==100,"pause wins")
	app.lose_focus()
	app.gain_focus()
	frame(15)
	mouse(442,193,true)
	mouse(442,193,false)
	frame()
	expect(g.phase=="DRIVE" and g.tick==100,"resume no brake")
	frame(50)
	touch(421,218,0,true)
	touch(422,218,1,true)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150,"multi touch")
	touch(422,218,1,false)
	touch(421,218,0,false)
	frame(9)
	app.lose_focus()
	var time:=g.sim.t
	frame(90)
	app.gain_focus()
	expect(g.phase=="PAUSED" and time==g.sim.t,"background")
	app.dispatch("resume")
	frame(120)
	expect(g.phase=="RESULT" and g.result.stars==3,"result")
	var current:String=g.result.hash
	touch(491,632,0,true)
	touch(621,518,0,false)
	frame()
	expect(g.phase=="RESULT","cancel outside")
	touch(491,632,0,true)
	touch(491,632,0,false)
	frame()
	expect(g.phase=="RECEIPT","touch receipt")
	expect(g.photo_key()=="01" and g.receipt.photo_time<g.receipt.time,"real contact frame")
	tap(507,550)
	expect(g.after,"final position")
	for choice in [1,2]:
		tap(970,650)
		expect(g.phase=="PHOTO_OPTIONS","photo tools")
		tap(466 if choice==1 else 213,355)
		expect(g.phase=="RECEIPT" and g.hidden==choice and g.after,"full screen preserves frame")
		tap(220,255)
		expect(not g.hidden and g.after,"one tap restores photo controls")
	tap(970,650)
	tap(340,542)
	expect(g.session.pinned["01"] and g.session.funny["01"].hash==current,"pin this photo")
	tap(940,542)
	expect(g.phase=="CHALLENGE" and app.hud.selected_key=="01","challenge uses this address")
	for i in 2:tap(74,69)
	expect(g.phase=="RECEIPT" and g.after and g.receipt.hash==current,"return to selected photo")
	tap(358,650)
	expect(g.phase=="REPLAY","playback")
	app.dispatch("back")
	frame()
	expect(g.phase=="RECEIPT" and g.replay.result.hash==current and g.after,"receipt restored")
	app.dispatch("back")
	frame()
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="DRIVE" and g.level.id=="02","instant next")
	key(KEY_SPACE,false)
	frame(199)
	expect(g.result.reason=="roof","NO_BRAKE")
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
	frame()
	tap(500,377)
	frame(150)
	tap(620,377)
	frame(270)
	tap(1199,57)
	tap(447,401)
	expect(g.phase=="MAP","Levels from pause")
	tap(640,244)
	expect(g.phase=="MAP" and g.level.id=="01","Locked level has no touch target")
	tap(420,580)
	tap(880,143)
	tap(299,299)
	expect(g.phase=="READY" and g.trick=="F01" and g.return_order=="02","enter bonus from album")
	tap(400,277)
	frame(100)
	tap(451,310)
	frame(270)
	expect(g.phase=="RESULT" and g.goal_met() and g.result.stars==0,"earn fish by touch")
	tap(332,470)
	expect(g.phase=="RESULT","do not skip earned photo")
	tap(120,630)
	expect(g.phase=="READY" and g.trick=="F02" and g.level.id=="02","next bonus respects locks")
	tap(119,61)
	expect(g.phase=="READY" and g.trick=="" and g.level.id=="02" and ss.best["01"].stars==3,"resume ordinary delivery")
	app.dispatch("challenge")
	app.dispatch("code")
	frame()
	router.key_buffer=Book.CODES.F04
	key(KEY_ENTER,true)
	frame()
	expect(g.phase=="CODE" and app.hud.message==English.LOCKED_CODE,"locked code")
	app.dispatch("clear")
	router.key_buffer="2m-5x"
	key(KEY_ENTER,true)
	frame()
	expect(g.mode=="series" and g.phase=="READY" and g.level.id=="01","type and confirm in one tick")
	g.end_series()
	app.dispatch("code")
	frame()
	router.key_buffer="2M5X8"
	key(KEY_ENTER,true)
	frame()
	expect(g.phase=="CODE" and app.hud.code=="" and app.hud.message!="","excess input")
	key(KEY_TAB,true)
	frame()
	key(KEY_TAB,true)
	frame()
	key(KEY_ENTER,true)
	frame()
	expect(g.phase=="CODE" and app.hud.code=="2","keyboard keypad")
	key(KEY_SPACE,true)
	frame()
	expect(g.phase=="CODE" and app.hud.code=="22","focused button consumes space")
	key(KEY_SPACE,false)
	g.back()
	g.back()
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
	expect(g.phase=="DRIVE" and g.tick==12,"mixed pointer press")
	mouse(600,380,false)
	touch(600,380,0,false)
	frame()
	app.lose_focus()
	frame(1800)
	app.gain_focus()
	expect(g.phase=="PAUSED" and g.tick==13,"30s simulated focus gap")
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
