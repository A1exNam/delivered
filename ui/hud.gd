class_name DeliveryHUD
extends Paper

var clock:=0.0
var result_age:=0.0
var release:=false
var duo:=false
var selected_key:="01"
var pages:=1
var confirm_action:=""

func storage_note()->String:
	return "Saved on this device" if flow.session.persistent else "This session only"

func render()->void:
	reset_page()
	paint_job=flow.session.paint_job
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
	btn("pause",1199,57,79,78,false,"","pause")
	match flow.phase:
		"READY":ready_street()
		"DRIVE":drive_prompt()
		"FLIGHT":
			if flow.can_rescue():
				var pct:=1.0-float(flow.sim.step_count)/AirMail.FIRE
				var caption:="Tap to save!" if router.touch else ("Space to save!" if router.key_mode else "Click to save!")
				if flow.armed:caption="Boost!"
				paper(260,129,413,108,"button_primary" if not flow.armed else "receipt")
				text_at(caption,260,113,380,44,not flow.armed,true)
				pic("world/lane_mark",81+179*pct,150,358*pct,9).modulate=Color("ffda43")
		"RESULT":result_strip()

func headline(value:String,x:float,y:float,width:float,fs:int,fill:Color,tilt:=0.0)->Label:
	var label:=text_at(value,x,y,width,fs,true,true)
	label.pivot_offset=label.size*.5
	label.rotation=tilt
	label.add_theme_color_override("font_color",fill)
	label.add_theme_color_override("font_outline_color",INK)
	label.add_theme_color_override("font_shadow_color",INK)
	label.add_theme_constant_override("outline_size",maxi(6,roundi(fs/9.0)))
	label.add_theme_constant_override("shadow_offset_y",maxi(3,roundi(fs/14.0)))
	return label

func star_count(x:float,y:float)->void:
	paper(x,y,132,70)
	pic("ui/star",x-31,y-4,49,49,-10)
	text_at(str(flow.session.stars.size()),x+24,y-3,60,36,false,true)

func ready_tour()->void:
	var s:=flow.level
	btn("routes",109,54,168,72,false,"Levels","routes",25)
	star_count(281,54)
	var fresh:=s.id=="01" and flow.session.main_count==0
	if fresh:
		headline("DELIVERED!",331,149,613,106,Color("ffda43"),-.053)
		headline("Hit the star on the way to 3B",323,219,588,34,Color("fffbed"))
	else:
		headline("#"+flow.session.number(s.id)+"   "+s.title,292,141,537,66,Color("ffda43"),-.032)
		var goal:="Aim for "+s.goal+"  •  Grab the star"
		if flow.special_order():goal=English.ORDER_PROMPT[s.id]
		if s.id=="27":goal="Bounce into the upper pool"
		if s.id=="42":goal="Catch the moving bus"
		if s.id=="35":goal="Bounce to play three notes"
		headline(goal,279,202,498,32,Color("fffbed"))
	var cx:=328.0 if fresh else 240.0
	var cy:=281.0 if fresh else 266.0
	paper(cx,cy,389,80,"button_primary")
	text_at("Hold to drive" if router.touch else "Hold mouse or Space",cx,cy-4,369,34,true,true)

func ready_street()->void:
	if flow.on_tour():
		ready_tour()
		return
	var s:=flow.level
	var series:=flow.mode=="series"
	var prompt:=English.TAP_TO_DRIVE if router.touch else English.CLICK_OR_SPACE_TO_DRIVE
	paper(230,265,402,76,"button_primary")
	text_at(prompt,230,265,366,29,true,true)
	btn("routes" if not series else "stop",115,65,177,78,false,English.COPY.routes if not series else English.COPY.stop,"routes" if not series else "")
	btn("order",357,65,273,78,false,"#%s   %s"%[flow.session.number(s.id),s.title],"",24)
	if s.id=="01" and flow.attempt_id==0 and not series:
		text_at(English.TITLE,125,141,195,30,false,true).rotation=-.048
	heart(51,192,43)
	text_at(English.ORDER_PROMPT[s.id] if flow.special_order() else English.delivery_goal(s),366,192,560,29,false,true,true)
	if series:
		paper(547,397,478,170)
		text_at(English.PLAYER_TRIES%(flow.series.player+1) if flow.series.duel else English.ATTEMPTS,547,345,430,23)
		text_at(s.cargo.title,547,394,441,34,false,true)
		text_at(English.TASKS[s.cargo.id],547,447,445,23)
	elif s.letter!="":
		paper(546,400,499,100)
		text_at(s.letter,546,400,464,25)

func drive_prompt()->void:
	var series:=flow.mode=="series"
	var bands:=flow.guide_ranges()
	var s:=flow.level
	if flow.on_tour():
		var msg:="Release" if release else ("Tap" if router.touch else ("Press Space" if router.key_mode else "Click"))
		var command:=msg+" to launch"
		var aim:=flow.lined_up()
		if aim:command=msg+" now!"
		var goal:String=English.ORDER_PROMPT[s.id] if flow.special_order() else English.drive_goal(s)
		if s.id=="01":goal="Line up the dots with the star"
		if s.id=="27":goal="Bounce the duck into the top pool"
		if s.id=="35":goal="Play a tune on the way up"
		if s.id=="42":goal="Get the pizza onto the bus"
		paper(218,61,380,82,"button_primary")
		text_at(command,218,57,361,42 if aim else 36,true,true)
		headline(s.goal+"   "+goal,358,134,675,32,Color("ffde47") if aim else Color.WHITE)
		return
	if not series:
		heart(53,48,38)
		var goal:String=English.ORDER_PROMPT[s.id] if flow.special_order() else English.drive_goal(s)
		if s.id=="01" and bands.is_empty():goal=English.TASKS[s.cargo.id]
		text_at(s.goal+"   "+goal,440,48,705,28,false,true,true)
	if not bands.is_empty():
		var a:Array=bands[0]
		var prompt:=English.TAP_TO_BRAKE if router.touch else English.CLICK_OR_SPACE_TO_BRAKE
		if flow.tick>=a[0] and flow.tick<=a[1] and a.size()==2:prompt=English.BRAKE
		if flow.tick<=a[1] and a.size()==2:
			var fs:=32
			if prompt==English.BRAKE and not flow.session.settings.reduced:fs+=roundi(5*sin(PI*(flow.tick-a[0])/maxf(1,a[1]-a[0])))
			paper(263,120,419,77,"button_primary")
			text_at(prompt,263,120,388,fs,true,true)
	if series:
		for i in 3:pic("ui/dot",49+37*i,51,21,21,0,1.0 if i<=flow.series.shots[flow.series.player].size() else .21)

func brake_advice()->String:
	var n:int=flow.result.n
	if n<0:return English.BRAKE_AGAIN
	var band:=flow.closest_band(Ballistics.wheel(n))
	if n<band[0]:return English.SLIGHTLY_LATER if band[0]-n<=7 else English.LATER
	return English.SLIGHTLY_EARLIER if n-band[1]<=7 else English.EARLIER

func result_strip()->void:
	var r:=flow.result
	var won:=flow.goal_met()
	var series:=flow.mode=="series"
	var review:=English.comment(r)
	paper(313,199,566,344)
	for skin in r.skins:
		if skin>=10:paper(313,199,574,352,["frame_corners","frame_perforated","frame_double","frame_ribbon"][skin-10])
	var verdict:=English.DELIVERED if won else English.MISSED
	if r.reason=="no_bounce":verdict=English.NO_BOUNCE
	if r.stars==3:verdict="Perfect!"
	text_at(verdict,172,72,234,45,false,true,true).add_theme_color_override("font_color",Color("007e79") if won else Color("ce3245"))
	text_at(English.rating(r),382,71,175,23,false,true)
	paper(525,75,96,58,"button_primary")
	text_at("%d/5"%review[1],525,72,88,34,true,true)
	var note:String="“"+review[0]+"”"
	if r.get("new_paint",false):note=flow.session.paint_name()+" paint unlocked!"
	elif flow.armed and won:note="Saved in midair!"
	elif r.reason=="no_bounce":note=English.HIT_AWNING
	elif not won and not series:note=brake_advice()
	elif flow.special_order() and r.id=="05" and r.stars==3:note=English.THREE_FLOORS
	elif flow.special_order() and r.id=="07" and r.stars==3:note=English.CUP_SAVED
	elif flow.level.cargo.id=="CF":note=English.fact(r,true)
	elif series:note=English.TRY_COUNT%flow.series.shots[flow.series.player].size()
	elif r.get("route_done",false):note=English.REWARD%Book.REWARDS[flow.session.block(flow.level)]
	text_at(note,313,121,512,26,false,not won,true)
	paper(313,255,540,207,"panel")
	text_at(English.STAMP_COUNT%r.stars,313,177,492,24,false,true,true)
	var goals:=English.stamp_goals(flow.level,flow.special_order())
	var titles:Array=English.ORDER_LABELS[r.id] if flow.special_order() else English.STAMP_LABELS
	for j in 3:
		var y:=222+51*j
		var age:=maxf(0,sin(clampf((result_age-.08*j)/.19,0,1)*PI))
		var size:=43.0 if flow.session.settings.reduced else 43.0+age*18.0
		stamp(r,j,86,y,size)
		text_at(titles[j],178,y,120,22,false,true,true)
		text_at(goals[j],402,y,320,21,false,false,true)
	if series:
		var pass_turn:bool=flow.series.shots[flow.series.player].size()==3
		var turn:String=English.COPY.results if flow.series.finished else (English.PASS if pass_turn else English.COPY.turn)
		btn("primary",201,632,342,88,true,turn,"",33)
		btn("stop",494,632,214,86)
	elif won and r.ending=="" and flow.level.order<=50:
		next_button(Book.LEVELS[flow.next_order()])
		if flow.on_tour():
			var current:=flow.session.stars.size()
			var unlocked:=Coast.paint(current)
			var hint:="All stars!"
			if unlocked<Coast.MILESTONES.size():
				hint="%d more for %s"%[Coast.MILESTONES[unlocked]-current,Coast.PAINTS[unlocked]]
			paper(567,660,345,66)
			pic("ui/star",435,656,47,47,-9,1.0 if flow.picked_at>=0 else .48)
			text_at(hint,593,657,252,25,false,true)
	else:
		var primary:String=English.COPY.back if won else English.COPY.retry
		if r.ending!="":primary=English.COPY.summary
		btn("primary",201,632,342,88,true,primary,"",33)

func next_button(item:LevelSpec)->void:
	# Align both lines to the thumbnail, including for short stop names.
	button_base("primary",201,632,342,108,true)
	paper(90,628,72,72)
	cargo_icon(item.cargo,90,624,51)
	text_at("Next #"+flow.session.number(item.id),244,612,202,33,true,true,true)
	text_at(item.title,244,646,202,22,true,false,true)

func pause_menu()->void:
	heading(English.PAUSED,"#"+flow.session.number(flow.level.id)+"   ·   "+flow.level.title+"   /   "+flow.level.cargo.title)
	var choices:=["resume","order","restart","settings","routes","garage","no_hint" if flow.guide else "hint","perfect_hint"]
	if flow.mode=="series":choices=["resume","order","series_restart","settings","stop"]
	for i in choices.size():
		btn(choices[i],447+(i%2)*386,199+floori(i/2.0)*101,366,83,i==0)

func settings()->void:
	heading(English.COPY.settings,storage_note())
	var i:=0
	for key in English.OPTIONS:
		var selected:bool=flow.session.settings[key]
		btn("toggle_"+key,640,205+97*i,532,81,selected,English.OPTIONS[key]+(English.OPTION_ON if selected else English.OPTION_OFF))
		i+=1

func order_sheet()->void:
	var s:=flow.level
	heading("#"+flow.session.number(s.id)+"   "+s.title,flow.session.route_name(flow.session.block(s)))
	paper(640,354,1050,361)
	cargo_icon(s.cargo,306,337,217)
	text_at(s.cargo.title+"   →   "+s.goal,792,255,620,40,false,true)
	var goals:=English.stamp_goals(s,flow.special_order())
	for j in 3:
		stamp({"stars":3,"skins":flow.session.equipped},j,486,326+65*j,48)
		text_at(goals[j],813,326+65*j,580,28,false,false,true)
	btn("back_order",640,622,292,83,true,English.COPY.back)

func rank_line()->String:
	var ss:=flow.session
	var i:=ss.rank_index()
	var limit:int=[15,45,90,150,180,180][i]
	return "%s   %d/%d"%[English.RANK[i],ss.main_sum+ss.reply_sum,limit]

func route_map()->void:
	var archive:=flow.tab==1
	var p:=flow.page
	var ss:=flow.session
	pages=1 if archive else 5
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
				paper(x,y,215,140,"receipt",1,.81)
				text_at(display,x,y-21,180,35,false,true)
				text_at(English.LOCKED if archive else English.FINISH_LEVEL%(int(display)-1),x,y+26,189,22)
				continue
			var action:="choose_"+id
			var item:LevelSpec=Book.LEVELS[id]
			var selected:=id==ss.recommended or (archive and id in ss.replies and not id in ss.solved)
			paper(x,y,215,140,"button_secondary",1,.83 if over==action or active==action else 1.0)
			if selected:paper(x,y,217,144,"frame")
			cargo_icon(item.cargo,x+39,y-20,72)
			text_at(display,x-49,y-29,87,37,false,true)
			stamps(ss.best.get(id,{}),x-44,y+8,26)
			if id in ss.stars:pic("ui/star",x+81,y-47,38,38)
			var name_text:=item.title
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
	text_at(storage_note(),640,666,974,24)

func garage()->void:
	var index:=flow.page
	var ss:=flow.session
	pages=14
	heading(English.COPY.garage,rank_line()+English.REWARDS%ss.unlocked.size())
	paper(640,353,1065,383)
	text_at(Book.REWARDS[index],640,213,796,40,false,true)
	var options:=ss.equipped.duplicate()
	for category in [[0,2,7],[4,8]]:
		if index in category:
			for existing in category:options.erase(existing)
	if not index in options:options.append(index)
	if index in [3,6,9]:
		pic("ui/"+{3:"stamp_window",6:"stamp_note",9:"stamp_wings"}[index],637,345,167,167)
	elif index>=10:
		text_at(English.DELIVERED,640,345,274,40,false,true)
		paper(640,345,367,211,["frame_corners","frame_perforated","frame_double","frame_ribbon"][index-10])
	else:
		van(640,1.3,-1,false,options,true)
		# Translate the entire articulated truck for the preview.
		for i in next:
			if sprites[i].position.y>432:sprites[i].position.y-=176
	if index in ss.unlocked:
		text_at(English.EQUIPPED if index in ss.equipped else English.AVAILABLE,640,497,740,26,false,true)
	else:
		var unlock:String=English.COMPLETE+ss.route_name(index) if index<10 else English.FINISH_LEVELS%[(index-9)*10]
		text_at(unlock,640,497,768,26)
	btn("prev_page",163,343,86,80,false,"","arrow_left")
	btn("next_page",1117,343,86,80,false,"","arrow_right")
	btn("default",376,596,216)
	if index in ss.unlocked:btn("equip",629,596,241,78,true)
	elif index not in [1,5]:text_at("%d / 14"%(index+1),640,596,191,26)
	if index in [1,5]:btn("listen",886,596,216)
	if ss.coast and not ss.stars.is_empty():
		btn("paint",640,674,541,68,false,"Change paint   •   "+ss.paint_name(),"",25)
	else:text_at(storage_note(),640,673,744,23)

func finale()->void:
	var ss:=flow.session
	var keys:=ss.endings.keys()
	pages=keys.size()
	var key:String=keys[flow.page]
	var r:Dictionary=ss.endings[key]
	heading(English.FINALE[key],English.TOTALS%[ss.main_count,ss.main_sum+ss.reply_sum])
	cargo_icon(Book.LEVELS[r.id].cargo,640,351,264)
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
	var lvl:LevelSpec=Book.LEVELS[address]
	heading(English.COPY.challenge,English.SERIES_RULES)
	paper(401,356,701,414)
	btn("solo",237,211,297,82,not duo)
	btn("duel",564,211,320,82,duo)
	cargo_icon(lvl.cargo,182,367,146)
	text_at(lvl.title,495,301,423,34,false,true)
	text_at("#"+flow.session.number(address)+"   ·   "+lvl.cargo.title,498,359,422,24)
	text_at(English.delivery_goal(lvl),498,414,422,23)
	btn("choose",401,502,399)
	paper(1006,356,443,414)
	text_at(English.DAILY_DELIVERY if day>=0 else English.FALLBACK,1006,204,406,34,false,true)
	var daily_id:String=daily
	var dl:LevelSpec=Book.LEVELS[daily_id]
	text_at(dl.title,1006,260,404,26)
	cargo_icon(dl.cargo,1006,348,104)
	if day in flow.session.day_records:
		var record:Array=flow.session.day_records[day]
		text_at(English.DAY_RECORD%[record[0].stars,record[1].stars],1006,438,396,24)
	elif day>=0:
		var tomorrow:=Challenges.daily(day+1)
		var next_lvl:LevelSpec=Book.LEVELS[tomorrow]
		text_at(English.TOMORROW,970,438,190,24)
		cargo_icon(next_lvl.cargo,1107,438,46)
	if flow.session.can_play(daily):
		btn("daily",1006,505,368,76,false,English.PLAY_DAILY if day>=0 else English.FALLBACK_PLAY)
	else:text_at(English.LOCKED+"   ·   #"+flow.session.number(daily_id),1006,505,394,25,false,true)
	btn("launch",640,633,486,91,true,English.START_DUEL if duo else English.START_SERIES)

func pick_challenge()->void:
	heading(English.CHOOSE_A_CHALLENGE,English.CHOOSE_ANY)
	var unlocked:=Book.LEVELS.keys().filter(flow.session.can_play)
	pages=ceili(float(unlocked.size())/8)
	for k in 8:
		var index:=flow.page*8+k
		if index>=unlocked.size():break
		var id:String=unlocked[index]
		var lvl:LevelSpec=Book.LEVELS[id]
		var name_text:=lvl.title
		var x:=340+600*(k%2)
		var y:=206+110*floori(k/2.0)
		var action:="pick_"+id
		paper(x,y,577,96,"button_secondary",1,.84 if action==over else 1.0)
		cargo_icon(lvl.cargo,x-221,y,69)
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
	heading(title,English.WHY[group_run.reason()] if duel else flow.level.title)
	for j in (2 if duel else 3):
		var r:Dictionary=group_run.best(j) if duel else group_run.shots[0][j]
		var x:=340+600*j if duel else 240+400*j
		var w:=551 if duel else 374
		paper(x,354,w,401)
		var caption:=English.PLAYER%(j+1) if duel else English.TRY%(j+1)
		if not duel and r.number==group_run.best(0).number:caption+=English.BEST_BADGE
		text_at(caption,x,193,w-20,28,false,true)
		text_at(English.STAMPS[r.stars],x,302,w-40,41,false,true)
		text_at(English.fact(r),x,365,w-32,26)
		stamps(r,x,465,52)
	btn("rematch",431,634,371,90,true)
	btn("exit_series",853,634,391,90,false,English.COPY.exit_series)
