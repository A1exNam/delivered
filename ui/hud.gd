class_name DeliveryHUD
extends Paper

var clock:=0.0
var result_age:=0.0
var controls_hidden:=false
var code:=""
var message:=""
var duo:=false
var selected_key:="01"
var pages:=1
var confirm_action:=""
var last_touch:=false
var order_caption:=""

func render()->void:
	reset_page()
	pages=1
	router.typing=flow.phase=="CODE"
	match flow.phase:
		"READY","DRIVE","FLIGHT","SETTLE","RESULT":street()
		"PAUSED":pause_menu()
		"ORDER":order_sheet()
		"SETTINGS":settings()
		"REPLAY":replay_bar()
		"RECEIPT":receipt_page()
		"CONFIRM":
			heading("Start a new series?" if confirm_action=="new" else "Leave this series?","These tries will be discarded.")
			btn("cancel",449,356,328)
			btn("confirm",831,356,328,78,true)
		"ERROR":
			heading("Please try again","Your attempt hasn’t been counted.")
			btn("retry",640,360,340,86,true)
		"ROTATE":
			heading("Turn your device sideways","Your delivery is paused.")
		_:other_screens()
	done()

func other_screens()->void:
	match flow.phase:
		"MAP":route_map()
		"ALBUM":album()
		"GARAGE":garage()
		"SUMMARY":finale()
		_:competition()

func competition()->void:
	match flow.phase:
		"CHALLENGE":challenge_menu()
		"CODE":keypad()
		"CHOOSER":pick_challenge()
		"PASS":handoff()
		"SCORE":scoreboard()

func street()->void:
	var s:=flow.level
	var phase:=flow.phase
	var series:=flow.mode=="series"
	btn("pause",1199,57,79,78,false,"","pause")
	if phase=="READY":
		btn("routes" if not series else "stop",115,65,177,78,false,"Routes" if not series else "Finish early","routes" if not series else "")
		btn("order",357,65,273,78,false,"#%s   %s"%[s.id,s.title],"",24)
		var prompt:="Tap to drive" if router.touch else "Click or Space to drive"
		paper(230,260,402,76,"button_primary")
		text_at(prompt,230,260,366,29,true,true)
		if s.id=="01" and flow.attempt_id==0 and not series:
			text_at("DELIVERED!",125,194,195,30,false,true).rotation=-.048
		if series:
			paper(547,397,478,170)
			var key:=flow.series.key
			text_at("Player %d   ·   3 tries"%(flow.series.player+1) if flow.series.duel else "3 tries   ·   "+Book.CODES[key],547,345,430,23)
			text_at(Book.SPECIAL[key][0] if key in Book.SPECIAL else s.cargo.title,547,394,441,34,false,true)
			text_at(Book.SPECIAL[key][2] if key in Book.SPECIAL else English.TASKS[s.cargo.id],547,447,445,23)
		elif s.letter!="":
			paper(546,400,499,100)
			text_at(s.letter,546,400,464,25)
	elif phase=="DRIVE":
		var bands:=flow.guide_ranges()
		if not bands.is_empty():
			var a:Array=bands[0]
			var prompt:="Tap to brake" if router.touch else "Click or Space to brake"
			if flow.tick>=a[0] and flow.tick<=a[1] and a.size()==2:prompt="BRAKE!"
			if flow.tick<=a[1] and a.size()==2:
				var fs:=32
				if prompt=="BRAKE!" and not flow.session.settings.reduced:fs+=roundi(5*sin(PI*(flow.tick-a[0])/maxf(1,a[1]-a[0])))
				paper(263,120,419,77,"button_primary")
				text_at(prompt,263,120,388,fs,true,true)
		if series:
			for i in 3:pic("ui/dot",49+37*i,51,21,21,0,1.0 if i<=flow.series.shots[flow.series.player].size() else .21)
	elif phase=="RESULT":result_strip()

func result_strip()->void:
	var r:=flow.result
	var s:=flow.level
	var series:=flow.mode=="series"
	var comment:=English.comment(r)
	var user:=flow.session
	var header:=""
	if r.get("route_done",false):
		header=Book.ROUTES[s.route]+"  ·  5/5    Garage +1"
		if s.route<9:text_at("Next route   ·   "+Book.ROUTES[s.route+1],306,425,498,26,false,true)
	elif r.get("new_photo",false):
		header=Book.SPECIAL[r.photos[0]][0]+("   ·   Garage +1" if r.get("reward",false) else "    +1")
	elif r.get("reward",false):header="Garage +1"
	elif series:
		var won:bool=flow.series.key in r.photos
		header=("Photo matched!   " if won else "")+"Try %d of 3    ·    %s"%[flow.series.shots[flow.series.player].size(),Book.CODES[flow.series.key]]
	elif not r.reply.is_empty():
		header="Neighbor "+r.reply+"    ·    "+("Solved" if user.solved.has(r.reply) else "New order")
	if header!="":
		paper(336,61,610,68,"button_primary")
		text_at(header,336,61,570,26,true,true)
	paper(336,246,610,279 if header else 288,"panel")
	var heading_text:String=English.STAMPS[r.stars]
	text_at(heading_text,223,160,343,44,false,true,true)
	var pop:=1.0 if user.settings.reduced else 1.0+.12*clampf(1-result_age/.12,0,1)
	stamps(r,519,160,54*pop)
	text_at(English.fact(r),336,219,556,28,false,true,true)
	text_at("“"+comment[0]+"”",336,276,556,26,false,false,true)
	var speaker:="Neighbor" if r.room>0 or r.reply!="" else "Customer"
	text_at("%s  %d/5"%[speaker,comment[1]],163,338,207,22,false,false,true)
	btn("proof",412,337,154,76,false,"Receipt","",23)
	btn("replay",560,337,110,76,false,"","replay")
	var primary:="Next" if r.stars>0 else "Retry"
	if r.ending!="":primary="Summary"
	elif series:primary="Results" if flow.series.finished else ("Pass" if flow.series.shots[flow.series.player].size()==3 else "Next try")
	elif r.stars>0 and s.order>50:primary="Back"
	var preview:bool=not series and r.stars>0 and s.order<=50 and primary=="Next"
	btn("primary",154,632,246,88,true,primary.to_upper()+("      " if preview else ""),"",33)
	if not series:
		if r.stars>0:
			btn("retry",374,632,160,85)
			if preview:
				var next_level:LevelSpec=Book.LEVELS[flow.next_order()]
				paper(228,632,65,66)
				cargo_icon(next_level.cargo,228,632,46)
		elif user.misses.get(s.id,0)>=2:
			btn("hint",392,632,197,84,false,"Hide hint" if flow.guide else "Show hint")
		btn("routes",561,632,87,84,false,"","routes")
		var neighbor:String=r.reply
		if neighbor=="" and r.get("route_done",false):neighbor="R%02d"%(s.route+1)
		if neighbor and not user.solved.has(neighbor):btn("choose_"+neighbor,741,632,241,84,false,"Visit "+neighbor)
		if not r.stars and r.n>=0 and flow.guide:
			var direction:="Brake farther ahead" if r.n<nearest(r.n) else "Brake closer to the start"
			paper(251,443,446,75)
			text_at(direction,251,443,416,27,false,true)
	else:btn("stop",412,632,228,86)

func nearest(n:int)->int:
	var closest:=INF
	var found:=0
	var x:=Ballistics.wheel(n)
	for band in Hints.WINDOWS[flow.level.id][0]:
		var d:=absf(x-clampf(x,Ballistics.wheel(band[0]),Ballistics.wheel(band[1])))
		if d<closest:
			found=(band[0]+band[1])>>1
			closest=d
	return found

func pause_menu()->void:
	heading("Paused","#"+flow.level.id+"   ·   "+flow.level.title+"   /   "+flow.level.cargo.title)
	var choices:=["resume","order","restart","settings","routes","album","garage","challenge","hint","perfect_hint"]
	if flow.mode=="series":choices=["resume","order","series_restart","settings","stop"]
	elif flow.stack.back()[0]=="REPLAY":choices=["resume","settings"]
	elif flow.guide:choices[8]="no_hint"
	for i in choices.size():
		btn(choices[i],447+(i%2)*386,199+floori(i/2.0)*101,366,83,i==0)

func settings()->void:
	heading("Settings","This session only")
	var i:=0
	for key in English.OPTIONS:
		var selected:bool=flow.session.settings[key]
		btn("toggle_"+key,640,205+97*i,532,81,selected,English.OPTIONS[key]+("    ON" if selected else "    OFF"))
		i+=1

func order_sheet()->void:
	var s:=flow.level
	heading("#"+s.id+"   "+s.title,Book.DISTRICTS[s.district]+"   /   "+Book.ROUTES[s.route])
	paper(640,354,1050,361)
	cargo_icon(s.cargo,306,337,217)
	text_at(s.cargo.title+"   →   "+s.goal,792,255,620,40,false,true)
	text_at("1    Land the heart in "+s.goal,804,334,630,28)
	text_at("2    Keep the order intact",804,395,630,28)
	text_at("3    "+English.TASKS[s.cargo.id],804,451,630,26)
	btn("back_order",640,622,292,83,true,"Back")

func replay_bar()->void:
	if flow.hidden:return
	paper(640,642,1240,121)
	btn("back",84,641,84,82,false,"","back")
	btn("play",184,641,84,82,false,"","pause" if flow.playing else "resume")
	var low:=-minf(.6,flow.replay.start)
	var k:float=clampf((flow.play_time-low)/(flow.replay.t-low),0,1)
	pic("world/lane_mark",640,641,778,10)
	pic("ui/dot",250+k*780,641,39,39)
	area("seek",640,641,780,79)
	btn("speed",1096,641,104,82,true,"1×" if flow.play_rate==1 else "½×")
	btn("hide",1202,641,84,82,false,"Hide","",21)
	btn("again",1176,74,128,80,false,"","retry")

func receipt_page()->void:
	var r:=flow.receipt
	var level:LevelSpec=Book.LEVELS[r.id]
	var id:String=flow.clean_key if flow.clean_key!="" else (r.photos[0] if r.photos else r.id)
	var poses:=[] if flow.after else GameFlow.poses_at(flow.replay,r.photo_time)
	var moment:float=r.time if flow.after else r.photo_time
	var trim:="frame"
	for i in r.skins:
		if i>=10:trim=["frame_corners","frame_perforated","frame_double","frame_ribbon"][i-10]
	if flow.hidden:
		photo(r,640,360,1280,720,poses,moment)
		if flow.hidden==1:
			paper(305,643,556,81)
			text_at("#%s   ·   %s    %s"%[r.id,Book.CODES[id],English.STAMPS[r.stars]],305,643,536,31,false,true)
		return
	heading("#%s   %s   ·   %s"%[r.id,level.title,level.goal])
	paper(640,364,1196,473)
	photo(r,391,340,638,356,poses,moment)
	paper(391,340,654,372,trim)
	text_at(English.STAMPS[r.stars],957,191,440,40,false,true)
	for j in 3:
		pic("ui/stamp_"+str(j+1),781,250+j*48,42,42,0,1 if j<r.stars else .19)
		text_at(["Delivered","Intact","Spot on"][j],986,250+j*48,338,27,false,false,true)
	text_at(Book.SPECIAL[id][0] if id in Book.SPECIAL else English.fact(r),972,407,431,26,false,true)
	text_at("Can you get this photo?" if id in Book.SPECIAL else "Beat my delivery",970,464,465,24)
	text_at(Book.CODES[id],980,532,310,55,false,true)
	var witness:=English.comment(r)
	text_at("“"+witness[0]+"”"+("    Fish 5/5" if id=="F01" else ""),380,557,652,24)
	btn("toggle_frame",144,652,200,79,false,"Impact" if flow.after else "After")
	btn("clean",359,652,197)
	btn("watch",563,652,175,78,false,"Replay")
	btn("beat",789,652,240,78,true)
	if flow.mode!="series":btn("pin",1075,652,279,78,false,"Unpin" if flow.session.pinned.get(r.id,false) else "Pin funniest")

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
	heading("Neighbors" if archive else Book.DISTRICTS[p])
	var caption:="10 return deliveries" if archive else "%d / 5 districts    ·    %d / 50 orders"%[p+1,ss.main_count]
	text_at(caption+"      ·      "+rank_line(),575,111,662,24)
	btn("main" if archive else "neighbors",1130,64,226)
	for row in 2:
		var y:=244+row*193
		var title:String=("Return orders  01–05" if row==0 else "Return orders  06–10") if archive else Book.ROUTES[p*2+row]
		text_at(title,640,y-91,944,26,false,true)
		for j in 5:
			var id:String="R%02d"%(1+5*row+j) if archive else "%02d"%(1+p*10+5*row+j)
			var x:=178+231*j
			var action:="choose_"+id
			var item:LevelSpec=Book.LEVELS[id]
			var selected:=id==ss.recommended or (archive and id in ss.replies and not id in ss.solved)
			paper(x,y,215,140,"button_secondary",1,.83 if over==action or active==action else 1)
			if selected:paper(x,y,217,144,"frame")
			cargo_icon(item.cargo,x+39,y-20,72)
			text_at(id,x-49,y-29,87,37,false,true)
			stamps(ss.best.get(id,{}),x-44,y+8,26)
			var name_text:=item.title
			if archive and id in ss.replies and not id in ss.solved:
				name_text="Dispatcher’s pick" if ss.replies[id]=="" else "New from "+ss.replies[id]
			if archive and id in ss.solved:name_text="Solved  ·  "+id
			text_at(name_text,x,y+44,192,21)
			area(action,x,y,216,140)
	if not archive:
		btn("prev_page",187,108,78,76,false,"","arrow_left")
		btn("next_page",953,108,78,76,false,"","arrow_right")
	btn("map_resume",171,580,268,78,true,"Resume  ·  "+ss.recommended)
	btn("album",420,580,197)
	btn("garage",640,580,211)
	btn("challenge",896,580,259)
	btn("summary" if ss.endings else "settings",1148,580,211)
	text_at(English.NOTE,640,666,974,24)

func album_entries()->Array:
	var ss:=flow.session
	if flow.tab==2:return Book.SPECIAL.keys()
	return ss.best.keys() if flow.tab==0 else ss.funny.keys()

func album()->void:
	var ss:=flow.session
	var keys:=album_entries()
	var items:=4 if small else 6
	pages=maxi(1,ceili(float(keys.size())/items))
	heading("Album  ·  %d/20"%ss.specials.size())
	for i in 3:
		btn(["best","funny","special"][i],400+240*i,143,225,77,flow.tab==i)
	if keys.is_empty():
		pic("ui/album",640,314,103,103)
		text_at("Every throw leaves a photo.",640,408,1015,35,false,true)
		text_at("Try a delivery or look through Specials.",640,462,929,25)
	for k in items:
		var idx:=flow.page*items+k
		if idx>=keys.size():break
		var id:String=keys[idx]
		var rare:=flow.tab==2
		var r:Dictionary=ss.specials.get(id,{}) if rare else (ss.best[id] if flow.tab==0 else ss.funny[id])
		var address:String=Book.SPECIAL[id][1] if rare else id
		var lvl:LevelSpec=Book.LEVELS[address]
		var cols:=2 if small else 3
		var x:=365+549*(k%2) if small else 245+395*(k%3)
		var y:=299+210*floori(float(k)/cols)
		var w:=521 if small else 378
		var key:="card_"+id
		paper(x,y,w,200,"button_secondary",1,.82 if over==key else 1)
		if r.is_empty():
			cargo_icon(lvl.cargo,x,y-38,77)
			text_at("#"+address+"   ·   "+id,x,y+24,340,23,false,true)
			text_at(Book.SPECIAL[id][2],x,y+66,w-18,23)
			area("try_"+id,x,y,w,200)
		else:
			photo(r,x,y-25,w-27,137)
			var caption:String=Book.SPECIAL[id][0]+"  ·  "+Book.CODES[id] if rare else "#"+id+"  ·  "+English.STAMPS[r.stars]
			if ss.pinned.get(id,false) and flow.tab==1:caption+="  ·  Pinned"
			text_at(caption,x,y+68,w-22,25,false,true)
			area(key,x,y,w,200)
	if pages>1:
		btn("prev_page",101,666,90,76,false,"","arrow_left")
		btn("next_page",1179,666,90,76,false,"","arrow_right")
		text_at("%d / %d"%[flow.page+1,pages],225,666,124,24)
	text_at(English.NOTE,640,668,650,23)

func garage()->void:
	var index:=flow.page
	var ss:=flow.session
	pages=14
	heading("Garage",rank_line()+"     ·     %d / 14 rewards"%ss.unlocked.size())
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
		var r:Dictionary=ss.best.values().front() if not ss.best.is_empty() else {}
		if not r.is_empty():photo(r,640,345,344,187)
		else:cargo_icon(Book.LEVELS["01"].cargo,640,345,115)
		paper(640,345,367,211,["frame_corners","frame_perforated","frame_double","frame_ribbon"][index-10])
	else:
		van(640,1.3,-1,false,options,true)
		# Translate the entire articulated truck for the preview.
		for i in next:
			if sprites[i].position.y>432:sprites[i].position.y-=176
	if index in ss.unlocked:
		text_at("Equipped" if index in ss.equipped else "Available",640,497,740,26,false,true)
	else:
		var unlock:String="Complete "+Book.ROUTES[index] if index<10 else "Find %d special photos"%[(index-9)*5]
		text_at(unlock,640,497,768,26)
	btn("prev_page",163,343,86,80,false,"","arrow_left")
	btn("next_page",1117,343,86,80,false,"","arrow_right")
	btn("default",376,596,216)
	if index in ss.unlocked:btn("equip",629,596,241,78,true)
	elif index not in [1,5]:text_at("%d / 14"%(index+1),640,596,191,26)
	if index in [1,5]:btn("listen",886,596,216)
	else:btn("album",886,596,216)
	text_at(English.NOTE,640,673,744,23)

func finale()->void:
	var ss:=flow.session
	var keys:=ss.endings.keys()
	pages=keys.size()
	var key:String=keys[flow.page]
	var r:Dictionary=ss.endings[key]
	heading(English.FINALE[key],"%d/50 deliveries    ·    %d/180 stamps    ·    %d/20 photos"%[ss.main_count,ss.main_sum+ss.reply_sum,ss.specials.size()])
	photo(r,640,351,678,373)
	paper(640,351,700,390,"frame_ribbon")
	if pages>1:
		btn("prev_page",177,355,90,79,false,"","arrow_left")
		btn("next_page",1103,355,90,79,false,"","arrow_right")
	btn("run",229,630,278,85,true)
	btn("routes",509,630,220)
	btn("challenge",773,630,266)
	btn("album",1055,630,242)

func challenge_menu()->void:
	var day:=Challenges.utc()
	var daily:=Challenges.daily(day)
	var address:String=Book.SPECIAL[selected_key][1] if selected_key in Book.SPECIAL else selected_key
	var lvl:LevelSpec=Book.LEVELS[address]
	heading("Challenges","3 tries each   ·   One device   ·   No hints")
	paper(401,356,701,414)
	btn("solo",237,211,297,82,not duo)
	btn("duel",564,211,320,82,duo)
	cargo_icon(lvl.cargo,182,367,146)
	text_at(Book.SPECIAL[selected_key][0] if selected_key in Book.SPECIAL else lvl.title,495,301,423,34,false,true)
	text_at("#"+address+"   ·   "+lvl.cargo.title,498,359,422,24)
	text_at(Book.CODES[selected_key],503,417,420,45,false,true)
	btn("choose",238,502,299)
	btn("code",563,502,315)
	paper(1006,356,443,414)
	text_at("Daily delivery" if day>=0 else "Delivery #03",1006,204,406,34,false,true)
	var daily_id:String=Book.SPECIAL[daily][1] if daily in Book.SPECIAL else daily
	var dl:LevelSpec=Book.LEVELS[daily_id]
	text_at(Book.SPECIAL[daily][0] if daily in Book.SPECIAL else dl.title,1006,260,404,26)
	cargo_icon(dl.cargo,1006,348,104)
	if day in flow.session.day_records:
		var record:Array=flow.session.day_records[day]
		text_at("First %d   ·   Best %d"%[record[0].stars,record[1].stars],1006,438,396,24)
	elif day>=0:
		var tomorrow:=Challenges.daily(day+1)
		var next_lvl:LevelSpec=Book.LEVELS[Book.SPECIAL[tomorrow][1] if tomorrow in Book.SPECIAL else tomorrow]
		text_at("Tomorrow",970,438,190,24)
		cargo_icon(next_lvl.cargo,1107,438,46)
	btn("daily",1006,505,368,76,false,"Play daily" if day>=0 else "Play #03")
	btn("launch",640,633,486,91,true,"Start duel" if duo else "Start series")

func keypad()->void:
	heading("Enter code")
	for j in 4:
		paper(483+j*105,148,91,92)
		text_at(code[j] if j<code.length() else "–",483+j*105,148,78,43,false,true)
	text_at(message,640,222,943,24)
	for j in 32:
		var c:=Book.ALPHABET[j]
		btn("char_"+c,230+117*(j%8),285+88*floori(j/8.0),102,77,false,c,"",34)
	btn("erase",297,640,227)
	btn("clear",546,640,232)
	btn("launch",865,640,357,82,true,"Start duel" if duo else "Start")

func pick_challenge()->void:
	heading("Choose a challenge","Every address and special photo is available.")
	pages=10
	for k in 8:
		var index:=flow.page*8+k
		var id:String=Book.CODES.keys()[index]
		var rare:=id in Book.SPECIAL
		var lvl:LevelSpec=Book.LEVELS[Book.SPECIAL[id][1] if rare else id]
		var name_text:String=Book.SPECIAL[id][0] if rare else lvl.title
		var x:=340+600*(k%2)
		var y:=206+110*floori(k/2.0)
		var action:="pick_"+id
		paper(x,y,577,96,"button_secondary",1,.84 if action==over else 1)
		cargo_icon(lvl.cargo,x-221,y,69)
		text_at(id+"    "+name_text,x+38,y,438,26,false,true)
		area(action,x,y,577,96)
	pager(flow.page,10,644)

func handoff()->void:
	paper(640,360,1380,820,"panel")
	pic("ui/challenge",640,171,122,122)
	text_at("Pass to Player %d"%(1+flow.series.player),640,311,1087,54,false,true)
	text_at("Three fresh tries. No shared trails.",640,390,1091,30)
	btn("pass",640,520,337,92,true,"Ready")
	btn("stop",640,638,331)

func scoreboard()->void:
	var group_run:=flow.series
	var duel:=group_run.duel
	var winner:=group_run.winner()
	var title:="Draw" if winner<0 else "Player %d wins"%(winner+1)
	var matched:bool=group_run.key in group_run.best(0).photos
	if not duel:
		title="Best of three"
		if group_run.key in Book.SPECIAL:title="Photo matched!" if matched else "Try that photo again"
	heading(title,English.WHY[group_run.reason()] if duel else "Series complete   ·   "+Book.CODES[group_run.key])
	for j in (2 if duel else 3):
		var r:Dictionary=group_run.best(j) if duel else group_run.shots[0][j]
		var x:=340+600*j if duel else 240+400*j
		var w:=551 if duel else 374
		paper(x,354,w,401)
		var caption:="Player %d"%(j+1) if duel else "Try %d"%(j+1)
		if not duel and r.number==group_run.best(0).number:caption+="  ·  Best"
		text_at(caption,x,193,w-20,28,false,true)
		photo(r,x,326,w-36,202)
		stamps(r,x,465,52)
		var info_text:=English.fact(r)
		if group_run.key in r.photos:info_text=Book.SPECIAL[group_run.key][0]
		text_at(info_text,x,524,w-28,22)
		area("view_"+str(j),x,354,w,401)
	btn("rematch",431,634,371,90,true)
	btn("best_play",853,634,391,90,false,"Replay best")
