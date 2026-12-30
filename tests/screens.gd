extends SceneTree

const Samples=preload("res://tests/brake_samples.gd")
var screen_count:=0
var issue:=0
var app

func _init()->void:
	call_deferred("test")

func render()->void:
	# Layout sweeps inspect the complete receipt. Motion is sampled separately.
	app.hud.result_age=DeliveryHUD.RESULT_TIME
	app.hud.render()
	screen_count+=1
	var g:GameFlow=app.game
	var labels:Array=app.hud.labels.slice(0,app.hud.written)
	check_wheel_hint(g,labels)
	if g.phase in ["READY","DRIVE"] and not g.level.relay.is_empty():
		check_target_clearance(g,labels)
	for room in g.level.rooms:
		for label in labels:
			if room[0] in label.text.split(" ") or (room[0]+".") in label.text.split(" "):
				push_error("Apartment number in "+label.text)
				issue+=1
	if g.phase=="READY":
		var load_top:=g.level.ramp_y-g.level.cargo.h
		if not labels.any(func(label):return label.text=="Start van") or app.input.hit(Vector2(148,270))!="start":
			issue+=1
			push_error("Missing Start button on "+g.level.id)
		for item in app.input.items:
			if item[0]=="start" and item[1].end.y>load_top-6:
				issue+=1
				push_error("Start overlaps cargo "+g.level.id)
	if (app.input.default_action=="start")!=(g.phase=="READY"):
		push_error("Unexpected keyboard start on "+g.phase)
		issue+=1
	if g.phase in ["READY","DRIVE","FLIGHT"] and labels.any(func(label):return label.text.contains("Release") or label.text.contains("Hold ") or label.text.contains("to save!")):
		issue+=1
		push_error("Obsolete launch hint "+g.level.id)
	if app.game.phase in ["READY","DRIVE","RESULT","ORDER","MAP","GARAGE","SETTINGS","PAUSED"]:
		for i in app.hud.written:
			var label:Label=app.hud.labels[i]
			var size:=label.get_theme_font_size("font_size")
			var width:=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
			if label.clip_text and width>label.size.x+1:
				push_error("Clipped text "+label.text+" on "+app.game.phase)
				issue+=1
	var ids:={}
	for e in app.input.items:
		var bounds:Rect2=e[1]
		if not Rect2(0,0,1280,720).encloses(bounds) or ids.has(e[0]):
			push_error("Bad target "+e[0]+" "+app.game.phase)
			issue+=1
		ids[e[0]]=true
		if app.game.phase=="PAUSED" and e[0]=="order":issue+=1
		if app.game.phase=="SETTINGS" and e[0] not in ["back","volume"]:issue+=1
		if e[0] in ["no_hint","perfect_hint","watch","code","album","proof","toggle_frame","best_play","options","trick"]:issue+=1
		if e[0].begins_with("choose_") or e[0].begins_with("try_") or e[0].begins_with("pick_"):
			if not app.game.session.can_play(e[0].get_slice("_",1)):
				push_error("Locked target "+e[0])
				issue+=1
	if app.game.phase=="RESULT" and app.game.mode=="campaign":
		if ids.size()!=2+int(ids.has("buy_strip")) or not ids.has_all(["pause","primary"]):
			push_error("Unexpected result buttons "+str(ids))
			issue+=1
	if app.input.items.is_empty():
		issue+=1
		push_error("Empty screen "+app.game.phase)

func check_target_clearance(g:GameFlow,labels:Array)->void:
	var edge:=0.0
	for i in app.hud.used:
		var panel:NinePatchRect=app.hud.patches[i]
		if panel.texture==ArtLayer.texture_for("ui/button_primary"):
			edge=maxf(edge,panel.get_rect().end.x)
	for label in labels:
		if label.position.x<160:edge=maxf(edge,label.get_rect().end.x)
	for leg in g.level.relay.stages:
		if leg.obstacle=="":continue
		var x:float=leg.prop_x+leg.lead-BrakeRun.road_offset(g.level)-WorldView.CAMERA_X
		if edge>=x-RelayLayout.PROP_HALF[leg.obstacle].x:
			push_error("Hint covers "+leg.obstacle+" on "+g.level.id+" in "+g.phase)
			issue+=1

func check_wheel_hint(g:GameFlow,labels:Array)->void:
	var first_five:=["01","27","42","35","05"] if g.session.coast else ["01","02","03","04","05"]
	var expected:=g.mode=="campaign" and g.phase in ["READY","DRIVE"] and g.level.id in first_five
	var pointer:Line2D=app.hud.wheel_pointer
	var captions:=labels.filter(func(label):return label.text=="Front wheel here")
	if pointer.visible!=expected or captions.size()!=int(expected):
		push_error("Unexpected wheel hint on "+g.level.id+" in "+g.phase)
		issue+=1
		return
	if expected:
		var target:=g.road.zone.focus-WorldView.CAMERA_X
		app.hud.animate_hint(app.hud.hint_start+.55)
		var box:Rect2=captions[0].get_rect()
		if not app.hud.wheel_tip.visible or pointer.points.size()<20 or captions[0].modulate.a<.99 or absf(pointer.position.x-target)>.01 or box.position.x<=target or not is_equal_approx(captions[0].rotation_degrees,-8.0) or pointer.position.y<=WorldView.ROAD_TOP+WorldView.STRIP_HEIGHT or box.end.y>=686 or captions[0].get_theme_font("font")!=DeliveryHUD.HAND:
			push_error("Misaligned wheel hint on "+g.level.id)
			issue+=1

func check_next_button()->void:
	var hud:DeliveryHUD=app.hud
	for id in Coast.STOPS:
		hud.reset_page()
		hud.next_button(Book.campaign(id))
		hud.done()
		var target:Rect2=app.input.items[0][1]
		var tile:Rect2=hud.patches[hud.used-1].get_rect()
		var first:=hud.labels[0]
		var second:=hud.labels[1]
		var arrow:=hud.sprites[hud.next-1]
		var arrow_box:=arrow.transform*arrow.get_rect()
		if arrow.texture!=ArtLayer.texture_for("ui/arrow_right") or not target.grow(-14).encloses(arrow_box):
			issue+=1
			push_error("Next arrow "+id)
		var gap:=first.position.x-tile.end.x
		if not target.grow(-14).encloses(tile) or gap<12 or gap>22 or first.position.x!=second.position.x:
			issue+=1
			push_error("Next tile or gutter "+id)
		for line in [first,second]:
			var size:int=line.get_theme_font_size("font_size")
			var span:float=line.get_theme_font("font").get_string_size(line.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
			var ink:=Rect2(line.position.x,line.get_rect().get_center().y-size*.5,span,size)
			if line.horizontal_alignment!=HORIZONTAL_ALIGNMENT_LEFT or not target.grow(-15).encloses(ink) or span>line.size.x+1 or ink.end.x>arrow_box.position.x-10:
				issue+=1
				push_error("Next padding "+id)

func release_load(g:GameFlow,n:int)->void:
	Samples.approach(g,n)
	render()
	g.advance(true)

func render_tour(g:GameFlow)->void:
	for id in (Coast.STOPS if g.session.coast else Coast.ORIGINAL):
		g.prepare(id)
		render()
		g.drive()
		render()
		release_load(g,g.road.zone.aim)
		render()
		for j in 410:
			if g.phase=="RESULT":break
			g.advance(false)
		render()

# The result previews the *next* district while the street still shows
# the landing. The two renderers must never change one another's sheets.
func check_world_transitions(g:GameFlow)->void:
	var hud:DeliveryHUD=app.hud
	var world:WorldView=app.world
	for chapter in range(1,10):
		var slot:=10*chapter
		g.prepare(Coast.STOPS[slot-1])
		g.drive()
		g.advance(true,g.road.zone.middle)
		for j in 450:
			if g.phase=="RESULT":break
			g.advance(false)
		app.refresh()
		render()
		if g.phase!="RESULT" or not g.goal_met() or world.travel.number!=chapter-1 or hud.travel.number!=chapter:
			push_error("Street and Next do not straddle stop "+str(slot))
			issue+=1
			continue
		var preview:=false
		for i in hud.next:
			var frame:=hud.sprites[i].texture as AtlasTexture
			var sheet:="orders" if chapter<=5 else "goods"
			if frame and frame.atlas.resource_path=="res://art/travel/%s%d.png"%[sheet,chapter]:
				preview=true
		if not preview or hud.travel.textures.has("ride/canopy"):
			push_error("Wrong Next parcel at stop "+str(slot))
			issue+=1
		g.primary()
		app.refresh()
		if g.level.id!=Coast.STOPS[slot] or world.travel.number!=chapter or world.relay_view.district!=chapter:
			push_error("Stale district after Next at stop "+str(slot))
			issue+=1
		g.push("GARAGE")
		render()
		var chosen:=TravelArt.fleet(g.session.van_skin)
		var visible:=[]
		for i in hud.next:visible.append(hud.sprites[i].texture)
		if visible.count(chosen.cab)!=2 or visible.count(chosen.driver)!=2 or not visible.has(chosen.rack) or hud.travel.textures.has("ride/canopy"):
			push_error("Wrong garage at stop "+str(slot+1))
			issue+=1
		g.back()

func check_strip_receipts(g:GameFlow)->void:
	for item in [["35",.4,1],["05",.2,2],["07",0,3],["24",.6,0]]:
		g.prepare(item[0])
		g.drive()
		g.advance(true,g.road.zone.middle+item[1]*g.road.zone.half_time*2)
		for j in 410:
			if g.phase=="RESULT":break
			g.advance(false)
		render()
		var labels:Array=app.hud.labels.slice(0,app.hud.written)
		if g.result.stars!=item[2] or not labels.any(func(label):return label.text==English.STAR_COUNT%item[2]):
			push_error("Wrong colour receipt "+str(item))
			issue+=1
		var stars:=0
		for i in app.hud.next:
			var sprite:Sprite2D=app.hud.sprites[i]
			if sprite.texture!=ArtLayer.texture_for("ui/star") or sprite.position.x!=86:continue
			if not app.hud.sprites[i-1].modulate.is_equal_approx(WorldView.BRAKE_COLORS[stars+1]):
				push_error("Star colour differs from brake strip")
				issue+=1
			stars+=1
		if stars!=item[2]:
			push_error("Wrong number of star badges")
			issue+=1

func result_frame(t:float)->void:
	# Sample the same points in the animation for both outcomes.
	app.age=t-app.hud.receipt_time(0.0)
	app.refresh()
	if app.hud.revealing_result() and (app.input.items.size()!=1 or app.input.hit(Vector2(201,632))!=""):
		push_error("Hidden result control at "+str(t))
		issue+=1

func check_result_motion(g:GameFlow)->void:
	var hud:DeliveryHUD=app.hud
	for won in [true,false]:
		g.prepare("01")
		g.drive()
		app.refresh()
		release_load(g,150 if won else 100)
		for j in 362:
			if g.phase=="RESULT":break
			g.advance(false)
		var target:=Rect2(30,578,342,108) if won else Rect2(30,588,342,88)
		app.refresh()
		result_frame(.59)
		if g.goal_met()!=won or hud.used!=1 or hud.written!=0:
			push_error("Receipt obscured the landing")
			issue+=1
		result_frame(.73)
		var card:=hud.patches[1]
		if hud.written!=1 or card.modulate.a<=0 or card.modulate.a>=1 or hud.labels[0].scale.x>=1:
			push_error("Verdict fade or initial size")
			issue+=1
		result_frame(.87)
		if (hud.labels[0].scale.x>1)!=won or hud.written!=1:
			push_error("Only a successful verdict should overshoot")
			issue+=1
		result_frame(1.34)
		var note:=hud.labels[1]
		if hud.written!=2 or (not won and (note.visible_characters<=0 or note.visible_characters>=note.text.length())):
			push_error("Feedback did not follow the verdict")
			issue+=1
		var typed:=note.visible_characters
		result_frame(1.65)
		if hud.written!=2 or (not won and (note.visible_characters<=typed or note.visible_characters>=note.text.length())):
			push_error("Hint must keep typing before the first row")
			issue+=1
		for j in 3:
			result_frame(2.10+.45*j)
			var heading:=English.STAR_COUNT%mini(g.result.stars,j+1)
			if hud.written!=5+2*j or hud.labels[2].text!=heading or note.visible_characters!=-1:
				push_error("Unexpected stamp sequence at row "+str(j))
				issue+=1
			if card.get_rect()!=Rect2(30,27,566,344) or card.modulate.a<.999 or hud.labels[0].scale!=Vector2.ONE:
				push_error("Receipt layout moved during the reveal")
				issue+=1
		result_frame(3.24)
		if hud.written!=9 or hud.used!=3:
			push_error("Rating revealed before the third row settled")
			issue+=1
		result_frame(3.38)
		if hud.written!=10 or hud.used!=4 or hud.labels[9].text!=English.rating(g.result) or hud.labels[9].modulate.a>=1:
			push_error("The rating caption should fade in before the points")
			issue+=1
		var score:int=English.comment(g.result)[1]
		for point in range(1,score+1):
			result_frame(3.58+.15*(point-1))
			var value:=hud.labels[10]
			if value.text!="%d/5"%point or value.scale.x<=1 or hud.written!=11:
				push_error("Rating skipped a point or exceeded the earned score")
				issue+=1
		var final_at:=3.50+.15*(score-1)
		result_frame(final_at+.14)
		var peak:=hud.labels[10].scale.x
		var gold:=hud.patches[3].modulate.b<.75 and hud.labels[10].get_theme_color("font_color")==Color("903000")
		if gold!=(score==5):
			push_error("Perfect score highlight missing or leaked into another rating")
			issue+=1
		if peak<1.4 or (peak>1.55)!=(score==5) or hud.labels[9].scale!=Vector2.ONE or hud.patches[3].scale!=Vector2.ONE:
			push_error("Only the number should spring, with the largest peak at 5/5")
			issue+=1
		result_frame(final_at+.26)
		if hud.labels[10].scale.x>=.95:
			push_error("Numeric rating lacks compression")
			issue+=1
		result_frame(final_at+.36)
		if hud.labels[10].scale.x<=1.02 or hud.labels[10].text!="%d/5"%score or hud.used!=4:
			push_error("Missing rebound or early button")
			issue+=1
		result_frame(final_at+.62)
		var button:=hud.patches[4]
		if button.scale.x<=1 or button.scale.x>1.06 or button.modulate.a<.95 or hud.labels[10].scale!=Vector2.ONE:
			push_error("Button spring")
			issue+=1
		# Jump past the deadline to catch a missed final draw.
		result_frame(final_at+.80)
		if button.scale!=Vector2.ONE or button.get_rect()!=target or button.modulate.a<.999 or app.input.hit(target.get_center())!="primary":
			push_error("Button failed to settle")
			issue+=1
		g.pause()
		app.refresh()
		g.back()
		app.refresh()
		if card.modulate.a<.999 or button.scale!=Vector2.ONE or button.modulate.a<.999:
			push_error("Entrance replayed after pause")
			issue+=1

func test()->void:
	app=load("res://main/Main.tscn").instantiate()
	root.add_child(app)
	# The layout sweep renders hundreds of runs without real-time audio frames.
	app.set_volume(0,false)
	var g:GameFlow=app.game
	for pair in [["01","2nd Floor"],["05","3rd Floor"],["03","1st Floor"],["42","2nd Floor"],["R01","1st Floor"]]:
		if English.floor_name(Book.LEVELS[pair[0]])!=pair[1]:
			push_error("Wrong visible floor "+pair[0])
			issue+=1
	check_next_button()
	app.hud.reset_page()
	app.hud.stamps({"stars":1},344,140,26)
	if app.hud.sprites[1].modulate.a<1 or app.hud.sprites[3].modulate.a>.2 or app.hud.sprites[5].modulate.a>.2:
		push_error("Uncollected map stars should be dim")
		issue+=1
	app.hud.done()
	render()
	var screens:=["MAP","PAUSED","SETTINGS","ORDER","GARAGE"]
	for key in screens:
		g.push(key)
		render()
		g.back()
	render_tour(g)
	check_strip_receipts(g)
	check_result_motion(g)
	if g.session.coast:check_world_transitions(g)
	g.session=SessionState.new()
	for id in Book.LEVELS:
		g.choose(id)
		if g.level.id!=id:issue+=1
		render()
		g.push("ORDER")
		render()
		g.back()
		g.drive()
		render()
		var band:Array=g.goal_bands()[0]
		release_load(g,(band[0]+band[1])>>1)
		for i in 370:g.advance(false)
		render()
		var labels:=[]
		for j in app.hud.written:labels.append(app.hud.labels[j].text)
		for line in English.stamp_goals(g.level):
			if line not in labels:issue+=1
	g.special_orders=true
	for pair in [["03",150],["03",112],["05",132],["07",152]]:
		g.prepare(pair[0])
		render()
		g.push("ORDER")
		render()
		g.back()
		g.drive()
		render()
		release_load(g,pair[1])
		for j in 370:g.advance(false)
		render()
		var lines:=[]
		for j in app.hud.written:lines.append(app.hud.labels[j].text)
		for line in English.ORDER_GOALS[g.level.id]:
			if line not in lines:issue+=1
	g.special_orders=false
	# Repeat the same release points with the classic session and HUD.
	render_tour(g)
	g.session=SessionState.new()
	for id in Book.LEVELS:
		var r:=ShotSim.simulate(id,Hints.WINDOWS[id][1][0][0])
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
	g.push("GARAGE")
	for skin in SessionState.SKINS.size():
		g.session.choose_skin(skin)
		render()
		for item in app.input.items:
			if item[0]!="back" and not item[0].begins_with("skin_"):issue+=1
	g.back()
	g.push("CHALLENGE")
	render()
	g.push("CHOOSER")
	render()
	for i in app.hud.pages:
		g.page=i
		render()
	g.back()
	for dual in [false,true]:
		g.challenge("01",dual)
		for p in (2 if dual else 1):
			for n in [150,98,1]:
				g.prepare("01")
				g.drive()
				release_load(g,n)
				for k in 370:g.advance(false)
				render()
			g.primary()
			render()
		g.end_series()
		render()
	print("Rendered screens=",screen_count," failures=",issue)
	app.free()
	quit(int(issue!=0 or screen_count<42))
