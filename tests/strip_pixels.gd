extends SceneTree

var errors:=0
var samples:=0
var checks:=0
var silhouettes:=0
var contact_checks:=0
var edges:=0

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
		var width:=strip.get_rect().size.x*strip.scale.x
		var y:=618
		var row:=WorldView.brake_colors(road,false)
		var pixels:=0
		for x in range(ceili(left),floori(left+width)):
			var index:=floori((x+.5-left)/width*row.get_width())
			var street:=road_only.get_pixel(x,y)
			var color:=frame.get_pixel(x,y)
			var target:=row.get_pixel(index,0)
			var d:=color-target
			var difference:=maxf(absf(d.r),maxf(absf(d.g),absf(d.b)))
			if difference>.012:
				if errors<12:print("MISMATCH ",id," ",x," ",y," UV=", (x+.5-left)/width*row.get_width()," left=",left," span=",width," actual ",color," background ",street," expected ",street.lerp(row.get_pixel(index,0),.76))
				errors+=1
			# Every section must start flush at y=612, with the same lower edge.
			if frame.get_pixel(x,612)!=target or frame.get_pixel(x,611)!=road_only.get_pixel(x,611) or frame.get_pixel(x,626)!=road_only.get_pixel(x,626):
				if errors<6:print("Edge error ",id," ",x)
				errors+=1
			if x+.5>left+6 and x+.5<left+width-6 and frame.get_pixel(x,625)!=target:
				if errors<6:print("Uneven bottom ",id," ",x)
				errors+=1
			silhouettes+=1
			samples+=1
			pixels+=1
		for press in range(zone.middle-30,zone.middle+31):
			if zone.strength(press)<=0:continue
			var wheel:=zone.center(press)+BrakeZone.AXLE-WorldView.CAMERA_X
			var px:=floori(wheel)
			var grade:=0
			for run in BrakeRatings.RUNS["tour/"+id]:
				if run[0]<=press:grade=run[1]
			var street_pixel:=road_only.get_pixel(px,y)
			var painted_pixel:=frame.get_pixel(px,y)
			if px+.5<left or px+.5>=left+width:
				# At an outer edge a wheel can be inside while the nearest
				# pixel centre is outside. Check for bleed, then move the
				# camera so the exact wheel coordinate is the sample point.
				if painted_pixel!=street_pixel:
					print("Outside strip ",id," ",press," at ",px+.5)
					errors+=1
				edges+=1
				var origin:=view.position
				view.position.x+=px+.5-wheel
				strip.hide()
				await RenderingServer.frame_post_draw
				street_pixel=root.get_texture().get_image().get_pixel(px,y)
				strip.show()
				await RenderingServer.frame_post_draw
				painted_pixel=root.get_texture().get_image().get_pixel(px,y)
				view.position=origin
			var expected:Color=WorldView.BRAKE_COLORS[grade]
			var delta_color:=painted_pixel-expected
			checks+=1
			if maxf(absf(delta_color.r),maxf(absf(delta_color.g),absf(delta_color.b)))>.012:
				print("WHEEL ",id," ",press," ",wheel," ",grade," x=",px," actual=",painted_pixel," expected=",expected," left=",left," right=",left+width)
				errors+=1
		if id=="01":print("Road 01 width=",width," pixels=",pixels," frame=",frame.get_size())
		if pixels<24:errors+=1
		# Test all four shapes with the front wheel over the target. No shadow tint.
		for model in SessionState.SKINS.size():
			view.van_skin=model
			view.paint(spec,zone.middle,-1,[],{},1,road)
			await RenderingServer.frame_post_draw
			var contact:=root.get_texture().get_image()
			for x in range(ceili(left),floori(left+width)):
				var index:=floori((x+.5-left)/width*row.get_width())
				if contact.get_pixel(x,618)!=row.get_pixel(index,0):
					if errors<6:print("Obscured strip ",id," ",model," ",x)
					errors+=1
				contact_checks+=1
		view.van_skin=0
	print("Flat edges=",silhouettes," under van=",contact_checks)
	print("OpenGL strip samples=",samples," wheel=",checks," subpixel edges=",edges," errors=",errors)
	quit(int(errors>0))
