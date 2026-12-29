class_name TravelNames
extends RefCounted

# Public stop order. CargoSpec is shared with the physics library and replays.
const GOODS:=[
	["Bamboo Steamers","Jade Piano","Bubble Tea","Tea Chiller","Mandarin Duck",
	"Silk Lanterns","Lotus Cake","Koi Garden","Plum Tea","Porcelain Egg"],
	["Sun Duck","Gourd Cups","Woven Sofa","Sunset TV","Acacia Piano",
	"Honey Cake","Sun Balloons","Sunbird Egg","Clay Cooler","Woven Baskets"],
	["Puppy Pool","Pup Cups","Bark Piano","Biscuit Tins","Puppy Egg",
	"Concert Piano","Puppy Sofa","Treat Cups","Kennel TV","Splash Pool"],
	["Milk Fridge","Cat TV","Fish Chiller","Kitten TV","Kitten Pool",
	"Cat Balloons","Pantry Fridge","Cat Nap Sofa","Milk Cups","Kitten Cake"],
	["Robo Duck","Circuit Boards","Test Monitor","Bot Capsule","Nano Tank",
	"Bot Aquarium","Synth Piano","Gear Balloons","Power Cells","Pixel Cake"],
	["Dinosaur Egg","Fern Sofa","Fossil Cases","Fossil TV","Reef Tank",
	"Fossil Cooler","Egg Balloons","Jungle Piano","Dino Duck","Hatchling Cake"],
	["Moon Duck","Flying Saucers","Meteor Soda","Orbit TV","Alien Egg",
	"Moon Sofa","Orbit Synth","Star Tea","Cryo Fridge","Cosmic Smoothies"],
	["Angel Duck","Halo Pastries","Cloud TV","Wing Balloons","Angel Egg",
	"Cloud Chiller","Cloud Sofa","Sky Aquarium","Golden Piano","Ambrosia"],
	["Fire Pizzas","Devil Duck","Inferno Fridge","Ember Sofa","Lava Reef",
	"Ember Piano","Flame Balloons","Hot Cocoa","Imp Egg","Volcano Cake"]
]
const DRIVERS:=[
	["Mei","Bo","Lin","Jun","Lan","Rui"],["Ama","Kito","Zuri","Tayo","Nia","Safi"],
	["Scout","Bean","Pip","Toby","Rusty","Spot"],["Ginger","Ash","Pearl","Mochi","Miso","Socks"],
	["Byte","Amp","Volt","Chip","Echo","Dash"],["Rex","Fern","Spike","Ruby","Roar","Pico"],
	["Orbit","Vega","Nova","Io","Puck","Zig"],["Dawn","Sunny","Halo","Skye","Cloud","Ray"],
	["Ember","Cinder","Ash","Flare","Coal","Spark"]
]

static func goods(spec:LevelSpec,coast:bool)->String:
	var chapter:=TravelArt.chapter(spec.id) if coast else 0
	if chapter==0:return spec.cargo.title
	return GOODS[chapter-1][Coast.STOPS.find(spec.id)%10]

static func title(spec:LevelSpec,coast:bool)->String:
	if not coast:return spec.title
	return {"11":"Dim Sum Tower","06":"Pup Cup Run","15":"Biscuit Run","72":"Saucer Rally","99":"Imp Hatchery"}.get(spec.id,spec.title)
