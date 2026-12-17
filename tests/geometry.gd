@tool
extends Node2D
# Editor-only inspection. No dependencies from Main or the Web package.
@export_file("*.tres") var address:String="res://content/levels/01.tres":
	set(value):
		address=value
		queue_redraw()
@export_range(0,198,1) var brake_tick:=150:
	set(value):
		brake_tick=value
		queue_redraw()
@export_range(0.0,6.0,.01) var flight_time:=1.0:
	set(value):
		flight_time=value
		queue_redraw()

func _ready()->void:
	if not Engine.is_editor_hint():
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--level=") and arg.get_slice("=",1) in Book.LEVELS:
				address="res://content/levels/"+arg.get_slice("=",1)+".tres"
			if arg.begins_with("--tick="):brake_tick=clampi(arg.get_slice("=",1).to_int(),0,198)
	queue_redraw()

func _draw()->void:
	if not ResourceLoader.exists(address):return
	var spec:=load(address) as LevelSpec
	if spec==null or spec.rooms.is_empty():return
	var t:=brake_tick/60.0+flight_time
	var gate:=spec.x+LevelSpec.offset(spec.bus,t)
	var target:=gate+spec.tx-spec.x+LevelSpec.offset(spec.tray,t)
	draw_rect(Rect2(0,0,1280,720),Color("#20242b"))
	for j in 17:
		draw_line(Vector2(80*j,0),Vector2(80*j,720),Color("#353940"))
	for j in 10:
		draw_line(Vector2(0,80*j),Vector2(1280,80*j),Color("#353940"))
	draw_string(ThemeDB.fallback_font,Vector2(28,48),"%s    n=%d    t=%.3f s"%[spec.id,brake_tick,t],HORIZONTAL_ALIGNMENT_LEFT,780,27)
	for k in spec.rooms.size():
		var r:Array=spec.rooms[k]
		var y0:float=r[1]-r[2]*.5
		var y1:float=r[1]+r[2]*.5
		if k==0 and not spec.shutter.is_empty():
			var depth:float=(spec.shutter[0]+LevelSpec.offset(spec.shutter,t))*.5
			if spec.shutter[3]:y0+=depth
			else:y1-=depth
		draw_line(Vector2(gate,y0),Vector2(gate,y1),Color.AQUA,4)
		draw_line(Vector2(gate+r[5],r[4]),Vector2(gate+r[6],r[4]),Color.GOLD,4)
		draw_string(ThemeDB.fallback_font,Vector2(gate+10,y0+22),str(r[0]))
	draw_line(Vector2(target-spec.tolerance,spec.floor_y),Vector2(target+spec.tolerance,spec.floor_y),Color.LIME_GREEN,8)
	for fixture in spec.fixtures:
		var point:=Mechanisms.pos(fixture,t)
		draw_circle(point,5,Color.CORAL)
		draw_string(ThemeDB.fallback_font,point+Vector2(5,-9),str(fixture[0]))
	if not Engine.is_editor_hint():
		var sim:=ShotSim.new(spec,brake_tick,true)
		while sim.result.is_empty() and sim.t<flight_time:sim.step()
		for frame in sim.frames:
			for pose in frame[1]:draw_circle(Vector2(pose[1],pose[2]),2.5,Color.WHITE)
		for body in sim.bodies:
			draw_rect(Rect2(body.x-body.rx(),body.y-body.ry(),body.rx()*2,body.ry()*2),Color.WHITE,false,2)
		print("Geometry ",spec.id," portals=",spec.rooms.size()," events=",sim.events.size())
