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
	expect(g.on_tour(),"F5 starts the coast tour")
	touch(320,305,0,true)
	frame()
	while g.tick<150 and g.phase=="DRIVE":frame()
	expect(g.lined_up() and app.hud.release,"Hold to aim")
	touch(320,305,0,false)
	frame()
	expect(g.phase=="FLIGHT" and g.sim.n==150,"Release launches")
	frame(175)
	expect(g.phase=="RESULT" and g.session.paint_job==1,"Gold star awards paint")
	tap(201,632)
	expect(g.phase=="DRIVE" and g.level.id=="27","Next stop is the pool")
	while g.tick<96 and g.phase=="DRIVE":frame()
	tap(420,290)
	frame(215)
	expect(g.phase=="RESULT" and g.goal_met() and g.session.stars.size()==2,"Second stop bounce")
	tap(201,632)
	frame(94)
	tap(620,290)
	frame(18)
	expect(g.can_rescue() and g.impulse>0,"Early pizza has a rescue")
	tap(542,349)
	frame(200)
	expect(g.phase=="RESULT" and g.goal_met() and g.armed and g.kick!=Vector2.ZERO,"Save the pizza")
	g.choose("42")
	frame()
	tap(321,390)
	frame(94)
	tap(510,310)
	frame(270)
	expect(g.phase=="RESULT" and not g.goal_met() and not g.armed,"Ignoring rescue keeps original miss")
	g.prepare("35")
	g.retry(false)
	g.prepare("05")
	app.toggle("help")
	g.prepare("35")
	expect(g.assisted() and g.guide_ranges()==[[75,86]],"Help on a previously visited stop")
	g.retry(false)
	g.prepare("05")
	app.toggle("help")
	g.prepare("35")
	expect(not g.assisted() and g.guide_ranges().is_empty(),"Turning off Help restores first-try difficulty")
	router.reset(true)
	g.session=SessionState.new()
	g.prepare("01")
	frame()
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
	touch(201,632,0,true)
	touch(621,518,0,false)
	frame()
	expect(g.phase=="RESULT","cancel outside")
	tap(491,632)
	expect(g.phase=="RESULT" and router.items.size()==2,"only primary and pause")
	tap(1199,57)
	tap(443,201)
	expect(g.phase=="RESULT","pause and resume keeps the same outcome")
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
	tap(782,580)
	expect(g.phase=="CHALLENGE","series without codes")
	tap(401,502)
	expect(g.phase=="CHOOSER" and router.items.size()==3,"only two open deliveries")
	tap(340,206)
	tap(640,633)
	expect(g.phase=="READY" and g.mode=="series" and g.level.id=="01","select level for series")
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
