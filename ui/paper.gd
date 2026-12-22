class_name Paper
extends ArtLayer

const UI_FONT=preload("res://text/fonts/OpenSans-Bold.ttf")
var patches:Array[NinePatchRect]=[]
var used:=0
var router:InputRouter
var flow:GameFlow
var active:=""
var over:=""
var focus:=""

func reset_page()->void:
	begin()
	used=0
	focus=router.focus_id()
	active=router.capture
	over=router.hover
	router.items=[]

func done()->void:
	end()
	for i in range(used,patches.size()):patches[i].visible=false

func paper(x:float,y:float,w:float,h:float,skin:="receipt",opacity:=1.0,amount:=1.0)->NinePatchRect:
	if used==patches.size():
		var created:=NinePatchRect.new()
		created.mouse_filter=Control.MOUSE_FILTER_IGNORE
		for side in 4:created.set_patch_margin(side,24)
		add_child(created)
		patches.append(created)
	var patch:=patches[used]
	used+=1
	order+=1
	patch.z_index=order
	patch.visible=true
	patch.texture=Art.ITEMS["ui/"+skin][0]
	patch.position=Vector2(x-w/2,y-h/2)
	patch.size=Vector2(w,h)
	patch.modulate=Color(amount,amount,amount,opacity)
	return patch

func text_at(value:String,x:float,y:float,w:float,fs:=27,light:=false,heavy:=false,left:=false)->Label:
	words(value,x,y,w,fs,light)
	var l:=labels[written-1]
	l.remove_theme_constant_override("outline_size")
	l.remove_theme_color_override("font_outline_color")
	l.remove_theme_color_override("font_shadow_color")
	l.remove_theme_constant_override("shadow_offset_y")
	l.modulate=Color.WHITE
	l.pivot_offset=Vector2.ZERO
	l.scale=Vector2.ONE
	var ft:Font=DISPLAY if heavy else UI_FONT
	if l.get_theme_font("font")!=ft:l.add_theme_font_override("font",ft)
	while fs>17 and ft.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w:
		fs-=1
	l.add_theme_font_size_override("font_size",fs)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	l.rotation=0
	l.clip_text=true
	l.size=Vector2(w,fs*1.65)
	l.position=Vector2(x,y)-l.size*.5
	return l

func area(action:String,x:float,y:float,w:float,h:float)->void:
	router.items.append([action,Rect2(x-w*.5,y-h*.5,w,h)])
	if action==focus:
		paper(x,y,w+12,h+12,"focus")
		paper(x,y,w+6,h+6,"focus",1,5)

func button_base(action:String,x:float,y:float,w:float,h:float,primary:=false)->void:
	var highlight:=active==action
	var shade:=1.0
	if over==action and not router.touch:shade=1.16 if primary else .96
	if highlight:shade=.84
	paper(x,y,w,h,"button_primary" if primary else "button_secondary",1,shade)
	area(action,x,y,w,h)

func btn(action:String,x:float,y:float,w:float,h:=78.0,primary:=false,caption:="",icon:="",fs:=27)->void:
	var title:String=caption if caption!="" else ("" if icon!="" else English.COPY.get(action,action))
	button_base(action,x,y,w,h,primary)
	if icon!="":
		var size:=minf(57,h*.62)
		pic("ui/"+icon,x if title=="" else x-w/2+34,y-3,size,size,0,1,7.5 if primary else 1.0)
	if title!="":
		var offset:=25 if icon!="" else 0
		text_at(title,x+offset,y-3,w-19-2*offset,fs+3,primary,true)

func heading(title:String,subtitle:="")->void:
	paper(640,360,1380,820,"panel")
	btn("back",72,68,82,80,false,"","back")
	text_at(title,640,58,900,48,false,true)
	if subtitle!="":text_at(subtitle,640,115,1160,25)

func pager(page:int,total:int,y:=568.0)->void:
	if total>1:
		btn("prev_page",502,y,85,76,false,"","arrow_left")
		text_at("%d / %d"%[page+1,total],640,y,157,27,false,true)
		btn("next_page",778,y,85,76,false,"","arrow_right")

func stamp(r:Dictionary,j:int,x:float,y:float,size:float)->void:
	var art:="stamp_"+str(j+1)
	for index in r.get("skins",[]):
		if index in [3,6,9] and j==2:art={3:"stamp_window",6:"stamp_note",9:"stamp_wings"}[index]
	pic("ui/"+art,x,y,size,size,0,1.0 if r.get("stars",0)>j else .19)

func stamps(r:Dictionary,x:float,y:float,size:float)->void:
	for j in 3:stamp(r,j,x+(j-1)*size*1.08,y,size)
