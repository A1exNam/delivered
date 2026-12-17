class_name English
extends RefCounted

const STAMPS=["MISSED","DELIVERED","INTACT","SPOT ON"]
const RANK=["Trainee","Courier","Specialist","Express","Ace","Legend"]
const NOTE="This session only · Reload resets progress"
const TASKS={
"CA":"Keep all three tiers upright on the dish.",
"CF":"Keep 100 cups and center the tray.",
"TV":"Stand the unbroken screen on its base.",
"FR":"Land upright with the door closed.",
"AQ":"Land the empty tank upright on its feet.",
"PN":"Close the lid and land on both legs.",
"SO":"Both cushions must stay on the sofa.",
"BA":"Keep three bunches clear of the ceiling.",
"PZ":"Stack all 50 with at most 10 px of slip.",
"EG":"Seat the uncracked egg upright in the nest.",
"DU":"Keep the crown and float inside the ring.",
"PO":"Inflate both sides on the marked mat."}
const REVIEWS={"F01":["The fish didn’t order dessert.",1],"F02":["Wrong wedding. Right flavor.",4],
"F03":["I meant to do that.",5],"F04":["We got the good part.",5],"F05":["That one was mine.",2],
"F06":["I saw nothing.",5],"F07":["The neighbors tipped.",4],"F08":["Still works.",4],
"F09":["Fridge works. House doesn’t.",2],"F10":["Lovely lampshade.",3],"F11":["Going up!",5],
"F12":["Outdoor seating.",4],"F13":["It checked in itself.",5],"F14":["He lives here now.",5],
"F15":["We have a balcony?",2],"F16":["One more time!",5],"F17":["One string left!",3],
"F18":["Next stop, lunch.",5],"F19":["We waited for you.",5],"F20":["Now do the rings.",5]}
const QUIPS={"CA":"Now do the rings.","CF":"All accounted for.","TV":"Great reception.","FR":"Cool.","AQ":"The fish approves.","PN":"Perfect pitch.","SO":"Make yourself at home.","BA":"High expectations.","PZ":"Still hot!","EG":"Breakfast is served.","DU":"Long live the king.","PO":"Everybody in!"}
const GAGS={"02":"lip","03":"awning","04":"cloth","05":"detach","06":"cup100","07":"spill","08":"cup100","09":"spill","10":"entry1","11":"cloth","12":"slice","13":"antenna","14":"crack","15":"detach","16":"swing","17":"door","18":"sign","19":"flip","20":"lift","21":"umbrella","22":"lip","23":"crack","24":"hatch","25":"tray","26":"detach","27":"entry1","28":"hiss","29":"jam","30":"pad","31":"note1","32":"canopy","33":"arm","34":"dock","35":"note3","36":"ceiling","37":"pop","38":"needles","39":"entry0","40":"detach","41":"entry0","42":"bench","43":"hatch","44":"gate","45":"entry0","46":"hiss","47":"note2","48":"door","49":"save","50":"tank"}
const FAILURE={"roof":"Still on the roof. Tap while driving.","wall":"Hit the frame","floor":"Wrong floor","outside":"Outside the window","exit":"Fell back out","timeout":"Still moving"}
const FINALE={"campaign":"All 50 delivered!","perfect":"180 stamps · Legend","album":"20 impossible photos"}
const WHY=["Special photo","More stamps","More intact cargo","Closer to the mark","Better angle","Equal deliveries"]
const OPTIONS={"sound":"Sound","music":"Music","reduced":"Reduced motion","ghost":"Show previous shot","help":"Help"}
const COPY={
"routes":"Routes","album":"Album","garage":"Garage","pause":"Pause","settings":"Settings","challenge":"Challenges",
"resume":"Resume","back":"Back","order":"Order","retry":"Retry","restart":"Restart","next":"Next","drive":"Drive",
"proof":"Receipt","hide":"Hide UI","replay":"Replay","pin":"Pin","unpin":"Unpin","clean":"Clean view",
"impact":"Impact","after":"After","beat":"Challenge","hint":"Show hint","no_hint":"Hide hint","perfect_hint":"Spot on hint",
"daily":"Daily","duel":"Pass & Play","solo":"Solo","code":"Enter code","clear":"Clear","erase":"Delete",
"launch":"Start","choose":"Choose","neighbors":"Neighbors","best":"Best","funny":"Funniest","special":"Specials",
"equip":"Equip","default":"Default","listen":"Listen","stop":"Finish early","new":"New series","summary":"Summary",
"pass":"Ready","results":"Results","turn":"Next try","rematch":"Rematch","run":"Run again","exit_series":"Leave series",
"confirm":"Confirm","cancel":"Cancel","main":"Campaign","series_restart":"New series","clean_off":"Full view","solved":"Solved"}

static func comment(r:Dictionary)->Array:
	var level:LevelSpec=Book.LEVELS[r.id]
	var cargo:=level.cargo.id
	if r.photos:return REVIEWS[r.photos[0]]
	if r.reason=="roof":return ["Still on the roof.",1]
	if r.stars and level.letter:return [level.letter,5]
	if r.id=="01" and r.stars==1:return ["We’ll cut smaller slices.",3]
	if cargo=="CF" and r.parts[0][8]==99:return REVIEWS.F05
	if r.id in GAGS and GAGS[r.id] in r.facts:return [level.reaction,4 if r.stars else 2]
	if cargo=="FR" and r.parts[0][8]==1:return ["Open-plan kitchen.",2]
	if cargo=="TV" and r.angle>100:return ["Great sound.",3]
	if cargo=="SO" and "detach" in r.facts:return ["Free cushion!",5]
	if cargo=="BA" and "pop" in r.facts:return ["There goes another one.",3]
	if cargo=="PN" and "ceiling" in r.facts:return ["A little sharp.",2]
	if r.stars>=2 and (r.number%2 or r.id=="01"):return [QUIPS[cargo],5]
	return [["Next window over." if r.room>0 else "So close.","It made it!","All in one piece.","Right on the mark."][r.stars],mini(5,r.stars+2)]

static func fact(r:Dictionary)->String:
	if r.reason=="roof":return FAILURE.roof
	var c:String=r.parts[0][0]
	if c=="CF":return "%d/100 cups"%r.parts[0][8]
	if r.stars==0:return FAILURE[r.reason]
	if c=="CA":return "%d of 3 tiers"%r.count
	if c=="PZ":return "%d/50 pizzas"%r.count
	if c=="FR" and r.parts[0][8]<2:return "Door outside"
	if c=="FR" and r.parts[0][10]>10:return "Door open"
	if c=="BA":return "%d/3 bunches"%r.count
	if r.stars==1:return "Damaged in transit"
	return "%d px from center"%r.distance
