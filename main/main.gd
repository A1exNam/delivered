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
var drive_frames:=0
var hold_launch:=false

func _ready()->void:
	if not game.special_orders:
		game.session.coast=true
		if get_tree().current_scene==self:game.session.load_local()
		game.prepare(game.session.recommended)
	add_child(input)
	audio.settings=game.session.settings
	add_child(audio)
	hud.router=input
	hud.flow=game
	$Interface.add_child(hud)
	game.attempt_started.connect(audio.drive)
	game.brake_applied.connect(audio.brake)
	game.rescued.connect(func():audio.effect("spring",1.15,-10))
	game.star_collected.connect(func():audio.effect("rare",1.23,-10))
	game.result_committed.connect(func(_shot:Dictionary):game.session.save_local())
	game.impact.connect(audio.contact)
	game.result_committed.connect(audio.finish)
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
	if what==NOTIFICATION_WM_MOUSE_EXIT and input.pointer==-2:input.reset(true)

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
	if shortcut!="":
		if shortcut=="sound":toggle("sound")
		elif game.phase=="PAUSED":dispatch("resume")
		elif game.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT"]:game.pause()
		else:dispatch("back")
	elif action!="":
		dispatch(action)
	else:
		if game.phase=="DRIVE":audio.engine(game.tick)
		if game.phase=="RESULT" and game.goal_met() and not input.key_mode:field=false
		if game.on_tour() and game.phase=="DRIVE":
			drive_tour(field)
		else:
			game.advance(field)
	if game.phase!=last_phase:
		changed()

# A short press starts the classic two-press control. Hold from READY
# instead to aim continuously and fire on release. Menus clear the latch.
func drive_tour(fire:bool)->void:
	drive_frames+=1
	if hold_launch and not input.held:
		fire=fire or drive_frames>=16
		hold_launch=false
	if fire:
		game.advance(true)
		return
	if drive_frames%2 and Coast.focus_time(game.level.id,game.tick):return
	for step in Coast.pace(game.level,game.tick):
		game.advance(false)
		if game.phase!="DRIVE":break

func changed()->void:
	drive_frames=0
	hold_launch=game.phase=="DRIVE" and last_phase in ["READY","RESULT"] and input.held
	input.reset()
	dirty=true
	age=0
	if game.phase in ["MAP","SETTINGS","GARAGE","CHALLENGE","READY","SCORE","PASS","ORDER"]:audio.stop_effects()
	audio.focus(focused and game.phase not in ["PAUSED","ROTATE"])
	last_phase=game.phase
	if game.phase in ["RESULT","READY","DRIVE","FLIGHT","SETTLE"]:
		world.visible=true
	else:world.visible=false
	hud.render()

func toggle(which:String)->void:
	game.session.settings[which]=not game.session.settings[which]
	if which=="help" and game.mode!="series":
		# Cached retry settings from earlier stops must follow the new default.
		if game.session.coast:game.hints.clear()
		game.guide=int(game.session.settings.help)
	game.session.save_local()
	audio.sync()

func dispatch(action:String)->void:
	var g:=game
	audio.effect("ui_back" if action=="back" else "ui_confirm")
	if action.begins_with("choose_"):
		g.choose(action.trim_prefix("choose_"))
		return
	if action.begins_with("toggle_"):
		toggle(action.trim_prefix("toggle_"))
		return
	match action:
		"pause":g.pause()
		"back","resume","back_order","cancel","exit_series":
			if g.phase in ["PASS","SCORE"] or (g.phase=="SUMMARY" and g.stack.is_empty()):g.end_series()
			elif g.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT"]:g.pause()
			else:g.back()
		"order":g.push("ORDER")
		"settings":g.push("SETTINGS")
		"routes":g.push("MAP",g.session.page_for(g.level),int(g.level.order>50))
		"garage":g.push("GARAGE")
		"challenge":
			hud.duo=false
			hud.selected_key=g.level.id
			g.push("CHALLENGE")
		"primary":g.primary()
		"retry","restart":g.retry(action=="retry")
		"hint","no_hint","perfect_hint":
			g.guide=2 if action=="perfect_hint" else (0 if g.guide or action=="no_hint" else 1)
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
	var ss:=game.session
	match action:
		"map_resume":g.choose(ss.recommended)
		"neighbors","main":
			g.tab=int(action=="neighbors")
			g.page=0 if g.tab==1 else ss.page_for(g.level)
		"equip":
			ss.equip(g.page)
			ss.save_local()
			if g.page in [1,5]:audio.effect("horn_double" if g.page==1 else "horn_squeak")
		"paint":
			ss.paint_job=(ss.paint_job+1)%(Coast.paint(ss.stars.size())+1)
			ss.save_local()
		"default":
			ss.equipped=[]
			ss.paint_job=0
			ss.save_local()
			audio.effect("horn")
		"listen":audio.effect("horn_double" if g.page==1 else "horn_squeak")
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
		world.skins=g.session.equipped
		world.decor=g.session.solved if g.mode!="series" else {}
		world.reduced=g.session.settings.reduced
		world.highlight_order=g.special_order()
		world.tour_task=TourGoals.task(g.level.id) if g.on_tour() else ""
		world.star=g.star
		world.picked_at=g.picked_at
		world.age=age
		world.kick=g.kick
		world.celebrating=g.phase=="RESULT" and g.goal_met()
		world.paint_job=g.session.paint_job
		world.aiming=g.phase=="DRIVE" and g.on_tour()
		world.lined_up=world.aiming and g.lined_up()
		if world.aiming:world.preview=g.predicted()
		hud.release=hold_launch and drive_frames>=15
		var n:=float(g.tick)
		var time:=-1.0
		var poses:=[]
		var info:={}
		var tail:=[]
		if g.phase=="DRIVE" and not g.on_tour():n+=alpha
		elif g.sim!=null:
			info=g.result if not g.result.is_empty() else {"events":g.sim.events,"facts":g.sim.facts}
			time=g.sim.t
			poses=g.sim.snapshot()[1]
			if g.phase!="RESULT":tail=g.trace
		var ghost:Array=g.previous if g.session.settings.ghost and g.phase!="RESULT" else []
		world.paint(g.level,n,time,poses,info,clock,ghost,g.guide_ranges(),tail)
	if dirty or last_capture!=input.capture or last_hover!=input.hover or last_focus!=input.focus_id() or g.phase=="DRIVE" or (g.phase=="FLIGHT" and g.impulse!=0 and g.sim.step_count<65) or (g.phase=="RESULT" and age<.4):
		hud.clock=clock
		hud.result_age=age
		hud.render()
		last_capture=input.capture
		last_hover=input.hover
		last_focus=input.focus_id()
		dirty=false

func _process(dt:float)->void:
	if focused and not portrait:
		clock+=dt
		age+=dt
	refresh()
