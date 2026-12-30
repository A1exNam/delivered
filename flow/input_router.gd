class_name InputRouter
extends Node

signal volume_input(value:int,finished:bool)
const SLIDER:=Rect2(340,300,600,80)

var items:Array=[]
var touch:=false
var held:=false
var pointer:=-1
var capture:=""
var hover:=""
var focus_index:=-1
var default_action:=""
var pending:=""
var key_mode:=false
var field:=false
var sample_tick:=-1.0
var sample_usec:=0
var press_tick:=-1.0
var web_input:JavaScriptObject

func brake_time(now:int,lag_ms:float)->float:
	if sample_tick<0:return -1.0
	var dt:=clampf((now-sample_usec)*.000001-lag_ms*.001,-.1,.1)
	return maxf(0,sample_tick+dt*BrakeZone.HZ)

var shortcut:=""
var block_space:=false
var valid_area:=Rect2(0,0,1280,720)
func _ready()->void:
	touch=DisplayServer.is_touchscreen_available()
	if OS.has_feature("web"):web_input=JavaScriptBridge.get_interface("DeliveredInput")
	for action in ["drive_brake","pause_game","mute_game","exit_menu"]:
		if not InputMap.has_action(action):InputMap.add_action(action)
		var event:=InputEventKey.new()
		event.keycode={"drive_brake":KEY_SPACE,"pause_game":KEY_P,"mute_game":KEY_M,"exit_menu":KEY_ESCAPE}[action]
		InputMap.action_add_event(action,event)

func reset(drop_press:=false)->void:
	capture=""
	hover=""
	focus_index=-1
	pending=""
	shortcut=""
	field=false
	sample_tick=-1.0
	press_tick=-1.0
	if drop_press:
		held=false
		pointer=-1
		block_space=false

func hit(point:Vector2)->String:
	for index in range(items.size()-1,-1,-1):
		if items[index][1].has_point(point):return items[index][0]
	return ""

func focus_id()->String:
	return items[focus_index][0] if focus_index>=0 and focus_index<items.size() else ""

func navigate(key:InputEventKey)->void:
	if items.is_empty():return
	if focus_index>=items.size():focus_index=-1
	if key.keycode==KEY_TAB or focus_index<0:
		if focus_index<0:focus_index=items.size()-1 if key.shift_pressed else 0
		else:focus_index=posmod(focus_index+(-1 if key.shift_pressed else 1),items.size())
		return
	var current:Vector2=items[focus_index][1].get_center()
	var dir:Vector2={KEY_DOWN:Vector2.DOWN,KEY_UP:Vector2.UP,KEY_LEFT:Vector2.LEFT,KEY_RIGHT:Vector2.RIGHT}[key.keycode]
	var score:=INF
	var found:=focus_index
	for i in items.size():
		var diff:Vector2=items[i][1].get_center()-current
		if diff.dot(dir)<=0:continue
		var cost:=diff.length()+absf(dir.cross(diff))*2
		if cost<score:
			score=cost
			found=i
	focus_index=found

func slide(x:float,finished:=false)->void:
	var level:=clampf((x-SLIDER.position.x)/SLIDER.size.x,0,1)
	volume_input.emit(roundi(level*100),finished)

func _input(e:InputEvent)->void:
	var viewport:=get_viewport()
	if e is InputEventKey:
		if not e.pressed:
			if e.keycode==KEY_SPACE:
				block_space=false
				if held and pointer==-1:
					held=false
			return
		if e.alt_pressed or e.ctrl_pressed or e.meta_pressed:return
		if focus_id()=="volume" and e.keycode in [KEY_LEFT,KEY_RIGHT]:
			pending="quieter" if e.keycode==KEY_LEFT else "louder"
			viewport.set_input_as_handled()
			return
		if e.echo:return
		key_mode=true
		touch=false
		if e.is_action_pressed("exit_menu"):shortcut="back"
		elif e.is_action_pressed("pause_game"):shortcut="pause"
		elif e.is_action_pressed("mute_game"):shortcut="sound"
		elif e.keycode in [KEY_TAB,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]:navigate(e)
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
			var target:=focus_id()
			if target=="":target=default_action
			if target=="" or held or block_space or pointer!=-1:return
			pending=target
			block_space=e.keycode==KEY_SPACE
		else:return
		viewport.set_input_as_handled()
		return
	if e.device==InputEvent.DEVICE_ID_EMULATION:return
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if e is InputEventScreenDrag and e.index!=pointer:return
		if e is InputEventMouseMotion and pointer>=0:return
		hover=hit(e.position)
		if capture=="volume":slide(e.position.x)
		elif capture!="" and hover!=capture:capture=""
		return
	if not (e is InputEventMouseButton or e is InputEventScreenTouch):return
	var finger:=e is InputEventScreenTouch
	if not finger and e.button_index!=MOUSE_BUTTON_LEFT:return
	var id:int=e.index if finger else -2
	if pointer!=-1 and pointer!=id:
		viewport.set_input_as_handled()
		return
	var item:=hit(e.position)
	if e.pressed:
		if held or block_space:
			viewport.set_input_as_handled()
			return
		focus_index=-1
		key_mode=false
		touch=finger
		pointer=id
		capture=item
		if item=="volume":slide(e.position.x)
		if capture!="":viewport.set_input_as_handled()
	elif pointer==id:
		if capture=="volume":slide(e.position.x,true)
		elif not e.canceled and capture!="" and capture==item:pending=capture
		pointer=-1
		capture=""
		held=false
		viewport.set_input_as_handled()

func _unhandled_input(e:InputEvent)->void:
	if e.device==InputEvent.DEVICE_ID_EMULATION:return
	var space:bool=e is InputEventKey and not e.echo and not e.ctrl_pressed and not e.alt_pressed and not e.meta_pressed and e.is_action_pressed("drive_brake")
	var point:bool=(e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT)) and e.pressed and valid_area.has_point(e.position)
	if ((space and pointer==-1) or point) and not held and not block_space and capture=="":
		held=true
		field=true
		var lag:=float(web_input.delay()) if web_input!=null else 0.0
		press_tick=brake_time(Time.get_ticks_usec(),lag)
		get_viewport().set_input_as_handled()
