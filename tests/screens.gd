extends SceneTree

var screen_count:=0
var issue:=0
var app

func _init()->void:
	call_deferred("test")

func render()->void:
	app.hud.render()
	screen_count+=1
	var ids:={}
	for e in app.input.items:
		var bounds:Rect2=e[1]
		if not Rect2(0,0,1280,720).encloses(bounds) or ids.has(e[0]):
			push_error("Bad target "+e[0]+" "+app.game.phase)
			issue+=1
		ids[e[0]]=true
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
	for id in Book.LEVELS:
		var r:=ShotSim.simulate(id,150)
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
	g.watch(g.receipt)
	render()
	g.back()
	g.back()
	print("Rendered screens=",screen_count," failures=",issue)
	app.free()
	quit(int(issue!=0 or screen_count<42))
