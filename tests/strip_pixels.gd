extends SceneTree

var errors:=0
var samples:=0

func _init()->void:
	call_deferred("test")

func test()->void:
	var view:=WorldView.new()
	root.add_child(view)
	await process_frame
	for id in Book.LEVELS:
		var spec:LevelSpec=Book.LEVELS[id]
		var zone:=BrakeZone.tour(spec)
		var road:=BrakeRun.new(spec,zone)
		view.paint(spec,0,-1,[],{},1,road)
		var strip:=view.brake_mark
		strip.hide()
		await RenderingServer.frame_post_draw
		var road_only:=root.get_texture().get_image()
		strip.show()
		await RenderingServer.frame_post_draw
		var frame:=root.get_texture().get_image()
		var left:=strip.global_position.x
		var width:=strip.size.x
		var y:=roundi(strip.global_position.y+13)
		var row:=WorldView.brake_colors(road,false)
		var pixels:=0
		for x in range(ceili(left),floori(left+width)):
			var index:=floori((x+.5-left)/width*row.get_width())
			var street:=road_only.get_pixel(x,y)
			var color:=frame.get_pixel(x,y)
			var difference:=1.0
			for i in [index]:
				var target:=street.lerp(row.get_pixel(i,0),.76)
				var d:=color-target
				difference=minf(difference,maxf(absf(d.r),maxf(absf(d.g),absf(d.b))))
			if difference>.012:
				if errors<12:print("MISMATCH ",id," ",x," ",y," UV=", (x+.5-left)/width*row.get_width()," left=",left," span=",width," actual ",color," background ",street," expected ",street.lerp(row.get_pixel(index,0),.76))
				errors+=1
			samples+=1
			pixels+=1
		if id=="01":print("Road 01 width=",width," pixels=",pixels," frame=",frame.get_size())
		if pixels<24:errors+=1
	print("OpenGL strip samples=",samples," errors=",errors)
	quit(int(errors>0))
