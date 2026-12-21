extends SceneTree

var failures:=0

func check_addresses(view:WorldView,shot:="")->void:
	var eaves:=0.0
	var plates:=[]
	var awnings:=[]
	var openings:=[]
	var people:=[]
	for i in view.next:
		var sprite:=view.sprites[i]
		var bounds:=sprite.transform*sprite.get_rect()
		if sprite.texture==Art.ITEMS["districts/"+WorldView.THEMES[view.s.district]+"/roof"][0]:
			eaves=bounds.end.y
		if sprite.texture==Art.ITEMS["room/interior"][0]:openings.append(bounds)
		if sprite.texture==Art.ITEMS["mech/awning"][0]:awnings.append(bounds)
		if sprite.texture==Art.ITEMS["room/table"][0]:
			var pane:Rect2=openings.back()
			if absf(bounds.end.y-pane.end.y)>.01 or bounds.size.y<5:
				push_error("Table and sill "+view.s.id)
				failures+=1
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
		for awning in awnings:
			if plate.intersects(awning):
				push_error("Awning hides number "+view.s.id)
				failures+=1
		if not plate.size.is_equal_approx(Vector2(92,60)) or pane.size.x<320 or plate.end.x+12>pane.position.x or absf(plate.get_center().y-pane.get_center().y)>.01 or absf(label.get_rect().get_center().x-view.gate-WorldView.sign_offset(view.s))>.01:
			push_error("Window and number alignment "+view.s.id+" "+address)
			failures+=1
	if shot in ["F01","F02"]:
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture==Art.ITEMS["ui/core_heart"][0] and plates[1].intersects(sprite.transform*sprite.get_rect()):
				push_error("Cake hidden by lower sign "+shot)
				failures+=1

func check_tray(view:WorldView,parts:Array,quantity:int,slots:int)->void:
	var visible_cups:=0
	var counts:=[]
	for i in view.written:
		var label:=view.labels[i]
		if label.text.is_valid_int():counts.append(int(label.text))
	for i in view.next:
		var tex:=view.sprites[i].texture
		if tex==Art.ITEMS["cargo/coffee/cup"][0]:visible_cups+=1
		if tex==Art.ITEMS["cargo/coffee/tray"][0] or tex==Art.ITEMS["cargo/coffee/cup_row"][0]:
			push_error("Static coffee artwork on "+view.s.id)
			failures+=1
	# Count tray positions separately from the flying cup and the marked bundle.
	for p in parts:
		if p[13]:continue
		if p[0]=="cup":visible_cups-=1
		elif p[0]=="group":visible_cups-=2
	if quantity not in counts or visible_cups!=slots:
		push_error("Tray on %s at %s saw %s cups in %d slots"%[view.s.id,view.elapsed,counts,visible_cups])
		failures+=1

func check_coffee(view:WorldView)->void:
	view.paint(Book.LEVELS["06"],0,-1,[],{},0)
	check_tray(view,[],100,4)
	for sample in [["06",124,100,4],["07",132,99,3],["07",183,69,2],["49",187,69,2],["06",79,9,1]]:
		var s:LevelSpec=Book.LEVELS[sample[0]]
		var model:=ShotSim.new(s,sample[1],true)
		var r:=model.run()
		var original:Array=r.parts.duplicate(true)
		view.paint(s,r.n,r.time,r.parts,r,2)
		check_tray(view,r.parts,sample[2],sample[3])
		if original!=r.parts or r.cups[0]!=sample[2] or (r.stars>0 and r.count!=r.cups[0]+r.cups[2]):
			push_error("Cup totals diverged on "+s.id)
			failures+=1
		if not r.facts.has("cup100"):continue
		for delta in [-.05,.05]:
			var t:float=r.facts.cup100+delta
			var parts:=GameFlow.poses_at(model,t)
			view.paint(s,r.n,t,parts,{"events":r.events,"facts":r.facts},t)
			if delta<0:check_tray(view,parts,100,4)
			else:check_tray(view,parts,sample[2],sample[3])
		# Lost bodies remain in snapshots, even after they leave the screen.
		for p in original:
			if p[0] in ["cup","group"]:p[13]=true
		view.paint(s,r.n,r.time,original,r,2)
		check_tray(view,original,sample[2],sample[3])

func _init()->void:
	call_deferred("test")

func test()->void:
	var view:=WorldView.new()
	root.add_child(view)
	check_coffee(view)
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
		var s:LevelSpec=Book.LEVELS[Book.SPECIAL[key][1]]
		for band in Hints.PHOTO_WINDOWS[key]:
			for n in range(band[0],band[1]+1):
				var r:=ShotSim.simulate(s.id,n)
				view.paint(s,n,r.time,r.parts,r,2.0)
				check_addresses(view,key)
				shots+=1
	print("Painted orders and ",count," results, lower-window throws ",shots,", pool size ",view.get_child_count())
	view.free()
	quit(int(count!=240 or failures>0))
