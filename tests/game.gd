extends SceneTree

var failures := 0
var checks := 0

func check(ok: bool, description: String) -> void:
	checks+=1
	if not ok:
		failures += 1
		push_error(description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if OS.get_environment("OM_TEST") != "isolated" or FileAccess.file_exists("user://empire.json"):
		quit(2)
		return
	var legacy := FileAccess.open("user://empire.json", FileAccess.WRITE)
	legacy.store_string('{"cash":1600,"day":9,"stock":5,"graphics_mode":2}')
	legacy.close()
	var game = load("res://Main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	check(game.cash == 1600 and game.day == 9 and game.graphics_mode == 2,"Legacy save")
	game._process(0.016)
	var starts := []
	for walker in game.walkers:
		starts.append(walker.position)
	game._process(0.1)
	for i in game.walkers.size():
		var walker: Node3D = game.walkers[i]
		var eyes := walker.get_node("Resident/Armature/Skeleton3D/Eyes") as MeshInstance3D
		var facing := eyes.global_basis * eyes.get_aabb().get_center()
		facing.y = 0
		var travel: Vector3 = walker.position-starts[i]
		check(travel.normalized().dot(facing.normalized()) > 0.99,"Pedestrian faces travel direction")
	for i in game.Vehicle.NAMES.size():
		var model = game.vehicles.build(i)
		var wheels = model.get_meta("wheels")
		check(wheels.size()==(2 if i==6 else 4),"Wheel count %d"%i)
		var before = wheels[0].basis
		game.Vehicle.roll(model,0.245,0.12,true)
		check(wheels[0].basis!=before and model.get_node("Brake").visible,"Steering and braking")
		model.free()
	for fps in [12, 20, 30, 60]:
		game.player.position = Vector3(-4,0,0)
		game.walk_velocity = Vector3.ZERO
		game.direction = Vector2.DOWN
		for frame in range(fps * 2):
			game._process(1.0/fps)
		print(fps," FPS distance ",game.player.position.z)
		check(absf(game.player.position.z - (6.4 - 3.2/11.)) < 0.05,"Consistent walking speed")
	var gait = game.player.get_node("Resident/AnimationPlayer")
	game.direction = Vector2.UP * 0.5
	game.walk_velocity = Vector3.ZERO
	for frame in range(20): game._process(0.025)
	var tree=game.gait_for(game.player)
	check(tree.active and absf(tree.pace-1.6)<.08 and tree.cadence>1,"Analog stride speed")
	game.player.position = Vector3(-4,0,-6)
	game.direction = Vector2.LEFT
	for frame in range(20): game._process(0.05)
	check(game.player.position.x >= -4.21 and tree.active and tree.pace<.08,"Stop at wall")
	game.direction = Vector2.ZERO
	game.walk_velocity = Vector3.ZERO
	game.player.position = Vector3(-4,0,0)
	game._process(0.016)
	check(game.action.text == "Walk to boutique" and not game.action.disabled,"Approach hint")
	game.interact()
	game._process(0.016)
	var animator = game.player.get_node("Resident/AnimationPlayer")
	var skeleton = game.player.get_node("Resident/Armature/Skeleton3D")
	check(tree.active and tree.pace>0,"Walk transition")
	tree.advance(0.25)
	var thigh = skeleton.find_bone("thigh_l")
	var pose = skeleton.get_bone_pose_rotation(thigh)
	tree.advance(0.25)
	check(not pose.is_equal_approx(skeleton.get_bone_pose_rotation(thigh)),"Animated skeleton")
	for frame in range(240): game._process(1.0/60)
	check(game.nearest() == 1 and not game.guiding,"Guided walk")
	check(tree.active and tree.pace<.08,"Idle transition")
	check(game.world.find_child("Building_Small_1",true,false) != null,"Brick building")
	check(game.world.find_child("Building_Medium_2_001",true,false) != null,"Tower building")
	game.player.position = Vector3(-2,0,12)
	game.context_action()
	check(game.phone.visible and not game.owned,"Inspect without purchase")
	game.phone_action(game.tour_shop)
	game._process(.04)
	check(game.touring and game.interior and not game.owned,"Free preview")
	game.context_action()
	check(not game.interior and not game.touring,"Exit preview")
	game.context_action()
	game.close_phone()
	game.cash = 1499
	game.interact()
	check(not game.owned and game.cash == 1499,"Insufficient funds")
	game.cash = 1600
	game.context_action()
	game.phone_action(38)
	check(game.owned and game.cash == 100,"Purchase")
	game.interact()
	check(game.interior and game.room.visible and not game.world.visible,"Entry")
	game.player.position = Vector3(0,0,4.6)
	game.interact()
	check(not game.interior and game.nearest() == 1 and not game.blocked_at(Vector2(game.player.position.x,game.player.position.z)),"Exit")
	game.graphics_mode = 0
	game.apply_graphics()
	check(is_equal_approx(root.scaling_3d_scale,0.75) and not game.sun_light.shadow_enabled,"Performance mode")
	game.save_game()
	game.cash = 0
	game.owned = false
	game.load_game()
	check(game.owned and game.cash == 100 and game.stock == 5 and game.graphics_mode == 0,"Save round trip")
	for page in ["Home","Bank","Businesses","Inventory","Garage","Properties","Route","Missions","Settings"]:
		game.show_phone(page)
		check(game.phone.visible and game.screen.get_child_count()>=4,"Phone "+page)
		game.close_phone()
		await process_frame
	game.cash=3200
	game.menu_action(2)
	check(game.savings==100 and game.cash==3100,"Deposit")
	game.menu_action(3)
	game.menu_action(0)
	check(game.debt==500 and game.cash==3700,"Borrow")
	game.menu_action(1)
	check(game.debt==0 and game.cash==3200 and game.savings==0,"Repay and withdraw")
	game.menu_action(10)
	check(game.stock==15,"Instant restock")
	game.daily_action(60)
	game.save_game()
	game.orders[0]=0
	game.load_game()
	check(game.orders[0]==20,"Delivery save")
	game.end_day()
	check(game.stock>=30 and game.orders[0]==0,"Next-day delivery")
	game.player.position = game.boutique_door()
	game.interact()
	game.player.position = Vector3(3.5,0,1.65)
	var start_stock = game.stock
	var start_cash = game.cash
	# Observe browsing before checkout, then let a second shopper join the queue.
	game.reset_customers()
	var visited_rack := false
	for tick in 220:
		game.serve_queue(0.08)
		if game.customer_stage==5: visited_rack=true
		if game.customer_ready: break
	check(visited_rack and game.customer_ready,"Shopper browses before checkout")
	for tick in 220:
		game.serve_queue(0.08)
		if game.waiting_stage>=5: break
	check(game.waiting_customer.visible and game.waiting_stage>=5,"Second shopper joins queue")
	check(game.stock==start_stock and game.cash==start_cash,"Browsing and queue do not charge")
	game.reset_customers()
	for sale in 3:
		for tick in 220:
			game._process(0.08)
			if game.customer_ready: break
		check(game.customer_ready,"Customer reaches checkout")
		game.interact()
	check(game.stock==start_stock-3 and game.cash==start_cash+game.price*3,"Three manual sales")
	game.daily_action(63)
	var paid = game.cash
	game.daily_action(63)
	check(game.daily_paid and paid==game.cash and paid==start_cash+game.price*3+75,"Daily reward once")
	# Exercise the same timer and transaction guard used by the live employee.
	var checkout_before = [game.staff,game.stock,game.cash,game.total_sales,game.counter_sales,game.shop_day_units.duplicate(),game.shop_day_revenue,game.training[game.city],game.life.state.regulars]
	game.staff=true
	game.training[game.city]=5
	game.stock=1
	game.shop_day_units[game.city]=0
	game.customer_ready=true
	game.customer_stage=1
	game.employee_checkout_elapsed=0.0
	game.update_employee_checkout(1.0)
	check(game.stock==1 and game.cash==checkout_before[2],"Employee waits for checkout")
	game.update_employee_checkout(1.0)
	check(game.stock==0 and game.cash==checkout_before[2]+game.price and game.total_sales==checkout_before[3]+1,"Employee completes stocked sale")
	check(game.shop_day_units[game.city]==1 and game.shop_day_revenue==checkout_before[6]+game.price,"Employee sale recorded for closing")
	check(not game.complete_checkout() and not game.customer_ready,"Cannot sell same basket twice")
	var checkout_save = JSON.parse_string(FileAccess.get_file_as_string("user://empire.json"))
	check(checkout_save.shop_day_units[game.city]==1 and checkout_save.shop_day_revenue==game.shop_day_revenue,"Employee ledger persisted")
	game.customer_ready=true
	game.customer_stage=1
	game.update_employee_checkout(4.0)
	check(game.stock==0 and game.cash==checkout_before[2]+game.price and not game.customer_ready,"Empty shelves cause no sale")
	game.staff=checkout_before[0]
	game.stock=checkout_before[1]
	game.cash=checkout_before[2]
	game.total_sales=checkout_before[3]
	game.counter_sales=checkout_before[4]
	game.shop_day_units=checkout_before[5]
	game.shop_day_revenue=checkout_before[6]
	game.training[game.city]=checkout_before[7]
	game.life.state.regulars=checkout_before[8]
	game.refresh()
	game.save_game()
	game.menu_action(5)
	game.player.position=Vector3(-3.5,0,-6)
	game.walk_route(1)
	for step in 300:
		game._process(0.04)
		if not game.guiding: break
	check(game.nearest()==1,"Walk from 18m away")
	game.player.position=Vector3(-3.5,0,0)
	game.cash=10000
	game.deal(0)
	check(game.car_owned and game.cash==9200,"Dealership")
	game.toggle_car()
	check(game.driving,"Enter vehicle")
	for car in game.cars: car.position.z=90
	game.direction=Vector2.UP
	for frame in 30: game._process(0.04)
	check(game.player.position.z > 2 and game.road_speed>1,"Accelerate")
	game.camera_command(2)
	game._process(0.04)
	check(not game.personal_car.visible and game.camera.position.y>1,"First person drive")
	game.camera_command(2)
	game.direction=Vector2.DOWN
	for frame in 36: game._process(0.04)
	check(game.road_speed<0,"Brake and reverse")
	check(game.travel_blocked(Vector2(-8,6)),"Building collision")
	game.cars[0].position=Vector3(0,0,10)
	check(game.travel_blocked(Vector2(0,10)),"Traffic collision")
	game.direction=Vector2.ZERO
	game.toggle_car()
	var parked = game.personal_car.position
	check(not game.driving and game.player.visible,"Exit and park")
	game.load_game()
	check(game.personal_car.position.is_equal_approx(parked) and game.car_owned,"Parking saved")
	game.deal(4)
	check(game.vehicle_id==4,"Trade in")
	game.deal(-1)
	check(not game.car_owned,"Sale")
	var zoom_before = game.map_zoom
	for id in 2:
		var finger = InputEventScreenTouch.new()
		finger.index=id
		finger.pressed=true
		finger.position=game.map_view.global_position+Vector2(44+40*id,70)
		game._input(finger)
	var drag=InputEventScreenDrag.new()
	drag.index=1
	drag.position=game.map_view.global_position+Vector2(121,70)
	game._input(drag)
	check(game.map_zoom>zoom_before,"Map pinch zoom")
	game.map_touches.clear()
	var stick=InputEventScreenTouch.new()
	stick.index=3
	stick.pressed=true
	stick.position=game.joystick.global_position+Vector2(80,26)
	game._input(stick)
	check(game.direction.y < -0.9,"Joystick")
	stick.pressed=false
	game._input(stick)
	check(game.direction==Vector2.ZERO,"Touch release")
	for page in ["Invest","Forecast","Listing0","Listing1","Listing2"]:
		game.show_phone(page)
		check(game.get_tree().paused and game.screen.visible,"Paused listing "+page)
		game.close_phone()
		await process_frame
	game.cash=12500
	game.phone_action(70)
	check(game.rentals[0]==1 and game.cash==500,"Rental purchase")
	game.load_game()
	check(game.rentals[0]==1,"Rental persistence")
	game.phone_action(73)
	check(game.rentals[0]==0 and game.cash==11300,"Resale discount")
	game.stock=0
	game.daily_action(65)
	game.end_day()
	check(game.stock==20,"Automatic order")
	game.menu_action(11)
	game.daily_action(61)
	game.daily_action(62)
	check(game.training[0]==1 and game.promotion,"Training and promotion")
	game.end_day()
	check(not game.promotion and game.last_sales>0,"Promotion settled")
	game.player.position=Vector3(-4,0,0)
	game.yaw=0
	game.direction=Vector2.UP
	for frame in 30: game._process(0.025)
	check(tree.active and absf(tree.pace-3.2)<.08,"Running animation")
	game.direction=Vector2.ZERO
	for name in ["Walk","Idle","Jog_Fwd","Driving","Sitting_Idle","Idle_Talking"]:
		check(gait.has_animation(name),"Imported "+name)
	for mode in 3:
		game.graphics_mode=mode
		game.apply_graphics()
		check(game.sun_light.shadow_enabled==(mode>0),"Shadow preset")
		for pair in game.blocks:
			check(not(pair[0].visible and pair[1].visible),"LOD exclusivity")
	game.player.position=Vector3(24,0,24)
	game.move_player_step(Vector3(24,0,24))
	check(game.player.position.y>1,"Pier elevation")
	game.player.position=Vector3(-4,0,0)
	game.yaw=0
	game.walk_velocity=Vector3.ZERO
	game.walk_route(0)
	for tick in 120: game._process(0.05)
	check(game.nearest()==0,"Job navigation")
	game.interact()
	check(game.shifts>0,"Shift income")
	for target_index in 10:
		game.player.position=Vector3(-4,0,0)
		game.walk_route(target_index)
		check(game.guiding and not game.route_points.is_empty(),"Reachable route "+game.nav_names[target_index])
		for tick in 1250:
			if not game.guiding:break
			game._process(0.12)
		var gap = game.player.position.distance_to(game.destinations[target_index])
		print("Route ",game.nav_names[target_index]," remaining ",snappedf(gap,0.1))
		check(gap < (3.1 if target_index==1 else 0.8),"Route endpoint")
	game.ventures=[true,true,true]
	game.venture_stock=[2,4,2]
	game.refresh()
	for i in 3:
		game.player.position=game.destinations[7+i]
		var prior = game.cash
		game.serve_venture(i)
		check(game.cash==prior+game.VENTURE_PRICE[i],"Counter service %d"%i)
	check(game.venture_rentals==1 and not game.bike_rack[3].visible,"Rental leaves display")
	game.end_day()
	check(game.bike_rack[3].visible and game.venture_rentals==0,"Rental returns")
	var batches := 0
	var panes := 0
	game.city=0
	game.cash=500
	game.life.state.energy=80
	game.life.state.food=80
	game.player.position=Vector3(-4,0,0)
	game.map_zoom=1.5
	game.route_marker(game.map_point(game.life.doors[0]))
	check(game.guiding and game.destination==11,"Tap door marker")
	for i in game.life.doors.size():
		game.player.position=Vector3(-4,0,0)
		game.walk_route(11+i)
		for tick in 800:
			if not game.guiding: break
			game._process(.12)
		check(game.life.nearby()==i,"Door route "+str(i))
		game.life.phase_offset=fposmod(45-game.clock,180)
		game.context_action()
		check(game.interior and game.life.inside==i,"Enter "+str(i))
		game.direction=Vector2.UP
		for tick in 20: game._process(.09)
		game.direction=Vector2.ZERO
		check(game.player.position.z>-1.3 and game.player.position.z<0,"Counter collision")
		game.context_action()
		check(game.phone.visible,"Service")
		if i==4:
			game.phone_action(game.life.buy.bind("Coffee",4))
			check(game.cash==496 and game.life.state.energy==100,"Coffee")
		else: game.close_phone()
		game.player.position=Vector3(0,0,4.6)
		game.context_action()
		check(not game.interior and game.life.nearby()==i,"Leave")
	game.player.position=Vector3(3.83,0,30)
	game.walkers[0].visible=true
	game.walkers[0].position=game.player.position
	game.context_action()
	check(game.phone.visible and game.life.state.contacts!=0,"Street conversation")
	game.close_phone()
	for i in [2,3]:
		game.life.talk(i)
		game.close_phone()
	var quote=game.wholesale_cost()
	game.life.negotiate()
	check(game.wholesale_cost()==quote-10,"Supplier relationship")
	game.life.accept_job()
	game.guiding=false
	game.life.enter(4)
	var wallet=game.cash
	game.life.deliver()
	game.life.deliver()
	check(game.cash==wallet+65,"One delivery payment")
	game.life.leave()
	for child in game.world.get_children():
		if child is MultiMeshInstance3D:
			batches += 1
			panes += child.multimesh.instance_count
	check(batches > 0 and panes >= batches*3,"Window batching")
	game.player.position=Vector3(32,0,4)
	game.sound.step(game)
	check(game.foot_audio.stream.resource_path.contains("sand"),"Sand footsteps")
	game.player.position=Vector3(32,1.2,24)
	game.sound.step(game)
	check(game.foot_audio.stream.resource_path.contains("wood"),"Deck footsteps")
	game.player.position=Vector3(28,1.2,24)
	game.context_action()
	check(game.phone.visible,"Tackle shop")
	for k in ["pass_day","rental","bait"]:
		game.close_phone()
		game.shore.gear(k,10 if k=="pass_day" else 5)
	game.close_phone()
	game.player.position.x=55
	game.context_action()
	game.shore.tick(5.1)
	check(game.shore.stage==game.shore.BITE and game.life.state.bait==4,"Cast and bite")
	game.shore.tick(4)
	check(game.shore.stage==0,"Missed hook")
	game.context_action()
	game.shore.tick(5.1)
	game.context_action()
	game.context_action()
	game.context_action()
	check(game.shore.stage==game.shore.READY and game.life.state.cooler==0,"Over-tension breaks line")
	game.context_action()
	game.shore.tick(5.1)
	game.context_action()
	for j in 3:
		game.shore.tick(.85)
		game.context_action()
	check(game.shore.stage==game.shore.LANDED and game.shore.rig.trophy.visible,"Fish displayed on line")
	game.context_action()
	check(game.life.state.cooler==1 and game.phone.visible,"Hook and reel")
	game.close_phone()
	game.save_game()
	game.life.state.cooler=0
	game.load_game()
	check(game.life.state.cooler==1 and game.life.state.contacts!=0,"Persistent catch and contacts")
	wallet=game.cash+game.life.state.value
	game.shore.sell()
	game.shore.sell()
	check(game.cash==wallet and game.life.state.cooler==0,"No duplicate sale")
	wallet=game.cash
	for p in game.life.LOCATIONS:
		game.player.position=p
		game.context_action()
	check(game.life.state.cards==7 and game.cash==wallet+75,"Postcard set")
	game.life.buy("Lunch",12)
	game.life.buy("Coffee",4)
	game.life.stamina=100
	check(game.life.shift_bonus()==15,"Meal and rest bonus")
	game.life.take_photo()
	var tap=InputEventScreenTouch.new()
	tap.pressed=true
	game._input(tap)
	check(not game.life.photo and game.hud.is_visible_in_tree(),"Exit photo mode")
	game.player.position=game.life.doors[7]
	game.life.phase_offset=fposmod(120-game.clock,180)
	game.context_action()
	check(game.phone.visible and not game.interior and not game.life.routine(1),"Bank closed and night crowd")
	game.phone_action(game.life.wait_until.bind(7))
	game.context_action()
	check(game.life.inside==7,"Wait and enter bank")
	game.owned=true
	game.life.state.contacts=15
	wallet=game.cash
	game.life.partner()
	game.life.partner()
	check(game.cash==wallet+500,"Single investment")
	game.life.state.regulars=0
	for i in 11: game.life.settle()
	check(game.cash==wallet-100,"Finite repayment")
	game.life.state.regulars=6
	game.stock=1
	check(game.life.repeat_sales()==1 and game.stock==0,"Returning shoppers capped at stock")
	game.life.state.daily_fish=3
	wallet=game.cash
	game.life.tournament()
	game.life.tournament()
	check(game.cash==wallet+45,"Daily fishing reward only once")
	game.car_key()
	game.player.position=game.shore.seats[0]
	game.context_action()
	game._process(.1)
	check(game.shore.seated and gait.current_animation=="Sitting_Enter","Bench approach")
	for i in 7: game._process(.1)
	check(game.shore.seated and gait.current_animation=="Sitting_Idle","Bench")
	game.context_action()
	game.player.position=Vector3(19.78,0,18)
	game.context_action()
	game.direction=Vector2.UP
	game._process(.15)
	check(game.shore.riding and game.player.position.z<18,"Cycle lane")
	game.context_action()
	game.direction=Vector2.ZERO
	var clear_path:=true
	for z in range(-190,185):
		if game.blocked_at(Vector2(19.78,z)): clear_path=false
	check(clear_path,"Cycle lane remains open by kiosk and pier")
	game.player.position=game.destinations[4]
	check(game.nearest()==5,"Kiosk still accessible from the marked point")
	check(game.sound.activated and game.coast_audio.stream in game.sound.WATER,"Interaction starts recorded waves")
	check(game.engine.stream is AudioStreamWAV and game.engine.stream.loop_mode!=0,"Engine loops")
	check(game.sound.wind.stream==game.sound.WIND and game.sound.gull.stream==game.sound.GULL,"Field recordings connected")
	check(game.engine.bus=="Vehicles" and game.sound.splash is AudioStreamPlayer3D,"Vehicle bus and positional splash")
	game.player.position=Vector3(21,0,24)
	game.walk_velocity=Vector3.ZERO
	for i in 900: game.move_player_step(game.player.position+Vector3(.1,0,0))
	check(game.player.position.x>107 and game.player.position.y>2,"Walk entire pier to end rail")
	for i in 60: game.move_player_step(game.player.position+Vector3(0,0,.1))
	check(game.player.position.z<27 and game.player.position.y>2,"End rail retains player")
	game.walk_route(3)
	for i in 600:
		if not game.guiding: break
		game._process(.11)
	check(game.life.nearby()==2,"Route back to apartment from pier")
	game.player.position=Vector3(50,game.pier.level(50),24)
	game._process(.1)
	game.context_action()
	check(game.life.talking==game.shore.angler and game.phone.visible and not game.player.visible,"Finn close-up")
	game.close_phone()
	check(game.player.visible and game.life.talking==null,"Exit portrait")
	game.walk_velocity=Vector3.ZERO
	game.player.position=game.life.doors[9]
	game.context_action()
	game.player.position=Vector3(0,0,-.83)
	game.context_action()
	check(game.life.inside==9 and game.phone.visible,"Walk-in tackle desk")
	wallet=game.cash
	game.phone_action(game.shore.gear.bind("rod",35))
	game.phone_action(game.shore.gear.bind("drag",25))
	check(game.life.state.drag==1 and game.cash==wallet-60,"Purchase rod and upgrade indoors")
	game.close_phone()
	game.car_key()
	check(game.shore.on_pier(),"Exit tackle shop above deck")
	game.player.position=Vector3(62,2.32,24)
	game.camera_command(2)
	game.head_pitch=-1.55
	game._process(.1)
	check(game.camera.basis.z.y>.99,"Look directly down from rail")
	game.camera_command(2)
	game.context_action()
	game._process(.1)
	check(game.shore.rig.pose.active and game.shore.rig.gear.visible,"Arm pose and gear active")
	game.direction=Vector2.UP
	game._process(.1)
	check(game.shore.stage==0 and not game.shore.rig.gear.visible,"Walking breaks cast safely")
	game.direction=Vector2.ZERO
	game.player.position=Vector3(40,0,5)
	var steps=game.beach.step_index
	game.beach.print_step()
	check(game.beach.step_index!=steps,"Footprints on sand")
	check(game.beach.elevation(27.5,6)>.2 and game.beach.elevation(27.5,12)<.1,"Low access path through dunes")
	game.driving=true
	game.player.position=Vector3(-4,0,0)
	game.walkers[0].visible=true
	game.walkers[0].position=Vector3(0,0,0)
	check(game.travel_blocked(Vector2.ZERO) and game.travel_blocked(Vector2(22,24)),"Car avoids pedestrian and boardwalk")
	game.driving=false
	game.save_game()
	game.life.state.drag=0
	game.load_game()
	check(game.life.state.drag==1 and game.life.state.caught>=1,"Rod and fishing stats round trip")
	var garage=game.garage
	game.cash=50000
	game.car_owned=false
	game.player.position=Vector3(-3.8,0,0)
	game.walk_velocity=Vector3.ZERO
	garage.selected=7
	garage.market(true,false)
	check(game.vehicle_id==7 and game.condition==68 and game.cash==49550,"Used hatchback price and condition")
	game.drive.fuel=60
	garage.service("Fuel")
	check(game.drive.fuel==100 and game.cash==49529,"Refuel charges by amount")
	garage.service("Paint")
	garage.service("Wheels")
	var worth=game.net_worth()
	garage.selected=8
	garage.market(false,false)
	check(garage.stored.size()==1 and game.vehicle_id==8 and garage.value()>0,"Store car on purchase")
	check(game.net_worth()==worth-game.Vehicle.COST[8]+game.resale(),"Stored equity retained")
	game.save_game()
	garage.stored.clear()
	game.load_game()
	garage.swap(0)
	check(game.vehicle_id==7 and garage.paint==1 and garage.rim==1 and game.condition==68 and garage.stored[0][0]==8,"Swap restores saved wear and finish")
	var before_trial=garage.active()
	var before_cash=game.cash
	var before_pose=game.player.position
	garage.selected=2
	garage.begin_trial()
	var snapshot=FileAccess.get_file_as_string("user://empire.json")
	check(game.driving and game.vehicle_id==2 and game.cash==before_cash,"Free test drive")
	game.drive.fuel=50
	game.save_game()
	check(FileAccess.get_file_as_string("user://empire.json")==snapshot,"Loaner excluded from saved garage")
	game.toggle_car()
	check(not game.driving and before_trial==garage.active() and game.player.position==before_pose and game.cash==before_cash,"Restore vehicle after test drive")
	garage.begin_trial()
	garage.left=.01
	game._process(.04)
	check(not game.driving and before_trial==garage.active() and garage.trial.is_empty(),"Timed return")
	garage.selected=3
	var credit=game.resale()
	garage.market(false,true)
	check(game.vehicle_id==3 and game.cash==before_cash+credit-3300 and garage.stored.size()==1,"Apply trade-in once")
	garage.selected=6
	garage.market(false,true)
	garage.service("Paint")
	check(game.personal_car.get_node("Frame/Fairing").material_override.albedo_color==Color("086c76"),"Motorcycle customization")
	# Exercise the same pad ownership and movement path used by the web game.
	game.controls.reset()
	game.player.position=Vector3(-3.8,0,4)
	game.yaw=0.
	game.view.drag=Vector2.ZERO
	game.player.rotation.y=0
	game.walk_velocity=Vector3.ZERO
	game.guiding=false
	game.first_person=false
	game.life.stamina=100.
	game._process(.04)
	var pads=game.controls.pads
	check(not game.notice.get_global_rect().intersects(pads.Crouch.get_global_rect()),"Clear movement notices")
	check(game.controls.handle(4,pads.Sprint.get_global_rect().get_center(),true),"Sprint touch")
	game.controls.handle(4,Vector2.ZERO,false)
	game.direction=Vector2.UP
	for i in 12: game._process(.04)
	check(game.motion.speed>5.3 and tree.pace>5.2 and game.life.stamina<100.,"Sprint stride and stamina")
	game.controls.handle(4,pads.Jump.get_global_rect().get_center(),true)
	game.controls.handle(4,Vector2.ZERO,false)
	game._process(.2)
	check(game.motion.height>.45 and gait.current_animation=="Jump","Jump motion and clip")
	var rise=game.motion.lift
	game.motion.jump(game)
	check(game.motion.lift==rise,"Cannot jump twice in the air")
	for i in 11: game._process(.05)
	check(game.motion.height==0 and gait.current_animation=="Jump_Land","Landing")
	game.direction=Vector2.ZERO
	game.controls.handle(4,pads.Crouch.get_global_rect().get_center(),true)
	game.controls.handle(4,Vector2.ZERO,false)
	for i in 10: game._process(.04)
	check(game.motion.crouch and not game.motion.sprint and tree.duck>.99,"Low posture blend")
	game.motion.crouch=false
	game.first_person=true
	game.direction=Vector2.DOWN*.5
	for i in 10: game._process(.04)
	check(game.motion.backwards and tree.cadence<0 and tree.active,"Directional reverse walk")
	check(game.view.arms.mesh.get_surface_count()==1 and game.camera.cull_mask&4,"First person arms")
	game.direction=Vector2.RIGHT*.5
	for i in 12: game._process(.04)
	check(game.motion.lateral>.91 and absf(game.player.rotation.y)<.1,"Side step holds facing")
	game.controls.reset()
	game.first_person=false
	game.player.position=game.personal_car.position
	game.walk_velocity=Vector3.ZERO
	game.car_key()
	check(not game.driving and game.entering>0 and gait.current_animation=="Sitting_Enter","Entry transition")
	for i in 16: game._process(.04)
	check(game.driving and pads.Gas.visible and not pads.Jump.visible,"Driving context")
	game.controls.handle(5,pads.Gas.get_global_rect().get_center(),true)
	var fuel_start=game.drive.fuel
	for i in 15: game._process(.04)
	check(game.drive.fuel<fuel_start and game.road_speed>1. and game.drive.rpm>1200.,"Touch gas, engine and fuel")
	game.first_person=true
	game._process(.04)
	check(game.cabin.visible and game.cabin.bike.visible,"Handlebars")
	game.controls.handle(6,pads.Rear.get_global_rect().get_center(),true)
	game._process(.04)
	check(not game.cabin.visible and game.view.reverse and game.controls.fingers.size()==2,"Hold gas and look back")
	game.controls.handle(6,Vector2.ZERO,false)
	game.controls.handle(5,Vector2.ZERO,false)
	game.controls.handle(7,pads["E-brake"].get_global_rect().get_center(),true)
	for i in 18: game._process(.04)
	check(game.drive.handbrake and is_zero_approx(game.road_speed) and not game.view.reverse,"Handbrake stops without reversing")
	game._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not game.drive.handbrake and game.controls.fingers.is_empty(),"No stuck touches on focus loss")
	game.controls.handle(7,pads.Lights.get_global_rect().get_center(),true)
	game._process(.04)
	check(game.drive.headlights and game.cabin.lamp.visible,"Headlights on")
	game.toggle_car()
	game.first_person=false
	game.player.position=Vector3(21,0,24)
	game.personal_car.position=Vector3(-14,0,10)
	var avenue=game.avenue
	avenue.time=13.
	check(avenue.state(0)==1,"Amber before red")
	for car in game.cars: car.position.z=95.
	game.cars[0].position=Vector3(-1.01,0,-4.06)
	avenue.time=15.
	avenue.speeds[0]=1.
	avenue.tick(.1,false)
	check(avenue.state(0)==2 and game.cars[0].position.z<=-4.05,"Traffic respects red light")
	avenue.time=0.
	avenue.tick(.1,true)
	check(avenue.state(0)==0 and game.cars[0].position.z>-4.05,"Traffic resumes on green")
	check(not avenue.in_service(1) and not game.cars[1].visible,"Nighttime traffic reduction")
	game.controls.reset()
	game.zoom=1.
	var fixed_map=game.map_zoom
	for i in 2:
		var pinch=InputEventScreenTouch.new()
		pinch.index=11+i
		pinch.pressed=true
		pinch.position=Vector2(400+80*i,294)
		game._input(pinch)
	drag.index=12
	drag.position=Vector2(520,294)
	game._input(drag)
	check(game.zoom<.71 and game.map_zoom==fixed_map,"Scene pinch independent of minimap")
	game.controls.reset()
	game.life.state.stick=2
	game.life.state.reach=2
	game.controls.layout()
	game.controls.update()
	check(not game.joystick.get_global_rect().intersects(game.notice.get_global_rect()),"Largest stick clears notices")
	var after_zoom=game.zoom
	game.view.rotate(game,Vector2(50,10))
	var original_yaw=game.yaw
	game.view.orbit(game,.02)
	check(absf(original_yaw-game.yaw)>.02 and game.view.drag.length()>.02 and game.zoom==after_zoom,"Look applies gradually without changing zoom")
	# Use the same wall as the on-foot collision test and the open lot across the road.
	var wall_target=Vector3(-6,1.5,-6)
	var wall=game.view.clearance(game,Vector3(-4,1.5,-6),wall_target)
	check(game.blocked_at(Vector2(wall_target.x,wall_target.z)) and wall.x>=-4.2 and not game.blocked_at(Vector2(wall.x,wall.z)),"Camera stays on street side of wall")
	var open_target=Vector3(-6,1.5,6)
	check(game.view.clearance(game,Vector3(-4,1.5,6),open_target)==open_target,"Open camera path remains unobstructed")
	game.city=0
	game.owned=true
	game.stock=0
	game.deal(4)
	game.personal_car.position=Vector3(-14,0,-12)
	game.site_action(2)
	check(game.stock==12,"Van pickup at wholesale")
	game.personal_car.position.z=33
	game.site_action(2)
	check(game.stock==22,"Remote van gives no extra goods")
	var drive=game.drive
	game.condition=100.
	game.market_event=0
	drive.reset()
	game.road_speed=0.
	for i in 80: drive.step(game,Vector2.UP,.025)
	var van_speed=game.road_speed
	game.deal(2)
	drive.reset()
	game.road_speed=0.
	for i in 80: drive.step(game,Vector2.UP,.025)
	check(game.road_speed>van_speed*1.5 and drive.gear>=3,"Sport GT outruns the van and shifts up")
	var pre_steer=game.player.rotation.y
	for i in 12: drive.step(game,Vector2(1,-1),.025)
	var steering_fast=absf(game.steering)
	check(game.player.rotation.y<pre_steer and steering_fast<.35,"High-speed steering limit")
	check(drive.skid>0 and absf(drive.spring.z)>.01,"Lateral tire slip and chassis roll")
	drive.handbrake=true
	drive.step(game,Vector2.RIGHT,.025)
	check(drive.skid>=.55 and game.braking,"Controlled skid under hard braking")
	drive.collide(game)
	check(game.condition<100 and game.road_speed<4.4,"Impact absorbs speed and damages car")
	var after_hit=game.condition
	game.road_speed=6.
	drive.collide(game)
	check(game.condition==after_hit,"No repeated damage from one impact")
	drive.reset()
	game.road_speed=.1
	drive.step(game,Vector2.DOWN,.025)
	check(game.road_speed==0 and drive.reverse_delay>0.,"Stop before engaging reverse")
	for i in 18: drive.step(game,Vector2(1,1),.025)
	check(game.road_speed<0 and absf(game.steering)>steering_fast,"Greater steering lock at parking speeds")
	drive.fuel=0.
	game.road_speed=0.
	for i in 60: drive.step(game,Vector2.UP,.025)
	check(game.road_speed==0,"Empty tank cannot propel car")
	game.life.restore({"buttons":20,"run":8,"buzz":3,"gain":55,"shoulder":-8})
	var valid_items={}
	game.controls.menu(valid_items)
	check(valid_items.size()==9 and game.life.state.shoulder==0,"Constrain imported control settings")
	# Isolated background retail scenario: three staffed stores, one unstaffed.
	game.interior=false
	game.touring=false
	game.active_local=-1
	game.life.inside=-1
	game.city=0
	game.owned=true
	game.staff=true
	game.stock=1
	game.branches=[true,true,false]
	game.inventory=[0,1,0]
	game.employees=[true,true,false]
	game.local_owned=[true,true]
	game.local_staff=[true,false]
	game.local_stock=[1,1]
	game.local_profit=[0,0]
	game.training=[5,0,0]
	game.shop_day_units=[0,0,0,0,0]
	game.shop_day_revenue=0
	game.clock=0.0
	game.life.phase_offset=0.0
	game.night_override=false
	game.shop_background_elapsed=game.SHOP_SALE_INTERVAL-0.25
	var background_cash: int=game.cash
	var background_count: int=game.total_sales
	game.tick_background_shops(0.25)
	check(game.stock==0 and game.inventory[1]==0 and game.local_stock==[0,1],"Background sales only consume staffed stock")
	check(game.cash==background_cash+3*game.price and game.total_sales==background_count+3,"Background sales credited exactly once")
	check(game.shop_day_units==[1,1,0,1,0] and game.local_profit[0]==game.price,"Per-store background ledger")
	check(not game.background_shop_sale(0) and not game.background_shop_sale(4),"Empty or unstaffed store cannot sell")
	game.stock=1
	game.interior=true
	check(not game.background_shop_sale(0),"Visible store excluded from background sales")
	game.interior=false
	game.shop_day_units[0]=game.daily_shop_target(0,game.market_demand())
	check(not game.background_shop_sale(0),"Background demand cap")
	game.shop_day_units[0]=1
	game.stock=0
	game.local_stock[1]=0
	game.kiosk_owned=false
	game.ventures=[false,false,false]
	game.rentals=[0,0,0]
	game.auto_order=[false,false,false]
	game.orders=[0,0,0]
	game.life.state.regulars=0
	game.life.state.partner=0
	var closing_cash: int=game.cash
	game.end_day(false)
	check(game.last_sales==3 and game.last_revenue==3*game.price,"Closing includes already-paid sales")
	check(game.cash==closing_cash-game.last_expenses and game.total_sales==background_count+3,"Closing never pays same sales twice")
	check(game.shop_day_units==[0,0,0,0,0] and game.shop_day_revenue==0,"Closing resets daily ledger")
	print("Checks: ",checks," batched instances: ",panes," batches: ",batches," failures: ",failures)
	for audio in [game.sound.effects,game.sound.splash,game.sound.wind,game.sound.gull,game.sound.room]: audio.stop()
	for audio in [game.engine,game.motor.road,game.motor.exhaust,game.motor.horn,game.motor.slide,game.motor.event]: audio.stop()
	game.foot_audio.stop()
	game.coast_audio.stop()
	game.traffic_audio.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	quit(int(failures > 0))
