class_name SessionState
extends RefCounted

var settings:={"sound":true,"music":true,"reduced":false,"ghost":true,"help":false}
var best:={}
var funny:={}
var pinned:={}
var specials:={}
var replies:={}
var solved:={}
var unlocked:={}
var equipped:=[]
var completed:={}
var ghosts:={}
var misses:={}
var day_records:={}
var last_id:=-1
var main_count:=0
var main_sum:=0
var reply_sum:=0
var endings:={}
var recommended:="01"

func can_play(key:String)->bool:
	var id:String=Book.SPECIAL[key][1] if key in Book.SPECIAL else key
	if id not in Book.LEVELS:return false
	if id.begins_with("R"):return id in replies
	return id==recommended or best.get(id,{}).get("stars",0)>0

static func compare(a:Dictionary,b:Dictionary,code:="") -> int:
	if a.is_empty():return -1
	if b.is_empty():return 1
	var x:Array=a.score.duplicate()
	var y:Array=b.score.duplicate()
	x.push_front(int(code in a.photos))
	y.push_front(int(code in b.photos))
	for i in x.size():
		if x[i]!=y[i]:return 1 if x[i]>y[i] else -1
	return 0

static func best_of(results:Array,key:String)->Dictionary:
	var winner:={}
	for r in results:
		if compare(r,winner,key)>0:winner=r
	return winner

func rank_index()->int:
	var index:=0
	for boundary in [15,45,90,150,180]:
		if main_sum+reply_sum>=boundary:index+=1
	return index

func equip(i:int)->void:
	if not unlocked.has(i):return
	var sets:=[[0,2,7],[1,5],[3,6,9],[4,8],[10,11,12,13]]
	for group in sets:
		if i in group:
			for other in group:equipped.erase(other)
	equipped.append(i)

func apply(r:Dictionary,attempt:int,trace:Array)->bool:
	if attempt<=last_id or r.invalid:return false
	last_id=attempt
	var id:String=r.id
	var s:LevelSpec=Book.LEVELS[id]
	ghosts[id]=trace.duplicate(true)
	var goal:String=r.get("trick","")
	if goal.is_empty():misses[id]=0 if r.stars>0 else misses.get(id,0)+1
	else:misses[goal]=0 if goal in r.photos else misses.get(goal,0)+1
	var previous:int=best[id].stars if best.has(id) else 0
	var gain:=maxi(0,r.stars-previous)
	if s.order<=50:
		main_sum+=gain
		if previous==0 and gain>0:main_count+=1
	elif r.stars>0:
		reply_sum+=gain
		solved[id]=true
	if not r.reply.is_empty() and not replies.has(r.reply):
		replies[r.reply]=id
	if compare(r,best.get(id,{}))>0:best[id]=r
	var humor:int=r.photos.size()*50+int(r.reply!="")*25+int("detach" in r.facts)*10+int(r.room>0)*12+r.events.size()
	r.humor=humor
	if not pinned.get(id,false) and (not funny.has(id) or funny[id].humor<humor):funny[id]=r
	var before:=unlocked.size()
	r.new_photo=false
	for key in r.photos:
		if not specials.has(key):
			specials[key]=r
			r.new_photo=true
	for i in 4:
		if specials.size()>=(i+1)*5:unlocked[10+i]=true
	if s.order<=50 and not completed.has(s.route) and route_progress(s.route)==5:
		completed[s.route]=true
		unlocked[s.route]=true
		r.route_done=true
		var target:="R%02d"%(s.route+1)
		if not replies.has(target):replies[target]=""
	r.reward=unlocked.size()>before
	r.ending=""
	for condition in [[main_count==50,"campaign"],[main_sum+reply_sum==180,"perfect"],[specials.size()==20,"album"]]:
		if condition[0] and not endings.has(condition[1]):
			endings[condition[1]]=r
			r.ending=condition[1]
	recommended="01"
	for k in range(1,51):
		if best.get("%02d"%k,{}).get("stars",0)<1:
			recommended="%02d"%k
			break
	return true

func route_progress(route:int)->int:
	var total:=0
	for i in range(1+5*route,6+5*route):
		if best.get("%02d"%i,{}).get("stars",0)>0:total+=1
	return total

func record_daily(day:int,r:Dictionary,key:String)->void:
	if not day_records.has(day):day_records[day]=[r,r]
	elif compare(r,day_records[day][1],key)>0:day_records[day][1]=r
