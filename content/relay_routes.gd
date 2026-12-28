class_name RelayRoutes
extends RefCounted

# A station is a real support. A suffix names an object in the incoming
# arc. Rows are in map order, not original library or replay order.
const REMIX:={
	11:"roof",12:"keys",13:"fan",14:"steel",15:"board ball",
	16:"net",17:"roof shade",18:"steel spring",19:"cart ball",
	21:"ball spring",22:"belt steel",23:"shade net",24:"roof steel",25:"keys drum keys",
	26:"cart shade",27:"fan net",28:"spring cart",29:"truck crane board",30:"roof board spring",
	31:"lift fan",32:"cart spring",33:"keys crane drum",34:"roof truck",35:"truck board",
	36:"crane keys",37:"lift board",38:"shade cart",39:"steel lift",40:"truck fan cart",
	41:"steel belt fan",42:"fan crane fan",43:"lift belt spring",44:"cart crane fan",45:"roof spring fan",
	46:"truck belt fan",47:"crane belt truck",48:"board fan net",50:"roof fan cart"
}
const NEW:=[
	["Glass Arcade","DU","board:glass shade"],
	["Paper Route","PZ","roof spring:paper"],
	["Crash Test","TV","steel:paper cart:glass"],
	["Pop the Top","EG","keys:glass spring"],
	["Window Wash","AQ","lift:glass shade fan"],
	["Tank Transfer","AQ","truck lift belt:glass"],
	["Sheet Music","PN","keys:paper drum:glass"],
	["Sky Lanterns","BA","crane:paper net fan:paper"],
	["Soda Shop","CF","shade:glass belt cart:paper"],
	["Breakthrough","CA","board:glass lift:paper spring:glass"],
	["Bell Hop","EG","switch:bell keys:gate drum"],
	["Drawbridge","SO","roof:paper switch lift:gate"],
	["Domino Dash","PZ","domino:paper cart:gate drum"],
	["Clock Tower","TV","crane:bell switch drum:gate"],
	["Catapult","AQ","lever:glass fan cart:gate"],
	["Door Service","FR","truck:bell lever belt:gate"],
	["Wind Chimes","BA","fan:bell switch shade:gate"],
	["Off Beat","PN","keys:bell domino drum:gate"],
	["Chain Drive","DU","ball lever:bell net:gate"],
	["Fireworks","CA","switch:glass lever:gate drum:paper"],
	["Beach Party","DU","ball:balloon board:paper truck"],
	["Pizza Rally","PZ","cart:balloon ball board:paper"],
	["Four to Go","CF","ball:balloon shade:paper cups"],
	["Billiard Hall","TV","steel:balloon ball:glass drum"],
	["Head Start","EG","lever ball:gate crane:balloon"],
	["Tug of War","SO","crane:bell switch ball:gate"],
	["Solo Chorus","PN","keys:balloon ball:bell keys"],
	["High Tea","CF","roof:glass cart:balloon cups"],
	["House Move","FR","truck:balloon steel belt:paper"],
	["Flying Brunch","CF","switch:balloon ball:gate cups:bell"],
	["Switchback","DU","turn:paper sling:bell fan"],
	["Rooftop Run","PZ","roof:paper lever:glass belt"],
	["U Turn","TV","turn:glass sling cart:bell"],
	["Wind Tunnel","BA","belt:paper fan:balloon fan:glass"],
	["Two Towers","EG","turn:paper sling:bell roof"],
	["Reverse Gear","FR","turn:bell sling truck:glass"],
	["Through Town","SO","truck:paper lift:glass belt:bell"],
	["Bounce Back","AQ","turn:paper sling ball:balloon"],
	["Round Trip","PN","turn:bell sling keys:bell"],
	["Spiral Café","CF","turn:paper sling:bell cups:glass"],
	["Rush Hour","PZ","roof:glass switch:balloon belt:gate"],
	["Disco Duck","DU","ball:balloon keys:bell fan:glass"],
	["Freight Train","FR","lever:glass cart:gate belt:bell"],
	["Bounce House","SO","turn:paper sling:bell ball:glass"],
	["Crystal Reef","AQ","fan:glass domino:bell lift:gate"],
	["Encore","PN","keys:bell lever:paper drum:gate"],
	["Sky Parade","BA","net:balloon crane:paper fan:glass"],
	["Last Orders","CF","switch:bell lever:gate cups:glass"],
	["Golden Egg","EG","turn:glass sling:bell board:paper"],
	["Grand Finale","CA","truck switch:glass vault:gate drum:paper"]
]

static func build(slot:int,source:LevelSpec,load_spec:CargoSpec)->LevelSpec:
	var level:=LevelSpec.new()
	var recipe:String
	if slot<=50:
		recipe=REMIX[slot]
		level.id=source.id
		level.order=source.order
		level.title=source.title
		level.cargo=source.cargo
		level.reply=source.reply
	else:
		var row:Array=NEW[slot-51]
		recipe=row[2]
		level.id=str(slot)
		level.order=slot
		level.title=row[0]
		level.cargo=load_spec
	level.district=posmod(slot*3+floori(slot/5.0),5)
	level.route=posmod(slot*7+floori(slot/10.0),10)
	level.difficulty=slot
	level.goal="%d%s"%[1+slot%7,["A","B","C","D"][slot%4]]
	level.floor_y=float([366,408,353,390,428,380,416][slot%7])
	level.y=level.floor_y-106
	level.h=290
	level.tx=level.x+109
	level.tolerance=18
	level.surface="nest" if level.cargo.id=="EG" else "cloth"
	level.rooms=[[level.goal,level.y,level.h,level.surface,level.floor_y,-48,255]]
	level.reaction="Right on cue!"
	if slot in [19,35,44,46,54,63,69,71,79,86,91,97]:
		level.x=946
		level.tx=level.x+109
		level.bus=[32,3.8,slot*.85]
	elif slot in [26,28,32,38,50,53,58,65,68,72,77,83,87,93,95,98,100]:
		level.tray=[29,3.2,slot*.61]
	level.relay=RelayLayout.plan(level,recipe.split(" "),slot)
	return level
