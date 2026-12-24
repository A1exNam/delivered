class_name English
extends RefCounted

# Count visible storeys from the street. The target is listed first in the
# level data, even when it is below another room (the neighbour in R01).
const FLOORS:=["1st Floor","2nd Floor","3rd Floor"]

static func floor_name(s:LevelSpec,room:=0)->String:
	var below:=0
	for other in s.rooms:
		if other[1]>s.rooms[room][1]:below+=1
	return FLOORS[below]

const STAMPS=["MISSED","DELIVERED","INTACT","SPOT ON"]
const STAMP_LABELS=["Delivered","Intact","On target"]
const ORDER_PROMPT={
"03":"Bounce the cake off the café awning.",
"05":"Serve a slice on each floor.",
"07":"Catch the last cup on the saucer."}
const ORDER_LABELS={
"03":["Bounce","Intact","On target"],
"05":["Delivered","Sliced","All floors"],
"07":["Delivered","Intact","Saucer"]}
const ORDER_GOALS={
"03":["Bounce to the 1st Floor.","Keep all three tiers together.","Land upright on the dish."],
"05":["Top tier on the 3rd Floor.","Split the cake.","One tier on each plate."],
"07":["Land the tray on the 1st Floor.","Deliver all four cups.","Catch a cup on the saucer."]}
const TOUR_PROMPTS={
"melody":"Play three notes • Kiosk, awning, window",
"tiers":"Serve one tier on each floor",
"saucer":"Deliver all 4 cups • Catch the last one",
"lift":"Ride the lift and deliver intact",
"awning":"Bounce off the awning into the window",
"bounce":"Bounce off the board into the pool",
"hatch":"Hatch the egg before it lands",
"duet":"Play two notes • Awning, window",
"bank":"Bounce off the awning onto the mark",
"late_cup":"Catch the last cup on the moving tray",
"finale":"Land all three tiers cleanly on the cart"}
const TOUR_MISSES={
"off_target":"Off target","damaged":"Damaged","melody":"Wrong tune",
"tiers":"Floor missed","saucer":"Cup missed","lift":"Lift missed",
"awning":"No bounce","bounce":"Board missed","hatch":"Unhatched",
"duet":"Wrong tune","late_cup":"Cup missed","finale":"Rough landing"}
const TOUR_PROGRESS={"35":"Melody steps   %d of 3","05":"Floors served   %d of 3"}
const TOUR_STAMPS={
"tiers":[[FLOORS[2],FLOORS[1],FLOORS[0]],["Serve the couple.","Serve the guest.","Serve the chef."]],
"bounce":[["Bounce","Pool","Crown"],["Bounce off the board.","Land in the pool.","Keep the crown on the duck."]],
"melody":[["Kiosk","Awning","Window"],["Start on the kiosk roof.","Hit the awning next.","Finish in the window."]],
"lift":[["Lift","Window","Intact"],["Catch the moving lift.","Ride it to the window.","Keep the load intact."]],
"duet":[["Awning","Two notes","Window"],["Bounce off the awning.","Play the second note.","Land in the window."]],
"hatch":[["Shell","Hatch","Nest"],["Crack the shell.","Hatch before entering.","Land in the nest."]],
"late_cup":[["Tray","Last cup","Intact"],["Reach the moving tray.","Catch the trailing cup.","Deliver all four cups."]],
"finale":[["Clean","Intact","On target"],["Clear the wall and awning.","Keep all three tiers together.","Land upright on the cart."]]}
const TOUR_WINS={"melody":"Three notes in a row!","duet":"Both notes in tune!","hatch":"The chick made it home!","lift":"A smooth ride all the way up!","late_cup":"Last cup caught!  4 of 4"}

static func tour_prompt(s:LevelSpec)->String:
	var job:=TourGoals.task(s.id)
	if job=="target":
		if s.surface=="water":return "Center the crowned duck in the ring"
		if s.cargo.id=="CF":return "Center all four cups on the mark"
		if s.cargo.id=="EG":return "Land the egg safely in the basket"
		if s.cargo.id=="BA":return "Center the weight with all balloons"
		if s.cargo.id=="PO":return "Fully inflate the pool on the mark"
		if not s.bus.is_empty():return "Land intact on the moving mark"
		return "Land intact on the mark"
	return TOUR_PROMPTS.get(job,drive_goal(s))

# The order sheet and the receipt describe the same task as the street.
static func tour_stamps(s:LevelSpec)->Array:
	var job:=TourGoals.task(s.id)
	if job in TOUR_STAMPS:return TOUR_STAMPS[job]
	if s.id in ORDER_LABELS:return [ORDER_LABELS[s.id],ORDER_GOALS[s.id]]
	var titles:=STAMP_LABELS.duplicate()
	var goals:=stamp_goals(s)
	if job in ["awning","bank"]:
		titles[0]="Bounce"
		goals[0]="Bounce off the awning." if job=="awning" else "Bounce onto the mark."
	if job=="target":goals[0]="Float in the ring." if s.surface=="water" else "Land on the mark."
	return [titles,goals]

const NO_BOUNCE="No bounce"
const HIT_AWNING="Brake earlier to hit the awning."
const THREE_FLOORS="A slice for every floor!"
const CUP_SAVED="Last cup caught!  4 of 4"
const DRIVE_GOALS={
"01":"Watch the front wheel. Brake on the stripes.",
"02":"Aim high. The lower wedding is a decoy.",
"03":"Bounce off the awning or fly over it.",
"04":"Time your landing on the moving dish.",
"05":"Keep the cake together for the top floor.",
"06":"Keep all four cups on the tray.",
"07":"Watch the last cup. It can land separately.",
"08":"Use the gust to reach the top floor.",
"09":"The belt keeps moving after you land.",
"10":"Try the awning to reach the moving tray.",
"12":"Watch the blade below the top window.",
"13":"Clear the antenna below the window.",
"15":"Go high or take the bounce.",
"17":"Keep the fridge door clear of the hinge.",
"18":"Ride the lift or clear it in one shot.",
"20":"Ride the lift or fly straight in.",
"21":"Try the awning for a softer landing.",
"24":"The egg can hatch on the way in.",
"27":"Bounce into the upper pool.",
"30":"Try a double bounce into the water.",
"33":"Wait for the crane to swing clear.",
"34":"The lift can carry the fridge up.",
"35":"Each surface plays a different note.",
"37":"Steer clear of the pin.",
"38":"Keep the balloons clear of the needles.",
"39":"Watch for two opposing gusts.",
"40":"Time the lift and dodge the crane.",
"47":"Bounce past the crane.",
"48":"Ride the lift through the gust.",
"49":"Catch the last cup on the moving tray.",
"50":"Land all three tiers on the moving cart."}
const CATCH_BUS="Catch the moving bus."
const DELIVERED="Delivered!"
const MISSED="Missed"
const LOCKED="Locked"
const FINISH_LEVEL="Finish #%02d"
const EARLIER="Brake earlier"
const LATER="Brake later"
const SLIGHTLY_EARLIER="Brake a little earlier"
const SLIGHTLY_LATER="Brake a little later"
const BRAKE_AGAIN="Press again to brake"
const INTACT_GOALS={
"CA":"Keep all three tiers together.",
"CF":"Deliver all four cups.",
"TV":"Keep the screen and stand intact.",
"FR":"Keep the door on and closed.",
"AQ":"Keep the glass in one piece.",
"PN":"Keep the piano in one piece.",
"SO":"Deliver the sofa and both cushions.",
"BA":"Keep all three bunches.",
"PZ":"Get all five pizzas inside.",
"EG":"Keep the shell intact.",
"DU":"Keep the crown on the duck.",
"PO":"Inflate fully without a puncture."}
const AIM_GOALS={
"CA":"Land upright on the dish.",
"CF":"Center the tray and keep it level.",
"TV":"Stand the screen on the mark.",
"FR":"Land upright on the mark.",
"AQ":"Land upright on the mark.",
"PN":"Land level on the mark, lid closed.",
"SO":"Center the sofa with cushions on.",
"BA":"Center the weight, clear the ceiling.",
"PZ":"Center the stack without it sliding.",
"EG":"Land upright in the nest.",
"DU":"Float upright in the ring.",
"PO":"Center the pool on the mat."}
const RANK=["Trainee","Courier","Specialist","Express","Ace","Legend"]
const NOTE="This session only · Reload resets progress"
const TASKS={
"CA":"Keep all three tiers upright on the dish.",
"CF":"Keep four cups and center the tray.",
"TV":"Stand the unbroken screen on its base.",
"FR":"Land upright with the door closed.",
"AQ":"Land the empty tank upright on its feet.",
"PN":"Close the lid and land on both legs.",
"SO":"Both cushions must stay on the sofa.",
"BA":"Keep three bunches clear of the ceiling.",
"PZ":"Stack all five with at most 10 px of slip.",
"EG":"Seat the uncracked egg upright in the nest.",
"DU":"Keep the crown and float inside the ring.",
"PO":"Inflate both sides on the marked mat."}
const REVIEWS={"F01":"The fish didn’t order dessert.","F02":"Wrong wedding. Right flavor.",
"F03":"I meant to do that.","F04":"We got the good part.","F05":"That one was mine.",
"F06":"I saw nothing.","F07":"The neighbors tipped.","F08":"Still works.",
"F09":"Fridge works. House doesn’t.","F10":"Lovely lampshade.","F11":"Going up!",
"F12":"Outdoor seating.","F13":"It checked in itself.","F14":"He lives here now.",
"F15":"We have a balcony?","F16":"One more time!","F17":"One string left!",
"F18":"Next stop, lunch.","F19":"We waited for you.","F20":"All three tiers made it!"}
const QUIPS={"CA":"Our cake made it!","CF":"All accounted for.","TV":"Great reception.","FR":"Cool.","AQ":"The fish approves.","PN":"Perfect pitch.","SO":"Make yourself at home.","BA":"High expectations.","PZ":"Still hot!","EG":"Breakfast is served.","DU":"Long live the king.","PO":"Everybody in!"}
const GAGS={"02":"lip","03":"awning","04":"cloth","05":"detach","06":"loose_cup","07":"spill","08":"loose_cup","09":"spill","10":"entry1","11":"cloth","12":"slice","13":"antenna","14":"crack","15":"detach","16":"swing","17":"door","18":"sign","19":"flip","20":"lift","21":"umbrella","22":"lip","23":"crack","24":"hatch","25":"tray","26":"detach","27":"entry1","28":"hiss","29":"jam","30":"pad","31":"note1","32":"canopy","33":"arm","34":"dock","35":"note3","36":"ceiling","37":"pop","38":"needles","39":"entry0","40":"detach","41":"entry0","42":"bench","43":"hatch","44":"gate","45":"entry0","46":"hiss","47":"note2","48":"door","49":"save","50":"tank"}
const FAILURE={"no_bounce":"Missed the awning","roof":"No brake applied","wall":"Hit the frame","floor":"Wrong floor","outside":"Outside the window","exit":"Fell back out","timeout":"Still moving"}
const FINALE={"campaign":"All 50 delivered!","perfect":"180 stamps · Legend"}
const WHY=["Best delivery","More stamps","More intact cargo","Closer to the mark","Better angle","Equal deliveries"]

const COPY={
"routes":"Levels","garage":"Garage","pause":"Pause","settings":"Settings","challenge":"Challenges",
"resume":"Resume","back":"Back","order":"Order","retry":"Retry","restart":"Restart","next":"Next level","drive":"Drive",
"hint":"Show hint",
"daily":"Daily","duel":"Pass & Play","solo":"Solo",
"launch":"Start","choose":"Choose","neighbors":"Neighbors",
"stop":"Finish early","new":"New series","summary":"Summary",
"pass":"Ready","results":"Results","turn":"Next try","rematch":"Rematch","run":"Run again","exit_series":"Leave series",
"confirm":"Confirm","cancel":"Cancel","main":"Campaign","series_restart":"New series","clean_off":"Full view","solved":"Solved"}

const START_A_NEW_SERIES = "Start a new series?"
const LEAVE_THIS_SERIES = "Leave this series?"
const THESE_TRIES_WILL_BE_DISCARDED = "These tries will be discarded."
const PLEASE_TRY_AGAIN = "Please try again"
const INVALID_ATTEMPT = "Your attempt hasn’t been counted."
const TURN_YOUR_DEVICE_SIDEWAYS = "Turn your device sideways"
const YOUR_DELIVERY_IS_PAUSED = "Your delivery is paused."
const TAP_TO_DRIVE = "Tap to drive"
const CLICK_OR_SPACE_TO_DRIVE = "Click or Space to drive"
const TITLE = "DELIVERED!"
const HEART_GOAL = "Land the heart on the %s."
const COFFEE_GOAL = "Land the tray on the %s."
const PLAYER_TRIES = "Player %d   ·   3 tries"
const ATTEMPTS = "Best of 3 tries"
const TAP_TO_BRAKE = "Tap to brake"
const CLICK_OR_SPACE_TO_BRAKE = "Click or Space to brake"
const BRAKE = "BRAKE!"

const TRY_COUNT = "Try %d of 3"
const NEIGHBOR_RATING = "Neighbor rating"
const CUSTOMER_RATING = "Customer rating"
const PASS = "Pass"
const PAUSED = "Paused"
const SESSION = "This session only"

const STAMP_COUNT = "Delivery stamps   %d of 3"
const TRAY_GOAL = "Land upright on the moving tray."
const RETURN_DELIVERIES = "10 return deliveries"
const MAP_PROGRESS = "Finish a level to unlock the next one."
const RETURN_FIRST = "Return orders  01–05"
const RETURN_SECOND = "Return orders  06–10"
const DISPATCHER_PICK = "Dispatcher’s pick"
const NEW_FROM = "New from "
const SOLVED_ID = "Solved  ·  "
const RESUME = "Resume  ·  "

const TOTALS = "%d/50 deliveries    ·    %d/180 stamps"
const SERIES_RULES = "3 tries each   ·   One device   ·   No hints"
const DAILY_DELIVERY = "Daily delivery"
const FALLBACK = "Delivery #03"
const DAY_RECORD = "First %d   ·   Best %d"
const TOMORROW = "Tomorrow"
const PLAY_DAILY = "Play daily"
const FALLBACK_PLAY = "Play #03"
const START_DUEL = "Start duel"
const START_SERIES = "Start series"
const CHOOSE_A_CHALLENGE = "Choose a challenge"
const CHOOSE_ANY = "Unlock more challenges by completing levels."
const PASS_TO_PLAYER = "Pass to Player %d"
const HANDOFF = "Three fresh tries. No shared trails."
const DRAW = "Draw"
const PLAYER_WINS = "Player %d wins"
const BEST_OF_THREE = "Best of three"
const PLAYER = "Player %d"
const TRY = "Try %d"
const BEST_BADGE = "  ·  Best"
static func delivery_goal(s:LevelSpec)->String:
	return (COFFEE_GOAL if s.cargo.id=="CF" else HEART_GOAL)%floor_name(s)

static func stamp_goals(s:LevelSpec,special:=false)->Array:
	if special:return ORDER_GOALS[s.id]
	return [delivery_goal(s),INTACT_GOALS[s.cargo.id],AIM_GOALS[s.cargo.id] if s.tray.is_empty() else TRAY_GOAL]

static func drive_goal(s:LevelSpec)->String:
	if not s.bus.is_empty():return CATCH_BUS
	return DRIVE_GOALS.get(s.id,TASKS[s.cargo.id])

static func rating(r:Dictionary)->String:
	return NEIGHBOR_RATING if r.room>0 or r.reply!="" else CUSTOMER_RATING

# A reaction can be funny even on a miss. Only the outcome sets the score.
static func rating_points(r:Dictionary)->int:
	return 2+r.stars if r.stars>0 else (2 if r.room>0 else 1)

static func comment(r:Dictionary)->Array:
	return [reaction(r),rating_points(r)]

static func reaction(r:Dictionary)->String:
	var level:LevelSpec=Book.LEVELS[r.id]
	var cargo:=level.cargo.id
	if r.photos:return REVIEWS[r.photos[0]]
	if r.reason=="roof":return "Still on the roof."
	if r.stars and level.letter:return level.letter
	if r.id=="01" and r.stars==1:return "We’ll cut smaller slices."
	if cargo=="CF" and r.count==3:return REVIEWS.F05
	if r.id in GAGS and GAGS[r.id] in r.facts:return level.reaction
	if cargo=="FR" and r.parts[0][8]==1:return "Open-plan kitchen."
	if cargo=="TV" and r.angle>100:return "Great sound."
	if cargo=="SO" and "detach" in r.facts:return "Free cushion!"
	if cargo=="BA" and "pop" in r.facts:return "There goes another one."
	if cargo=="PN" and "ceiling" in r.facts:return "A little sharp."
	if r.stars>=2:return QUIPS[cargo]
	if r.stars==1:return "It made it!"
	return "Next window over." if r.room>0 else "So close."

static func fact(r:Dictionary,details:=false)->String:
	if r.reason=="roof":return FAILURE.roof
	var c:String=r.parts[0][0]
	if r.stars==0:return FAILURE[r.reason]
	if c=="CF":
		if details and r.cups[2]>0:return "%d on the tray + %d caught = %d cups"%[r.cups[0],r.cups[2],r.count]
		return "All four cups" if r.count==4 else "%d of 4 cups"%r.count
	if c=="CA":return "%d of 3 tiers"%r.count
	if c=="PZ":return "%d/5 pizzas"%r.count
	if c=="FR" and r.parts[0][8]<2:return "Door outside"
	if c=="FR" and r.parts[0][10]>10:return "Door open"
	if c=="BA":return "%d/3 bunches"%r.count
	if r.stars==1:return "Damaged in transit"
	return "%d px from center"%r.distance
