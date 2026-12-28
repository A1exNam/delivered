# godot --headless --path . --script res://tests/tour_sweep.gd [-- --bake]
extends SceneTree

static func add_tick(bands:Array,n:int)->void:
	if bands.is_empty() or bands.back()[1]+1!=n:bands.append([n,n])
	else:bands.back()[1]=n

static func wider(a:Array,b:Array)->bool:
	return a[1]-a[0]>b[1]-b[0] or (a[1]-a[0]==b[1]-b[0] and a[0]<b[0])

func _init()->void:
	var baking:bool="--bake" in OS.get_cmdline_user_args()
	var rows:=PackedStringArray()
	var count:=0
	var errors:=0
	for id in Coast.ORIGINAL:
		# These reference bands describe the original scenes and contact
		# rules. GameFlow now uses the wheel position and remixed scenes.
		var scene:LevelSpec=Book.LEVELS[id]
		var pass_bands:=[]
		var perfect:=[]
		var ideal:=false
		for n in scene.max_brake_tick+1:
			var shot:=ShotSim.simulate(id,n)
			var original:int=shot.score[0]
			var result:=TourGoals.grade(scene,shot)
			count+=1
			if result.invalid or result.score[0]!=result.stars or shot.score[0]!=original:errors+=1
			if result.stars>0:
				add_tick(pass_bands,n)
				if n==Coast.ideal(id):ideal=true
			if result.stars==3:add_tick(perfect,n)
		pass_bands.sort_custom(wider)
		perfect.sort_custom(wider)
		if not ideal or perfect.is_empty():
			push_error("No ideal or perfect delivery on "+id)
			errors+=1
		var bands:=[pass_bands,perfect]
		print(id," ",bands)
		rows.append('\t"'+id+'":'+JSON.stringify(bands)+',')
		if not baking and TourWindows.BANDS.get(id,[])!=bands:
			push_error("Stale tour bands on "+id)
			errors+=1
	if baking and not errors:
		var file:=FileAccess.open("res://flow/tour_windows.gd",FileAccess.WRITE)
		file.store_string("class_name TourWindows\nextends RefCounted\n\n# Generated from graded shots by tests/tour_sweep.gd -- --bake.\nconst BANDS:={\n"+"\n".join(rows)+"\n}\n")
		file.close()
	print("Tour attempts=",count," errors=",errors)
	quit(int(errors>0))
