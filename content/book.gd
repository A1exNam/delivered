class_name Book
extends RefCounted

const LEVELS := {
	"01": preload("res://content/levels/01.tres"),
	"02": preload("res://content/levels/02.tres"),
	"03": preload("res://content/levels/03.tres"),
	"04": preload("res://content/levels/04.tres"),
	"05": preload("res://content/levels/05.tres"),
	"06": preload("res://content/levels/06.tres"),
	"07": preload("res://content/levels/07.tres"),
	"08": preload("res://content/levels/08.tres"),
	"09": preload("res://content/levels/09.tres"),
	"10": preload("res://content/levels/10.tres"),
	"11": preload("res://content/levels/11.tres"),
	"12": preload("res://content/levels/12.tres"),
	"13": preload("res://content/levels/13.tres"),
	"14": preload("res://content/levels/14.tres"),
	"15": preload("res://content/levels/15.tres"),
	"16": preload("res://content/levels/16.tres"),
	"17": preload("res://content/levels/17.tres"),
	"18": preload("res://content/levels/18.tres"),
	"19": preload("res://content/levels/19.tres"),
	"20": preload("res://content/levels/20.tres"),
	"21": preload("res://content/levels/21.tres"),
	"22": preload("res://content/levels/22.tres"),
	"23": preload("res://content/levels/23.tres"),
	"24": preload("res://content/levels/24.tres"),
	"25": preload("res://content/levels/25.tres"),
	"26": preload("res://content/levels/26.tres"),
	"27": preload("res://content/levels/27.tres"),
	"28": preload("res://content/levels/28.tres"),
	"29": preload("res://content/levels/29.tres"),
	"30": preload("res://content/levels/30.tres"),
	"31": preload("res://content/levels/31.tres"),
	"32": preload("res://content/levels/32.tres"),
	"33": preload("res://content/levels/33.tres"),
	"34": preload("res://content/levels/34.tres"),
	"35": preload("res://content/levels/35.tres"),
	"36": preload("res://content/levels/36.tres"),
	"37": preload("res://content/levels/37.tres"),
	"38": preload("res://content/levels/38.tres"),
	"39": preload("res://content/levels/39.tres"),
	"40": preload("res://content/levels/40.tres"),
	"41": preload("res://content/levels/41.tres"),
	"42": preload("res://content/levels/42.tres"),
	"43": preload("res://content/levels/43.tres"),
	"44": preload("res://content/levels/44.tres"),
	"45": preload("res://content/levels/45.tres"),
	"46": preload("res://content/levels/46.tres"),
	"47": preload("res://content/levels/47.tres"),
	"48": preload("res://content/levels/48.tres"),
	"49": preload("res://content/levels/49.tres"),
	"50": preload("res://content/levels/50.tres"),
	"R01": preload("res://content/levels/R01.tres"),
	"R02": preload("res://content/levels/R02.tres"),
	"R03": preload("res://content/levels/R03.tres"),
	"R04": preload("res://content/levels/R04.tres"),
	"R05": preload("res://content/levels/R05.tres"),
	"R06": preload("res://content/levels/R06.tres"),
	"R07": preload("res://content/levels/R07.tres"),
	"R08": preload("res://content/levels/R08.tres"),
	"R09": preload("res://content/levels/R09.tres"),
	"R10": preload("res://content/levels/R10.tres"),
}
# Keep the original resources available for historical replay and the
# experimental export. The normal campaign adds authored relay layouts.
static var stages:Dictionary={}

static func campaign(id:String)->LevelSpec:
	if stages.has(id):return stages[id]
	var slot:=Coast.STOPS.find(id)+1
	if slot<=50 and not RelayRoutes.REMIX.has(slot):return LEVELS[id]
	var base:LevelSpec=LEVELS.get(id)
	var cargo:CargoSpec=null
	if slot>50:
		var key:String=RelayRoutes.NEW[slot-51][1]
		for level in LEVELS.values():
			if level.cargo.id==key:
				cargo=level.cargo
				break
	var spec:=RelayRoutes.build(slot,base,cargo)
	stages[id]=spec
	return spec

const ROUTES := ["Wedding Run", "Morning Rush", "Dinner & TV", "Moving In", "Handle With Care", "Pool Party", "Heavy Notes", "Up in the Air", "In Transit", "The Penthouse"]
const DISTRICTS := ["Happy Suburbs", "Downtown", "Rich Hills", "Construction Site", "Absolute Chaos"]
const SPECIAL := {"F01": ["Fish Cake", "01", "Give the fish a taste."], "F02": ["Wrong Wedding", "02", "Find the other couple."], "F03": ["Calculated", "03", "Bounce off the awning."], "F04": ["Everybody Gets Cake", "05", "One tier on every plate."], "F05": ["One Short", "07", "Lose just one cup."], "F06": ["Nothing Happened", "07", "Catch the last cup."], "F07": ["Dinner for One", "12", "Send one box downstairs."], "F08": ["Still Works", "14", "Crack the screen and deliver."], "F09": ["Open House", "17", "Leave the door outside."], "F10": ["Lampshade", "19", "Cover the lamp upside down."], "F11": ["Taking the Lift", "20", "Ride the lift into the room."], "F12": ["Outdoor Seating", "21", "Park on the umbrella."], "F13": ["Self Delivery", "24", "Hatch before the nest."], "F14": ["King of the Pool", "27", "Keep the crown downstairs."], "F15": ["No More Balcony", "29", "Inflate against the arch."], "F16": ["On the Beat", "35", "Play three different notes."], "F17": ["One String Left", "38", "Land with one bunch."], "F18": ["Catch That Bus", "42", "Catch a bus moving away."], "F19": ["Last Call", "49", "Send the last cup late."], "F20": ["Professional", "50", "Perfect. No detours."]}
const DAILY := ["03", "07", "F03", "13", "16", "R01", "21", "24", "27", "F05", "29", "31", "R05", "35", "36", "F11", "40", "42", "45", "R09", "47", "F08", "49", "50", "05", "F14", "19", "30", "43", "F20"]
