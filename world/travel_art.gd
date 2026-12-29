class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
const DARK_SKY:=[4,7,9]

# Address IDs predate the current map. Return deliveries have no chapter.
static func chapter(id:String)->int:
	return floori(maxi(0,Coast.STOPS.find(id))/10.0)

var number:=0
var textures:Dictionary={}
enum SetType {STREET, ICON, GARAGE}
var active_set:=SetType.STREET

func select(index:int,usage:=SetType.STREET)->void:
	if index==number and usage==active_set:return
	textures.clear()
	number=index
	active_set=usage
	if number==0:return
	if usage==SetType.STREET:
		add_sheet("places",Cuts.PLACES)
		add_sheet("neighbors",Cuts.NEIGHBORS)
		add_sheet("rides",Cuts.RIDES,"ride/")
	if usage!=SetType.ICON:add_sheet("fleet",Cuts.FLEET)
	if usage!=SetType.GARAGE:add_sheet("goods",Cuts.GOODS,"")

func add_sheet(page:String,cuts:Dictionary,prefix:="travel/")->void:
	var atlas:Texture2D=load("res://art/travel/%s%d.png"%[page,number])
	for key in cuts:
		var frame:=AtlasTexture.new()
		frame.atlas=atlas
		frame.region=cuts[key]
		frame.filter_clip=true
		textures[prefix+key]=frame
