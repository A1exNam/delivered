class_name Coast
extends RefCounted

# Public numbers are stops on the journey. Physics, replays and challenges use
# stable level IDs.
const ORIGINAL:=[
	"01","27","42","35","05", "36","07","20","23","03",
	"11","31","08","16","30", "38","02","19","41","24",
	"26","09","21","13","47", "04","37","25","18","12",
	"28","06","32","15","43", "33","22","10","14","46",
	"17","39","34","44","29", "45","48","40","49","50"]
const STOPS:=ORIGINAL+["51","52","53","54","55","56","57","58","59","60","61","62","63","64","65","66","67","68","69","70","71","72","73","74","75","76","77","78","79","80","81","82","83","84","85","86","87","88","89","90","91","92","93","94","95","96","97","98","99","100"]
const NAMES:=["Postcard Bay","Market Street","China · Lotus River","China · Lantern Town",
	"Sunweave · Acacia Hills","Sunweave · Ochre Valley","Dog Park","Bark Avenue",
	"Catnip Canal","Kitten Heights","Robot Works","Circuit City","Dinosaur Valley",
	"Fossil Falls","Alien Outpost","Orbit Market","Heaven · Cloud Nine","Heaven · Golden Gates",
	"Hell · Ember Road","Hell · Lava Castle"]
# Aim *through* the trampoline, lift etc., even where a direct shot works too.
const TRICK:={"27":96,"42":136,"35":81,"05":132,"07":152,"20":91,"03":107,"30":125,"47":108,
	"24":121,"21":116,"18":86,"32":111,"15":97,"34":116,"40":92,"49":193,"48":61}

# The street and the text above it must agree on sky contrast, including
# letter deliveries and the alternative order of the original levels.
static func hour(id:String)->int:
	return [0,1,2,0,1,0,2,1,0,2][maxi(0,STOPS.find(id))%10]

static func ideal(id:String)->int:
	if id not in Hints.WINDOWS:return Book.campaign(id).relay.aim
	var band:Array=Hints.WINDOWS[id][1][0]
	return TRICK.get(id,(band[0]+band[1])>>1)
