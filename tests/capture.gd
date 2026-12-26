# Offline visual regression scene, exported only by tools/capture.py in an isolated copy.
extends Node

const Samples=preload("res://tests/brake_samples.gd")
var app
var g:GameFlow
var shots:=[]
var index:=0
var moments:=0
var pending:=false
var ok:=true

func _ready()->void:
	app=load("res://main/Main.tscn").instantiate()
	add_child(app)
	app.set_volume(0,false)
	g=app.game
	app.set_process(false)
	app.set_physics_process(false)
	app.input.set_process_input(false)
	app.input.set_process_unhandled_input(false)
	shots=preload("res://tests/capture_list.gd").CASES
	next_case()

func _input(e:InputEvent)->void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ENTER and not pending:
		next_case()

func command(n:int,frames:=-1)->void:
	Samples.approach(g,n)
	g.advance(true)
	for j in 362:
		if g.phase=="RESULT" or j==frames:break
		g.advance(false)

func next_case()->void:
	pending=true
	if index==shots.size():
		print("QA_FINISHED ",index," checks=",ok)
		return
	var item:Array=shots[index]
	var frame:String=item[0]
	match frame:
		"ready":g.prepare("01")
		"coffee":g.prepare("06")
		"flight":
			g.prepare("01")
			command(150,33)
		"balcony","awning","rooms","home":g.prepare(item[1])
		"map":g.push("MAP")
		"garage":g.push("GARAGE")
		"challenge":g.push("CHALLENGE")
		"duel":
			g.challenge("01",true)
			for k in 2:
				for n in ([150,161,165] if k==0 else [85,98,148]):
					g.prepare("01")
					command(n)
				g.primary()
		_:
			g.prepare(item[1])
			command(item[2])
			if item.size()>3 and g.result.hash!=item[3]:
				ok=false
				print("DIFF ",frame," ",g.result.hash," vs ",item[3]," ",g.result.stars," ",g.result.photos)
	app.age=DeliveryHUD.RESULT_TIME if g.phase=="RESULT" else .8
	app.clock=1.5
	app.dirty=true
	app.refresh()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	print("QA_FRAME ",frame)
	index+=1
	pending=false
