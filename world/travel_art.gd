class_name TravelArt
extends RefCounted

const Cuts=preload("res://world/travel_regions.gd")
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
var number:=0
var textures:Dictionary={}
enum SetType {STREET, ICON, GARAGE}
var active_set:=SetType.STREET

func parcel_key(key:String)->String:
	if number==0:return key
	if delivery=="46" and key.begins_with("cargo/pool/") and key!="cargo/pool/valve" and key!="cargo/pool/puncture":
		return "cargo/pool/fetch_"+key.get_file()
	if ALTERNATES.has(delivery):return ALTERNATES[delivery].get(key,key)
	return key

func select(index:int,usage:=SetType.STREET,address:="")->void:
	delivery=address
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
