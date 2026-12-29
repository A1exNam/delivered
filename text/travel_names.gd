class_name TravelNames
extends RefCounted

# Public stop order. CargoSpec is shared with the physics library and replays.
const GOODS:=[
	["Dumplings","Jade Piano","Bubble Tea","Tea Cabinet","Mandarin Duck",
	"Silk Lanterns","Lotus Cake","Koi Garden","Plum Tea","Porcelain Egg"],
	["Sun Duck","Gourd Cups","Woven Sofa","Sunset Theatre","Balafon",
	"Honey Cake","Sun Balloons","Sunbird Egg","Clay Cooler","Woven Baskets"],
	["Ball Pit","Pup Cups","Bone Piano","Dog Bones","Tennis Ball",
	"Paw Piano","Puppy Bed","Treat Cups","Kennel TV","Fetch Pool"],
	["Milk Cooler","Cat TV","Fish Chiller","Kitten TV","Kitten Pool",
	"Cat Balloons","Pantry Fridge","Cat Basket","Milk Cups","Kitten Cake"],
	["Pocket Bot","Circuit Boards","Test Monitor","Bot Capsule","Nano Tank",
	"Bot Aquarium","Synth Piano","Bot Balloons","Power Cells","Pixel Cake"],
	["Dinosaur Egg","Egg Nest","Fossil Cases","Fossil TV","Reef Tank",
	"Amber Fossil","Egg Balloons","Bone Marimba","Mini Rex","Hatchling Cake"],
	["Space Octopus","Flying Saucers","Meteor Soda","Alien Eye","Alien Pod",
	"UFO Taxi","Orbit Synth","Star Tea","Cryo Pod","Cosmic Smoothies"],
	["Angel Duck","Halo Pastries","Cloud TV","Star Balloons","Angel Egg",
	"Golden Gates","Cloud Bed","Sky Aquarium","Angel Harp","Ambrosia"],
	["Fire Pizzas","Devil Duck","Firebox","Imp Throne","Lava Reef",
	"Flame Organ","Imp Balloons","Hot Cocoa","Phoenix Egg","Volcano Cake"]
]
# Keep reactions about the visible parcel. The original physics profiles
# include eggs, ducks and pizzas, even when the order is a robot or a pet.
const REPLIES:={
	"11":"Still steaming!","16":"Just in time for tea.","24":"No chips!",
	"26":"My royal duck!","25":"I heard a chirp.","12":"Beautiful weaving!",
	"28":"Everybody in!","15":"Who wants a treat?","43":"Fetch!",
	"22":"Room for two.","46":"Last one in!",
	"17":"Just in time for milk.","34":"Fish for dinner!","48":"Snack time!",
	"40":"Nap time already?","51":"It waved at me!","52":"Ready to plug in.",
	"54":"Welcome online!","55":"It swims on batteries.",
	"61":"Did it just move?","62":"Keep them warm!","63":"Handle with care.",
	"66":"A museum piece!","69":"Look at those tiny arms!",
	"71":"Eight high fives!","72":"The fleet’s here!","74":"It blinked!",
	"75":"It’s watching me.","76":"My ride’s here!","79":"Still in stasis.",
	"81":"A duck with a halo!","82":"A little slice of heaven.",
	"85":"A tiny miracle!","86":"The gates have arrived.","87":"Soft as a cloud.",
	"92":"One hot duck!","93":"Nice and toasty.","94":"A seat fit for a demon.",
	"99":"My little firebird!"
}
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
	return {"11":"Dim Sum Tower","06":"Pup Cup Run","15":"Bone Run","10":"Treat Break",
		"58":"Bot Parade","59":"Power Station","72":"Saucer Rally","99":"Phoenix Nest"}.get(spec.id,spec.title)
