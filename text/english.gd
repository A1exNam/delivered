class_name English
extends RefCounted

const STAMPS=["MISSED","DELIVERED","INTACT","SPOT ON"]
const STAMP_LABELS=["Delivered","Intact","On target"]
const TRICK_GOALS={
"F01":"Feed cake to the fish in 2B.",
"F02":"Aim for the other wedding in 3A.",
"F03":"Bounce the cake off the awning into 3C.",
"F04":"Land one cake tier on each plate.",
"F05":"Deliver exactly 99 cups to 3A.",
"F06":"Catch the last cup on the saucer in 3A.",
"F07":"Send 40 pizzas to 4P and 10 to 3P.",
"F08":"Crack the screen, then land the TV in 3C.",
"F09":"Leave the fridge door outside.",
"F10":"Flip the tank over the lamp.",
"F11":"Ride the lift up to 4F with the fish tank.",
"F12":"Land the sofa on the umbrella at 2S.",
"F13":"Hatch the egg before it reaches the nest.",
"F14":"Land the crowned duck in the lower pool.",
"F15":"Wedge the inflating pool in the arch.",
"F16":"Play the pad, awning and table.",
"F17":"Pop two bunches. Deliver the last.",
"F18":"Land all 50 pizzas as the bus pulls away.",
"F19":"Deliver 99 cups, then catch the last one.",
"F20":"Land perfectly on the moving cart."}
const DRIVE_GOALS={
"01":"Watch the front wheel. Brake on the stripes.",
"02":"Aim high. The lower wedding is a decoy.",
"03":"Bounce off the awning or fly over it.",
"04":"Time your landing on the moving dish.",
"05":"Aim for the top plate. Can you split the tiers?",
"06":"Keep all 100 cups on the tray.",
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
const TRICK_PROGRESS="Bonus photos   ·   %d of 20 collected"
const BACK_TO_ORDER="Back to #%s"
const GOT_IT="Photo earned!"
const TRY_AGAIN="No photo yet"
const TRICK_NEXT="Next photo"
const DELIVERED="Delivered!"
const MISSED="Missed"
const LOCKED="Locked"
const FINISH_LEVEL="Finish #%02d"
const BONUS_HELP="Pick a goal to earn a bonus photo."
const EARLIER="Brake earlier"
const LATER="Brake later"
const SLIGHTLY_EARLIER="Brake a little earlier"
const SLIGHTLY_LATER="Brake a little later"
const BRAKE_AGAIN="Press again to brake"
const INTACT_GOALS={
"CA":"Keep all three tiers together.",
"CF":"Deliver all 100 cups.",
"TV":"Keep the screen and stand intact.",
"FR":"Keep the door on and closed.",
"AQ":"Keep the glass in one piece.",
"PN":"Keep the piano in one piece.",
"SO":"Deliver the sofa and both cushions.",
"BA":"Keep all three bunches.",
"PZ":"Get all 50 pizzas inside.",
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
const FAILURE={"roof":"No brake applied","wall":"Hit the frame","floor":"Wrong floor","outside":"Outside the window","exit":"Fell back out","timeout":"Still moving"}
const FINALE={"campaign":"All 50 delivered!","perfect":"180 stamps · Legend","album":"20 impossible photos"}
const WHY=["Special photo","More stamps","More intact cargo","Closer to the mark","Better angle","Equal deliveries"]
const OPTIONS={"sound":"Sound","music":"Music","reduced":"Reduced motion","ghost":"Show previous shot","help":"Help"}
const COPY={
"routes":"Levels","album":"Album","garage":"Garage","pause":"Pause","settings":"Settings","challenge":"Challenges",
"resume":"Resume","back":"Back","order":"Order","retry":"Retry","restart":"Restart","next":"Next level","drive":"Drive",
"proof":"Details","hide":"Hide UI","replay":"Watch throw","pin":"Pin in album","unpin":"Unpin","clean":"With code",
"only_photo":"Photo only","options":"Photo options","beat":"Set up challenge","hint":"Show hint","no_hint":"Hide hint","perfect_hint":"Spot on hint",
"daily":"Daily","duel":"Pass & Play","solo":"Solo","code":"Enter code","clear":"Clear","erase":"Delete",
"launch":"Start","choose":"Choose","neighbors":"Neighbors","best":"Best","funny":"Funniest","special":"Bonus photos",
"equip":"Equip","default":"Default","listen":"Listen","stop":"Finish early","new":"New series","summary":"Summary",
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
const HEART_GOAL = "Land the part with the heart in %s."
const COFFEE_GOAL = "Land the coffee tray in %s."
const PLAYER_TRIES = "Player %d   ·   3 tries"
const ATTEMPTS = "Best of 3 tries"
const TAP_TO_BRAKE = "Tap to brake"
const CLICK_OR_SPACE_TO_BRAKE = "Click or Space to brake"
const BRAKE = "BRAKE!"
const REWARD = "%s unlocked"
const TRY_COUNT = "Try %d of 3"
const NEIGHBOR_RATING = "Neighbor rating"
const CUSTOMER_RATING = "Customer rating"
const PASS = "Pass"
const PAUSED = "Paused"
const SESSION = "This session only"
const OPTION_ON = "    ON"
const OPTION_OFF = "    OFF"
const HIDE = "Hide"
const STAMP_COUNT = "%d/3 delivery stamps"
const SHOW_FINAL = "Show final position"
const SHOW_MOMENT = "Show key moment"
const MOMENT = "Key moment"
const FINAL_POSITION = "Final position"
const FULL_SCREEN = "Full screen"
const EXIT_PHOTO = "Tap, click or press Space to return."
const PIN_HELP = "Keep this shot in Funniest for this session."
const PINNED_HELP = "Pinned in Funniest until you unpin it."
const CHALLENGE_CODE = "Challenge code %s"
const SHARE_CODE = "Use Enter code in Challenges to play the same task."
const CODE_HELP = "Your score stays on this device."
const MATCH_TRIES = "Play solo or take turns on one device. Three tries each."
const TRAY_GOAL = "Land upright on the moving tray."
const RETURN_DELIVERIES = "10 return deliveries"
const MAP_PROGRESS = "Finish a level to unlock the next one."
const RETURN_FIRST = "Return orders  01–05"
const RETURN_SECOND = "Return orders  06–10"
const DISPATCHER_PICK = "Dispatcher’s pick"
const NEW_FROM = "New from "
const SOLVED_ID = "Solved  ·  "
const RESUME = "Resume  ·  "
const ALBUM_COUNT = "Album  ·  %d/20"
const EVERY_THROW_LEAVES_A_PHOTO = "Every throw leaves a photo."
const ALBUM_HELP = "Try a delivery or pick a goal in Bonus photos."
const PINNED = "  ·  Pinned"
const REWARDS = "     ·     %d / 14 rewards"
const EQUIPPED = "Equipped"
const AVAILABLE = "Available"
const COMPLETE = "Complete "
const FIND_SPECIAL_PHOTOS = "Find %d special photos"
const TOTALS = "%d/50 deliveries    ·    %d/180 stamps    ·    %d/20 photos"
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
const PHOTO_MATCHED = "Photo matched!"
const TRY_THAT_PHOTO_AGAIN = "Try that photo again"
const PLAYER = "Player %d"
const TRY = "Try %d"
const BEST_BADGE = "  ·  Best"
const REPLAY_BEST = "Replay best"
const CHECK_CODE = "Check the four characters"
const INVALID_CODE = "Invalid code. Check all four characters."
const LOCKED_CODE = "This challenge is locked. Play more levels to unlock it."

static func delivery_goal(s:LevelSpec)->String:
	return (COFFEE_GOAL if s.cargo.id=="CF" else HEART_GOAL)%s.goal

static func stamp_goals(s:LevelSpec)->Array:
	return [delivery_goal(s),INTACT_GOALS[s.cargo.id],AIM_GOALS[s.cargo.id] if s.tray.is_empty() else TRAY_GOAL]

static func drive_goal(s:LevelSpec)->String:
	if not s.bus.is_empty():return CATCH_BUS
	return DRIVE_GOALS.get(s.id,TASKS[s.cargo.id])

static func rating(r:Dictionary)->String:
	return NEIGHBOR_RATING if r.room>0 or r.reply!="" else CUSTOMER_RATING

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

static func fact(r:Dictionary,details:=false)->String:
	if r.reason=="roof":return FAILURE.roof
	var c:String=r.parts[0][0]
	if r.stars==0:return FAILURE[r.reason]
	if c=="CF":
		if details and r.cups[2]>0:return "%d on the tray + %d caught = %d cups"%[r.cups[0],r.cups[2],r.count]
		return "All 100 cups" if r.count==100 else "%d of 100 cups"%r.count
	if c=="CA":return "%d of 3 tiers"%r.count
	if c=="PZ":return "%d/50 pizzas"%r.count
	if c=="FR" and r.parts[0][8]<2:return "Door outside"
	if c=="FR" and r.parts[0][10]>10:return "Door open"
	if c=="BA":return "%d/3 bunches"%r.count
	if r.stars==1:return "Damaged in transit"
	return "%d px from center"%r.distance
