extends SceneTree

var failures := 0

func check(ok: bool, description: String) -> void:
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
		check(absf(game.player.position.z - 6.2) < 0.05,"Consistent walking speed")
	var gait = game.player.get_node("Resident/AnimationPlayer")
	game.direction = Vector2.DOWN * 0.5
	game.walk_velocity = Vector3.ZERO
	for frame in range(20): game._process(0.025)
	check(gait.current_animation == "Walk" and absf(gait.speed_scale-0.825)<0.01,"Analog stride speed")
	game.player.position = Vector3(-4,0,-6)
	game.direction = Vector2.LEFT
	for frame in range(20): game._process(0.05)
	check(game.player.position.x >= -4.21 and gait.current_animation == "Idle","Stop at wall")
	game.direction = Vector2.ZERO
	game.walk_velocity = Vector3.ZERO
	game.player.position = Vector3(-4,0,0)
	game._process(0.016)
	check(game.action.text == "Walk to boutique" and not game.action.disabled,"Approach hint")
	game.interact()
	game._process(0.016)
	var animator = game.player.get_node("Resident/AnimationPlayer")
	var skeleton = game.player.get_node("Resident/Armature/Skeleton3D")
	check(animator.current_animation == "Walk","Walk transition")
	animator.advance(0.25)
	var thigh = skeleton.find_bone("thigh_l")
	var pose = skeleton.get_bone_pose_rotation(thigh)
	animator.advance(0.25)
	check(not pose.is_equal_approx(skeleton.get_bone_pose_rotation(thigh)),"Animated skeleton")
	for frame in range(240): game._process(1.0/60)
	check(game.nearest() == 1 and not game.guiding,"Guided walk")
	check(animator.current_animation == "Idle","Idle transition")
	check(game.world.find_child("Building_Small_1",true,false) != null,"Brick building")
	check(game.world.find_child("Building_Medium_2_001",true,false) != null,"Tower building")
	game.player.position = Vector3(-2,0,12)
	game.cash = 1499
	game.interact()
	check(not game.owned and game.cash == 1499,"Insufficient funds")
	game.cash = 1600
	game.interact()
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
	var batches := 0
	var panes := 0
	for child in game.world.get_children():
		if child is MultiMeshInstance3D:
			batches += 1
			panes += child.multimesh.instance_count
	check(batches > 0 and panes >= batches*8,"Window batching")
	print("Window panes: ",panes," batches: ",batches," failures: ",failures)
	game.foot_audio.stop()
	game.coast_audio.stop()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	quit(int(failures > 0))
