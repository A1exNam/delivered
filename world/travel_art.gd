class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
const Orders=preload("res://world/order_book.gd")
const DARK_SKY:=[4,7,9]

# Address IDs predate the current map. Return deliveries have no chapter.
static func chapter(id:String)->int:
	return floori(maxi(0,Coast.STOPS.find(id))/10.0)

# Keys are stable campaign address IDs, independent of the displayed order.
const ALTERNATES:={
	"41":{"cargo/coffee/cup":"cargo/coffee/special"},
	"10":{"cargo/coffee/cup":"cargo/coffee/special"},
	"33":{"cargo/piano/lid":"cargo/piano/paws"},
	"17":{"cargo/fridge/door":"cargo/fridge/milk"},
	"48":{"cargo/fridge/door":"cargo/fridge/pantry"},
	"44":{"cargo/tv/glass":"cargo/tv/kitten"},
	"55":{"room/fish":"cargo/tank/nano"},
	"78":{"cargo/coffee/cup":"cargo/coffee/special"},
	"80":{"cargo/coffee/cup":"cargo/coffee/cosmic"}
}

var delivery:=""
var slot:=0
var parcel:={}
var cells:Array[AtlasTexture]=[]

static func order_slot(address:String)->int:
	var index:=Coast.STOPS.find(address)+1
	return index if Orders.ITEMS.has(index) else 0

func load_orders()->void:
	var atlas:Texture2D=load("res://art/travel/orders%d.png"%number)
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

func parcel_key(key:String)->String:
	if number==0:return key
	if delivery=="46" and key.begins_with("cargo/pool/") and key!="cargo/pool/valve" and key!="cargo/pool/puncture":
		return "cargo/pool/fetch_"+key.get_file()
	if ALTERNATES.has(delivery):return ALTERNATES[delivery].get(key,key)
	return key

func select(index:int,usage:=SetType.STREET,address:="")->void:
	delivery=address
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
	add_sheet("goods",Cuts.GOODS,"")

func add_sheet(page:String,cuts:Dictionary,prefix:="travel/")->void:
	var atlas:Texture2D=load("res://art/travel/%s%d.png"%[page,number])
	for key in cuts:
		var frame:=AtlasTexture.new()
		frame.atlas=atlas
		frame.region=cuts[key]
		frame.filter_clip=true
		textures[prefix+key]=frame
