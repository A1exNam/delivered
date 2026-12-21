# Compare player-facing review scores for the very same physical outcome.
extends SceneTree

func _init()->void:
	var wins:=0
	var inconsistent:=0
	var scores:=[0,0]
	for i in range(1,51):
		var id:="%02d"%i
		for n in range(Book.LEVELS[id].max_brake_tick+1):
			var result:=ShotSim.simulate(id,n)
			if result.stars==0:continue
			wins+=1
			var ratings:=[]
			for j in 2:
				result.number=j+1
				var rating:int=English.comment(result)[1]
				ratings.append(rating)
				if result.stars<3 and rating==5:scores[j]+=1
			if ratings[0]!=ratings[1]:inconsistent+=1
	print("Delivered ",wins," / different reviews by attempt parity ",inconsistent,
		" / top reviews below three stamps (odd, even) ",scores)
	quit(int(inconsistent!=0 or scores!=[0,0]))
