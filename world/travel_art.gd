class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
const Orders=preload("res://world/order_book.gd")
const DARK_SKY:=[4,7,9]

# Address IDs predate the current map. Return deliveries have no chapter.
static func chapter(id:String)->int:
	return floori(maxi(0,Coast.STOPS.find(id))/10.0)

var slot:=0
var parcel:={}
var cells:Array[AtlasTexture]=[]

static func order_slot(address:String)->int:
	var index:=Coast.STOPS.find(address)+1
	return index if Orders.ITEMS.has(index) else 0

# The 28 large order, resident and obstacle sheets ship at full resolution.
# Generate the same lower levels as the importer once per loaded sheet.
# Reuse Godot's resource cache so street, map and Next share one texture
# and old districts can be freed when the last atlas region is released.
static func scaled_sheet(page:String,index:int)->Texture2D:
	var path:="res://art/travel/%s%d.png"%[page,index]
	var source:Texture2D=load(path)
	if page=="places" or source is ImageTexture:return source
	var pixels:=source.get_image()
	if pixels==null or pixels.generate_mipmaps()!=OK:
		push_error("Cannot build mipmaps for "+path)
		return source
	var sheet:=ImageTexture.create_from_image(pixels)
	if page=="orders":sheet.set_meta(&"order_mask",CargoContact.mask_for(pixels))
	sheet.take_over_path(path)
	return sheet

func load_orders()->void:
	var atlas:=scaled_sheet("orders",number)
	for index in 6*roundi(atlas.get_height()/268.0):
		var region:=Rect2(index%6*300+6,floori(index/6.0)*268+6,288,256)
		cells.append(PierArt.region(atlas,region))
var number:=0
var textures:Dictionary={}
enum SetType {STREET, ICON}
var active_set:=SetType.STREET

# Independent of the street. Garage previews and the active van share
# the same small sheets without loading any other district's scenery.
static var fleets:={}

static func fleet(index:int)->Dictionary:
	if not fleets.has(index):
		var parts:={}
		if index==0:
			parts.cab=Art.ITEMS["van/truck_body"][0]
			parts.wheel=Art.ITEMS["van/wheel"][0]
			parts.rack=PierArt.TEXTURES["van/ramp"]
			for pose in ["driver","driver_blink","driver_surprise"]:
				parts[pose]=Art.ITEMS["van/"+pose][0]
		else:
			var sheet:Texture2D=load("res://art/travel/fleet%d.png"%index)
			for key in Cuts.FLEET:
				parts[key]=PierArt.region(sheet,Cuts.FLEET[key])
		fleets[index]=parts
	return fleets[index]

func select(index:int,usage:=SetType.STREET,address:="")->void:
	slot=order_slot(address) if index==chapter(address) else 0
	parcel=Orders.ITEMS.get(slot,{})
	if index==number and usage==active_set:
		if slot and cells.is_empty():load_orders()
		return
	cells.clear()
	textures.clear()
	number=index
	active_set=usage
	if slot:load_orders()
	if number==0:return
	if usage==SetType.STREET:
		add_sheet("places",Cuts.PLACES)
		add_sheet("neighbors",Cuts.NEIGHBORS)
		add_sheet("rides",Cuts.RIDES,"ride/")
		# Wheels on local obstacles, buses and tables belong to the street.
		textures["travel/wheel"]=fleet(number).wheel

func add_sheet(page:String,cuts:Dictionary,prefix:="travel/")->void:
	var atlas:=scaled_sheet(page,number)
	for key in cuts:
		var frame:=AtlasTexture.new()
		frame.atlas=atlas
		frame.region=cuts[key]
		frame.filter_clip=true
		textures[prefix+key]=frame
