extends SceneTree

var screen_count:=0
var issue:=0
var app

func _init()->void:
	call_deferred("test")

func render()->void:
	app.hud.render()
	screen_count+=1
	if app.game.phase in ["READY","DRIVE","RESULT","RECEIPT","PHOTO_OPTIONS","ORDER","ALBUM","MAP"]:
		for i in app.hud.written:
			var label:Label=app.hud.labels[i]
			var size:=label.get_theme_font_size("font_size")
			var width:=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
			if label.clip_text and width>label.size.x+1:
				push_error("Clipped text "+label.text+" on "+app.game.phase)
				issue+=1
	var ids:={}
	for e in app.input.items:
		var bounds:Rect2=e[1]
		if not Rect2(0,0,1280,720).encloses(bounds) or ids.has(e[0]):
			push_error("Bad target "+e[0]+" "+app.game.phase)
			issue+=1
		ids[e[0]]=true
		if e[0].begins_with("choose_") or e[0].begins_with("try_") or e[0].begins_with("pick_"):
			if not app.game.session.can_play(e[0].get_slice("_",1)):
				push_error("Locked target "+e[0])
				issue+=1
	if app.game.phase=="RESULT" and app.game.mode=="campaign" and app.game.trick=="":
		if ids.size()!=3 or not ids.has_all(["pause","primary","proof"]):
			push_error("Unexpected result buttons "+str(ids))
			issue+=1
	if app.input.items.is_empty() and not app.game.hidden:
		issue+=1
		push_error("Empty screen "+app.game.phase)

func test()->void:
	app=load("res://main/Main.tscn").instantiate()
	root.add_child(app)
	var g:GameFlow=app.game
	render()
	var screens:=["MAP","PAUSED","ALBUM","SETTINGS","ORDER","GARAGE"]
	for key in screens:
		g.push(key)
		render()
		g.back()
	for trick in GameFlow.TRICK_ORDER:
		g.prepare(Book.SPECIAL[trick][1],false,trick)
		g.return_order="02"
		render()
		g.pause()
		render()
		g.back()
		g.drive()
		render()
		var band:Array=g.goal_bands()[0]
		for i in ((band[0]+band[1])>>1):g.advance(false)
		g.advance(true)
		for i in 370:g.advance(false)
		render()
		if g.phase!="RESULT" or not g.goal_met():issue+=1
		g.open_receipt(g.result)
		render()
		g.back()
	g.session=SessionState.new()
	for id in Book.LEVELS:
		g.choose(id)
		if g.level.id!=id:issue+=1
		render()
		g.push("ORDER")
		render()
		g.back()
		g.drive()
		render()
		var band:Array=g.goal_bands()[0]
		for i in ((band[0]+band[1])>>1):g.advance(false)
		g.advance(true)
		for i in 370:g.advance(false)
		render()
		g.open_receipt(g.result)
		render()
		g.back()
	g.prepare("01")
	g.session=SessionState.new()
	for id in Book.LEVELS:
		var r:=ShotSim.simulate(id,Hints.WINDOWS[id][1][0][0])
		r.skins=[]
		r.decor={}
		r.number=1
		g.session.apply(r,Book.LEVELS[id].order,[])
	g.push("MAP")
	for i in 5:
		g.page=i
		render()
	g.page=0
	g.tab=1
	render()
	g.back()
	g.push("ALBUM")
	g.session.specials.clear()
	for tab in 3:
		g.tab=tab
		g.page=0
		render()
		for p in app.hud.pages:
			g.page=p
			render()
	g.back()
	g.push("GARAGE")
	for p in 14:
		g.page=p
		render()
	g.back()
	g.open_receipt(g.session.best["01"])
	render()
	g.push("PHOTO_OPTIONS")
	render()
	g.back()
	g.watch(g.receipt)
	render()
	g.back()
	g.back()
	g.push("CHALLENGE")
	render()
	g.push("CHOOSER")
	for i in 10:
		g.page=i
		render()
	g.back()
	g.push("CODE")
	render()
	g.back()
	for dual in [false,true]:
		g.challenge("F01",dual)
		for p in (2 if dual else 1):
			for n in [150,98,1]:
				g.prepare("01")
				g.drive()
				for i in n:g.advance(false)
				g.advance(true)
				for k in 370:g.advance(false)
				g.open_receipt(g.result)
				render()
				if n==98 and (g.photo_key()!="F01" or app.input.items.any(func(e):return e[0]=="toggle_frame")):issue+=1
				g.push("PHOTO_OPTIONS")
				render()
				if app.input.items.any(func(e):return e[0] in ["beat","pin"]):issue+=1
				g.back()
				g.back()
			g.primary()
			render()
		g.watch(g.series.best(0))
		render()
		g.back()
		g.end_series()
		render()
	print("Rendered screens=",screen_count," failures=",issue)
	app.free()
	quit(int(issue!=0 or screen_count<42))
