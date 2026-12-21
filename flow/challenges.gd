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

static func utc()->int:
	var utc_day:=floori(Time.get_unix_time_from_system()/86400.0)
	return utc_day if utc_day>=18000 and utc_day<60000 else -1

static func daily(utc_day:int)->String:
	var job:String=Book.DAILY[posmod(utc_day,30)] if utc_day>=0 else "03"
	return Book.SPECIAL[job][1] if job in Book.SPECIAL else job

func address()->String:
	return key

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
	return SessionState.best_of(shots[index])

func winner()->int:
	if not duel:return 0
	var comparison:=SessionState.compare(best(0),best(1))
	return -1 if comparison==0 else (0 if comparison>0 else 1)

func reason()->int:
	var a:=best(0)
	var b:=best(1)
	for k in 4:
		if a.score[k]!=b.score[k]:return k+1
	return 5
