class_name AudioDirector
extends Node

const Clips=preload("res://audio/clips.gd")
var voices:Array[AudioStreamPlayer]=[]
var unlocked:=false
var muted:=false
var since:={}
var settings:Dictionary
var next:=2
var fanfare:=0.0

func _ready()->void:
	for i in 10:
		var player:=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)

func enable()->void:
	if unlocked:return
	unlocked=true
	sync()

func sync()->void:
	if not unlocked:return
	if settings.music and not voices[0].playing and not muted:
		_start(0,"music",-22,1.0)
	if not settings.music:voices[0].stop()
	if not settings.sound:stop_effects()
	for player in voices:player.stream_paused=muted

func focus(on:bool)->void:
	muted=not on
	if muted:stop_effects()
	sync()

func stop_effects()->void:
	for i in range(1,10):voices[i].stop()
	since.clear()

func _start(i:int, key:String, volume:float, pitch:float)->void:
	var v:=voices[i]
	v.stop()
	v.stream=Clips.SOUNDS[key]
	v.volume_db=volume
	v.pitch_scale=pitch
	v.play()

func effect(key:String,pitch:=1.0,volume:=-14.0)->void:
	if muted or not unlocked or not settings.sound:return
	var now:=Time.get_ticks_msec()
	if now-since.get(key,-1000)<45:return
	since[key]=now
	_start(next,key,volume,pitch)
	next=2+(next-1)%8

func drive()->void:
	stop_effects()
	effect("start")
	if unlocked and settings.sound:_start(1,"drive_loop",-21,.85)

func engine(tick:int)->void:
	if settings.sound and unlocked and not muted:
		if not voices[1].playing:_start(1,"drive_loop",-21,1)
		voices[1].pitch_scale=.84+tick*.005

func brake()->void:
	voices[1].stop()
	effect("tire_stop")
	effect("release",1.3,-17)
	effect("whoosh",1.0,-17)

func contact(ev:Array)->void:
	var sound:String={
		"note1":"piano_1","note2":"piano_2","note3":"piano_3","awning":"spring","pad":"spring",
		"crack":"glass","swing":"door","door":"door","jam":"hiss","hiss":"hiss","cup100":"cup_roll",
		"spill":"cup_fall","save":"glass","hatch":"egg_crack","shell":"egg_crack","ground":"wood",
		"tank":"icing","detach":"icing","water":"water","pop":"string_pop","cloth":"fabric",
		"tray":"fabric","wall":"metal","gate":"metal","lift":"metal","back":"wood","ceiling":"wood",
		"spring":"spring","lip":"wood","balcony":"wood","net":"fabric","nest":"fabric"}.get(ev[1],"")
	if sound!="":effect(sound,clampf(.96+ev[4]*.00026,.94,1.14))
	if ev[5]=="DU" and ev[4]>0:effect("duck")

func finish(result:Dictionary)->void:
	voices[1].stop()
	effect("camera",1,-12)
	if result.get("trick","")!="":
		if result.trick in result.photos:effect("rare")
		return
	if result.stars>0:effect("stamp_"+str(result.stars),1,-10)
	else:effect("cup_fall",.7)
	if result.get("new_photo",false):effect("rare")
