class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
const DARK_SKY:=[4,7,9]

# Address IDs predate the current map. Return deliveries have no chapter.
static func chapter(id:String)->int:
	return floori(maxi(0,Coast.STOPS.find(id))/10.0)

var number:=0
var textures:Dictionary={}

func select(index:int)->void:
	if index==number:return
	textures.clear()
	number=index
	if number==0:return
	add_sheet("places",Cuts.PLACES)
	add_sheet("neighbors",Cuts.NEIGHBORS)

func add_sheet(page:String,cuts:Dictionary)->void:
	var atlas:Texture2D=load("res://art/travel/%s%d.png"%[page,number])
	for key in cuts:
		var frame:=AtlasTexture.new()
		frame.atlas=atlas
		frame.region=cuts[key]
		frame.filter_clip=true
		textures["travel/"+key]=frame
