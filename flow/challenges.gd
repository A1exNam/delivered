class_name Challenges
extends RefCounted

var key:=""
var duel:=false
var day:=-1
var first:=0
var player:=0
var shots:=[[],[]]
var previous:=[]
var finished:=false

static func decode(raw:String)->String:
	var code:=raw.to_upper().replace("-","").replace(" ","")
	if code.length()!=4:return ""
	var checksum:=5
	for i in 4:
		var j:=Book.ALPHABET.find(code[i])
		if j<0:return ""
		if i<3:checksum+=[7,11,13][i]*j
		elif j!=checksum%32:return ""
	return Book.CODES.find_key(code) if code in Book.CODES.values() else ""

static func utc()->int:
	var utc_day:=floori(Time.get_unix_time_from_system()/86400.0)
	return utc_day if utc_day>=18000 and utc_day<60000 else -1

static func daily(utc_day:int)->String:
	return Book.DAILY[posmod(utc_day,30)] if utc_day>=0 else "03"

func address()->String:
	return Book.SPECIAL[key][1] if key in Book.SPECIAL else key

func reset(k:String,pair:=false,date:=-1,lead:=0)->void:
	key=k
	duel=pair
	day=date
	first=lead
	player=first
	shots=[[],[]]
	previous=[]
	finished=false

func accept(r:Dictionary,trace:Array)->void:
	if shots[player].size()>=3:return
	shots[player].append(r)
	previous=trace.duplicate(true)
	finished=shots[player].size()==3 and (not duel or player!=first)

func pass_device()->void:
	player=1-first
	previous=[]

func best(index:int)->Dictionary:
	return SessionState.best_of(shots[index],key)

func winner()->int:
	if not duel:return 0
	var comparison:=SessionState.compare(best(0),best(1),key)
	return -1 if comparison==0 else (0 if comparison>0 else 1)

func reason()->int:
	var a:=best(0)
	var b:=best(1)
	if (key in a.photos)!=(key in b.photos):return 0
	for k in 4:
		if a.score[k]!=b.score[k]:return k+1
	return 5
