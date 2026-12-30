class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
# The editor can still have the district tables from before the shared sheet.
const VariantCuts=preload("res://world/travel_variants.gd")
const Orders=preload("res://world/order_book.gd")
const DARK_SKY:=[4,7,9]

# Address IDs predate the current map. Return deliveries have no chapter.
static func chapter(id:String)->int:
	return floori(maxi(0,Coast.STOPS.find(id))/10.0)

# Stage art follows the address, independently of the selected van.
const PENDANTS:=["","knot","gourd","squeaker","moth","bearing","amber","probe","peach","hourglass"]
const BALANCED:={3:"hoop",4:"macaron",5:"cube",7:"crystal",8:"parcel",9:"crown"}
const SHELVES:={
	12:0,14:2,16:0,19:1,21:2,22:1,24:1,25:2,28:1,30:1,34:2,35:0,38:2,39:0,40:1,
	41:2,42:1,43:2,44:1,46:2,47:1,49:2,50:1,61:2,62:0,64:1,65:0,69:1,70:2,
	72:0,75:0,78:0,80:0,81:1,83:0,84:1,86:0,87:1,89:0,90:1,91:1,100:1
}
# Avoid putting the delivery itself on a ride, or adding a second copy
# of a featured object in a different role on the same route.
const SUBSTITUTES:={
	16:{"airship":"blimp"},
	25:{"keys":"strings"}, 35:{"orb":"canary"}, 40:{"source":"sprinkler"},
	42:{"weight":"moth"}, 44:{"weight":"seedling"}, 47:{"weight":"flask"},
	49:{"carrier":"blimp"}, 57:{"stage":"cube","keys":"pipes"},
	61:{"stage":"cliff","airship":"pinecone"},
	68:{"keys":"strings"}, 69:{"orb":"fanleaf"}, 70:{"stage":"cliff"},
	72:{"canopy":"awning","source":"portal","stage":"starfish"},
	73:{"weight":"comet"}, 76:{"airship":"blimp"}, 78:{"weight":"flask","source":"portal","crystal":"cube"},
	80:{"orb":"starfish","paper":"kite"},
	89:{"bell":"triangle"}, 91:{"source":"vent"}, 96:{"stage":"basalt","keys":"cymbals"}
}

func shelf_key()->String:
	return "travel/shelf"+str(SHELVES.get(slot,(slot-1)%3))

func sky_key()->String:
	return "travel/horizon" if slot in [21,31,70,80,82,100] else "travel/sky"

func illustration(key:String)->String:
	if key=="pendant":key=PENDANTS[number]
	if key=="balance":key=BALANCED[number]
	return SUBSTITUTES.get(slot,{}).get(key,key)

var slot:=0
var parcel:={}
var cells:Array[AtlasTexture]=[]

static func order_slot(address:String)->int:
	var index:=Coast.STOPS.find(address)+1
	return index if Orders.ITEMS.has(index) else 0

# The order, resident and obstacle sheets ship at full resolution.
# Generate the same lower levels as the importer once per loaded sheet.
# Reuse Godot's resource cache so street, map and Next share one texture
# and old districts can be freed when the last atlas region is released.
static func scaled_sheet(page:String,index:int)->Texture2D:
	var path:="res://art/travel/"+page+("" if page=="variants" else str(index))+".png"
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
		add_sheet("variants",VariantCuts.REGIONS,"ride/")
		if number in [2,3,6,7,8,9]:
			var horizon:Texture2D=load("res://art/travel/horizon%d.png"%number)
			textures["travel/horizon"]=PierArt.region(horizon,Rect2(Vector2.ZERO,horizon.get_size()))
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
