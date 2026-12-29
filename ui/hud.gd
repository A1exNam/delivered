class_name DeliveryHUD
extends Paper

# Seconds on the receipt clock.
const VERDICT_AT:=.60
const MIN_MISS_VIEW:=.20
const CARD_FADE:=.36
const NOTE_AT:=1.05
const TYPE_TIME:=.75
const FIRST_ROW_AT:=NOTE_AT+TYPE_TIME+.10
const ROW_GAP:=.45
const RATING_AT:=FIRST_ROW_AT+3*ROW_GAP
const FIRST_POINT_AT:=RATING_AT+.25
const POINT_TIME:=.15
const FINAL_SPRING:=.45
const BUTTON_TIME:=.30
# Upper bound for skips, captures and returning to a completed receipt.
const RESULT_TIME:=FIRST_POINT_AT+4*POINT_TIME+FINAL_SPRING+BUTTON_TIME
var clock:=0.0
var result_age:=0.0
var duo:=false
var selected_key:="01"
var pages:=1
var confirm_action:=""
var wheel_pointer:=Line2D.new()
var wheel_style:=LabelSettings.new()
var wheel_caption:Label

func _init()->void:
	var lettering:=FontVariation.new()
	lettering.base_font=DISPLAY
	lettering.variation_transform=Transform2D(Vector2(1,.15),Vector2.DOWN,Vector2.ZERO)
	lettering.spacing_space=2
	wheel_style.font=lettering
	wheel_style.font_size=25
	wheel_style.outline_size=6
	wheel_style.outline_color=INK
	wheel_style.shadow_color=Color("102339")
	wheel_style.shadow_size=4
	wheel_style.shadow_offset=Vector2(0,2)
	wheel_pointer.points=PackedVector2Array([Vector2(0,9),Vector2(0,17)])
	wheel_pointer.width=8
	wheel_pointer.default_color=Color.WHITE
	wheel_pointer.end_cap_mode=Line2D.LINE_CAP_ROUND
	wheel_pointer.antialiased=true
	var tip:=Polygon2D.new()
	tip.polygon=PackedVector2Array([Vector2(-11,11),Vector2.ZERO,Vector2(11,11)])
	tip.antialiased=true
	wheel_pointer.add_child(tip)
	wheel_pointer.hide()
	add_child(wheel_pointer)

func reset_page()->void:
	# Return the caption to the shared label pool without its lettering.
	if wheel_caption!=null:
		wheel_pointer.hide()
		wheel_caption.label_settings=null
		wheel_caption=null
	super.reset_page()

func storage_note()->String:
	return "Saved on this device" if flow.session.persistent else "This session only"

static func button_at(score:int)->float:
	return FIRST_POINT_AT+(score-1)*POINT_TIME+FINAL_SPRING

func receipt_time(elapsed:float)->float:
	if flow.goal_met() or flow.result.reason=="crash" or flow.sim==null:return elapsed
	# Count the time the load has already spent still while confirming rest
	# or waiting for loose parts. Leave a clear view of the last landing.
	var still:=flow.sim.core.quiet*Ballistics.H
	return elapsed+minf(still,VERDICT_AT-MIN_MISS_VIEW)

func revealing_result()->bool:
	return flow.phase=="RESULT" and result_age<button_at(English.rating_points(flow.result))+BUTTON_TIME

# While the receipt is opening, a press belongs to the field. Only Pause
# can take focus or capture a pointer before the final button has settled.
func area(action:String,x:float,y:float,w:float,h:float)->void:
	if action=="pause" or not revealing_result():
		super.area(action,x,y,w,h)

func render()->void:
	reset_page()
	van_skin=flow.session.van_skin
	pages=1
	match flow.phase:
		"READY","DRIVE","FLIGHT","SETTLE","RESULT":street()
		"PAUSED":pause_menu()
		"ORDER":order_sheet()
		"SETTINGS":settings()
		"CONFIRM":
			heading(English.START_A_NEW_SERIES if confirm_action=="new" else English.LEAVE_THIS_SERIES,English.THESE_TRIES_WILL_BE_DISCARDED)
			btn("cancel",449,356,328)
			btn("confirm",831,356,328,78,true)
		"ERROR":
			heading(English.PLEASE_TRY_AGAIN,English.INVALID_ATTEMPT)
			btn("retry",640,360,340,86,true)
		"ROTATE":
			heading(English.TURN_YOUR_DEVICE_SIDEWAYS,English.YOUR_DELIVERY_IS_PAUSED)
		_:other_screens()
	done()

func other_screens()->void:
	match flow.phase:
		"MAP":route_map()
		"GARAGE":garage()
		"SUMMARY":finale()
		_:competition()

func competition()->void:
	match flow.phase:
		"CHALLENGE":challenge_menu()
		"CHOOSER":pick_challenge()
		"PASS":handoff()
		"SCORE":scoreboard()

func street()->void:
	btn("pause",1215,57,66,66,false,"","pause")
	match flow.phase:
		"READY":ready_street()
		"DRIVE":drive_prompt()
		"RESULT":result_strip()

# The first hanging target can be much closer than the first landing.
# Keep its silhouette and cable clear even before the van starts moving.
func prompt_right()->float:
	var s:=flow.level
	if s.relay.is_empty():return 1280.0
	var edge:=1280.0
	for leg in s.relay.stages:
		if leg.obstacle!="":
			edge=minf(edge,leg.prop_x+leg.lead-RelayLayout.PROP_HALF[leg.obstacle].x)
		if leg.kind=="crane":
			edge=minf(edge,leg.x-RelayLayout.TRAVEL.crane-leg.span*.5)
	return edge-BrakeRun.road_offset(s)-WorldView.CAMERA_X-16

func street_line(value:String,x:float,y:float,width:float,fs:int,heading_text:=false)->Label:
	var night:=Coast.hour(flow.level.id)==2
	if flow.session.coast:
		var chapter:=TravelArt.chapter(flow.level.id)
		if chapter!=0:night=chapter in TravelArt.DARK_SKY
	width=minf(width,prompt_right()-x)
	return text_at(value,x+width*.5,y,width,fs,night,false,true,DISPLAY if heading_text else UI_FONT)

func stop_name(spec:LevelSpec)->String:
	return TravelNames.title(spec,flow.session.coast)

func goods_name(spec:LevelSpec)->String:
	return TravelNames.goods(spec,flow.session.coast)

func parcel_icon(spec:LevelSpec,x:float,y:float,extent:float)->void:
	# Next and the route map may preview a different world than the street.
	self.travel.select(TravelArt.chapter(spec.id) if flow.session.coast else 0,TravelArt.SetType.ICON,spec.id)
	cargo_icon(spec.cargo,x,y,extent)

func ready_tour()->void:
	var s:=flow.level
	btn("routes",111,57,158,66,false,"Levels","routes",25)
	var fresh:=s.id=="01" and flow.session.main_count==0
	if fresh:
		pic("coast/title",311,155,560,67)
		street_line("Deliver the cake to the "+English.floor_name(s),36,217,604,32)
	else:
		street_line("#"+flow.session.number(s.id)+"   "+stop_name(s),31,141,554,59,true)
		var goal:="Aim for the "+English.floor_name(s)
		if TourGoals.task(s.id)!="learn":goal=English.delivery_goal(s)
		if s.id=="27":goal="Deliver to the upper pool"
		if s.id=="42":goal="Catch the moving bus"
		street_line(goal,34,197,528,31)
	brake_instructions(282.0 if fresh else 262.0)

func brake_instructions(y:float,cue:=false)->void:
	# Leave the top of the cake and the tallest balloons clear at rest.
	var prompt:="Tap to brake" if router.touch else "Click or press Space"
	var driving:=flow.phase=="DRIVE"
	# The map and the classic campaign use different orders for the same addresses.
	var number:=flow.session.number(flow.level.id)
	var teach_wheel:=flow.mode=="campaign" and number.is_valid_int() and int(number)<=5
	var width:=minf(456,prompt_right()-29)
	var x:=29+width*.5
	paper(x,y,width,104 if driving else 84,"button_primary")
	text_at("Brake now!" if cue else prompt,x,y-18,width-30,35 if driving else 30,true,true)
	text_at("Aim for green" if teach_wheel else "Front wheel on green",x,y+20,width-30,24,true)
	if teach_wheel:wheel_hint()

func wheel_hint()->void:
	var zone:=flow.road.zone
	var x:=zone.focus-WorldView.CAMERA_X
	var bottom:=WorldView.ROAD_TOP+WorldView.STRIP_HEIGHT
	var approach:=smoothstep(0.0,1.0,zone.strength(flow.tick))
	var caption_y:=bottom+39
	wheel_pointer.position=Vector2(x,bottom+3)
	wheel_pointer.show()
	wheel_caption=text_at("Front wheel here",x,caption_y,232,wheel_style.font_size,true,false,false,wheel_style.font)
	wheel_caption.label_settings=wheel_style
	wheel_style.font_color=Color("ffda4a").lerp(Color("fffbee"),approach)
	var size:=15.0+10*approach
	for side in [-1,1]:
		pic("fx/glint",x+side*(119+approach*7),caption_y+side*5,size,size,side*approach*24).modulate=Color("ffe16d")

func ready_street()->void:
	if flow.on_tour():
		ready_tour()
		return
	var s:=flow.level
	var series:=flow.mode=="series"
	brake_instructions(257)
	btn("routes" if not series else "stop",115,65,177,78,false,English.COPY.routes if not series else English.COPY.stop,"routes" if not series else "")
	btn("order",357,65,273,78,false,"#%s   %s"%[flow.session.number(s.id),stop_name(s)],"",24)
	if s.id=="01" and flow.attempt_id==0 and not series:
		street_line(English.TITLE,28,141,195,30,true)
	street_line(English.ORDER_PROMPT[s.id] if flow.special_order() else English.delivery_goal(s),30,192,616,29,true)
	if series:
		paper(547,421,478,170)
		text_at(English.PLAYER_TRIES%(flow.series.player+1) if flow.series.duel else English.ATTEMPTS,547,369,430,23)
		text_at(goods_name(s),547,418,441,34,false,true)
		text_at(English.delivery_goal(s) if flow.session.coast and TravelArt.chapter(s.id)>0 else English.TASKS[s.cargo.id],547,471,445,23)
	elif s.letter!="":
		paper(455,379,364,82)
		text_at(s.letter,455,379,338,24)

func drive_prompt()->void:
	var s:=flow.level
	var goal:=goods_name(s) if flow.session.coast and not s.id.begins_with("R") else English.drive_goal(s)
	if flow.special_order():goal=English.ORDER_PROMPT[s.id]
	if s.id=="01":goal="Deliver the cake"
	if s.id=="27":goal="Deliver to the upper pool"
	if s.id=="42":goal="Catch the moving bus"
	brake_instructions(90,flow.brake_cue())
	street_line(English.floor_name(s)+"  •  "+goal,33,188,605,30,true)
	if flow.mode=="series":
		for i in 3:pic("ui/dot",49+37*i,234,21,21,0,1.0 if i<=flow.series.shots[flow.series.player].size() else .21)

func brake_advice()->String:
	var shot:=flow.result
	if shot.reason=="crash":return "Brake sooner to avoid the crash."
	var zone:=flow.road.zone
	var press:int=shot.get("brake_tick",shot.n)
	if press<zone.middle:
		var near:=press+7>=(zone.early if zone.classic else zone.entry)
		return English.SLIGHTLY_LATER if near else English.LATER
	var near_end:=press-7<=(zone.late if zone.classic else zone.middle+zone.half_time)
	return English.SLIGHTLY_EARLIER if near_end else English.EARLIER

func result_strip()->void:
	if result_age<VERDICT_AT:return
	var r:=flow.result
	var won:=flow.goal_met()
	var series:=flow.mode=="series"
	result_title(r,won)
	if result_age<NOTE_AT:return
	var review:=English.comment(r)
	result_feedback(r,won,series,review[0])
	if result_age<FIRST_ROW_AT:return
	result_rows(r)
	if result_age<RATING_AT:return
	result_rating(r,review[1])
	var since_button:=result_age-button_at(review[1])
	if since_button>=0:result_buttons(r,won,series,since_button)

func result_title(r:Dictionary,won:bool)->void:
	var elapsed:=result_age-VERDICT_AT
	var card:=cursor()
	paper(313,199,566,344)
	var verdict:=English.DELIVERED if won else English.MISSED
	if flow.on_tour() or flow.special_order():verdict=English.TOUR_MISSES.get(r.reason,verdict)
	if r.reason=="no_bounce":verdict=English.NO_BOUNCE
	if r.reason=="crash":verdict="Crashed!"
	if r.stars==3:verdict="Perfect!"
	var title:=cursor()
	text_at(verdict,172,72,234,45,false,true,true).add_theme_color_override("font_color",Color("007e79") if won else Color("ce3245"))
	if elapsed<.45:
		var zoom:=lerpf(.88,1,smoothstep(0,.39,elapsed))
		if won:zoom=.78+.31*smoothstep(0,.27,elapsed)-.09*smoothstep(.27,.45,elapsed)
		reveal(title,0,1,zoom,Vector2(172,72))
		reveal(card,0,smoothstep(0,CARD_FADE,elapsed))

func result_feedback(r:Dictionary,won:bool,series:bool,comment:String)->void:
	var quote:String=TravelNames.REPLIES.get(r.id,comment) if flow.session.coast and won and r.stars>=2 else comment
	var note:="“"+quote+"”"
	if r.get("new_skin","")!="":
		note=r.new_skin+(" and a new driver unlocked!" if r.reward else " unlocked in Garage!")
	elif r.get("reward",false):note="New driver in Garage!"
	elif r.reason=="crash":note=brake_advice()
	elif r.reason=="no_bounce":note=English.HIT_AWNING
	elif not won and not series:note=brake_advice()
	elif flow.special_order() and r.id=="05" and r.stars==3:note=English.THREE_FLOORS
	elif flow.special_order() and r.id=="07" and r.stars==3:note=English.CUP_SAVED
	elif flow.level.cargo.id=="CF":note=English.fact(r,true)
	elif series:note=English.TRY_COUNT%flow.series.shots[flow.series.player].size()
	var feedback:=text_at(note,313,121,512,26,false,not won,true)
	# Size the whole sentence once. Only the launch hint is typed.
	if not won and not series:
		if result_age<NOTE_AT+TYPE_TIME:
			feedback.visible_characters=ceili(note.length()*(result_age-NOTE_AT)/TYPE_TIME)
	else:
		feedback.modulate.a=smoothstep(NOTE_AT,NOTE_AT+.42,result_age)

func result_rows(r:Dictionary)->void:
	var elapsed:=result_age-FIRST_ROW_AT
	var rows:=mini(3,1+floori(elapsed/ROW_GAP))
	var panel:=cursor()
	paper(313,256,536,203,"panel")
	var steps:=flow.receipt_checks()
	var caption:=English.STAR_COUNT if flow.session.coast else English.STAMP_COUNT
	var heading_text:=caption%steps.slice(0,rows).count(true)
	text_at(heading_text,313,181,492,23,false,true,true)
	if elapsed<.25:reveal(panel,0,smoothstep(0,.25,elapsed))
	var details:=stamp_details()
	var titles:Array=details[0]
	var goals:Array=details[1]
	for j in rows:
		var y:=227+50*j
		var row:=cursor()
		var local_time:=elapsed-ROW_GAP*j
		var row_opacity:=smoothstep(0,.27,local_time)
		var earned:bool=steps[j]
		var pulse:=sin(clampf(local_time/.38,0,1)*PI) if earned else 0.0
		var size:=37.0*(.80+.20*row_opacity)+8*pulse*pulse
		if not earned:
			pic("ui/heart_plate",86,y,size,size).modulate=Color("ffd8cd")
			pic("ui/close",86,y,size*.73,size*.73)
		else:stamp(r,j,86,y,size)
		text_at(titles[j],178,y,120,21,false,true,true)
		text_at(goals[j],400,y,324,21,false,false,true)
		if row_opacity<1:reveal(row,-14*(1-row_opacity),row_opacity)

# Only the number scales. The last point springs past full size, compresses
# and rebounds once, keeping the caption and score plate stationary.
static func point_scale(elapsed:float,points:int,score:int)->float:
	if points<score:
		var bump:=sin(PI*clampf(elapsed/POINT_TIME,0,1))
		return 1+.17*bump*bump
	if elapsed>=FINAL_SPRING:return 1.0
	var peak:=1.65 if score==5 else 1.45
	if elapsed<.14:return lerpf(.56,peak,smoothstep(0,.14,elapsed))
	if elapsed<.26:return lerpf(peak,.86,smoothstep(.14,.26,elapsed))
	if elapsed<.36:return lerpf(.86,1.08,smoothstep(.26,.36,elapsed))
	return lerpf(1.08,1,smoothstep(.36,FINAL_SPRING,elapsed))

func result_rating(r:Dictionary,score:int)->void:
	var rating:=cursor()
	text_at(English.rating(r),380,71,170,22)
	var badge:=paper(521,72,98,55,"panel")
	var elapsed:=result_age-FIRST_POINT_AT
	if elapsed<0:
		reveal(rating,0,smoothstep(RATING_AT,FIRST_POINT_AT,result_age))
		return
	# Derive the count from elapsed time so a dropped frame or a skip always
	# lands on the actual rating without replaying intermediate points.
	var points:=mini(score,1+floori(elapsed/POINT_TIME))
	var value:=cursor()
	var digits:=text_at("%d/5"%points,521,71,86,34,false,true)
	digits.oversampling_with_scale=OVERSAMPLING_WITH_SCALE_ENABLED
	var since_point:=elapsed-(points-1)*POINT_TIME
	if points==5:
		# A flash at the peak leaves a permanent gold badge. Neither
		# the adjacent caption nor the lower scores change colour.
		var flash:=sin(PI*clampf(since_point/.30,0,1))
		badge.modulate=Color(1.15,.88,.29).lerp(Color(1.15,1.04,.62),flash)
		digits.add_theme_color_override("font_color",Color("903000"))
	var zoom:=point_scale(since_point,points,score)
	if zoom!=1.0:reveal(value,0,1,zoom,Vector2(521,71))

func result_buttons(r:Dictionary,won:bool,series:bool,elapsed:float)->void:
	var controls:=cursor()
	if series:
		var pass_turn:bool=flow.series.shots[flow.series.player].size()==3
		var turn:String=English.COPY.results if flow.series.finished else (English.PASS if pass_turn else English.COPY.turn)
		btn("primary",201,632,342,88,true,turn,"",33)
		btn("stop",494,632,214,86)
	elif won and r.ending=="" and not flow.level.id.begins_with("R"):
		next_button(flow.session.level_for(flow.next_order()))
	else:
		var primary:String=English.COPY.back if won else English.COPY.retry
		if r.ending!="":primary=English.COPY.summary
		btn("primary",201,632,342,88,true,primary,"",33)
	if flow.session.coast and not series:
		var income:int=r.get("coins",0)
		var total:=flow.session.coins()
		var can_widen:=total>=DeliveryRules.PRICE and flow.session.brake_rank<DeliveryRules.MAX_RANK
		if income>0 or can_widen:
			coin(422,642,40)
			if income>0:
				text_at("+%d coins"%income,516,629,141,25,true,true)
				text_at("%d total"%total,516,656,141,21,true)
			else:text_at("%d coins"%total,516,640,141,24,true,true)
		if can_widen:
			var height:=108 if won and r.ending=="" and not flow.level.id.begins_with("R") else 88
			button_base("buy_strip",723,632,238,height)
			text_at("Widen strip",723,616,209,29,false,true)
			text_at("%d coins"%DeliveryRules.PRICE,723,649,209,23)
	if elapsed<BUTTON_TIME:
		var progress:=elapsed/BUTTON_TIME
		var remaining:=pow(1-progress,3)
		var spring:=sin(PI*progress)
		var zoom:=1-.10*remaining+(.046 if won else .028)*spring*spring
		reveal(controls,0,smoothstep(0,.55,progress),zoom,Vector2(313 if series else 201,632))

func next_button(item:LevelSpec)->void:
	# Align both lines to the thumbnail, including for short stop names.
	button_base("primary",201,632,342,108,true)
	paper(90,632,72,72)
	parcel_icon(item,90,632,51)
	text_at("Next #"+flow.session.number(item.id),224,615,162,32,true,true,true)
	text_at(stop_name(item),224,649,162,22,true,false,true)
	pic("ui/arrow_right",336,632,35,35,0,1,12)

func pause_menu()->void:
	# Resume also serves as Back. Keyboard focus follows the visible column.
	heading(English.PAUSED,"#"+flow.session.number(flow.level.id)+"   ·   "+stop_name(flow.level)+"   /   "+goods_name(flow.level),false)
	var choices:=["resume","restart","settings","routes","garage"]
	if flow.mode=="series":
		choices=["resume","series_restart","settings","stop"]
	elif flow.can_request_hint():choices.insert(2,"hint")
	var spacing:=90 if choices.size()==6 else 100
	for i in choices.size():
		btn(choices[i],640,200+i*spacing,436,78,i==0)

func settings()->void:
	heading(English.COPY.settings,storage_note())
	var value:int=flow.session.settings.volume
	var track:=InputRouter.SLIDER
	var mid:=track.get_center()
	var x:=lerpf(track.position.x,track.end.x,value*.01)
	paper(640,307,738,231)
	pic("ui/music",364,251,45,45)
	text_at("Volume",509,251,220,38,false,true,true)
	text_at(str(value)+"%",868,250,146,42,false,true).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	# The thumb extends past the track at 0% and 100%.
	area("volume",mid.x,mid.y,track.size.x+56,track.size.y)
	pic("world/lane_mark",mid.x,mid.y,track.size.x,14).modulate=Color("c5dcdb")
	if value>0:pic("world/lane_mark",(track.position.x+x)*.5,mid.y,x-track.position.x,14).modulate=Color("008984")
	var size:=52 if focus=="volume" or active=="volume" or over=="volume" else 45
	pic("ui/heart_plate",x,mid.y,size,size).modulate=INK
	pic("ui/heart_plate",x,mid.y,size-10,size-10).modulate=Color("ffcf39")

func stamp_details()->Array:
	if not flow.road.zone.classic:return [["Delivery","Precision","Perfect"],["Stop inside the strip.","Reach yellow or green.","Stop on green."]]
	var titles:Array=English.ORDER_LABELS[flow.level.id] if flow.special_order() else English.STAMP_LABELS
	return [titles,English.stamp_goals(flow.level,flow.special_order())]

func order_sheet()->void:
	var s:=flow.level
	heading("#"+flow.session.number(s.id)+"   "+stop_name(s),flow.session.route_name(flow.session.block(s)))
	paper(640,354,1050,361)
	parcel_icon(s,306,337,217)
	text_at(goods_name(s)+"   →   "+English.floor_name(s),792,255,620,40,false,true)
	var goals:Array=stamp_details()[1]
	for j in 3:
		stamp({"stars":3},j,486,326+65*j,48)
		text_at(goals[j],813,326+65*j,580,28,false,false,true)
	btn("back_order",640,622,292,83,true,English.COPY.back)

func route_map()->void:
	var archive:=flow.tab==1
	var p:=flow.page
	var ss:=flow.session
	pages=1 if archive else int(ss.stop_count()/10.0)
	heading(English.COPY.neighbors if archive else English.COPY.routes)
	text_at(English.RETURN_DELIVERIES if archive else English.MAP_PROGRESS,640,111,590,24)
	if archive or ss.replies:btn("main" if archive else "neighbors",1130,64,226)
	for row in 2:
		var y:=244+row*193
		var title:String=(English.RETURN_FIRST if row==0 else English.RETURN_SECOND) if archive else ss.route_name(p*2+row)
		text_at(title,640,y-91,944,26,false,true)
		for j in 5:
			var id:String="R%02d"%(1+5*row+j) if archive else ss.address(1+p*10+5*row+j)
			var display:=ss.number(id)
			var x:=178+231*j
			if not ss.can_play(id):
				paper(x,y,215,140,"pressed")
				text_at(display,x,y-21,180,35,false,true)
				text_at(English.LOCKED if archive else English.FINISH_LEVEL%(int(display)-1),x,y+26,189,22)
				continue
			var action:="choose_"+id
			var item:LevelSpec=flow.session.level_for(id)
			var selected:=id==ss.recommended or (archive and id in ss.replies and not id in ss.solved)
			paper(x,y,215,140,"button_secondary",1,.83 if over==action or active==action else 1.0)
			if selected:paper(x,y,217,144,"frame")
			parcel_icon(item,x+32,y-20,67)
			text_at(display,x-49,y-29,87,37,false,true)
			stamps(ss.best.get(id,{}),x-44,y+8,26)
			var name_text:=stop_name(item)
			if archive and id in ss.replies and not id in ss.solved:
				name_text=English.DISPATCHER_PICK if ss.replies[id]=="" else English.NEW_FROM+ss.number(ss.replies[id])
			if archive and id in ss.solved:name_text=English.SOLVED_ID+id
			text_at(name_text,x,y+44,192,21)
			area(action,x,y,216,140)
	if not archive:
		if p>0:btn("prev_page",187,108,78,76,false,"","arrow_left")
		if p<pages-1:btn("next_page",953,108,78,76,false,"","arrow_right")
	btn("map_resume",171,580,268,78,true,English.RESUME+ss.number(ss.recommended))
	btn("garage",475,580,271)
	btn("challenge",782,580,271)
	btn("summary" if ss.endings else "settings",1092,580,271)
	if ss.coast and flow.mode=="campaign":
		coin(103,668,40)
		text_at("%d coins"%ss.coins(),211,668,155,26,false,true,true)
		text_at("Brake strip",390,668,176,27,false,true)
		for i in DeliveryRules.MAX_RANK:
			var filled:=i<ss.brake_rank
			pic("world/lane_mark",514+29*i,668,23,17).modulate=Color("008984" if filled else "bdcccf")
		text_at("%d / 8"%ss.brake_rank,797,668,81,26,false,true)
		if ss.brake_rank==DeliveryRules.MAX_RANK:text_at("Fully upgraded",1046,668,315,27,false,true)
		elif ss.coins()>=DeliveryRules.PRICE:btn("buy_strip",1046,668,344,66,true,"Widen  •  %d coins"%DeliveryRules.PRICE,"",24)
		else:text_at("%d more coins to widen"%(DeliveryRules.PRICE-ss.coins()),1046,668,356,24)
	else:text_at(storage_note(),640,666,974,24)

func coin(x:float,y:float,size:float)->void:
	pic("ui/heart_plate",x,y+size*.06,size,size).modulate=Color("dc7620")
	pic("ui/heart_plate",x,y,size,size).modulate=Color("ffce37")
	pic("ui/heart_plate",x,y,size*.71,size*.71).modulate=Color("f19614")
	pic("ui/star",x,y,size*.58,size*.58)

func garage()->void:
	var ss:=flow.session
	driver_skin=ss.driver
	self.travel.select(TravelArt.chapter(flow.level.id) if ss.coast else 0,TravelArt.SetType.GARAGE)
	var names:Array=SessionState.DRIVERS if not self.travel.number else TravelNames.DRIVERS[self.travel.number-1]
	heading(English.COPY.garage)
	pic("pier/bay",296,365,480,405)
	var first:=next
	van(640,1.3,-1,false,true)
	var zoom:=1.68
	var placement:=Transform2D(0,Vector2.ONE*zoom,0,Vector2(296,507)-Vector2(640,611)*zoom)
	for i in range(first,next):sprites[i].transform=placement*sprites[i].transform
	text_at(SessionState.SKINS[van_skin]+"  •  "+names[driver_skin],296,611,474,30,false,true)
	paper(897,365,663,405)
	text_at("Vans",734,199,280,32,false,true,true)
	var cleared:="%d levels cleared"%ss.main_count
	if ss.main_count==1:cleared="1 level cleared"
	text_at(cleared,1050,199,300,24,false,true).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	for i in SessionState.SKINS.size():
		var x:=669+i*152
		var selected:=i==van_skin
		var locked:=not ss.skin_available(i)
		var key:="skin_"+str(i)
		var hover:=key==over and not locked
		paper(x,296,144,139,"pressed" if locked else "button_secondary",1,.94 if hover else 1.0)
		if selected:paper(x,296,148,143,"frame")
		if not locked:area(key,x,296,144,139)
		var start:=cursor()
		thumbnail(i,x,266,.51 if hover else .47)
		if locked:reveal(start,0,.68)
		text_at(SessionState.SKINS[i],x,312,134,22,false,true)
		if locked:
			text_at("Level %d"%SessionState.SKIN_LEVELS[i],x,340,122,20)
		elif selected:
			pic("ui/check",x,340,29,29)
		else:
			text_at("Select",x,340,121,20,false,true).add_theme_color_override("font_color",Color("007e79"))
	pic("world/lane_mark",897,382,597,3).modulate=Color("daebe8")
	text_at("Driver",727,409,266,32,false,true,true)
	for i in SessionState.DRIVERS.size():
		var x:=646+i*100
		var threshold:int=SessionState.DRIVER_LEVELS[i]
		var locked:=threshold>ss.main_count
		var key:="driver_"+str(i)
		if not locked:area(key,x,492,93,119)
		if driver_skin==i:
			pic("ui/heart_plate",x,477,86,86).modulate=INK
			pic("ui/heart_plate",x,477,78,78).modulate=Color("ffdf75")
		else:pic("ui/heart_plate",x,477,79,79).modulate=Color("dfedea" if locked else "b9e8e7")
		var size:=74 if key==over and not locked else 67
		pic(courier(i),x,477,size,size*.89 if self.travel.number else float(size),0,.65 if locked else 1.0)
		var title:String="Level "+str(threshold) if locked else names[i]
		text_at(title,x,537,94,21,false,driver_skin==i)

func finale()->void:
	var ss:=flow.session
	var keys:=ss.endings.keys()
	pages=keys.size()
	var key:String=keys[flow.page]
	var r:Dictionary=ss.endings[key]
	var count:=ss.stop_count()
	var total:=count*3+30
	var title:="All %d delivered!"%count if key=="campaign" else "%d stars • Legend"%total
	heading(title,"%d/%d deliveries    ·    %d/%d stars"%[ss.main_count,count,ss.main_sum+ss.reply_sum,total])
	parcel_icon(flow.session.level_for(r.id),640,351,264)
	paper(640,351,700,390,"frame_ribbon")
	if pages>1:
		btn("prev_page",177,355,90,79,false,"","arrow_left")
		btn("next_page",1103,355,90,79,false,"","arrow_right")
	btn("run",330,630,278,85,true)
	btn("routes",640,630,278)
	btn("challenge",950,630,278)

func challenge_menu()->void:
	var day:=Challenges.utc()
	var daily:=Challenges.daily(day)
	var address:String=selected_key
	var lvl:LevelSpec=flow.session.level_for(address)
	heading(English.COPY.challenge,English.SERIES_RULES)
	paper(401,356,701,414)
	btn("solo",237,211,297,82,not duo)
	btn("duel",564,211,320,82,duo)
	parcel_icon(lvl,182,367,146)
	text_at(stop_name(lvl),495,301,423,34,false,true)
	text_at("#"+flow.session.number(address)+"   ·   "+goods_name(lvl),498,359,422,24)
	text_at(English.delivery_goal(lvl),498,414,422,23)
	btn("choose",401,502,399)
	paper(1006,356,443,414)
	text_at(English.DAILY_DELIVERY if day>=0 else English.FALLBACK,1006,204,406,34,false,true)
	var daily_id:String=daily
	var dl:LevelSpec=flow.session.level_for(daily_id)
	text_at(stop_name(dl),1006,260,404,26)
	parcel_icon(dl,1006,348,104)
	if day in flow.session.day_records:
		var record:Array=flow.session.day_records[day]
		text_at(English.DAY_RECORD%[record[0].stars,record[1].stars],1006,438,396,24)
	elif day>=0:
		var tomorrow:=Challenges.daily(day+1)
		var next_lvl:LevelSpec=flow.session.level_for(tomorrow)
		text_at(English.TOMORROW,970,438,190,24)
		parcel_icon(next_lvl,1107,438,46)
	if flow.session.can_play(daily):
		btn("daily",1006,505,368,76,false,English.PLAY_DAILY if day>=0 else English.FALLBACK_PLAY)
	else:text_at(English.LOCKED+"   ·   #"+flow.session.number(daily_id),1006,505,394,25,false,true)
	btn("launch",640,633,486,91,true,English.START_DUEL if duo else English.START_SERIES)

func pick_challenge()->void:
	heading(English.CHOOSE_A_CHALLENGE,English.CHOOSE_ANY)
	var choices:=Book.LEVELS.keys()
	if flow.session.coast:choices=Coast.STOPS+flow.session.replies.keys()
	var unlocked:=choices.filter(flow.session.can_play)
	pages=ceili(float(unlocked.size())/8)
	for k in 8:
		var index:=flow.page*8+k
		if index>=unlocked.size():break
		var id:String=unlocked[index]
		var lvl:LevelSpec=flow.session.level_for(id)
		var name_text:=stop_name(lvl)
		var x:=340+600*(k%2)
		var y:=206+110*floori(k/2.0)
		var action:="pick_"+id
		paper(x,y,577,96,"button_secondary",1,.84 if action==over else 1.0)
		parcel_icon(lvl,x-221,y,69)
		text_at(flow.session.number(id)+"    "+name_text,x+38,y,438,26,false,true)
		area(action,x,y,577,96)
	pager(flow.page,pages,644)

func handoff()->void:
	paper(640,360,1380,820,"panel")
	pic("ui/challenge",640,171,122,122)
	text_at(English.PASS_TO_PLAYER%(1+flow.series.player),640,311,1087,54,false,true)
	text_at(English.HANDOFF,640,390,1091,30)
	btn("pass",640,520,337,92,true,English.COPY.pass)
	btn("stop",640,638,331)

func scoreboard()->void:
	var group_run:=flow.series
	var duel:=group_run.duel
	var winner:=group_run.winner()
	var title:=English.DRAW if winner<0 else English.PLAYER_WINS%(winner+1)
	if not duel:title=English.BEST_OF_THREE
	heading(title,English.WHY[group_run.reason()] if duel else stop_name(flow.level))
	for j in (2 if duel else 3):
		var r:Dictionary=group_run.best(j) if duel else group_run.shots[0][j]
		var x:=340+600*j if duel else 240+400*j
		var w:=551 if duel else 374
		paper(x,354,w,401)
		var caption:=English.PLAYER%(j+1) if duel else English.TRY%(j+1)
		if not duel and r.number==group_run.best(0).number:caption+=English.BEST_BADGE
		text_at(caption,x,193,w-20,28,false,true)
		if flow.session.coast:
			text_at(English.ZONE_NAMES[r.stars],x,302,w-40,41,false,true)
			text_at(English.STAR_COUNT%r.stars,x,365,w-32,26)
		else:
			text_at(English.STAMPS[r.stars],x,302,w-40,41,false,true)
			text_at(English.fact(r),x,365,w-32,26)
		stamps(r,x,465,52)
	btn("rematch",431,634,371,90,true)
	btn("exit_series",853,634,391,90,false,English.COPY.exit_series)
