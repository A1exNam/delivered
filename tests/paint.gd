extends SceneTree

var failures:=0

func check_addresses(view:WorldView)->void:
	var eaves:=0.0
	var plates:=[]
	var openings:=[]
	var people:=[]
	for i in view.next:
		var sprite:=view.sprites[i]
		var bounds:=sprite.transform*sprite.get_rect()
		if sprite.texture==Art.ITEMS["districts/"+WorldView.THEMES[view.s.district]+"/roof"][0]:
			eaves=bounds.end.y
		if sprite.texture==Art.ITEMS["room/interior"][0]:openings.append(bounds)
		if sprite.texture==Art.ITEMS["room/address_plate"][0] and bounds.size.y>56:
			plates.append(bounds)
	for k in view.s.rooms.size():
		for person in WorldView.residents(view.s,k):
			if people.has(person):
				push_error("Duplicate resident on "+view.s.id)
				failures+=1
			people.append(person)
		var address:String=view.s.rooms[k][0]
		var label:Label
		for i in view.written:
			if view.labels[i].text==address:label=view.labels[i]
		if not label or label.get_theme_font_size("font_size")!=WorldView.ADDRESS_FONT or k>=plates.size() or plates[k].position.y<=eaves or not plates[k].has_point(label.get_rect().get_center()):
			push_error("Address layout "+view.s.id+" "+address)
			failures+=1
			continue
		var pane:Rect2=openings[k]
		var plate:Rect2=plates[k]
		if pane.size.x<320 or plate.end.x+12>pane.position.x or absf(plate.get_center().y-pane.get_center().y)>.01 or absf(label.get_rect().get_center().x-view.gate-WorldView.sign_offset(view.s))>.01:
			push_error("Window and number alignment "+view.s.id+" "+address)
			failures+=1
	if view.photo_goal in ["F01","F02"]:
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture==Art.ITEMS["ui/core_heart"][0] and plates[1].intersects(sprite.transform*sprite.get_rect()):
				push_error("Cake hidden by lower sign "+view.photo_goal)
				failures+=1

func _init()->void:
	call_deferred("test")

func test()->void:
	var view:=WorldView.new()
	root.add_child(view)
	var count:=0
	for k in Book.LEVELS:
		var s:LevelSpec=Book.LEVELS[k]
		view.paint(s,0,-1,[],{},1)
		check_addresses(view)
		for n in [0,98,150,184]:
			var r:=ShotSim.simulate(k,n)
			view.paint(s,n,r.time,r.parts,r,2.0)
			check_addresses(view)
			count+=1
	var shots:=0
	for key in ["F01","F02"]:
		view.photo_goal=key
		var s:LevelSpec=Book.LEVELS[Book.SPECIAL[key][1]]
		for band in Hints.PHOTO_WINDOWS[key]:
			for n in range(band[0],band[1]+1):
				var r:=ShotSim.simulate(s.id,n)
				view.paint(s,n,r.time,r.parts,r,2.0)
				check_addresses(view)
				shots+=1
	print("Painted orders and ",count," results, lower-window photos ",shots,", pool size ",view.get_child_count())
	view.free()
	quit(int(count!=240 or failures>0))
