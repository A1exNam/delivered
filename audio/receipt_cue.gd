class_name ReceiptCue
extends RefCounted

var at:float
var key:String
var pitch:float
var db:float

func _init(time:float,sound:String,speed:float,level:float)->void:
	at=time
	key="receipt_"+sound
	pitch=speed
	db=level

# Times are relative to the committed result. Offset the attacks of the
# longer samples so their peaks land on the visible bounces.
static func sequence(flow:GameFlow)->Array[ReceiptCue]:
	var shot:=flow.result
	var won:=flow.goal_met()
	var cues:Array[ReceiptCue]=[]
	cues.append(ReceiptCue.new(DeliveryHUD.VERDICT_AT,"paper",1.0,-8))
	cues.append(ReceiptCue.new(DeliveryHUD.VERDICT_AT+.20,"stamp",1.05 if won else .78,-8 if won else -13))
	if not won and flow.mode!="series":
		cues.append(ReceiptCue.new(DeliveryHUD.NOTE_AT,"keys",1.0,-14))
	elif shot.get("reward",false) or shot.get("new_paint",false):
		cues.append(ReceiptCue.new(DeliveryHUD.NOTE_AT,"spark",1.22,-14))
	else:
		cues.append(ReceiptCue.new(DeliveryHUD.NOTE_AT+.06,"pop",1.15,-15))

	var checks:=flow.receipt_checks()
	for j in 3:
		var row_at:=DeliveryHUD.FIRST_ROW_AT+j*DeliveryHUD.ROW_GAP+.10
		if checks[j]:cues.append(ReceiptCue.new(row_at,"pop",.98+.13*j,-10))
		else:cues.append(ReceiptCue.new(row_at,"click",.78,-12))

	cues.append(ReceiptCue.new(DeliveryHUD.RATING_AT,"paper",1.36,-13))
	var score:=English.rating_points(shot)
	for j in range(score-1):
		cues.append(ReceiptCue.new(DeliveryHUD.FIRST_POINT_AT+j*DeliveryHUD.POINT_TIME,"bead",.68+.065*j,-17))
	var button:=DeliveryHUD.button_at(score)
	var final_at:=button-DeliveryHUD.FINAL_SPRING
	cues.append(ReceiptCue.new(final_at,"spring",1.04 if won else .84,-13 if won else -16))
	if score==5:cues.append(ReceiptCue.new(final_at+.10,"spark",1.0,-8))
	cues.append(ReceiptCue.new(button+.06,"click",1.08,-7))
	return cues
