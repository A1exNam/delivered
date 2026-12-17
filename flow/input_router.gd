class_name InputRouter
extends Node

var items:Array=[]
var touch:=false
var held:=false
var pointer:=-1
var capture:=""
var hover:=""
var focus_index:=-1
var pending:=""
var key_mode:=false
var typing:=false
var seek:=-1.0
var field:=false
var shortcut:=""
var block_space:=false
var valid_area:=Rect2(0,0,1280,720)
var key_buffer:=""
var paste_handler:JavaScriptObject

# Accept only text explicitly pasted by the player into the focused code page.
# This never asks the OS for clipboard access.
func on_paste(args:Array)->void:
	if not typing or args.is_empty():return
	var event:JavaScriptObject=args[0]
	if not event.isTrusted or event.clipboardData==null:return
	var value:String=event.clipboardData.getData("text/plain")
	key_buffer+=value.left(64) if value.length()<=64 else "!"
	event.preventDefault()

func _exit_tree()->void:
	if paste_handler!=null:
		JavaScriptBridge.get_interface("window").removeEventListener("paste",paste_handler)
		paste_handler=null

func _ready()->void:
	touch=DisplayServer.is_touchscreen_available()
	if OS.has_feature("web"):
		paste_handler=JavaScriptBridge.create_callback(on_paste)
		JavaScriptBridge.get_interface("window").addEventListener("paste",paste_handler)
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
	seek=-1.0
	key_buffer=""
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

func _input(e:InputEvent)->void:
	var viewport:=get_viewport()
	if e is InputEventKey:
		if e.alt_pressed or e.ctrl_pressed or e.meta_pressed:return
		if not e.pressed:
			if e.keycode==KEY_SPACE:
				block_space=false
				held=false
			return
		if e.echo:return
		key_mode=true
		touch=false
		if e.is_action_pressed("exit_menu"):shortcut="back"
		elif typing and e.keycode==KEY_BACKSPACE:pending="erase"
		elif typing and e.keycode in [KEY_ENTER,KEY_KP_ENTER] and focus_id()=="":pending="launch"
		elif typing and e.unicode>=32 and not (e.keycode==KEY_SPACE and focus_id()!=""):
			focus_index=-1
			key_buffer+=String.chr(e.unicode)
		elif e.is_action_pressed("pause_game"):shortcut="pause"
		elif e.is_action_pressed("mute_game"):shortcut="sound"
		elif e.keycode in [KEY_TAB,KEY_UP,KEY_RIGHT,KEY_DOWN,KEY_LEFT]:navigate(e)
		elif e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] and focus_id()!="":
			pending=focus_id()
			block_space=e.keycode==KEY_SPACE
		else:return
		viewport.set_input_as_handled()
		return
	if e.device==InputEvent.DEVICE_ID_EMULATION:return
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if e is InputEventScreenDrag and e.index!=pointer:return
		if e is InputEventMouseMotion and pointer>=0:return
		hover=hit(e.position)
		if capture=="seek":seek=clampf((e.position.x-250.0)/780,0,1)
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
		if capture=="seek":seek=clampf((e.position.x-250.0)/780,0,1)
		if capture!="":viewport.set_input_as_handled()
	elif pointer==id:
		if not e.canceled and capture!="" and capture==item:pending=capture
		pointer=-1
		capture=""
		held=false
		viewport.set_input_as_handled()

func _unhandled_input(e:InputEvent)->void:
	if e.device==InputEvent.DEVICE_ID_EMULATION:return
	var space:bool=e is InputEventKey and not e.echo and not e.ctrl_pressed and not e.alt_pressed and not e.meta_pressed and e.is_action_pressed("drive_brake")
	var point:bool=(e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT)) and e.pressed and valid_area.has_point(e.position)
	if (space or point) and not held and not block_space and capture=="":
		held=true
		field=true
		get_viewport().set_input_as_handled()
