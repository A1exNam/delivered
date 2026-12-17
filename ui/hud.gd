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
	pass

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
		if flow.attempt_id==0 and not series:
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
	elif r.get("reward",false):header="Garage +1"
	elif r.get("new_photo",false):header=Book.SPECIAL[r.photos[0]][0]+"    +1"
	elif series:
		var won:bool=flow.series.key in r.photos
		header=("Photo matched!   " if won else "")+"Try %d of 3    ·    %s"%[flow.series.shots[flow.series.player].size(),Book.CODES[flow.series.key]]
	elif not r.reply.is_empty():
		header="Neighbor "+r.reply+"    ·    "+("Solved" if user.solved.has(r.reply) else "New order")
	if header!="":
		paper(336,61,610,68,"button_primary")
		text_at(header,336,61,570,26,true,true)
	paper(336,246,610,279 if header else 288)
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
	btn("primary",154,632,246,88,true,primary.to_upper(),"",33)
	if not series:
		if r.stars>0:
			btn("retry",374,632,160,85)
			if s.order<=50:
				var next_level:LevelSpec=Book.LEVELS[flow.next_order()]
				cargo_icon(next_level.cargo,232,548,50)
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
	text_at(English.fact(r),972,407,431,26,false,true)
	text_at("Can you get this photo?" if id in Book.SPECIAL else "Beat my delivery",970,464,465,24)
	text_at(Book.CODES[id],980,532,310,55,false,true)
	var witness:=English.comment(r)
	text_at("“"+witness[0]+"”"+("    Fish 5/5" if id=="F01" else ""),380,557,652,24)
	btn("toggle_frame",144,652,200,79,false,"Impact" if flow.after else "After")
	btn("clean",359,652,197)
	btn("watch",563,652,175,78,false,"Replay")
	btn("beat",789,652,240,78,true)
	if flow.mode!="series":btn("pin",1075,652,279,78,false,"Unpin" if flow.session.pinned.get(r.id,false) else "Pin funniest")
