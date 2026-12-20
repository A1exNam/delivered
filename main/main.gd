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

func _ready()->void:
	add_child(input)
	audio.settings=game.session.settings
	add_child(audio)
	hud.router=input
	hud.flow=game
	$Interface.add_child(hud)
	game.attempt_started.connect(audio.drive)
	game.brake_applied.connect(audio.brake)
	game.impact.connect(audio.contact)
	game.result_committed.connect(audio.finish)
	game.replay_opened.connect(audio.stop_effects)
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
	if game.phase in ["DRIVE","FLIGHT","SETTLE","REPLAY"]:game.pause()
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
		if game.phase in ["DRIVE","FLIGHT","SETTLE","REPLAY"]:game.pause()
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
	var typed:=input.key_buffer
	input.field=false
	input.pending=""
	input.shortcut=""
	input.key_buffer=""
	if field or action!="" or shortcut!="" or typed!="":
		audio.enable()
		dirty=true
	if shortcut!="":
		if shortcut=="sound":toggle("sound")
		elif game.phase=="PAUSED":dispatch("resume")
		elif game.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT","REPLAY"] and (game.phase!="REPLAY" or shortcut=="pause"):game.pause()
		else:dispatch("back")
	elif typed and game.phase=="CODE":
		type_code(typed)
		if action=="launch":dispatch("launch")
	elif action!="":
		dispatch(action)
	elif input.seek>=0 and game.phase=="REPLAY":
		game.play_time=lerpf(-minf(.6,game.replay.start),game.replay.t,input.seek)
		game.playing=false
		input.seek=-1
	elif game.hidden>0 and field:
		game.hidden=0
	else:
		if game.phase=="DRIVE":audio.engine(game.tick)
		if game.phase=="RESULT" and game.goal_met() and not input.key_mode:field=false
		if game.phase=="REPLAY" and field:game.playing=not game.playing
		game.advance(field)
	if game.phase!=last_phase:
		changed()

func changed()->void:
	input.reset()
	dirty=true
	age=0
	if game.phase in ["MAP","ALBUM","SETTINGS","GARAGE","CHALLENGE","READY","SCORE","PASS","ORDER"]:audio.stop_effects()
	audio.focus(focused and game.phase not in ["PAUSED","ROTATE"])
	last_phase=game.phase
	if game.phase in ["REPLAY","RESULT","READY","DRIVE","FLIGHT","SETTLE"]:
		world.visible=true
	else:world.visible=false
	hud.render()

func toggle(which:String)->void:
	game.session.settings[which]=not game.session.settings[which]
	if which=="help" and game.mode!="series":game.guide=int(game.session.settings.help)
	audio.sync()

func dispatch(action:String)->void:
	var s:=game.session
	var g:=game
	if action!="seek":audio.effect("ui_back" if action=="back" else "ui_confirm")
	if action.begins_with("try_"):
		hud.selected_key=action.trim_prefix("try_")
		hud.duo=false
		game.push("CHALLENGE")
		return
	if action.begins_with("choose_"):
		g.choose(action.trim_prefix("choose_"))
		return
	if action.begins_with("toggle_") and action!="toggle_frame":
		toggle(action.trim_prefix("toggle_"))
		return
	match action:
		"pause":g.pause()
		"back","resume","back_order","cancel":
			if g.hidden:g.hidden=0
			elif g.phase in ["PASS","SCORE"] or (g.phase=="SUMMARY" and g.stack.is_empty()):g.end_series()
			elif g.phase in ["READY","DRIVE","FLIGHT","SETTLE","RESULT"]:g.pause()
			else:g.back()
		"order":g.push("ORDER")
		"settings":g.push("SETTINGS")
		"routes":g.push("MAP",g.level.district if g.level.order<=50 else 0,int(g.level.order>50))
		"album":g.push("ALBUM")
		"garage":g.push("GARAGE")
		"challenge":
			hud.duo=false
			hud.selected_key=g.level.id
			g.push("CHALLENGE")
		"primary":g.primary()
		"retry","restart":g.retry(action=="retry")
		"trick":g.start_trick()
		"deliveries":g.choose(g.return_order)
		"hint","no_hint","perfect_hint":
			g.guide=2 if action=="perfect_hint" else (0 if g.guide or action=="no_hint" else 1)
			if g.phase=="PAUSED":g.back()
		"proof":g.open_receipt(g.result)
		"watch":g.watch(g.receipt)
		"play":g.playing=not g.playing
		"again":
			g.play_time=-minf(.6,g.replay.start)
			g.playing=true
		"speed":g.play_rate=1.5-g.play_rate
		"hide":g.hidden=1
		"options":g.push("PHOTO_OPTIONS")
		"clean","only_photo":
			g.back()
			g.hidden=1 if action=="clean" else 2
		"pin":
			var id:String=g.receipt.id
			if not s.pinned.get(id,false):s.funny[id]=g.receipt
			s.pinned[id]=not s.pinned.get(id,false)
		"toggle_frame":g.after=not g.after
		"beat":
			hud.duo=false
			hud.selected_key=g.photo_key()
			g.push("CHALLENGE")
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

func type_code(value:String)->void:
	hud.message=""
	for c in value.to_upper():
		if c in [" ","-"]:continue
		if not c in Book.ALPHABET or hud.code.length()>=4:
			hud.code=""
			hud.message=English.CHECK_CODE
			return
		hud.code+=c

func menu_action(action:String)->void:
	var g:=game
	var ss:=game.session
	if action.begins_with("card_"):
		var id:=action.trim_prefix("card_")
		if g.tab==2:g.open_receipt(ss.specials[id],id)
		else:g.open_receipt(ss.best[id] if g.tab==0 else ss.funny[id],id)
		return
	match action:
		"map_resume":g.choose(ss.recommended)
		"neighbors","main":
			g.tab=int(action=="neighbors")
			g.page=0 if g.tab==1 else g.level.district
		"best","funny","special":
			g.page=0
			g.tab=["best","funny","special"].find(action)
		"equip":
			ss.equip(g.page)
			if g.page in [1,5]:audio.effect("horn_double" if g.page==1 else "horn_squeak")
		"default":
			ss.equipped=[]
			audio.effect("horn")
		"listen":audio.effect("horn_double" if g.page==1 else "horn_squeak")
		"summary":
			g.ending=""
			g.push("SUMMARY")
		"run":g.choose("01")
		_:series_action(action)

func series_action(action:String)->void:
	var g:=game
	if action.begins_with("char_"):
		type_code(action.right(1))
		return
	if action.begins_with("pick_"):
		hud.selected_key=action.trim_prefix("pick_")
		g.back()
		return
	if action.begins_with("view_"):
		var i:=action.right(1).to_int()
		g.watch(g.series.best(i) if g.series.duel else g.series.shots[0][i])
		return
	match action:
		"solo","duel":hud.duo=action=="duel"
		"code":
			hud.code=""
			hud.message=""
			g.push("CODE")
		"choose":g.push("CHOOSER")
		"erase":
			hud.code=hud.code.left(maxi(0,hud.code.length()-1))
			hud.message=""
		"clear":
			hud.code=""
			hud.message=""
		"launch":
			if g.phase=="CODE":
				var key:=Challenges.decode(hud.code)
				if key.is_empty() or hud.message!="":
					hud.message=English.INVALID_CODE
					return
				hud.selected_key=key
			g.challenge(hud.selected_key,hud.duo)
		"daily":
			var day:=Challenges.utc()
			g.challenge(Challenges.daily(day),false,day)
		"pass":g.prepare(g.series.address())
		"best_play":g.watch(g.series.best(maxi(0,g.series.winner())))
		"rematch":g.challenge(g.series.key,g.series.duel,g.series.day,true)

func refresh()->void:
	if last_phase!=game.phase:changed()
	var g:=game
	var alpha:=Engine.get_physics_interpolation_fraction()
	if world.visible:
		world.photo_goal=game.trick if g.phase!="REPLAY" else g.receipt.get("trick","")
		world.skins=g.session.equipped
		world.decor=g.session.solved if g.mode!="series" else {}
		world.reduced=g.session.settings.reduced
		var n:=float(g.tick)
		var time:=-1.0
		var poses:=[]
		var info:={}
		var tail:=[]
		if g.phase=="DRIVE":n+=alpha
		elif g.phase=="REPLAY":
			var r:=g.receipt
			world.skins=r.skins
			world.decor=r.decor
			n=g.replay.start*60.0+minf(0,g.play_time)*60.0
			time=g.play_time
			if time>=0:
				poses=GameFlow.poses_at(g.replay,time)
				info=r if time>=r.time else {"facts":r.facts,"events":r.events}
			world.paint(g.replay.spec,n,time,poses,info,g.play_time+g.replay.start)
		elif g.sim!=null:
			info=g.result if not g.result.is_empty() else {"events":g.sim.events,"facts":g.sim.facts}
			time=g.sim.t
			poses=g.sim.snapshot()[1]
			if g.phase!="RESULT":tail=g.trace
		if g.phase!="REPLAY":
			var ghost:Array=g.previous if g.session.settings.ghost and g.phase!="RESULT" else []
			world.paint(g.level,n,time,poses,info,clock,ghost,g.guide_ranges(),tail)
	if dirty or last_capture!=input.capture or last_hover!=input.hover or last_focus!=input.focus_id() or g.phase in ["DRIVE","REPLAY"] or (g.phase=="RESULT" and age<.19):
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
