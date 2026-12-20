extends SceneTree

var failures:=0

func check_addresses(view:WorldView)->void:
	var eaves:=0.0
	var plates:=[]
	for i in view.next:
		var sprite:=view.sprites[i]
		var bounds:=sprite.transform*sprite.get_rect()
		if sprite.texture==Art.ITEMS["districts/"+WorldView.THEMES[view.s.district]+"/roof"][0]:
			eaves=bounds.end.y
		if sprite.texture==Art.ITEMS["room/address_plate"][0] and bounds.size.y>50:
			plates.append(bounds)
	for k in view.s.rooms.size():
		var label:=view.labels[view.written-view.s.rooms.size()+k]
		if label.text!=view.s.rooms[k][0] or label.get_theme_font_size("font_size")!=WorldView.ADDRESS_FONT or k>=plates.size() or plates[k].position.y<=eaves or not plates[k].has_point(label.get_rect().get_center()):
			push_error("Address layout "+view.s.id+" "+label.text)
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
	print("Painted orders and ",count," results, pool size ",view.get_child_count())
	view.free()
	quit(int(count!=240 or failures>0))
