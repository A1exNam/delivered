extends Node

@onready var world:WorldView=$WorldRoot
var game:=GameFlow.new()
var audio:=AudioDirector.new()
var input:=InputRouter.new()
var hud:=DeliveryHUD.new()
var last_phase:=""
var dirty:=true
var focused:=true
var portrait:=false
var last_hover:=""
var last_focus:=""
var last_capture:=""
var clock:=0.0
var age:=0.0
var active:=false
var last_volume:=100

func _ready()->void:
	if not game.special_orders:
		game.session.coast=true
		if get_tree().current_scene==self:game.session.load_local()
		game.prepare(game.session.recommended)
	add_child(input)
	input.volume_input.connect(set_volume)
	audio.settings=game.session.settings
	if audio.settings.volume>0:last_volume=audio.settings.volume
	add_child(audio)
	hud.router=input
	hud.flow=game
	$Interface.add_child(hud)
	game.attempt_started.connect(audio.drive)
	game.brake_applied.connect(audio.brake)
	game.launched.connect(audio.launch)
	game.launched.connect(func(_power:float):world.lens.start(game.road,game.sim))
	game.crashed.connect(audio.crash)
	game.result_committed.connect(func(_shot:Dictionary):game.session.save_local())
	game.impact.connect(audio.contact)
	game.result_committed.connect(func(_shot:Dictionary):audio.finish(game))
	get_window().focus_exited.connect(lose_focus)
	get_window().focus_entered.connect(gain_focus)
	get_window().size_changed.connect(resized)
	active=true
	resized()
	refresh()

func _notification(what:int)->void:
	if not active:return
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:lose_focus()
	if what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]:gain_focus()
	if what==NOTIFICATION_WM_MOUSE_EXIT and input.pointer==-2:
		if input.held and game.phase=="DRIVE":game.pause()
		input.reset(true)

func lose_focus()->void:
	if not active:return
	focused=false
	if game.phase in ["DRIVE","FLIGHT","SETTLE"]:game.pause()
	input.reset(true)
	audio.focus(false)
	dirty=true

func gain_focus()->void:
	focused=true
	input.reset(true)
	resized()

func resized()->void:
	var size:=get_window().size
	var vertical:=size.y>size.x and size.x>0
	if vertical and not portrait:
		if game.phase in ["DRIVE","FLIGHT","SETTLE"]:game.pause()
		game.push("ROTATE")
		input.reset(true)
	elif not vertical and portrait:game.back()
	portrait=vertical
	dirty=true
	audio.focus(focused and game.phase not in ["PAUSED","ROTATE"])

func _physics_process(_dt:float)->void:
	if not focused or portrait:return
	var field:=input.field
	var action:=input.pending
	var shortcut:=input.shortcut
	input.field=false
	input.pending=""
	input.shortcut=""
	if field or action!="" or shortcut!="":
		audio.enable()
		dirty=true
	if shortcut=="sound":
		set_volume(0 if game.session.settings.volume else last_volume,true)
		shortcut=""
	if shortcut!="":
		if game.phase=="PAUSED":dispatch("resume")
		elif game.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT"]:game.pause()
		else:dispatch("back")
	elif action!="":
		dispatch(action)
	elif field and hud.revealing_result():
		# Consume just this press. The held latch stays set until release.
		# Leave the street celebration and the committed result untouched.
		hud.result_age=DeliveryHUD.RESULT_TIME
		audio.skip_receipt()
	else:
		game.advance(field,input.press_tick if field else -1.0)
		if game.phase=="DRIVE":audio.engine(game.road)
	if game.phase!=last_phase:
		changed()

func changed()->void:
	input.reset(game.phase in ["PAUSED","ROTATE"])
	dirty=true
	age=0
	if game.phase=="RESULT" and last_phase not in ["DRIVE","FLIGHT","SETTLE"]:
		# Returning to an existing receipt must not replay its entrance.
		age=DeliveryHUD.RESULT_TIME
	hud.result_age=age
	if game.phase in ["MAP","SETTINGS","GARAGE","CHALLENGE","READY","SCORE","PASS","ORDER"]:audio.stop_effects()
	audio.focus(focused and game.phase not in ["PAUSED","ROTATE"])
	hud.clock=clock
	last_phase=game.phase
	if game.phase in ["RESULT","READY","DRIVE","FLIGHT","SETTLE"]:
		world.visible=true
	else:world.visible=false
	hud.render()

func set_volume(value:int,finished:bool)->void:
	var prefs:=game.session.settings
	prefs.volume=clampi(value,0,100)
	# Remember a completed adjustment, not the last pixel before silence.
	if finished and prefs.volume>0:last_volume=prefs.volume
	audio.settings=prefs
	audio.enable()
	audio.sync()
	dirty=true
	if finished:game.session.save_local()

func dispatch(action:String)->void:
	var g:=game
	audio.effect("ui_back" if action=="back" else "ui_confirm")
	if action.begins_with("choose_"):
		g.choose(action.trim_prefix("choose_"))
		return
	match action:
		"quieter","louder":set_volume(g.session.settings.volume+(-5 if action=="quieter" else 5),true)
		"pause":g.pause()
		"back","resume","back_order","cancel","exit_series":
			if g.phase in ["PASS","SCORE"] or (g.phase=="SUMMARY" and g.stack.is_empty()):g.end_series()
			elif g.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT"]:g.pause()
			else:g.back()
		"order":g.push("ORDER")
		"settings":g.push("SETTINGS")
		"routes":g.push("MAP",g.session.page_for(g.level),int(g.level.id.begins_with("R")))
		"garage":g.push("GARAGE")
		"buy_strip":
			if g.phase in ["MAP","RESULT"] and g.mode=="campaign" and g.session.buy_strip():
				g.refresh_width()
				dirty=true
		"challenge":
			hud.duo=false
			hud.selected_key=g.level.id
			g.push("CHALLENGE")
		"start":g.drive()
		"primary":g.primary()
		"retry","restart":g.retry()
		"hint":
			g.guide=1
			if g.phase=="PAUSED":g.back()
		"next_page","prev_page":
			g.page=posmod(g.page+(1 if action=="next_page" else -1),hud.pages)
			if g.phase=="SUMMARY":g.ending=""
		"stop","series_restart":
			hud.confirm_action="new" if action=="series_restart" else "exit"
			g.push("CONFIRM")
		"confirm":
			if hud.confirm_action=="new":g.challenge(g.series.key,g.series.duel,g.series.day,true)
			else:g.end_series()
		_:menu_action(action)

func menu_action(action:String)->void:
	var g:=game
	var ss:=g.session
	if g.phase=="GARAGE" and action.begins_with("skin_"):
		var choice:=action.trim_prefix("skin_")
		if not choice.is_valid_int() or not ss.skin_available(int(choice)):return
		ss.choose_skin(int(choice))
		ss.save_local()
		dirty=true
		return
	match action:
		"map_resume":g.choose(ss.recommended)
		"neighbors","main":
			g.tab=int(action=="neighbors")
			g.page=0 if g.tab==1 else ss.page_for(g.level)
		"summary":
			g.ending=""
			g.push("SUMMARY")
		"run":g.choose("01")
		_:series_action(action)

func series_action(action:String)->void:
	var g:=game
	if action.begins_with("pick_"):
		hud.selected_key=action.trim_prefix("pick_")
		g.back()
		return
	match action:
		"solo","duel":hud.duo=action=="duel"
		"choose":g.push("CHOOSER")
		"launch":g.challenge(hud.selected_key,hud.duo)
		"daily":
			var day:=Challenges.utc()
			g.challenge(Challenges.daily(day),false,day)
		"pass":g.prepare(g.series.address())
		"rematch":g.challenge(g.series.key,g.series.duel,g.series.day,true)

func refresh()->void:
	if last_phase!=game.phase:changed()
	var g:=game
	var alpha:=Engine.get_physics_interpolation_fraction()
	if world.visible:
		world.travel.select(TravelArt.chapter(g.level.id) if g.session.coast else 0,TravelArt.SetType.STREET,g.level.id if g.session.coast else "")
		audio.select_music(world.travel.number)
		world.decor=g.session.solved if g.mode!="series" else {}
		world.highlight_order=g.special_order()
		world.tour_task=TourGoals.task(g.level.id) if g.on_tour() else ""
		world.age=age
		world.celebrating=g.phase=="RESULT" and g.goal_met()
		world.van_skin=g.session.van_skin
		var n:=float(g.tick)
		var time:=-1.0
		var poses:=[]
		var info:={}
		var tail:=[]
		if g.phase=="DRIVE":
			n+=alpha
			if get_tree().current_scene==self:
				input.sample_tick=n
				input.sample_usec=Time.get_ticks_usec()
		elif g.sim!=null:
			info=g.result if not g.result.is_empty() else {"events":g.sim.events,"facts":g.sim.facts}
			time=g.sim.t
			poses=g.sim.snapshot()[1]
			if g.phase!="RESULT":tail=g.trace
		var windup:=(GameFlow.IMPACT_TICKS-g.freeze_ticks)/60.0 if g.road.perfect else 0.0
		world.paint(g.level,n,time,poses,info,clock,g.road,tail,windup)
	if dirty or last_capture!=input.capture or last_hover!=input.hover or last_focus!=input.focus_id() or g.phase=="DRIVE" or hud.revealing_result():
		hud.clock=clock
		if hud.revealing_result():
			# Share the receipt clock with its cues, leaving world effects alone.
			hud.result_age=hud.receipt_time(age)
			audio.advance_receipt(hud.result_age)
		hud.render()
		last_capture=input.capture
		last_hover=input.hover
		last_focus=input.focus_id()
		dirty=false
	elif g.phase=="READY":hud.animate_hint(clock)

func _process(dt:float)->void:
	if focused and not portrait:
		clock+=dt
		age+=dt
	refresh()
