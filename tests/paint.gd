extends SceneTree

var failures:=0
var counters:=WorldView.COUNTERS.map(ArtLayer.texture_for)
var wall_props:=PierArt.WALL_PROPS.keys().map(ArtLayer.texture_for)
var interiors:=[Art.ITEMS["room/interior"][0],ArtLayer.texture_for("pier/pool_arch"),ArtLayer.texture_for("pier/pool_tile")]+PierArt.INTERIORS.keys().map(ArtLayer.texture_for)

func check_rooms(view:WorldView)->void:
	for i in view.written:
		if view.labels[i].text=="BUS" or view.s.rooms.any(func(r):return r[0]==view.labels[i].text):
			push_error("Obsolete address label "+view.s.id)
			failures+=1
	var eaves:=0.0
	var exterior:=ArtLayer.texture_for("districts/"+WorldView.THEMES[view.s.district]+"/facade" if view.s.bus.is_empty() else "mech/bus_body")
	var body:=Rect2()
	var openings:=[]
	var rooms:=[]
	var people:=[]
	var figures:=0
	var sills:Array[Rect2]=[]
	for i in view.next:
		var sprite:=view.sprites[i]
		var bounds:=sprite.transform*sprite.get_rect()
		if sprite.texture==exterior:body=bounds
		if sprite.texture in [ArtLayer.texture_for("pier/clay"),ArtLayer.texture_for("pier/glaze")]:
			eaves=bounds.end.y
		if sprite.texture==ArtLayer.texture_for("room/sill"):sills.append(bounds)
		if sprite.texture==ArtLayer.texture_for("room/dish") and absf(bounds.size.aspect()-132.0/38)>.001:
			push_error("Flattened dish "+view.s.id)
			failures+=1
		if sprite.texture==ArtLayer.texture_for("mech/nest") and absf(bounds.size.aspect()-5)>.001:
			push_error("Flattened basket "+view.s.id)
			failures+=1
		if sprite.texture in interiors and bounds.size.x>=320:
			if view.s.bus.is_empty() and rooms.has(sprite.texture):
				push_error("Duplicate interior "+view.s.id)
				failures+=1
			rooms.append(sprite.texture)
			openings.append(bounds)
		if sprite.texture in wall_props:
			var pane:Rect2=openings.back()
			if absf(sprite.scale.x-sprite.scale.y)>.001 or not pane.encloses(bounds):
				push_error("Stretched or clipped wall prop "+view.s.id)
				failures+=1
		if sprite.texture in counters:
			var pane:Rect2=openings.back()
			if view.s.id=="05" and (bounds.position.x<pane.position.x+15.99 or bounds.end.x>pane.end.x-15.99):
				push_error("Serving table outside window")
				failures+=1
			if absf(bounds.end.y-pane.end.y)>.01 or bounds.size.y<5:
				push_error("Table and sill "+view.s.id)
				failures+=1
		if sprite.texture==ArtLayer.texture_for("ui/core_heart"):
			push_error("A heart is still on the load or target "+view.s.id)
			failures+=1
		# Tiny portraits inside souvenirs are not residents.
		if sprite.texture is AtlasTexture and sprite.texture.atlas in PierArt.FACES.values() and bounds.size.y>70:
			var pane:Rect2=openings.back()
			figures+=1
			if not is_equal_approx(bounds.size.y,WorldView.RESIDENT_HEIGHT) or bounds.position.y<pane.position.y+7 or absf(bounds.end.y-pane.end.y-1)>.01:
				push_error("Inconsistent resident scale or baseline "+view.s.id)
				failures+=1
		if sprite.texture==Art.ITEMS["room/address_plate"][0]:
			push_error("Apartment plate on "+view.s.id)
			failures+=1
	if openings.size()!=view.s.rooms.size() or sills.size()!=openings.size():
		push_error("Missing window "+view.s.id)
		failures+=1
		return
	for k in view.s.rooms.size():
		for person in WorldView.residents(view.s,k):
			if people.has(person):
				push_error("Duplicate resident on "+view.s.id)
				failures+=1
			people.append(person)
		var pane:Rect2=openings[k]
		if absf(pane.size.y-openings[0].size.y)>.01 or absf(sills[k].position.y-pane.end.y+1)>.01:
			push_error("Unequal storeys or detached sill "+view.s.id)
			failures+=1
		if view.s.bus.is_empty() and sills[k].end.y>555:
			push_error("Sill too close to the pavement "+view.s.id)
			failures+=1
		for other in openings:
			if other.position.y>pane.position.y and other.position.y-sills[k].end.y<19:
				push_error("Missing wall between frames "+view.s.id)
				failures+=1
		if not body.encloses(pane) or pane.position.y<=eaves:
			push_error("Window outside facade "+view.s.id)
			failures+=1
		var width:=462 if view.s.id=="05" else 334
		if absf(pane.size.x-width)>.01:
			push_error("Opening width changed on "+view.s.id)
			failures+=1
		var margin:=76.8 if view.s.bus.is_empty() else 52.8
		if absf(pane.position.x-body.position.x-margin)>.01 or absf(body.end.x-pane.end.x-margin)>.01 or body.end.x+view.position.x>1280.01:
			push_error("Uneven window margins "+view.s.id)
			failures+=1
	if openings.size()==3 and absf(openings[1].position.y*2-openings[0].position.y-openings[2].position.y)>.01:
		push_error("Uneven spacing between floors "+view.s.id)
		failures+=1
	if figures!=people.size():
		push_error("Missing or extra residents "+view.s.id)
		failures+=1

func check_tray(view:WorldView,parts:Array,slots:int)->void:
	var cups:=0
	var trays:=0
	for i in view.written:
		if view.labels[i].text.is_valid_int():
			push_error("Unexpected cargo counter")
			failures+=1
	for i in view.next:
		var tex:=view.sprites[i].texture
		if tex==Art.ITEMS["cargo/coffee/cup"][0]:cups+=1
		if tex==Art.ITEMS["cargo/coffee/tray"][0]:trays+=1
	for p in parts:
		if p[0]=="cup" and not p[13]:cups-=1
	if trays!=1 or cups!=slots or (not parts.is_empty() and parts[0][8]!=slots):
		push_error("Cup slots on "+view.s.id+" at "+str(view.elapsed))
		failures+=1

func check_depth(view:WorldView,parts:Array)->void:
	var trim:=0
	var cargo:=4096
	var deck_top:=INF
	var cart_top:=INF
	var sill_top:=INF
	for i in view.next:
		var sprite:=view.sprites[i]
		var tex:=sprite.texture
		var bounds:=sprite.transform*sprite.get_rect()
		if tex in [ArtLayer.texture_for("room/sill"),Art.ITEMS["room/jamb_left"][0],Art.ITEMS["mech/bus_wheel"][0],Art.ITEMS["mech/gate"][0]]:
			trim=maxi(trim,sprite.z_index)
		if tex==ArtLayer.texture_for("room/sill") and bounds.size.x>320:
			sill_top=minf(sill_top,bounds.position.y)
		if tex in counters:
			deck_top=minf(deck_top,bounds.position.y)
		if tex==Art.ITEMS["mech/cart"][0]:cart_top=bounds.position.y
		if tex in [ArtLayer.texture_for("cargo/cake/tier_bottom"),ArtLayer.texture_for("cargo/cake/tier_middle"),ArtLayer.texture_for("cargo/cake/tier_top"),ArtLayer.texture_for("cargo/coffee/tray"),ArtLayer.texture_for("cargo/pizza/bundle")]:
			cargo=mini(cargo,sprite.z_index)
	if trim==0 or trim>=cargo:
		push_error("Facade in front of cargo "+view.s.id)
		failures+=1
	if view.s.tray.is_empty():return
	if absf(cart_top+view.elevation-view.s.floor_y)>.01 or absf(deck_top-cart_top-32)>.01 or sill_top<deck_top+5:
		push_error("Cart, deck or sill height "+view.s.id)
		failures+=1
	for p in parts:
		if p[6]!=0 or p[13] or not p[14] or p[7]=="ground":continue
		var contact:=cart_top if p[7]=="tray" else deck_top
		if absf(p[2]+p[4]*.5-view.elevation-contact)>.01:
			push_error("Contact at wrong height on "+view.s.id+" "+str(p))
			failures+=1

func check_pools(view:WorldView)->void:
	for item in [["26",143],["27",96],["30",165]]:
		var shot:=ShotSim.simulate(item[0],item[1])
		view.paint(Book.LEVELS[item[0]],item[1],shot.time,shot.parts,shot,2)
		var rear:=-1
		var duck:=-1
		var rim:=-1
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture==ArtLayer.texture_for("mech/ring"):rear=i
			if sprite.texture==ArtLayer.texture_for("cargo/duck/body"):duck=i
			if sprite.texture==ArtLayer.texture_for("pier/buoy"):rim=i
			if sprite.texture==ArtLayer.texture_for("world/lane_mark"):
				var bounds:=sprite.transform*sprite.get_rect()
				if bounds.size.y>bounds.size.x and bounds.position.x>view.gate:
					push_error("Precision marks on water "+view.s.id)
					failures+=1
		if rear<0 or rear>=duck or duck>=rim:
			push_error("Floating duck outside its ring layers "+view.s.id)
			failures+=1

func check_landing_spots(view:WorldView)->void:
	for id in Coast.ORIGINAL:
		var spec:LevelSpec=Book.LEVELS[id]
		view.tour_task=TourGoals.task(id)
		var precise:=view.tour_task in ["target","bank"] and spec.surface!="water"
		for tick in [0,93,185]:
			view.paint(spec,tick,-1,[],{},0)
			var inlays:=0
			var baskets:=0
			for i in view.next:
				var item:=view.sprites[i]
				var box:=item.transform*item.get_rect()
				if item.texture==ArtLayer.texture_for("pier/inlay"):
					inlays+=1
					if absf(box.get_center().x-spec.target(view.physical))>.01 or absf(box.size.x-TourGoals.radius(spec)*2)>.01:
						push_error("Target width or position "+id)
						failures+=1
				if item.texture==ArtLayer.texture_for("world/lane_mark") and box.size.y>box.size.x and box.position.x>view.gate:
					push_error("Vertical post on a landing spot "+id)
					failures+=1
				if item.texture==ArtLayer.texture_for("mech/nest"):
					baskets+=1
					if not spec.tray.is_empty() and (absf(box.get_center().x-spec.target(view.physical))>.01 or not box.has_point(Vector2(box.get_center().x,spec.floor_y))):
						push_error("Basket detached from trolley "+id)
						failures+=1
				if spec.surface=="nest" and item.texture==ArtLayer.texture_for("room/dish"):
					push_error("Duplicate dish over the basket "+id)
					failures+=1
			if baskets!=int(spec.surface=="nest") or inlays!=int(precise):
				push_error("Unexpected number of target inlays "+id)
				failures+=1
	view.tour_task=""

# Cosmetics must keep the actual launch and aiming geometry intact.
func check_fleet(view:WorldView)->void:
	var level:LevelSpec=Book.LEVELS["01"]
	var bodies:=[]
	var faces:=[]
	for index in SessionState.SKINS.size():
		view.van_skin=index
		var art:=TravelArt.fleet(index)
		bodies.append(art.cab)
		faces.append(art.driver)
		for n in [0,150]:
			view.paint(level,n,-1,[],{},1)
			var found:=[]
			var wheels:=[]
			for i in view.next:
				var item:=view.sprites[i]
				if item.texture==art.wheel:wheels.append(item.global_position)
				if item.texture in [art.cab,art.driver,art.rack]:found.append(item.texture)
				if item.texture==art.rack and absf(item.position.x+view.position.x+WorldView.CAMERA_X-Ballistics.van(n)-24)>.01:
					push_error("Shifted lift on "+SessionState.SKINS[index])
					failures+=1
			var front:=Vector2(Ballistics.wheel(n)-WorldView.CAMERA_X,589)
			if found!=[art.cab,art.driver,art.rack] or wheels.size()!=2 or not wheels[1].is_equal_approx(front) or not wheels[0].is_equal_approx(front-Vector2(148,0)):
				push_error("Misaligned axles or cabin on "+SessionState.SKINS[index])
				failures+=1
	if bodies.size()!=10 or bodies.any(func(body):return bodies.count(body)>1) or faces.any(func(face):return faces.count(face)>1):
		push_error("The garage must contain ten distinct pairs")
		failures+=1
	view.van_skin=0

func check_braking(view:WorldView)->void:
	for key in ["pier/brake","pier/stripe","pier/wheel_arrow","pier/swoop"]:
		if key in PierArt.TEXTURES:
			push_error("Obsolete road guide "+key)
			failures+=1
	for spec in Book.LEVELS.values():
		var zone:=BrakeZone.tour(spec)
		var road:=BrakeRun.new(spec,zone)
		var row:Texture2D=null
		for n in [0,zone.middle]:
			view.paint(spec,n,-1,[],{},1,road)
			var strip:=view.brake_mark
			if strip.texture==null or strip.texture_filter!=CanvasItem.TEXTURE_FILTER_NEAREST or (row!=null and strip.texture!=row):
				push_error("Missing, blended or regenerated brake colours "+spec.id)
				failures+=1
			row=strip.texture
			var left:=strip.position.x+view.position.x
			var size:=strip.get_rect().size*strip.scale
			if not strip.visible or strip.modulate.a!=1 or absf(left-zone.left+WorldView.CAMERA_X)>.01 or absf(size.x-zone.right+zone.left)>.01:
				push_error("Missing or moving strip "+spec.id)
				failures+=1
			if strip.global_position.y!=612 or size.y!=14:
				push_error("Strip must meet the road at full height "+spec.id)
				failures+=1
			for i in view.next:
				var item:=view.sprites[i]
				if item.texture==ArtLayer.texture_for("coast/shadow") and item.position.y==611 and item.z_index>=strip.z_index:
					push_error("Van shadow covers brake colours "+spec.id)
					failures+=1
		road.advance_to(zone.middle)
		road.brake(zone.middle)
		var m:=ShotSim.new(spec,road.launch_tick)
		for frame in [0,4,10]:
			road.advance_to(zone.middle+frame)
			view.paint(spec,zone.middle,frame/60.0,m.snapshot()[1],{},1,road)
			var mark:=view.brake_mark
			var height:=mark.get_rect().size.y*mark.scale.y
			if not mark.visible or mark.global_position.y!=612 or mark.modulate.a!=1 or (frame==4 and height<=14) or (frame==10 and height>=14):
				push_error("Brake strip moved off the curb, faded or missed its pulse "+spec.id)
				failures+=1
		road.advance_to(zone.middle+15)
		view.paint(spec,zone.middle,.25,m.snapshot()[1],{},1,road)
		if view.brake_mark.visible:
			push_error("Strip still visible in flight "+spec.id)
			failures+=1
		if spec.id=="01":check_recoil(view,zone)

func check_recoil(view:WorldView,zone:BrakeZone)->void:
	var spec:LevelSpec=Book.LEVELS["01"]
	for model in SessionState.SKINS.size():
		view.van_skin=model
		var wheel:Texture2D=TravelArt.fleet(model).wheel
		for press in [zone.middle,zone.middle-16]:
			var road:=BrakeRun.new(spec,zone)
			road.brake(press)
			for frames in [3,26]:
				road.advance_to(press+frames)
				view.paint(spec,press,frames/60.0,[],{},1,road,[],.05 if road.perfect else 0.0)
				var heights:=[]
				for i in view.next:
					if view.sprites[i].texture==wheel:heights.append(view.sprites[i].position.y)
				var rear:=575.0 if frames==3 and road.perfect else 589.0
				if heights!=[rear,589.0]:
					push_error("Unexpected wheel lift on "+SessionState.SKINS[model])
					failures+=1
	view.van_skin=0

func check_wreck(view:WorldView)->void:
	var broken:=ArtLayer.texture_for("fleet/crumple")
	var smoke:=ArtLayer.texture_for("fleet/smoke")
	var flash:=ArtLayer.texture_for("fleet/flash")
	var flow:=GameFlow.new()
	for id in ["01","42"]:
		flow.prepare(id)
		flow.drive()
		while flow.phase=="DRIVE" and flow.tick<400:flow.advance(false)
		var origin:=Vector2(-WorldView.CAMERA_X-BrakeRun.road_offset(flow.level),0)
		for model in SessionState.SKINS.size():
			view.van_skin=model
			for t in [.07,.29,.45,3.7]:
				view.age=t
				view.paint(flow.level,flow.tick,0,flow.result.parts,flow.result,t,flow.road)
				var parts:=[]
				for i in view.next:parts.append(view.sprites[i].texture)
				if parts.count(broken)!=1 or parts.has(flash)!=(t<.24) or (t>.2 and not parts.has(smoke)):
					push_error("Missing or mistimed wreck on "+id+" / "+str(model))
					failures+=1
				if view.position.is_equal_approx(origin)!=(t>=.34):
					push_error("Impact shake duration "+id)
					failures+=1
		flow.retry()
		view.paint(flow.level,0,-1,[],{},0,flow.road)
		for item in view.sprites:
			if item.visible and item.texture in [broken,smoke,flash]:
				push_error("Impact persisted through retry "+id)
				failures+=1
	view.age=0
	view.van_skin=0

func check_music_shop(view:WorldView)->void:
	var spec:LevelSpec=Book.LEVELS["35"]
	var roof:Array=spec.fixtures[0]
	var shot:=ShotSim.new(spec,81)
	var faces:=PierArt.FACES.values()
	var recipient:=WorldView.residents(spec,0)[0] as String
	var poses:=[]
	for mood in PierArt.FACES:poses.append(ArtLayer.texture_for("people/"+recipient+"/"+mood))
	# Check the actual cast and contact surface through all three impacts.
	while true:
		var data:=shot.result if shot.result else {"facts":shot.facts,"events":shot.events}
		view.paint(spec,81,shot.t,shot.snapshot()[1],data,shot.t)
		var people:=[]
		var cap:=Rect2()
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture is AtlasTexture and sprite.texture.atlas in faces:people.append(sprite.texture)
			if sprite.texture==ArtLayer.texture_for("pier/kiosk_roof"):cap=sprite.transform*sprite.get_rect()
		if people.size()!=1 or people[0] not in poses:
			push_error("Unexpected resident at the piano delivery "+str(shot.t))
			failures+=1
			return
		if not cap.is_equal_approx(Rect2(roof[1]-roof[3]*.5,roof[2],roof[3],30)):
			push_error("Kiosk roof moved off its contact plane "+str(shot.t))
			failures+=1
			return
		if shot.result:break
		shot.step()
	if not shot.facts.has_all(["note1","note2","note3"]):
		push_error("Piano did not reach all three notes")
		failures+=1

func check_celebration(view:WorldView)->void:
	var paper:=ArtLayer.texture_for("fx/confetti")
	for sample in [["01",150],["05",132],["27",96],["42",136],["01",100]]:
		var spec:LevelSpec=Book.LEVELS[sample[0]]
		var result:=ShotSim.simulate(spec.id,sample[1])
		view.celebrating=result.stars>0
		for seconds in [0.0,.48,1.30,1.9]:
			view.age=seconds
			view.paint(spec,result.n,result.time,result.parts,result,seconds)
			var count:=0
			var visible_pieces:=0
			var large:=0
			for i in view.next:
				var item:=view.sprites[i]
				if item.texture!=paper:continue
				count+=1
				if item.modulate.a<.5 or not Rect2(0,0,1280,720).has_point(item.global_position):continue
				visible_pieces+=1
				if item.scale.y*paper.get_height()>=21:large+=1
				for face in view.faces:
					if item.position.distance_to(face)<30:
						push_error("Confetti hiding a face "+spec.id)
						failures+=1
			if not view.celebrating or seconds>=1.9:
				if count!=0:
					push_error("Confetti after a miss or timeout "+spec.id)
					failures+=1
			elif visible_pieces==0 or (seconds==.48 and (visible_pieces<40 or large<24)):
				push_error("Missing or too small confetti burst "+spec.id+" "+str(seconds))
				failures+=1
	view.celebrating=false
	view.age=0

func check_atlas(view:WorldView)->void:
	# All rotating attachments and the ladder basket use the last row.
	var cells:=RelayView.Tile.size()
	if RelayView.SHEET.get_size()!=Vector2(4,ceili(cells/4.0))*320:
		push_error("Pier illustration grid does not match the loaded texture")
		failures+=1
	for key in PierArt.TEXTURES:
		var piece:AtlasTexture=ArtLayer.texture_for(key)
		if not Rect2(Vector2.ZERO,piece.atlas.get_size()).encloses(piece.region) or not piece.filter_clip:
			push_error("Atlas bounds "+key)
			failures+=1
	var level:LevelSpec=Book.LEVELS["01"]
	view.paint(level,0,-1,[],{},0)
	var ramp:=Rect2()
	var cake:=Rect2()
	for i in view.next:
		var sprite:=view.sprites[i]
		var rect:=sprite.transform*sprite.get_rect()
		if sprite.texture==ArtLayer.texture_for("van/ramp"):ramp=rect
		if sprite.texture==ArtLayer.texture_for("cargo/cake/tier_bottom"):cake=rect
	if ramp.position.x>cake.position.x or ramp.end.x<cake.end.x or absf(cake.end.y-level.ramp_y)>.01 or absf(ramp.position.y-cake.end.y)>4:
		push_error("Ramp contact")
		failures+=1
	for n in [98,120,150]:
		var r:=ShotSim.simulate("01",n)
		var original:Array=r.parts.duplicate(true)
		view.paint(level,n,r.time,r.parts,r,2)
		var fish:=0
		var tiers:=[]
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture==ArtLayer.texture_for("room/fish"):fish+=1
			if sprite.texture in [ArtLayer.texture_for("cargo/cake/tier_bottom"),ArtLayer.texture_for("cargo/cake/tier_middle")]:
				tiers.append(sprite.transform*sprite.get_rect())
		if original!=r.parts or fish!=1 or tiers.size()!=2:
			push_error("Atlas draw count on throw "+str(n))
			failures+=1
		elif n==120 and (tiers[0].intersects(tiers[1]) or absf(tiers[0].end.y-612)>.01 or absf(tiers[1].end.y-612)>.01):
			push_error("Overlapping cake tiers on the street")
			failures+=1

# Track each seat relative to the cabin throughout the drive. A passenger
# drawn with a screen-space animation phase can jitter even at constant speed.
func check_passengers(view:WorldView,spec:LevelSpec)->void:
	var seats:={}
	for k in spec.rooms.size():
		for who in WorldView.residents(spec,k):
			seats[ArtLayer.texture_for("people/"+who+"/calm")]=null
	if spec.rooms.size()==1:
		seats[ArtLayer.texture_for("mural/coach")]=null
		seats[ArtLayer.texture_for("mural/"+WorldView.SINGLE_DECKERS[spec.id].emblem)]=null
	for tick in spec.max_brake_tick+1:
		view.paint(spec,tick,-1,[],{},tick/60.0)
		var count:=0
		var sill_bottom:=0.0
		var tyres:=0
		var body:=Rect2()
		var axle_sum:=0.0
		for i in view.next:
			var sprite:=view.sprites[i]
			if sprite.texture==ArtLayer.texture_for("mech/bus_body"):
				body=sprite.transform*sprite.get_rect()
			if sprite.texture==ArtLayer.texture_for("room/sill"):
				if absf(sprite.position.x-body.get_center().x)>.01 or body.end.x+view.position.x>1280.01:
					push_error("Off-centre window or cropped bus "+spec.id+" frame "+str(tick))
					failures+=1
					return
				sill_bottom=maxf(sill_bottom,(sprite.transform*sprite.get_rect()).end.y)
			if sprite.texture==ArtLayer.texture_for("mech/bus_wheel"):
				tyres+=1
				axle_sum+=sprite.position.x
				var radius:=sprite.texture.get_height()*sprite.scale.y*.5
				if sprite.position.y-radius-sill_bottom<24 or absf(sprite.position.y+radius-612)>1:
					push_error("Wheel touching cabin or off road "+spec.id+" frame "+str(tick))
					failures+=1
					return
			if not seats.has(sprite.texture):continue
			count+=1
			var pos:=sprite.position-Vector2(view.gate,0)
			if tick==0:seats[sprite.texture]=pos
			elif pos.distance_to(seats[sprite.texture])>.001:
				push_error("Passenger or artwork moved on "+spec.id+" frame "+str(tick))
				failures+=1
				return
		if count!=seats.size() or tyres!=2 or sill_bottom<=0 or absf(axle_sum*.5-body.get_center().x)>.01:
			push_error("Missing seat, artwork or misaligned axles on "+spec.id+" frame "+str(tick))
			failures+=1
			return

func check_route_interiors(view:WorldView)->void:
	var previous:Texture2D=null
	for id in Coast.ORIGINAL:
		view.paint(Book.LEVELS[id],0,-1,[],{},0)
		var first:Texture2D=null
		for i in view.next:
			if view.sprites[i].texture in interiors:
				first=view.sprites[i].texture
				break
		if not first or first==previous:
			push_error("Missing or repeated main interior at "+id)
			failures+=1
		previous=first

# Visiting a neighbour changes the decor, never the clear landing area.
func check_souvenirs(view:WorldView)->void:
	var galleries:=WorldView.DISPLAY_WALLS.values().map(func(key):return ArtLayer.texture_for("pier/"+key))
	var keepsakes:=[]
	for key in ["pier/photo","pier/bench","pier/songbook","pier/icebox","pier/pulley"]:
		keepsakes.append(ArtLayer.texture_for(key))
	for solved in [false,true]:
		view.decor={}
		if solved:
			for n in 10:view.decor["R%02d"%(n+1)]=true
		for id in Book.LEVELS:
			var spec:LevelSpec=Book.LEVELS[id]
			if spec.order<=50 and spec.reply=="":continue
			view.paint(spec,0,-1,[],{},1)
			check_rooms(view)
			var gallery_count:=0
			var fish:=0
			var shelf:=Rect2()
			for i in view.next:
				var item:=view.sprites[i]
				var box:=item.transform*item.get_rect()
				if item.texture==ArtLayer.texture_for("room/fish"):fish+=1
				if item.texture in galleries:
					gallery_count+=1
					shelf=box
					shelf.size.y*=.54
				if item.texture in keepsakes and not shelf.encloses(box):
					push_error("Souvenir outside alcove "+id)
					failures+=1
			if id=="R01" and fish!=1:
				push_error("Expected one goldfish on the shelf")
				failures+=1
			if spec.order>50 and gallery_count!=spec.rooms.size():
				push_error("Missing neighbour shelf "+id)
				failures+=1
	view.decor={}

func check_dishes(view:WorldView)->void:
	for sample in [["01",150,1],["05",132,3],["07",152,2],["49",193,2],["06",150,2]]:
		var spec:LevelSpec=Book.LEVELS[sample[0]]
		var result:=ShotSim.simulate(spec.id,sample[1])
		view.highlight_order=true
		view.paint(spec,result.n,result.time,result.parts,result,1)
		var plates:Array[Rect2]=[]
		for i in view.next:
			var item:=view.sprites[i]
			if item.texture!=ArtLayer.texture_for("room/dish"):continue
			var box:=item.transform*item.get_rect()
			if absf(box.size.aspect()-132.0/38)>.001:
				push_error("Plate proportions "+spec.id)
				failures+=1
			for plate in plates:
				if plate.intersects(box):
					push_error("Overlapping dishes "+spec.id)
					failures+=1
			plates.append(box)
		if plates.size()!=sample[2]:
			push_error("Missing or duplicate dishes "+spec.id)
			failures+=1
	view.highlight_order=false

func check_hatching(view:WorldView)->void:
	var fragments:=["cargo/egg/shell_left","cargo/egg/shell_right"].map(ArtLayer.texture_for)
	var chick:=ArtLayer.texture_for("cargo/egg/chick")
	var rays:=ArtLayer.texture_for("fx/impact_ray")
	# Include the edge bounce into the basket and a short fall that ends
	# while the two shards are still in flight.
	for sample in [["23",100],["24",121],["24",80],["25",99],["43",117]]:
		var spec:LevelSpec=Book.LEVELS[sample[0]]
		var sim:=ShotSim.new(spec,sample[1])
		while sim.result.is_empty() and not sim.facts.has("hatch"):sim.step()
		for settled in [false,true]:
			var data:=sim.run() if settled else {"facts":sim.facts,"events":sim.events}
			view.age=1.0 if settled else 0.0
			view.paint(spec,sim.n,sim.t,sim.snapshot()[1],data,sim.t)
			var pieces:=0
			var front:=0
			var bird:=0
			var bounds:=Rect2()
			for i in view.next:
				var item:=view.sprites[i]
				if item.texture in fragments:pieces+=1
				if item.texture in fragments or item.texture==rays:front=maxi(front,item.z_index)
				if item.texture==chick:
					bird=item.z_index
					bounds=item.transform*item.get_rect()
			if bird<=front or pieces!=(0 if settled else 2) or bounds.size.y<60:
				push_error("Missing or obscured chick "+str(sample))
				failures+=1
			if settled and absf(bounds.end.y-sim.core.y-sim.core.ry())>.01:
				push_error("Chick off its support "+str(sample))
				failures+=1
	view.age=0

func check_landings(view:WorldView)->void:
	# Measure the visible load, including its extra decorative height.
	for sample in [["01",150],["01",100],["05",93],["42",136],["42",86],["50",174],["50",94]]:
		var spec:LevelSpec=Book.LEVELS[sample[0]]
		var result:=ShotSim.simulate(spec.id,sample[1])
		var original:Array=result.parts.duplicate(true)
		view.paint(spec,result.n,result.time,result.parts,result,1)
		var room_index:int=original[0][6]
		var pane:Rect2
		var stack:=Rect2()
		var support:=INF
		var idx:=-1
		for i in view.next:
			var item:=view.sprites[i]
			var bounds:=item.transform*item.get_rect()
			if item.texture in interiors:
				idx+=1
				if idx==room_index:pane=bounds
			if idx==room_index:
				if item.texture in counters or item.texture==ArtLayer.texture_for("mech/cart"):
					support=minf(support,bounds.position.y)
				if item.texture==ArtLayer.texture_for("room/fish_tank"):
					support=bounds.position.y+4
			if item.texture in [ArtLayer.texture_for("cargo/cake/tier_bottom"),ArtLayer.texture_for("cargo/cake/tier_top"),ArtLayer.texture_for("cargo/pizza/bundle")]:
				stack=stack.merge(bounds) if stack.has_area() else bounds
		if result.parts!=original or not stack.has_area() or stack.position.y<pane.position.y or absf(stack.end.y-support)>1:
			push_error("Load outside room or detached from support "+str(sample)+" "+str([pane,stack,support]))
			failures+=1

func check_crossings(view:WorldView)->void:
	for pair in [["01",120],["01",150],["05",132],["04",134],["50",160],["42",136]]:
		var spec:LevelSpec=Book.LEVELS[pair[0]]
		var sim:=ShotSim.new(spec,pair[1])
		while sim.result.is_empty():
			sim.step()
			if sim.core.x<spec.x-165 and sim.result.is_empty():continue
			var parts:Array=sim.snapshot()[1]
			view.paint(spec,sim.n,sim.t,parts,sim.result if not sim.result.is_empty() else {"facts":sim.facts},sim.t)
			check_depth(view,parts)

func check_counted_cargo(view:WorldView)->void:
	# Completed neighbor requests add room decorations on later visits.
	# Neither those nor separated bodies should produce extra items.
	view.decor={"R02":true,"R09":true}
	for id in Book.LEVELS:
		var spec:LevelSpec=Book.LEVELS[id]
		if spec.cargo.id not in ["CF","PZ"]:continue
		var coffee:=spec.cargo.id=="CF"
		var piece:=ArtLayer.texture_for("cargo/coffee/cup" if coffee else "cargo/pizza/bundle")
		var total:=4 if coffee else 5
		for tick in [-1,85,132,152,Hints.WINDOWS[id][1][0][0]]:
			var expected:=total
			if tick<0:
				view.paint(spec,0,-1,[],{},0)
			else:
				var shot:=ShotSim.simulate(id,tick)
				expected=0
				var units:=0
				for body in shot.parts:
					units+=body[8]
					if not body[13]:expected+=body[8]
				if units!=total:
					push_error("Incorrect cargo total "+id)
					failures+=1
				view.paint(spec,tick,shot.time,shot.parts,shot,2)
			var drawn:=0
			for i in view.next:
				if view.sprites[i].texture==piece:drawn+=1
			if drawn!=expected:
				push_error("Visible cargo on %s at %s: %d instead of %d"%[id,tick,drawn,expected])
				failures+=1
	view.decor={}

func check_shore(view:WorldView)->void:
	var murals:=PierArt.MURALS.map(func(key):return ArtLayer.texture_for("mural/"+key))
	for spec in Book.LEVELS.values():
		var fixture_count:=0
		for f in spec.fixtures:
			if f[0]=="fan":fixture_count+=1
		var first:=[]
		for n in [0,88,167]:
			view.paint(spec,n,-1,[],{},n/60.0)
			var rails:=[]
			var rotors:=[]
			var feet:=[]
			var forks:=[]
			var shelves:=0
			for i in view.next:
				var item:=view.sprites[i]
				var box:=item.transform*item.get_rect()
				if item.texture==ArtLayer.texture_for("coast/rail"):rails.append(item.position)
				if item.texture==ArtLayer.texture_for("mech/fan"):rotors.append(item.position)
				if item.texture==ArtLayer.texture_for("pier/fan_stand"):feet.append(box)
				if item.texture==ArtLayer.texture_for("pier/fan_fork"):forks.append(box)
				if item.texture==ArtLayer.texture_for("pier/cafe_ledge"):shelves+=1
				if spec.id in ["07","49","R02"] and item.texture==ArtLayer.texture_for("mech/lip"):
					push_error("Stray platform by saucer "+spec.id)
					failures+=1
				if item.texture in murals and absf(box.size.aspect()-2)>.001:
					push_error("Stretched mural "+spec.id)
					failures+=1
			if n==0:first=rails
			if rails.is_empty() or rails!=first or shelves!=int(spec.id in ["07","49"]):
				push_error("Moving rail or missing shelf "+spec.id)
				failures+=1
			if rotors.size()!=fixture_count or feet.size()!=fixture_count or forks.size()!=fixture_count:
				push_error("Incomplete fan "+spec.id)
				failures+=1
				continue
			for k in rotors.size():
				if not forks[k].has_point(rotors[k]) or not feet[k].intersects(forks[k]) or absf(feet[k].end.y-599)>.01:
					push_error("Detached fan on "+spec.id)
					failures+=1

func check_coffee(view:WorldView)->void:
	view.paint(Book.LEVELS["06"],0,-1,[],{},0)
	check_tray(view,[],4)
	for sample in [["06",124,4],["07",132,3],["07",152,3],["49",187,3],["06",79,3]]:
		var s:LevelSpec=Book.LEVELS[sample[0]]
		var model:=ShotSim.new(s,sample[1],true)
		var r:=model.run()
		var original:Array=r.parts.duplicate(true)
		view.paint(s,r.n,r.time,r.parts,r,2)
		check_tray(view,r.parts,sample[2])
		if original!=r.parts or r.cups[0]!=sample[2] or (r.stars>0 and r.count!=r.cups[0]+r.cups[2]):
			push_error("Cup totals diverged on "+s.id)
			failures+=1
		if not r.facts.has("loose_cup"):continue
		for delta in [-.05,.05]:
			var t:float=r.facts.loose_cup+delta
			var parts:=GameFlow.poses_at(model,t)
			view.paint(s,r.n,t,parts,{"events":r.events,"facts":r.facts},t)
			if delta<0:check_tray(view,parts,4)
			else:check_tray(view,parts,sample[2])
		# Lost bodies remain in snapshots, even after they leave the screen.
		for p in original:
			if p[0]=="cup":p[13]=true
		view.paint(s,r.n,r.time,original,r,2)
		check_tray(view,original,sample[2])

func check_return(view:WorldView,s:LevelSpec)->void:
	var zone:=BrakeZone.tour(s,DeliveryRules.MAX_RANK)
	for side in [-1,0,1]:
		var road:=BrakeRun.new(s,zone)
		road.brake(zone.middle+zone.half_time*side)
		var model:=LaunchPlan.throw_at(road)
		while not model.facts.has("sling") and model.result.is_empty():model.step()
		var data:={"facts":model.facts,"events":model.events}
		view.paint(s,road.pressed_at,model.t,model.snapshot()[1],data,model.t,road)
		var left:=model.core.x+view.position.x-model.core.rx()
		if not model.facts.has("sling") or left<80:
			push_error("Return throw too close to the left edge on "+s.id)
			failures+=1

func check_relay_cups(view:WorldView,s:LevelSpec,shot:Dictionary)->void:
	check_tray(view,shot.parts,3 if s.id=="49" else 0)
	for i in view.next:
		var item:=view.sprites[i]
		if item.texture!=ArtLayer.texture_for("cargo/coffee/cup"):continue
		var bounds:=item.transform*item.get_rect()
		var on_saucer:=s.id=="49" and bounds.get_center().x>s.x+175
		var surface:=s.floor_y+(WorldView.CART_DROP if on_saucer else -20.0)
		if absf(bounds.end.y-surface)>.01 or absf(item.rotation)>.001:
			push_error("Tilted or floating coffee on "+s.id)
			failures+=1

# Sample actual alpha under the drawn sprites, independently of the
# contact hull. The transparent margin of an atlas frame is not a foot.
var street_images:={}

func painted_row(piece:Sprite2D,y:float)->bool:
	if not street_images.has(piece.texture):street_images[piece.texture]=piece.texture.get_image()
	var pixels:Image=street_images[piece.texture]
	var rect:=piece.get_rect()
	var box:=piece.transform*rect
	if y<box.position.y or y>=box.end.y:return false
	var inverse:=piece.transform.affine_inverse()
	for x in range(floori(box.position.x),ceili(box.end.x)):
		var local:=inverse*Vector2(x+.5,y)
		if not rect.has_point(local):continue
		var point:=Vector2i(local-rect.position)
		if pixels.get_pixelv(point).a>=.48:return true
	return false

func check_street_contact(view:WorldView,shot:Dictionary)->void:
	var still:Array[Transform2D]=[]
	for age in [.8,2.1]:
		view.begin()
		view.parcel_art.sample(shot.time,shot,age)
		for p in shot.parts:
			if p[13] or p[7]!="ground" or p[0]=="beach_ball":continue
			var first:=view.next
			view.flying_cargo(p,age,true)
			var touching:=false
			var tag:=view.s.id+" / "+str(p[0])
			for i in range(first,view.next):
				var piece:=view.sprites[i]
				if age>1:
					if i>=still.size() or not piece.transform.is_equal_approx(still[i]):
						push_error("Resting part drifted on "+tag)
						failures+=1
					continue
				still.append(piece.transform)
				var contact:=painted_row(piece,WorldView.ROAD_TOP-1.5)
				touching=touching or contact
				if painted_row(piece,WorldView.ROAD_TOP+2) or (view.travel.slot==70 and not contact):
					push_error("Bad street contact on "+tag)
					failures+=1
			if age<1 and not touching:
				push_error("Order suspended above street on "+tag)
				failures+=1
		view.end()

func check_missed_loads(view:WorldView)->void:
	for id in Coast.STOPS:
		var s:=Book.campaign(id)
		var road:=BrakeRun.new(s,BrakeZone.tour(s))
		# The final possible press may already be beyond the old screen.
		var stop:=0
		while not road.advance_to(stop):stop+=1
		road=BrakeRun.new(s,road.zone)
		road.brake(stop-1)
		var drop:=LaunchPlan.throw_at(road)
		var shot:=drop.run()
		view.travel.select(TravelArt.chapter(id),TravelArt.SetType.STREET,id)
		view.paint(s,stop-1,shot.time,shot.parts,shot,2,road)
		var b:=drop.core
		var screen_x:=b.x+view.position.x
		if (b.lost or not b.resting or shot.facts.has("timeout")
				or screen_x<b.rx() or screen_x>1280-b.rx() or b.y+b.ry()>720):
			push_error("Late miss disappeared before settling on "+id)
			failures+=1
		check_street_contact(view,shot)
		for tick in [0.0,road.zone.entry-.1,road.zone.middle+road.zone.half_time+.1]:
			var miss:=BrakeRun.new(s,road.zone)
			miss.brake(tick)
			check_street_contact(view,LaunchPlan.throw_at(miss).run())
		street_images.clear()
	view.travel.select(0)
	# Glancing misses must show the consequences of hitting the pavement.
	for sample in [["23",81,"hatch"],["08",82,"loose_cup"]]:
		var s:=Book.campaign(sample[0])
		var road:=BrakeRun.new(s,BrakeZone.tour(s))
		road.brake(sample[1])
		var drop:=LaunchPlan.throw_at(road)
		var shot:=drop.run()
		if not drop is RelayShot or not shot.facts.has(sample[2]) or shot.stars!=0:
			push_error("Missing ground reaction on "+s.id)
			failures+=1
		for body in drop.bodies:
			if body.lost or not body.resting or body.vy!=0 or body.vx!=0:
				push_error("Miss cut short on "+s.id+" / "+body.kind)
				failures+=1

func check_tour_van(view:WorldView,spec:LevelSpec,road:BrakeRun)->void:
	var crew:=TravelArt.fleet(view.van_skin)
	var pieces:=[]
	if not view.travel.slot or TravelNames.goods(spec,true).is_empty():
		push_error("Missing local delivery on "+spec.id)
		failures+=1
	var wheels:=[]
	for i in view.next:
		var item:=view.sprites[i]
		# The moving facade and table now use the same local hub design.
		if item.texture in [crew.cab,crew.driver,crew.rack]:pieces.append(item.texture)
		if item.texture!=crew.wheel:continue
		if is_equal_approx(item.scale.y*item.get_rect().size.y,46.0 if TravelArt.Cuts.CAB_MODELS[view.van_skin]==0 else 48.0):
			wheels.append(item.global_position)
	if pieces!=[crew.cab,crew.driver,crew.rack] or view.travel.textures["travel/wheel"]!=TravelArt.fleet(view.travel.number).wheel:
		push_error("Crew changed with the street on "+spec.id)
		failures+=1
	var front:=Vector2(road.center(0)+74-WorldView.CAMERA_X,589)
	if wheels.size()!=2 or not wheels[1].is_equal_approx(front):
		push_error("Changed front wheel on "+spec.id)
		failures+=1

func check_ride_sheet(view:WorldView,spec:LevelSpec)->void:
	var art:=view.travel
	var track:=view.relay_view
	if track==null or not track.visible or track.travel!=art or track.district!=art.number:
		push_error("Missing or stale obstacle theme on "+spec.id)
		failures+=1
		return
	if art.number==0:return
	check_ride_regions(art,spec,"res://art/travel/rides%d.png"%art.number,TravelArt.Cuts.RIDES)
	check_ride_regions(art,spec,"res://art/travel/variants.png",TravelArt.VariantCuts.REGIONS)

func check_ride_regions(art:TravelArt,spec:LevelSpec,path:String,regions:Dictionary)->void:
	for key in regions:
		var frame:AtlasTexture=art.textures.get("ride/"+key)
		if frame==null or frame.atlas.resource_path!=path or frame.region!=regions[key] or not Rect2(Vector2.ZERO,frame.atlas.get_size()).encloses(frame.region):
			push_error("Wrong obstacle region on "+spec.id+" / "+key)
			failures+=1

# A district order must use the same local layers on the rack and in the
# menu, with a different sheet from every other chapter and no old props.
func check_order(view:WorldView,icon:ArtLayer,spec:LevelSpec,slot:int)->void:
	var art:=view.travel
	icon.travel.select(art.number,TravelArt.SetType.ICON,spec.id)
	if art.cells[0].atlas!=icon.travel.cells[0].atlas:
		push_error("Duplicate street and icon sheet at "+str(slot))
		failures+=1
	if slot==5 or slot%10==1:
		var sheets:=[art.cells[0].atlas]
		if art.number>0:
			sheets.append(art.textures["ride/deck"].atlas)
			sheets.append(art.textures["travel/"+TravelArt.Cuts.NEIGHBORS.keys()[0]].atlas)
		for sheet:Texture2D in sheets:
			if not sheet.get_image().has_mipmaps():
				push_error("Unfiltered district sheet "+sheet.resource_path)
				failures+=1
	icon.begin()
	icon.cargo_icon(spec.cargo,0,0,96)
	icon.end()
	var rack:=[]
	for i in view.next:
		var texture:=view.sprites[i].texture
		if texture is AtlasTexture and texture in art.cells and texture!=art.cells[art.parcel.base]:rack.append(texture.region)
	var preview:=[]
	for i in icon.next:
		var texture:=icon.sprites[i].texture as AtlasTexture
		if texture==null or texture.atlas.resource_path!="res://art/travel/orders%d.png"%art.number or not Rect2(Vector2.ZERO,texture.atlas.get_size()).encloses(texture.region):
			push_error("Foreign order layer at "+str(slot))
			failures+=1
		else:preview.append(texture.region)
	if rack.is_empty() or rack!=preview or art.slot!=slot or icon.travel.slot!=slot or TravelNames.goods(spec,true)!=art.parcel.name or art.parcel.reply.is_empty():
		push_error("Order mismatch at "+str(slot))
		failures+=1

# Inspect the actual draw commands so a newly added stop can't quietly
# reuse the same illustration for two different targets. Structural
# hardware (beams, feet and decks) is shared by design.
class RideInventory extends RelayView:
	var seen:={}
	var plume_base:=Vector2.INF
	var jet_joined:=true

	func fountain(x:float,top:float,base:float,age:float)->void:
		plume_base=Vector2(x,base)
		super.fountain(x,top,base,age)

	# The source is painted over the stream. Its centre must cover the end
	# of the plume, and the spring must stay blue-green down into the rock.
	func joins_plume(key:String,box:Rect2)->bool:
		if not box.has_point(plume_base) or not is_equal_approx(plume_base.x,box.get_center().x):return false
		var pixels:=illustration_image(key)
		var middle:=floori(pixels.get_width()*.5)
		var depth:=floori((plume_base.y-box.position.y)/box.size.y*pixels.get_height())
		if pixels.get_pixel(middle,depth).a<.9:return false
		if self.district==2:
			for row in floori(pixels.get_height()*.25):
				var c:=pixels.get_pixel(middle,row)
				if c.a<.5 and row<depth:continue
				if c.a<.5 or minf(c.g,c.b)<=c.r:return false
		return true

	func part(key:String,x:float,y:float,w:float,h:float,angle:=0.0,ax:=.5,ay:=0.0)->void:
		var picture:=self.travel.illustration(key)
		if key=="source" and self.district not in [5,7]:
			jet_joined=jet_joined and joins_plume(picture,Rect2(x-ax*w,y-ay*h,w,h))
			plume_base=Vector2.INF
		if picture not in ["foot","column","deck"]:
			seen[picture]=seen.get(picture,0)+1
		super.part(key,x,y,w,h,angle,ax,ay)

	func leap(x:float,y:float,w:float,age:float)->void:
		# The partially submerged sprite uses a region draw instead of part().
		seen["jumper"]=seen.get("jumper",0)+1
		super.leap(x,y,w,age)

	# Compare the silhouette and large colour blocks as seen at game scale.
	# Normalize both dimensions to pick up stretched copies, too.
	var sheets:={}
	var thumbs:={}
	func use_art(art:TravelArt)->void:
		if district!=art.number:
			sheets.clear()
			thumbs.clear()
		super.use_art(art)

	func illustration_image(key:String)->Image:
		var frame:AtlasTexture=travel.textures["ride/"+key]
		if not sheets.has(frame.atlas):sheets[frame.atlas]=frame.atlas.get_image()
		return sheets[frame.atlas].get_region(frame.region)

	func thumbnail(key:String)->Image:
		if thumbs.has(key):return thumbs[key]
		var crop:=illustration_image(key)
		crop.premultiply_alpha()
		crop.resize(16,16,Image.INTERPOLATE_LANCZOS)
		thumbs[key]=crop
		return crop

# These illustrations represent the parcel itself or its prominent motif.
# This table is independent of the substitutions chosen by the renderer.
const CARGO_LOOKALIKES:={
	11:["giant"],14:["shelf1"],16:["airship","shelf2"],17:["stage"],18:["carrier"],
	21:["sky","shelf1"],22:["shelf2","weight"],24:["carrier","shelf2"],25:["keys"],
	27:["drum"],28:["jumper","balancer"],31:["booth","sky"],34:["shelf0","stock"],
	35:["orb","shelf1"],40:["source"],41:["orb","shelf1"],42:["weight","carrier","shelf0"],
	44:["chest"],45:["source","stage"],49:["carrier","shelf0"],52:["weight"],57:["stage"],
	61:["orb","stage"],62:["shelf1"],65:["shelf2"],68:["keys"],69:["carrier"],70:["sky"],
	71:["comet"],72:["canopy","source","stage","airship"],78:["crystal"],
	80:["sky","orb","paper","shelf2"],82:["sky"],83:["stage","shelf2"],87:["shelf2"],
	89:["bell"],90:["carrier"],91:["source"],96:["stage","keys"],100:["sky"]
}

func check_inventory(track:RideInventory,slot:int)->void:
	var art:=track.travel
	var pictures:=track.seen
	if not track.jet_joined:
		push_error("Detached fountain at stop "+str(slot))
		failures+=1
	if pictures.is_empty():
		push_error("No ride draw for "+str(slot))
		failures+=1
	# A 20% RMS difference catches the two cracked lava balls on 98 and
	# the two flame wheels on 92, even when stored under distinct names.
	var checked:=[]
	for key in pictures:
		var thumb:=track.thumbnail(key)
		for other in checked:
			var metrics:=thumb.compute_image_metrics(track.thumbnail(other),false)
			if metrics.root_mean_squared<.20*255:
				push_error("Similar illustrations at %d / %s and %s"%[slot,key,other])
				failures+=1
		checked.append(key)
		if pictures[key]!=1:
			push_error("Repeated ride at %d / %s"%[slot,key])
			failures+=1
	for key in CARGO_LOOKALIKES.get(slot,[]):
		if pictures.has(key) or art.shelf_key()=="travel/"+key or art.sky_key()=="travel/"+key:
			push_error("Cargo duplicated at %d / %s"%[slot,key])
			failures+=1
	if slot==21 and not (pictures.has("orb") and pictures.has("gourd") and pictures.has("basin") and pictures.has("jumper")):
		push_error("Missing or repeated targets on 21")
		failures+=1

func check_flight_camera(view:WorldView,spec:LevelSpec,slot:int)->void:
	var lens:=view.lens
	var zone:=BrakeZone.tour(spec)
	for offset in [0.0,1.08]:
		var road:=BrakeRun.new(spec,zone)
		road.brake(zone.middle+offset*zone.half_time)
		var sim:=LaunchPlan.throw_at(road)
		var before:=sim.snapshot()
		lens.start(road,sim)
		if sim.snapshot()!=before or not sim.events.is_empty() or lens.magnification(0)!=1:
			push_error("Camera changed launch "+str(slot))
			failures+=1
		var frame_time:=.52
		var max_zoom:=1.15 if lens.hits.is_empty() else 1.1
		if lens.hits.is_empty() and lens.landing>=frame_time+.08:
			if not is_equal_approx(lens.magnification(frame_time),max_zoom):
				push_error("Unexpected direct throw zoom on "+str(slot))
				failures+=1
		var step:=0
		while sim.result.is_empty():
			sim.step()
			if lens.magnification(sim.t)>max_zoom+.000001:
				push_error("Camera exceeded zoom limit on %d at %.3f"%[slot,sim.t])
				failures+=1
				return
			# On an exact step boundary the next step resolves the contact.
			var contact:=step<lens.hits.size() and sim.t>lens.hits[step]+.000001
			if not contact and sim.t<frame_time:continue
			if contact:
				var hit:float=lens.hits[step]
				if not sim.events.any(func(e):return absf(e[0]-hit)<.00001 and e[5]==spec.cargo.id):
					push_error("Camera peak without contact on "+str(slot))
					failures+=1
				var peak:float=lens.magnification(hit)
				if peak<=maxf(lens.magnification(hit-.12),lens.magnification(hit+.12)):
					push_error("No distinct camera peak on "+str(slot))
					failures+=1
				# The first and last contacts can fall inside the camera fades.
				var full_peak:bool=hit>=.49 and hit<=lens.landing-.08
				if peak>max_zoom+.000001 or (full_peak and not is_equal_approx(peak,max_zoom)):
					push_error("Unexpected impact zoom on %d: %.5f"%[slot,peak])
					failures+=1
				step+=1
			else:frame_time=INF
			var data:={"facts":sim.facts,"events":sim.events}
			var poses:Array=sim.snapshot()[1]
			view.paint(spec,road.pressed_at,sim.t,poses,data,sim.t,road)
			var pose:Array=view.display_poses(poses)[0]
			var screen:=view.to_global(Vector2(pose[1]+view.flight_offset(sim.t),pose[2]))
			if not Rect2(85,65,1110,590).has_point(screen) or not is_equal_approx(view.scale.x,lens.magnification(sim.t)):
				push_error("Flight framing on %d at %.3f, %s"%[slot,sim.t,screen])
				failures+=1
			if lens.follow(sim.t)>.999 and absf(screen.x-640)>1:
				push_error("Lost the parcel on "+str(slot))
				failures+=1
		var shot:=sim.result
		if step!=lens.hits.size() or (offset==0.0 and not spec.relay.is_empty() and step!=spec.relay.stages.size()-1):
			push_error("Incorrect number of camera contacts "+str(slot))
			failures+=1
		view.age=.36
		view.paint(spec,road.pressed_at,shot.time,shot.parts,shot,shot.time,road)
		if view.scale!=Vector2.ONE or lens.follow(shot.time+view.age)!=0:
			push_error("Did not return to normal framing "+str(slot))
			failures+=1
		view.age=0.0
		view.paint(spec,0,-1,[],{},0,BrakeRun.new(spec,zone))
		if lens.road!=null or view.scale!=Vector2.ONE or view.pan!=0.0:
			push_error("Camera persisted through retry "+str(slot))
			failures+=1

# Run the 100-stop visuals alongside the original order and letter checks.
func check_chapters(view:WorldView)->void:
	if view.relay_view!=null:view.relay_view.free()
	var probe:=RideInventory.new()
	view.relay_view=probe
	view.add_child(probe)
	var art:=view.travel
	var icon:=ArtLayer.new()
	var orders:={}
	for slot in range(1,101):
		var id:String=Coast.STOPS[slot-1]
		var spec:=Book.campaign(id)
		art.select(TravelArt.chapter(id),TravelArt.SetType.STREET,id)
		var title:=TravelNames.goods(spec,true)
		if title.is_empty() or orders.has(title) or TravelNames.goods(spec,false)!=spec.cargo.title:
			push_error("Duplicate or leaked delivery on "+id+": "+title)
			failures+=1
		orders[title]=slot
		if art.number!=floori((slot-1)/10.0):
			push_error("Wrong chapter at stop "+str(slot))
			failures+=1
		var road:=BrakeRun.new(spec,BrakeZone.tour(spec))
		check_flight_camera(view,spec,slot)
		if slot<=10:
			if slot in [5,10]:
				view.paint(spec,0,-1,[],{},1,road)
				check_order(view,icon,spec,slot)
			if not spec.relay.is_empty():
				view.paint(spec,0,-1,[],{},1,road)
				check_ride_sheet(view,spec)
			continue
		view.van_skin=slot%SessionState.SKINS.size()
		probe.seen.clear()
		probe.jet_joined=true
		probe.plume_base=Vector2.INF
		view.paint(spec,0,-1,[],{},1,road)
		check_ride_sheet(view,spec)
		# Flush the custom Node2D draw for this route before changing sheets.
		await process_frame
		check_inventory(probe,slot)
		var seen:={}
		var skin:=art.textures
		for i in view.next:
			var item:=view.sprites[i]
			var tex:=item.texture
			if not tex is AtlasTexture:continue
			var name_key:Variant=skin.find_key(tex)
			if name_key==null:continue
			seen[name_key]=item.transform*item.get_rect()
		check_tour_van(view,spec,road)
		check_order(view,icon,spec,slot)
		var surface:="travel/counter" if spec.tray.is_empty() else "ride/deck"
		if spec.rooms[0][3]=="nest":surface="travel/basket"
		if not seen.has(surface) or not seen.has(art.shelf_key()):
			push_error("Missing district furniture on "+id)
			failures+=1
		for key in [art.sky_key(),"travel/roof","travel/house","travel/room","travel/road","travel/crest"]:
			if not seen.has(key):
				push_error("Missing "+key+" on "+id)
				failures+=1
		if not seen.has("travel/room") or not seen.has("travel/house"):continue
		var room:Rect2=seen["travel/room"]
		var facade:Rect2=seen["travel/house"]
		if not facade.encloses(room) or not is_equal_approx(room.size.x,334) or absf(facade.get_center().x-room.get_center().x)>.01:
			push_error("Shifted opening on "+id)
			failures+=1
		var count:=0
		for key in TravelArt.Cuts.NEIGHBORS:
			if seen.has("travel/"+key):
				count+=1
				var person:Rect2=seen["travel/"+key]
				if not is_equal_approx(person.size.y,WorldView.RESIDENT_HEIGHT) or not room.grow(2).encloses(person) or absf(person.end.y-room.end.y-1)>.01:
					push_error("Resident outside room on "+id)
					failures+=1
		if count!=WorldView.residents(spec,0).size():
			push_error("Missing or repeated resident on "+id)
			failures+=1
	icon.free()
	view.van_skin=0
	art.select(9,TravelArt.SetType.ICON)
	if art.textures.has("ride/canopy"):
		push_error("Obstacle atlas in menu")
		failures+=1
	art.select(TravelArt.chapter("R01"))
	if art.number!=0 or not art.textures.is_empty() or art.slot or not art.cells.is_empty():
		push_error("Chapter carried over to a return delivery")
		failures+=1

func _init()->void:
	call_deferred("test")

func test()->void:
	var view:=WorldView.new()
	root.add_child(view)
	check_atlas(view)
	check_celebration(view)
	check_fleet(view)
	check_braking(view)
	check_wreck(view)
	check_landing_spots(view)
	check_dishes(view)
	check_music_shop(view)
	check_pools(view)
	check_route_interiors(view)
	check_souvenirs(view)
	check_counted_cargo(view)
	check_shore(view)
	check_coffee(view)
	check_crossings(view)
	check_landings(view)
	check_hatching(view)
	check_missed_loads(view)
	await check_chapters(view)
	for id in Coast.STOPS:
		var s:=Book.campaign(id)
		var road:=BrakeRun.new(s,BrakeZone.tour(s))
		view.paint(s,0,-1,[],{},1,road)
		var zoomed:=road.zone.right-road.zone.left<BrakeDetail.LIMIT
		if (view.detail!=null and view.detail.visible)!=zoomed:
			push_error("Unexpected close-up on "+id)
			failures+=1
		if zoomed:
			for ratio in [-.5,-.35,-.15,0,.15,.35,.5]:
				view.paint(s,road.zone.middle+ratio*2*road.zone.half_time,-1,[],{},1,road)
				if absf(view.detail.offset-ratio)>.00001 or absf(view.detail.position.x+view.position.x-road.zone.focus+WorldView.CAMERA_X)>.01:
					push_error("Zoomed tyre and strip disagree on "+id)
					failures+=1
		if (view.relay_view!=null and view.relay_view.visible)==s.relay.is_empty():
			push_error("Wrong obstacle layer on "+id)
			failures+=1
		if s.relay.is_empty():continue
		if view.pan!=0:
			push_error("Camera moved during approach "+id)
			failures+=1
		if s.relay.stages[0].kind=="turn":check_return(view,s)
		road.brake(road.zone.middle)
		var shot:=LaunchPlan.throw_at(road).run()
		view.paint(s,road.pressed_at,shot.time,shot.parts,shot,2,road)
		if shot.facts.has("cups"):check_relay_cups(view,s,shot)
		if not is_equal_approx(view.pan,s.relay.scroll):
			push_error("Camera missed the delivery "+id)
			failures+=1
		check_rooms(view)
	var count:=0
	for k in Book.LEVELS:
		var s:LevelSpec=Book.LEVELS[k]
		view.paint(s,0,-1,[],{},1)
		check_rooms(view)
		if not s.bus.is_empty():check_passengers(view,s)
		for n in [0,98,150,184]:
			var r:=ShotSim.simulate(k,n)
			view.paint(s,n,r.time,r.parts,r,2.0)
			check_rooms(view)
			check_depth(view,r.parts)
			count+=1
	var shots:=0
	for key in ["F01","F02"]:
		var s:LevelSpec=Book.LEVELS[Book.SPECIAL[key][1]]
		for band in Hints.PHOTO_WINDOWS[key]:
			for n in range(band[0],band[1]+1):
				var r:=ShotSim.simulate(s.id,n)
				view.paint(s,n,r.time,r.parts,r,2.0)
				check_rooms(view)
				shots+=1
	print("Painted orders and ",count," results, lower-window throws ",shots,", pool size ",view.get_child_count())
	view.free()
	quit(int(count!=240 or failures>0))
