class_name TourGoals
extends RefCounted

# A campaign delivery is judged from the actual contacts and resting pose.
# A boost can change both, so brake tick alone must never decide the outcome.
const TASKS:={
	"01":"learn","27":"learn","42":"learn",
	"35":"melody","05":"tiers","07":"saucer","20":"lift","03":"awning",
	"30":"bounce","24":"hatch","21":"awning","47":"duet","18":"lift",
	"32":"duet","15":"bank","34":"lift","48":"lift","40":"lift",
	"49":"late_cup","50":"finale"
}
const EVENTS:={"melody":"F16","tiers":"F04","saucer":"F06","hatch":"F13","late_cup":"F19","finale":"F20"}

static func task(id:String)->String:
	return TASKS.get(id,"target")

# The middle of the load must land between the two markers. The extra
# margin narrows until the last two districts use the actual dish tolerance.
static func radius(spec:LevelSpec)->int:
	var stop:=Coast.STOPS.find(spec.id)+1
	return roundi(spec.tolerance)+maxi(0,floori((40-stop)*.8))

static func failure(spec:LevelSpec,shot:Dictionary)->String:
	var job:=task(spec.id)
	if job in EVENTS:return "" if EVENTS[job] in shot.photos else job
	match job:
		"target","bank":
			if job=="bank" and not shot.facts.has("awning"):return "awning"
			if shot.stars<2:return "damaged"
			if shot.distance>radius(spec):return "off_target"
		"duet":
			if not shot.facts.has_all(["awning","note2"]):return job
		"lift":
			if not shot.facts.has_all(["lift","dock"]):return job
			if shot.stars<2:return "damaged"
		"awning","bounce":
			if not shot.facts.has("pad" if job=="bounce" else "awning"):return job
	return ""

static func grade(spec:LevelSpec,shot:Dictionary)->Dictionary:
	if shot.stars==0:return shot
	var reason:=failure(spec,shot)
	var stars:int=shot.stars
	if reason!="":stars=0
	elif task(spec.id)=="bounce":stars=3 if shot.stars>=2 else 2
	elif task(spec.id) in ["melody","tiers","saucer","hatch","late_cup","lift","duet"]:
		# Breaking the shell, splitting the cake or riding the lift off
		# center is the requested outcome. These replace the usual stamps.
		stars=3
	if stars==shot.stars:return shot
	var graded:=shot.duplicate()
	graded.score=shot.score.duplicate()
	graded.score[0]=stars
	graded.stars=stars
	if reason!="":graded.reason=reason
	return graded
