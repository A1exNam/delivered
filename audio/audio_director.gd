class_name AudioDirector
extends Node

const Clips=preload("res://audio/clips.gd")
const MUSIC_GAIN:=-14.0
const TRANSITION:=.55
var district:=0
var outgoing:=AudioStreamPlayer.new()
var transition:Tween
var voices:Array[AudioStreamPlayer]=[]
var unlocked:=false
var muted:=false
var since:={}
var settings:Dictionary
var next:=2
var receipt:Array[ReceiptCue]=[]

func _ready()->void:
	add_child(outgoing)
	for i in 10:
		var player:=AudioStreamPlayer.new()
		add_child(player)
		voices.append(player)

func enable()->void:
	if unlocked:return
	unlocked=true
	sync()

# Only an actual change of district swaps players. Restart, Next within
# the same neighbourhood and a trip to the garage preserve the playhead.
func select_music(index:int)->void:
	if index==district:return
	district=index
	if unlocked:sync()

func finish_mix()->void:
	if transition!=null:
		transition.kill()
		transition=null
	outgoing.stop()
	voices[0].volume_db=MUSIC_GAIN

func play_music()->void:
	var theme:AudioStreamOggVorbis=Clips.THEMES[district]
	if voices[0].playing and voices[0].stream==theme:return
	finish_mix()
	if voices[0].playing:
		var old:=voices[0]
		voices[0]=outgoing
		outgoing=old
	var incoming:=voices[0]
	incoming.stream=theme
	incoming.volume_linear=0.0
	incoming.play()
	transition=create_tween()
	transition.tween_property(incoming,"volume_linear",db_to_linear(MUSIC_GAIN),TRANSITION).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if outgoing.playing:
		transition.parallel().tween_property(outgoing,"volume_linear",0.0,TRANSITION).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	transition.tween_callback(outgoing.stop)

func sync()->void:
	var level:float=settings.volume*.01
	AudioServer.set_bus_mute(0,level<=0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,level)))
	if not unlocked:return
	if level<=0:
		finish_mix()
		voices[0].stop()
		stop_effects()
	elif muted:
		finish_mix()
	else:
		play_music()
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
	if muted or not unlocked or settings.volume==0:return
	var now:=Time.get_ticks_msec()
	if now-since.get(key,-1000)<45:return
	since[key]=now
	_play_effect(key,pitch,volume)

func _play_effect(key:String,pitch:float,volume:float)->void:
	_start(next,key,volume,pitch)
	next=2+(next-1)%8

func drive()->void:
	# Web audio unlocks through the Start gesture. Desktop simulations
	# can also start a drive directly without going through the HUD.
	if not OS.has_feature("web"):enable()
	stop_effects()
	effect("start")
	if unlocked and settings.volume>0:_start(1,"drive_loop",-25,.85)

func engine(road:BrakeRun)->void:
	if settings.volume>0 and unlocked and not muted:
		if not voices[1].playing:_start(1,"drive_loop",-25,1)
		var speed:=road.speed(road.frame)
		voices[1].pitch_scale=.59+speed*.0048
		voices[1].volume_db=-33+minf(8,speed*.08)

func brake(precision:float,perfect:bool)->void:
	voices[1].stop()
	effect("tire_stop",.74+.22*precision,-18+4*precision)
	effect("hiss",.72+.30*precision,-25+5*precision)
	if perfect:
		effect("receipt_stamp",.62,-9)
		effect("receipt_click",1.24,-10)

func launch(power:float)->void:
	effect("release",.85+.45*power,-20+5*power)
	if power>.65:effect("metal",1.72,-24+6*power)
	if power>.04:effect("whoosh",.78+.28*power,-25+10*power)

func crash(speed:float)->void:
	voices[1].stop()
	var force:=clampf(speed/225.0,0,1)
	effect("metal",.72,-12+5*force)
	effect("wood",.64,-11+4*force)
	effect("hiss",.58,-17)

func contact(ev:Array)->void:
	var sound:String={
		"note1":"piano_1","note2":"piano_2","note3":"piano_3","awning":"spring","pad":"spring",
		"crack":"glass","swing":"door","door":"door","jam":"hiss","hiss":"hiss","loose_cup":"cup_roll",
		"spill":"cup_fall","save":"glass","hatch":"egg_crack","shell":"egg_crack","ground":"wood",
		"tank":"icing","detach":"icing","water":"water","pop":"string_pop","cloth":"fabric",
		"tray":"fabric","wall":"metal","gate":"metal","lift":"metal","back":"wood","ceiling":"wood",
		"spring":"spring","roof":"wood","shade":"fabric","board":"spring","steel":"metal",
		"ball":"spring","balloon":"string_pop","cups":"cup_roll","vault":"spring",
		"crane":"metal","fan":"hiss","cart":"metal","truck":"spring","belt":"hiss",
		"glass":"glass","bell":"piano_3","paper":"egg_crack","switch":"receipt_click",
		"jet":"water","dolphin":"water","airship":"fabric","bubble":"string_pop","pinwheel":"whoosh",
		"lever":"door","domino":"wood","turn":"spring","sling":"spring","lip":"wood","balcony":"wood","net":"fabric","nest":"fabric"}.get(ev[1],"")
	if sound!="":effect(sound,clampf(.96+ev[4]*.00026,.94,1.14))
	if ev[5]=="DU" and ev[4]>0:effect("duck")

func finish(flow:GameFlow)->void:
	voices[1].stop()
	# Confetti starts at the landing, before the receipt fades in. Keep
	# this separate from the staggered cues even on a long first frame.
	if flow.goal_met():effect("receipt_confetti",1.0,-6)
	receipt=ReceiptCue.sequence(flow)

func advance_receipt(elapsed:float)->void:
	# Consume each cue once, even on mute. A slow frame should never turn
	# several missed points into a burst or replay them on the next draw.
	var latest:ReceiptCue
	while not receipt.is_empty() and receipt[0].at<=elapsed:
		latest=receipt.pop_front()
	if latest==null or elapsed-latest.at>.12:return
	if muted or not unlocked or settings.volume==0:return
	_play_effect(latest.key,latest.pitch,latest.db)

func skip_receipt()->void:
	receipt.clear()
	stop_effects()
	effect("receipt_click",1.08,-12)
