class_name SessionState
extends RefCounted

var settings:={"volume":100}
var best:={}
var replies:={}
var solved:={}
const DRIVERS:=["Cat","Puppy","Panda","Bunny","Raccoon","Duck"]
const DRIVER_LEVELS:=[0,3,5,10,20,35]
const SKINS:=["Classic","Surf Club","Dino Dash","Moonshot"]
const SKIN_LEVELS:=[0,5,15,30]
var driver:=0
var van_skin:=0
var pinned_skin:=false
var completed:={}
var ghosts:={}
var misses:={}
var day_records:={}
var last_id:=-1
var main_count:=0
var brake_rank:=0

# Every cleared campaign stop earns 8 + 2 per best star. The balance
# follows from the records, so loading a v1 save also credits past wins.
func coins()->int:
	return 8*main_count+2*main_sum-brake_rank*DeliveryRules.PRICE

func buy_strip()->bool:
	if not coast or brake_rank>=DeliveryRules.MAX_RANK or coins()<DeliveryRules.PRICE:return false
	brake_rank+=1
	save_local()
	return true

var main_sum:=0
var reply_sum:=0
var endings:={}
var recommended:="01"

var coast:=false
var persistent:=false
var browser_store:JavaScriptObject
const FILE:="user://coast-v1.json"

func stop_count()->int:
	return Coast.STOPS.size() if coast else 50

func level_for(id:String)->LevelSpec:
	return Book.campaign(id) if coast else Book.LEVELS[id]

func address(slot:int)->String:
	return Coast.STOPS[slot-1] if coast else "%02d"%slot

func number(id:String)->String:
	if not coast or id.begins_with("R"):return id
	return "%02d"%(Coast.STOPS.find(id)+1)

func block(s:LevelSpec)->int:
	if s.id.begins_with("R") or not coast:return s.route
	return floori((int(number(s.id))-1)/5.0)

func page_for(s:LevelSpec)->int:
	if s.id.begins_with("R"):return 0
	return block(s)>>1

func route_name(index:int)->String:
	return Coast.NAMES[index] if coast else Book.ROUTES[index]

func skin_available(index:int)->bool:
	return index>=0 and index<SKINS.size() and main_count>=SKIN_LEVELS[index]

func choose_skin(index:int)->void:
	if skin_available(index):
		van_skin=index
		pinned_skin=true

func choose_driver(index:int)->void:
	if index>=0 and index<DRIVERS.size() and main_count>=DRIVER_LEVELS[index]:driver=index

# No shot bodies, cookies, remote calls or personal data. Only best scores,
# unlocked side jobs, van, preferences and the selected driver survive a restart.
func export_data()->String:
	var marks:={}
	for id in best:
		if best[id].stars>0:marks[id]=best[id].score
	return JSON.stringify({"marks":marks,"replies":replies,"settings":settings,"driver":driver,
		"strip":brake_rank,"pinned_skin":pinned_skin,"skin":van_skin})

func import_data(data:String)->void:
	var raw=JSON.parse_string(data)
	if not raw is Dictionary or not raw.get("marks") is Dictionary:return
	var prefs=raw.get("settings")
	if prefs is Dictionary:
		var value=prefs.get("volume")
		if value is int or value is float:settings.volume=clampi(roundi(value),0,100)
		elif prefs.get("music",true)==false and prefs.get("sound",true)==false:settings.volume=0
	var links=raw.get("replies")
	if links is Dictionary:
		for k in links:
			if k in Book.LEVELS and k.begins_with("R") and links[k] is String and links[k] in Book.LEVELS:replies[k]=links[k]
	var ids:=Coast.STOPS.duplicate()
	for j in range(1,11):ids.append("R%02d"%j)
	for id in ids:
		var points=raw.marks.get(id)
		if not can_play(id) or not points is Array or points.size()!=4:continue
		if not points.all(func(n):return (n is float or n is int) and is_finite(n) and absf(n)<100000):continue
		if points[0] not in [1.0,2.0,3.0]:continue
		var mark:={"id":id,"stars":int(points[0]),"score":points,"invalid":false,"reply":""}
		apply(mark,last_id+1,[])
	last_id=-1
	brake_rank=0
	var rank=raw.get("strip",0)
	if (rank is float or rank is int) and is_finite(rank):
		brake_rank=clampi(int(rank),0,mini(DeliveryRules.MAX_RANK,floori(coins()/float(DeliveryRules.PRICE))))
	# Replaying marks earns the highest available van, including for v1
	# saves. Honour a pinned classic, but never treat a paint ID as a skin.
	var selected=raw.get("skin")
	if raw.get("pinned_skin")==true and (selected is float or selected is int):
		choose_skin(int(selected))
	elif selected==null and raw.get("pinned_paint")==true and raw.get("paint")==0:
		choose_skin(0)
	var face=raw.get("driver")
	if face is int or face is float:choose_driver(int(face))

# Editor playtests start clean. Only the normal storage path can enable
# save_local(), so an isolated run cannot overwrite the existing profile.
static func should_persist(editor_build:bool, args:PackedStringArray)->bool:
	return "--fresh" not in args and (not editor_build or "--keep-progress" in args)

func load_local()->void:
	if not should_persist(OS.has_feature("editor"),OS.get_cmdline_user_args()):return
	var disk:=OS.is_userfs_persistent()
	persistent=disk
	if OS.has_feature("web"):
		browser_store=JavaScriptBridge.get_interface("DeliveredSave")
		if browser_store!=null:
			var data:Variant=browser_store.read()
			if data is String:
				persistent=true
				if not data.is_empty():
					import_data(data)
					return
			else:browser_store=null
	# Preserve earlier Web saves and support the native project.
	if disk and FileAccess.file_exists(FILE):
		import_data(FileAccess.get_file_as_string(FILE))

func save_local()->void:
	if not persistent:return
	var data:=export_data()
	if browser_store!=null:
		persistent=browser_store.write(data)
		return
	var output:=FileAccess.open(FILE,FileAccess.WRITE)
	if output==null:
		persistent=false
		return
	output.store_string(data)
	output.close()

func can_play(id:String)->bool:
	if id not in Book.LEVELS and not (coast and id in Coast.STOPS):return false
	if id.begins_with("R"):return id in replies
	return id==recommended or best.get(id,{}).get("stars",0)>0

static func compare(a:Dictionary,b:Dictionary) -> int:
	if a.is_empty():return -1
	if b.is_empty():return 1
	var x:Array=a.score
	var y:Array=b.score
	for i in x.size():
		if x[i]!=y[i]:return 1 if x[i]>y[i] else -1
	return 0

static func best_of(results:Array)->Dictionary:
	var winner:={}
	for r in results:
		if compare(r,winner)>0:winner=r
	return winner

func rank_index()->int:
	var index:=0
	for boundary in [15,45,90,150,180]:
		if main_sum+reply_sum>=boundary:index+=1
	return index

func apply(r:Dictionary,attempt:int,trace:Array)->bool:
	if attempt<=last_id or r.invalid:return false
	last_id=attempt
	var id:String=r.id
	var s:=level_for(id)
	ghosts[id]=trace.duplicate(true)
	misses[id]=0 if r.stars>0 else misses.get(id,0)+1
	var previous:int=best[id].stars if best.has(id) else 0
	var gain:=maxi(0,r.stars-previous)
	r.coins=0
	var before:=main_count
	if not id.begins_with("R"):
		if coast and gain>0:r.coins=DeliveryRules.REWARDS[r.stars]-DeliveryRules.REWARDS[previous]
		main_sum+=gain
		if previous==0 and gain>0:main_count+=1
	elif r.stars>0:
		reply_sum+=gain
		solved[id]=true
	if not r.reply.is_empty() and not replies.has(r.reply):
		replies[r.reply]=id
	if compare(r,best.get(id,{}))>0:best[id]=r
	var route_index:=block(s)
	if not id.begins_with("R") and not completed.has(route_index) and route_progress(route_index)==5:
		completed[route_index]=true
		r.route_done=true
		var target:="R%02d"%(route_index+1)
		if route_index<10 and not replies.has(target):replies[target]=""
	r.reward=main_count>before and main_count in DRIVER_LEVELS
	r.new_skin=""
	if main_count>before and main_count in SKIN_LEVELS:
		var unlocked:=SKIN_LEVELS.find(main_count)
		r.new_skin=SKINS[unlocked]
		if not pinned_skin:van_skin=unlocked
	r.ending=""
	for condition in [[main_count==stop_count(),"campaign"],[main_sum+reply_sum==stop_count()*3+30,"perfect"]]:
		if condition[0] and not endings.has(condition[1]):
			endings[condition[1]]=r
			r.ending=condition[1]
	recommended="01"
	for k in range(1,stop_count()+1):
		if best.get(address(k),{}).get("stars",0)<1:
			recommended=address(k)
			break
	return true

func route_progress(route:int)->int:
	var total:=0
	for i in range(1+5*route,6+5*route):
		if best.get(address(i),{}).get("stars",0)>0:total+=1
	return total

func record_daily(day:int,r:Dictionary)->void:
	if not day_records.has(day):day_records[day]=[r,r]
	elif compare(r,day_records[day][1])>0:day_records[day][1]=r
