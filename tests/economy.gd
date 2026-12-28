extends RefCounted

static func run(test:Callable)->void:
	var s:=SessionState.new()
	s.coast=true
	var attempt:=0
	for rank in range(9):
		var prev:=INF
		for i in range(1,101):
			var w:=DeliveryRules.width(i,rank)
			test.call(w<prev and w>0,"Strictly shrinking strip")
			if rank>0:test.call(is_equal_approx(w-DeliveryRules.width(i,rank-1),2.92),"Upgrade width")
			prev=w
	test.call(is_equal_approx(DeliveryRules.width(100,0),5.84) and is_equal_approx(DeliveryRules.width(100,8),29.2),"End widths")
	for side in [-1,1]:
		for sample in [[0,3],[.15,3],[.150001,2],[.35,2],[.350001,1],[.5,1],[.500001,0]]:
			test.call(DeliveryRules.grade(side*sample[0])==sample[1],"Strip boundary")
	test.call(not s.buy_strip(),"No overdraft")
	for i in range(1,11):
		var id:=s.address(i)
		for stars in [0,1,1,3,2]:
			attempt+=1
			var shot:={"id":id,"stars":stars,"score":[stars,0,0,0],"reply":"","invalid":false}
			var before:=s.coins()
			s.apply(shot,attempt,[])
			test.call(s.coins()==before+shot.coins and not s.apply(shot,attempt,[]),"Credit once per record")
	test.call(s.coins()==140 and s.buy_strip() and s.coins()==40 and not s.buy_strip(),"Purchase")
	var recovered:=SessionState.new()
	recovered.coast=true
	recovered.import_data(s.export_data())
	test.call(recovered.brake_rank==1 and recovered.coins()==40,"Save and restore rank")
	var legacy:Dictionary=JSON.parse_string(s.export_data())
	legacy.erase("strip")
	var old:=SessionState.new()
	old.coast=true
	old.import_data(JSON.stringify(legacy))
	test.call(old.coins()==140 and old.brake_rank==0,"Credit legacy best results")
	for stars in [1,2,3]:
		var expected:int=[0,80,67,58][stars]
		var profile:=SessionState.new()
		profile.coast=true
		for i in range(1,101):
			var id:=profile.address(i)
			var mark:={"id":id,"stars":stars,"score":[stars,0,0,0],"reply":"","invalid":false}
			profile.apply(mark,i,[])
			profile.buy_strip()
			test.call((profile.brake_rank==DeliveryRules.MAX_RANK)==(i>=expected),"Affordable rank on stop %d for %d stars"%[i,stars])
		test.call(not profile.buy_strip() and profile.coins()==100*DeliveryRules.REWARDS[stars]-800,"Cap at eight")
		var restored:=SessionState.new()
		restored.coast=true
		restored.import_data(profile.export_data())
		test.call(restored.main_count==100 and restored.main_sum==100*stars and restored.coins()==profile.coins() and restored.brake_rank==8,"Full campaign restored")
