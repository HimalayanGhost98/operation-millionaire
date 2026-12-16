extends Node3D
var cash: int = 1000
var debt := 0
var savings := 0
var city := 0
var total_sales := 0
var rival := 20
var reputation := 0
var interior := false
var world: Node3D
var room: Node3D
var room_obstacles: Array[Rect2] = []
var shop_customer: Node3D
var customer_wait := 0.0
var shop_employee: Node3D
var display_items: Array[Node3D] = []
var customer_ready := false
var employee_checkout_elapsed := 0.0
var waiting_customer: Node3D
var checkout_parcel: Node3D
var waiting_stage := 0
var waiting_pause := 0.0
var browsing_pause := 0.0
# City boutiques 0–2 and local branches 3–4. Already-paid counter sales.
var shop_day_units := [0,0,0,0,0]
var shop_day_revenue := 0
var shop_background_elapsed := 0.0
const SHOP_SALE_INTERVAL := 24.0
var last_revenue := 0
var last_expenses := 0
var last_sales := 0
var active_local := -1
var detail_elapsed := 0.0
var local_profit := [0,0]
var ventures := [false,false,false]
var venture_sites := [Vector3(8,0,66),Vector3(15,0,-78),Vector3(8,0,-174)]
var bike_rack: Array[Node3D] = []
var venture_signs: Array[Label3D] = []
var venture_stock := [0,0,0]
var venture_staff := [false,false,false]
var venture_profit := [0,0,0]
var venture_manual := [0,0,0]
var venture_rentals := 0
var sky_elapsed := 0.0
var coastal_sky: ProceduralSkyMaterial
var view_limit:=48.0
var graphics_mode := 0 if OS.has_feature("mobile") or (OS.has_feature("web") and DisplayServer.is_touchscreen_available()) else 1
var economy_reserve := 0
const VENTURE_LIMIT = [18,8,14]
const VENTURE_NAMES = ["Coffee shop","Bike rental","Food truck"]
const VENTURE_COST = [1800,2400,3500]
const VENTURE_PRICE = [8,22,14]
const VENTURE_SUPPLY = [3,4,6]
const VENTURE_DAILY = [18,28,35]
var local_owned := [false,false]
var local_stock := [0,0]
var local_staff := [false,false]
var local_sites := [Vector3(8,0,-54),Vector3(8,0,-150)]
var local_signs: Array[Label3D] = []
var local_names := ["Atlantic 20th Street boutique","Atlantic 28th Street boutique"]
var personal_car: Node3D
var driving := false
var car_owned := false
var car_button: Button
var shop_levels := [0,0,0]
var shop_themes := [0,0,0]
var upgrade_display: Node3D
var theme_wall: MeshInstance3D
var city_names := ["Virginia Beach", "Kathmandu", "Manila"]
var city_coords := [Vector2(36.852,-75.977),Vector2(27.7172,85.324),Vector2(14.5995,120.9842)]
var branches := [false,false,false]
var inventory := [0,0,0]
var employees := [false,false,false]
var mission := 0
var kiosk_owned := false
var kiosk_stock := 0
var kiosk_sales := 0
var shifts := 0
var claimed := 0
var night_override := false
var lamps: Array[MeshInstance3D] = []
var status_line: Label
var location_label: Label
var day: int = 1
var stock: int = 0
var owned: bool = false
var staff: bool = false
var price: int = 35
var player: Node3D
var camera: Camera3D
var hud: Label
var notice: Label
var shown_notice := ""
var notice_seconds := 0.0
var action: Button
var direction := Vector2.ZERO
var joystick: Control
var knob: Panel
var stick_id := -1
var facing := Vector3(0,0,-1)
var map_label: Label
var map_view: Control
var guiding := false
var yaw := 0.0
var camera_pitch := 4.8
var first_person := false
var head_pitch := 0.0
var head_yaw := 0.0
var head_tilt := 0.0
var walk_velocity := Vector3.ZERO
var stride_phase := 0.0
var step_timer := 0.0
var foot_audio: AudioStreamPlayer
var sound := preload("res://coast_audio.gd").new()
var coast_audio: AudioStreamPlayer3D
var smooth_pitch := 0.0
var map_zoom := 1.4
var camera_touches := {}
var map_touches := {}
var map_pinch_start := 0.0
var map_pinch_zoom := 1.4
var zoom := 1.0
var sun_light: DirectionalLight3D
var sky: Environment
var extra_sites := [Vector3(-20,0,-36),Vector3(16.25,0,36),Vector3(8,0,12),Vector3(8,0,-12),Vector3(8,0,-120),Vector3(15,0,140.875),Vector3(15,0,116.875),Vector3(15,0,105.925),Vector3(15,0,93.325),Vector3(-7,0,81.25),Vector3(15,0,45.175),Vector3(15,0,20.875),Vector3(15,0,-38.075),Vector3(15,0,-51.125),Vector3(-7,0,-98.75),Vector3(-7,0,-104.5),Vector3(-7,0,-110),Vector3(15,0,-110.075),Vector3(15,0,-122.525),Vector3(15,0,-134.375),Vector3(15,0,-170.075)]
var extra_names := ["Logistics depot","Beach kiosk","It\u0027s a Shore Thing 1511","Aradhaya 1702","T-Shirt Factory 2610","Waterman's Surfside Grille 415","Mahi's 615","Chix on the Beach 701","Barclay Towers 809","Il Giardino 910","Four Points by Sheraton 1211","Ocean Eddie's 1415","Fairfield Inn 1901","Coastal Hotel & Suites 2015","Dough Boy's Pizza 2410","Kilwins 2420","Sunsations 2500","Courtyard Marriott 2501","Holiday Inn Express 2607","Hyatt House 2705","Hilton Oceanfront 3001"]
var goal_label: Label
var portfolio_dialog: AcceptDialog
var walkers: Array[Node3D] = []
const Vehicle := preload("res://vehicle.gd")
var vehicles := Vehicle.new()
var cars: Array[Node3D] = []
var clock := 0.0
var materials: Dictionary = {}
var surface_textures: Dictionary = {}
var boxes: Dictionary = {}
var obstacles: Array[Rect2] = []
var map_elapsed := 0.0

var sites := [Vector3(8,0,0),Vector3(-8,0,12),Vector3(-20,0,-12),Vector3(-20,0,24)]
var names := ["T-Shirt Factory 1602", "Your boutique", "Wholesale market", "Apartment"]
var colors := [Color("e8a66b"),Color("55b9a3"),Color("e3c66f"),Color("829dc7")]
func cube(pos: Vector3, size: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if not boxes.has(size):
		var b := BoxMesh.new()
		b.size = size
		boxes[size] = b
	m.mesh = boxes[size]
	if not materials.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.88
		if color in [Color("668e9f"),Color("395967"),Color("557e91")]:
			mat.roughness = 0.22
			mat.metallic = 0.18
			mat.albedo_color = color.darkened(0.22)
		var kind := "stone"
		if color in [Color("424b52"),Color("4b555d")]: kind = "asphalt"
		elif color == Color("e8d2a0"): kind = "sand"
		elif color in [Color("c4ad92"),Color("bdb6a7"),Color("b9b7ae")]: kind = "concrete"
		elif color == Color("9d8264"): kind = "wood"
		elif color == Color("b78c71"): kind = "brick"
		if kind != "stone" or color in [Color("aaa79c"),Color("e5d8bf"),Color("e8e3d6"),Color("d2c5b0"),Color("c7d1d0"),Color("ead6b6")]:
			mat.albedo_texture = surface_texture(kind)
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE*(0.29 if kind in ["concrete","asphalt","sand"] else 0.52)
		if color == Color("fff1ba"):
			mat.emission_enabled = true
			mat.emission = Color("ffd28d")
		materials[color] = mat
	m.material_override = materials[color]
	if parent == null: parent = world if is_instance_valid(world) else self
	parent.add_child(m)
	m.position = pos
	if parent == world and size.length()<2.5:
		m.visibility_range_end = 48.0
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m
func sign_at(pos: Vector3, value: String) -> void:
	var l := Label3D.new()
	l.text = value
	l.font_size = 32
	l.pixel_size = 0.009
	l.visibility_range_begin = 5.0
	l.visibility_range_end = 17.0
	l.fixed_size = false
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.outline_size = 4
	world.add_child(l)
	l.position = pos
var beach:=preload("res://beach.gd").new()
var pier:=preload("res://pier.gd").new()
var shore := preload("res://shore.gd").new()
var life := preload("res://living.gd").new()

func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_SKY
	var atmosphere := ProceduralSkyMaterial.new()
	coastal_sky = atmosphere
	atmosphere.sky_top_color = Color("477fae")
	atmosphere.sky_horizon_color = Color("d1e4eb")
	atmosphere.ground_bottom_color = Color("7a858c")
	atmosphere.ground_horizon_color = Color("d1e4eb")
	var sky_resource := Sky.new()
	sky_resource.sky_material = atmosphere
	env.environment.sky = sky_resource
	env.environment.background_color = Color("9bd5e8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("e4efff")
	env.environment.fog_enabled = true
	env.environment.fog_density = 0.004
	env.environment.fog_sky_affect = 0.15
	env.environment.fog_light_color = Color("b3d3df")
	env.environment.ambient_light_energy = 0.32
	add_child(env)
	sky = env.environment
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 28.0
	sun.shadow_bias = 0.08
	sun.light_energy = 0.82
	sun.light_color = Color("ffe7c6")
	sun_light = sun
	world = Node3D.new()
	add_child(world)
	build_oceanfront()
	sound.setup(self)
	engine.bus="Vehicles"
	traffic_audio.bus="Vehicles"
	engine.stream=preload("res://assets/coast/engine.wav")
	add_child(engine)
	add_child(traffic_audio)
	traffic_audio.stream=engine.stream
	traffic_audio.volume_db=-60
	traffic_audio.play()
	build_local_storefronts()
	build_venture_sites()
	street_details()
	coastal_details()
	life.setup(self)

	room = Node3D.new()
	add_child(room)
	cube(Vector3(0,-0.1,0),Vector3(14,0.2,12),Color("e0c8a2"),room)
	cube(Vector3(0,1.5,-6),Vector3(14,3,0.2),Color("648e88"),room)
	for x in [-4,0,4]:
		cube(Vector3(x,0.6,-2),Vector3(2.5,1.2,1),Color("91694d"),room)
		cube(Vector3(x,1.19,-2),Vector3(2.6,0.08,1.07),Color("e2ceb0"),room)
		for y in [0.43,0.83]:
			cube(Vector3(x,y,-1.49),Vector3(2.44,0.035,0.025),Color("613c30"),room)
			cube(Vector3(x,y+0.17,-1.46),Vector3(0.43,0.04,0.035),Color("e9b872"),room)
	cube(Vector3(4,0.6,3),Vector3(3,1.2,1),Color("203d44"),room)
	cube(Vector3(4,1.18,3),Vector3(3.15,0.09,1.14),Color("c4ad92"),room)
	for i in 16:
		cube(Vector3(2.61+i*0.185,0.6,3.52),Vector3(0.055,1.07,0.04),Color("54767a"),room)
	for side in [-1,1]:
		cube(Vector3(6.65*side,1.4,1.6),Vector3(0.18,2.8,1.72),Color("a88655"),room)
		cube(Vector3(6.54*side,1.4,1.6),Vector3(0.06,2.68,1.58),Color("8eb9c0"),room)
	build_shop_details()
	room.hide()
	player = Node3D.new()
	add_child(player)
	player.position = Vector3(-4,0,0)
	person(player)
	contact_shadow(player,0.51,0.39)
	shore.build(self)
	beach.build(self)
	batch_street_detail()
	build_personal_car()
	for i in range(16):
		var n := Node3D.new()
		add_child(n)
		person(n,i%3==1)
		var body := n.get_node("Resident/Armature/Skeleton3D/"+("Superhero_Female" if i%3==1 else "SuperHero_Male")) as MeshInstance3D
		var fabric := body.mesh.surface_get_material(0).duplicate() as StandardMaterial3D
		fabric.albedo_color = [Color("ffd5a4"),Color("ccb5b4"),Color("c6ddff"),Color.WHITE][i%4]
		body.material_override = fabric
		contact_shadow(n,0.48,0.35)
		walkers.append(n)
		n.rotation.y = PI if i%2==0 else 0.0
	for i in range(10):
		var car := vehicles.build(i%6)
		car.position = Vector3(-0.95 if i%2==0 else 0.95,0,i*37.2-192)
		add_child(car)
		contact_shadow(car,1.05,1.75)
		cars.append(car)
		car.rotation.y = PI if i%2==0 else 0.0
	camera = Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 62
	camera.far = 85.0
	camera.position = player.position + Vector3(0,4,7)
	camera.current = true
	load_game()
	life.postcards()
	life.dress()
	sound.apply(life.state)
	decorate_city()
	make_ui()
	apply_graphics()
	notice.text = "Choose Route to find work. Earn $1,500 for a boutique." if day==1 else "Welcome back to "+str(city_names[city])
	refresh()
func rounded(pos: Vector3, scale_v: Vector3, tint: Color, parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	var landmark := pos.z < -174.0 and pos.z > -186.0 and pos.x > 20.0 and parent == world
	mesh.radial_segments = 24 if landmark else 10
	mesh.rings = 14 if landmark else 6
	m.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	if landmark:
		mat.roughness = 0.68
		if tint in [Color("78877b"),Color("52665d")]:
			mat.metallic = 0.28
			mat.emission_enabled = true
			mat.emission = tint*0.09
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	m.scale = scale_v
	return m
const RESIDENT := preload("res://assets/quaternius/resident.gltf")
const BRICK := preload("res://assets/quaternius/brick.gltf")
const HOTEL := preload("res://assets/quaternius/hotel.gltf")
const PLANTER := preload("res://assets/quaternius/planter.gltf")
const COOLER := preload("res://assets/quaternius/cooler.gltf")
const TOWER := preload("res://assets/quaternius/tower.gltf")

const ASSOCIATE := preload("res://assets/quaternius/associate.gltf")
const PART := preload("res://assets/quaternius/SimpleParted.gltf")
const BUNS := preload("res://assets/quaternius/Buns.gltf")
func person(n: Node3D, alternate: bool = false) -> void:
	var model := (ASSOCIATE if alternate else RESIDENT).instantiate() as Node3D
	model.name = "Resident"
	model.rotation.y = PI
	model.position.y = 0.08
	n.add_child(model)
	var skeleton := model.get_node("Armature/Skeleton3D") as Skeleton3D
	var attachment := BoneAttachment3D.new()
	skeleton.add_child(attachment)
	attachment.bone_name = "Head"
	var hair := (BUNS if alternate else PART).instantiate() as Node3D
	attachment.add_child(hair)
	hair.transform = skeleton.get_bone_global_rest(skeleton.find_bone("Head")).affine_inverse()
	var animator := model.get_node("AnimationPlayer") as AnimationPlayer
	animator.play("Idle")
	n.visibility_changed.connect(func(): animator.active = n.is_visible_in_tree())

func animate_person(n: Node3D, moving: bool, speed: float = 0.0) -> void:
	var animator := n.get_node("Resident/AnimationPlayer") as AnimationPlayer
	var clip := "Walk" if moving else "Idle"
	if moving and speed>2.45: clip="Jog_Fwd"
	if n==shop_employee and not moving and customer_ready: clip="Idle_Talking"
	if animator.current_animation != clip:
		animator.play(clip,0.16)
		animator.speed_scale = 1.0
	if moving and speed > 0.0:
		animator.speed_scale = clampf(speed/(3.2 if clip=="Jog_Fwd" else 1.94),0.25,1.65)

var blocks := []
var distant_materials := {}
var detail_timer := 0.0
var contact_mesh: PlaneMesh

func contact_shadow(parent: Node3D, width: float, length: float) -> void:
	if not contact_mesh:
		var shadow := Image.create(32,32,false,Image.FORMAT_RGBA8)
		for x in 32:
			for y in 32:
				var radius := Vector2(x-15.5,y-15.5).length()/15.5
				shadow.set_pixel(x,y,Color(0.04,0.07,0.11,0.52*(1.0-smoothstep(0.35,1.0,radius))))
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = ImageTexture.create_from_image(shadow)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		contact_mesh = PlaneMesh.new()
		contact_mesh.material=mat
	var shade := MeshInstance3D.new()
	parent.add_child(shade)
	shade.mesh = contact_mesh
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.scale=Vector3(width,1,length)
	shade.position.y=0.165
	shade.visibility_range_end=19.0
	shade.name="Contact"

func facade_material(style: int) -> StandardMaterial3D:
	if distant_materials.has(style): return distant_materials[style]
	var wall: Color = [Color("b57054"),Color("ab9786"),Color("ddd1b6")][style]
	var img := Image.create(128,192,false,Image.FORMAT_RGB8)
	img.fill(wall)
	for floor_index in 6:
		var y := 32*floor_index
		img.fill_rect(Rect2i(0,y,128,3),wall.darkened(0.24))
		for col in 4:
			var x := 32*col+8
			img.fill_rect(Rect2i(x-2,y+5,20,22),wall.lightened(0.24))
			img.fill_rect(Rect2i(x,y+7,16,18),Color("344958") if floor_index%3 else Color("567381"))
			img.fill_rect(Rect2i(x,y+13,16,2),wall.darkened(0.18))
	img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture=ImageTexture.create_from_image(img)
	distant_materials[style]=mat
	return mat

func update_blocks() -> void:
	var radius: float = [17.0,30.0,49.0][graphics_mode]
	for block in blocks:
		var dist := camera.position.distance_squared_to(block[0].position)
		var near := dist<radius*radius
		block[0].visible=near
		block[1].visible=not near and dist<(view_limit+6)*(view_limit+6)

func downtown_building(p: Vector3, tall: bool) -> void:
	var building := (HOTEL if p.x == 15 else (TOWER if tall else BRICK)).instantiate() as Node3D
	var facade := building.get_child(0) as MeshInstance3D
	var bounds := facade.get_aabb()
	# Center the off-axis kit pivot on the existing collision lot.
	facade.position = -bounds.get_center()
	facade.position.y = -bounds.position.y
	if p.x == -7 and absf(p.z) < 12:
		building.scale = Vector3(5.0/bounds.size.x,0.43,7.0/bounds.size.z)
		building.rotation.y = 0.0 if p.z < 0 else PI
	else:
		building.scale = Vector3(7.0/bounds.size.x,0.43,5.0/bounds.size.z)
		building.rotation.y = PI/2 if p.x < 0 else -PI/2
	building.scale.y *= 0.90+0.18*absf(sin(p.z+p.x))
	building.position = p
	world.add_child(building)
	var h := bounds.size.y*building.scale.y
	var proxy := MeshInstance3D.new()
	var shell := BoxMesh.new()
	shell.size=Vector3(5.0,h,7.0)
	proxy.mesh=shell
	proxy.material_override=facade_material(2 if p.x==15 else int(tall))
	proxy.position=p+Vector3.UP*h*0.5
	proxy.hide()
	world.add_child(proxy)
	blocks.append([building,proxy])

const INK := Color("0b1928ec")
const MINT := Color("64f1c0")
const GOLD := Color("ffce70")
var phone: ColorRect
var screen: Control
var summary: Label
var gps: Label
var strain:ProgressBar
var speedometer: Label
var balance_delta: Label
var last_cash := -1
var cash_tween: Tween
var destination := 1
var nav_names := ["Retail job","Boutique","Wholesale","Apartment","Kiosk","Fishing pier","King Neptune","Coffee","Bike rental","Food truck","Vehicle"]
var destinations := [Vector3(4,0,0),Vector3(-4,0,12),Vector3(-16,0,-12),Vector3(-16,0,24),Vector3(21,0,36),Vector3(21,0,24),Vector3(21,0,-180),Vector3(4,0,66),Vector3(11,0,-78),Vector3(4,0,-174),Vector3.ZERO]

func tile(color: Color, radius: int = 16) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = Color("ffffff22")
	style.set_border_width_all(1)
	return style

func card(parent: Control,rect: Rect2,color: Color = INK) -> Panel:
	var node := Panel.new()
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_stylebox_override("panel",tile(color))
	return node

func caption(parent: Control,rect: Rect2,value: String,points: int,color: Color = Color.WHITE) -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.position = rect.position
	node.size = rect.size
	node.clip_text = true
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",points)
	node.add_theme_color_override("font_color",color)
	node.text = value
	return node

func key(parent: Control,rect: Rect2,value: String,cb: Callable,primary: bool = false) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.position = rect.position
	b.size = rect.size
	b.text = value
	b.clip_text = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",16)
	for state in ["normal","hover","pressed","disabled"]:
		var fill := MINT if primary else Color("172c40f5")
		if state == "pressed": fill = fill.darkened(0.22)
		if state == "hover": fill = fill.lightened(0.06)
		if state == "disabled": fill = INK
		b.add_theme_stylebox_override(state,tile(fill,14))
		b.add_theme_color_override("font_"+state+"_color",Color("0c2630") if primary and state!="disabled" else Color.WHITE)
	b.add_theme_color_override("font_color",Color("0c2630") if primary else Color.WHITE)
	b.pressed.connect(cb)
	return b

func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var wallet := card(root,Rect2(28,20,282,82))
	hud = caption(wallet,Rect2(15,4,156,41),"",27,MINT)
	summary = caption(wallet,Rect2(181,9,92,30),"",14,GOLD)
	status_line = caption(wallet,Rect2(15,42,258,33),"",13,Color("cee0ef"))
	goal_label = caption(root,Rect2(29,110,301,30),"",14,GOLD)
	goal_label.add_theme_stylebox_override("normal",tile(INK,10))
	balance_delta = caption(root,Rect2(42,145,240,34),"",22)
	balance_delta.add_theme_constant_override("outline_size",5)
	location_label = caption(root,Rect2(30,313,175,26),"V11.2.0   /   "+str(city_names[city]).to_upper(),12,Color.WHITE)
	location_label.add_theme_constant_override("outline_size",4)
	notice = caption(root,Rect2(236,464,468,48),"",15)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_constant_override("outline_size",6)
	map_view = Control.new()
	root.add_child(map_view)
	map_view.position = Vector2(785,17)
	map_view.size = Vector2(150,150)
	map_view.mouse_filter = Control.MOUSE_FILTER_STOP
	map_view.draw.connect(draw_map)
	gps = caption(root,Rect2(775,168,160,32),"",14,MINT)
	gps.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gps.add_theme_stylebox_override("normal",tile(INK))
	speedometer = caption(root,Rect2(712,322,216,51),"",18,MINT)
	speedometer.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	speedometer.add_theme_stylebox_override("normal",tile(INK))
	speedometer.hide()
	strain=ProgressBar.new()
	root.add_child(strain)
	strain.position=Vector2(730,416)
	strain.size=Vector2(192,16)
	strain.show_percentage=false
	strain.add_theme_stylebox_override("background",tile(INK,8))
	strain.add_theme_stylebox_override("fill",tile(MINT,8))
	strain.hide()
	key(root,Rect2(657,24,112,48),"Phone",open_menu)
	key(root,Rect2(679,82,90,44),"View",camera_command.bind(2))
	key(root,Rect2(678,137,91,44),"Route",show_phone.bind("Route"))
	action = key(root,Rect2(718,449,211,60),"Interact",context_action,true)
	car_button = key(root,Rect2(766,390,163,48),"Garage",car_key)
	joystick = Control.new()
	root.add_child(joystick)
	joystick.position = Vector2(34,347)
	joystick.size = Vector2(160,160)
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base := card(joystick,Rect2(0,0,160,160),Color("0a1d3299"))
	base.add_theme_stylebox_override("panel",tile(Color("0a1d3299"),80))
	knob = card(joystick,Rect2(48,48,64,64))
	knob.add_theme_stylebox_override("panel",tile(Color("d8fff2cd"),32))
	portfolio_dialog = AcceptDialog.new()
	root.add_child(portfolio_dialog)
	portfolio_dialog.title = "Portfolio"
	phone = ColorRect.new()
	root.add_child(phone)
	phone.process_mode=Node.PROCESS_MODE_ALWAYS
	phone.color = Color("04111bbb")
	phone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phone.hide()

var touring:=false
func tour_shop() -> void:
	if owned or interior or driving or nearest()!=1: return
	touring=true
	menu_action(5)
	notice.text="Preview • Walk around, then exit to purchase."

func car_key() -> void:
	if shore.stage!=shore.READY:
		shore.reset_cast()
		return
	if interior:
		menu_action(5)
		return
	if car_owned: toggle_car()
	else: show_phone("Garage")

func close_phone() -> void:
	life.close_portrait()
	engine.stream_paused = false
	phone.hide()
	get_tree().paused=false
	if is_instance_valid(screen): screen.queue_free()

func show_phone(page: String = "Home") -> void:
	life.close_portrait()
	guiding = false
	direction = Vector2.ZERO
	stick_id = -1
	camera_touches.clear()
	map_touches.clear()
	knob.position = Vector2(48,48)
	if is_instance_valid(screen): screen.queue_free()
	engine.stream_paused = true
	get_tree().paused=true
	phone.show()
	var chatting:bool=life.portrait(page)
	screen = card(phone,Rect2(484,32,447,476) if chatting else Rect2(179,32,602,476),Color("091828"))
	screen.modulate.a = 0.0
	screen.create_tween().tween_property(screen,"modulate:a",1.0,0.14)
	if chatting:
		caption(screen,Rect2(24,14,280,40),page+"   /   "+life.ROLES[life.role_of(life.speaker)],21,MINT)
		key(screen,Rect2(318,14,108,42),"Bye",close_phone)
	else:
		caption(screen,Rect2(25,14,390,40),"Millionaire   /   "+page,21,MINT)
		key(screen,Rect2(457,14,122,42),"Resume" if page=="Home" else "Back",close_phone if page=="Home" else open_menu)
	var description := "%s   /   Day %d     •     Cash $%d     •     Net worth $%d" % [city_names[city],day,cash,net_worth()]
	var items := {}
	match page:
		"Home":
			items={"Bank":"Bank","Businesses":"Businesses","Inventory":"Inventory","Garage":"Garage","Properties":"Properties","Route":"Route","Missions":"Missions","Settings":"Settings","Save":30,"More":"More"}
		"More":
			items={"Calendar":"Calendar","Explore":"Explore","Contacts":"Contacts","Pier":"Pier","End day":31}
		"Bank":
			description = "Bank $%d    /    Debt $%d    /    Reserve $%d\nDaily loan interest 0.05%%    /    Credit limit $5,000" % [savings,debt,economy_reserve]
			items={"Deposit $100":2,"Withdraw $100":3,"Borrow $500":0,"Repay up to $500":1,"Reserve $100":25,"Release reserve":33}
		"Boutique":
			description="Asking $1,500    /    Rent $15 per day   /   Cash $%d\nStock costs $%d per 10 items. Your retail price is $%d."%[cash,wholesale_cost(),price]
			items={"Purchase • $1,500":38,"Check financing":"Bank","Review demand":21,"Find work":100,"Tour boutique":tour_shop}
		"Businesses":
			description = "Last close: %d sales / $%d revenue / $%d costs\nToday: %d items / $%d paid revenue • Rep %d" % [last_sales,last_revenue,last_expenses,int(shop_day_units[0])+int(shop_day_units[1])+int(shop_day_units[2])+int(shop_day_units[3])+int(shop_day_units[4]),shop_day_revenue,reputation]
			items={"Portfolio":14,"New businesses":32,"Enter or exit shop":5,"Upgrade boutique":19,"Hire staff • $300":11,"Marketing • $50":4,"Interior palette":20,"Market report":21,"Inventory":"Inventory","Route to boutique":101}
		"Inventory":
			description = "Apparel   %d × $%d    /    Beach goods   %d\nCoffee supplies   %d     Bikes   %d     Food supplies   %d" % [stock,price,kiosk_stock,venture_stock[0],venture_stock[1],venture_stock[2]]
			items={"Buy 10 • $%d"%wholesale_cost():10,"Wholesale route":102,"Price + $5":12,"Price − $5":13,"Manage branches":32,"Order 20 • $%d"%int(wholesale_cost()*1.65):60,"Train team • $200":61,"Dismiss staff":64,"Promote • $65":62}
			description += "   /   In transit %d"%orders[city]
			items["Auto-order: "+("On" if auto_order[city] else "Off")]=65
		"Invest":
			description = "Rental income varies with tourism. Daily upkeep always applies.\nSell for 90% of cost. Select a listing to inspect it first."
			for i in 3:
				items[PROPERTY_NAMES[i]+"    × "+str(rentals[i])] = "Listing"+str(i)
			items["Weekly projections"]="Forecast"
		"Forecast":
			description="7 days at today's demand. Weather and weekends can change results."
			for i in 3:
				var estimate := roundi(PROPERTY_RATE[i]*market_demand())-int(PROPERTY_FEES[i])
				items["%s    $%d / week"%[PROPERTY_NAMES[i],estimate*7]]="Listing"+str(i)
		"Listing0","Listing1","Listing2":
			var i := int(page.right(1))
			description = "%s   /   Owned %d    /    Cash $%d\nBase rent $%d a day    /    Upkeep $%d a day"%[PROPERTY_NAMES[i],rentals[i],cash,PROPERTY_RATE[i],PROPERTY_FEES[i]]
			items={"Buy   $%d"%PROPERTY_BUY[i]:70+i,"Sell   $%d"%int(PROPERTY_BUY[i]*0.9):73+i,"Other listings":"Invest"}
		"Properties":
			description = "Rental portfolio   /   %d units     •     City travel costs $250"%[rentals[0]+rentals[1]+rentals[2]]
			items={"Rental listings":"Invest","Virginia Beach":6,"Kathmandu":7,"Manila":8,"Expand":32,"3D district":23,"Oceanfront map":22,"OpenStreetMap":9,"Find apartment":103}
		"Route":
			description = "Choose a place to walk there. When driving, follow the mint marker."
			for i in 10: items[nav_names[i]]=100+i
		"Missions":
			description = goal_label.text+"\nWork shifts pay $120. Save $1,500 to buy your first boutique."
			items={"Find work":100,"Claim reward":15,"Find boutique":101,"Find kiosk":104,"Claim daily $75":63}
			description += "\nServe 3 shoppers today • %d/3    /    %s"%[mini(counter_sales,3),NEWS[market_event]]
		"Settings":
			description = "V11.2.0     /     "+["Performance","Balanced","High"][graphics_mode]+"     /     Pinch the map to zoom"
			items={"Graphics preset":24,"Night preview":16,"Camera":34,"Zoom map in":35,"Zoom map out":36,"Export save":17,"Import save":18,"Backup":26,"Audio":"Audio"}
		"Garage":
			description = "Atlantic Motors    /    Cash $%d"%cash
			if car_owned:
				description += "    /    %s  %d%%\nPurchase replaces your vehicle. Trade-in credit $%d."%[Vehicle.NAMES[vehicle_id],int(condition),resale()]
			for i in Vehicle.COST.size():
				if not car_owned or vehicle_id!=i: items["%s   $%d"%[Vehicle.NAMES[i],Vehicle.COST[i]]]=50+i
			if car_owned:
				items["Sell   $%d"%resale()]=48
				items["Service   $%d"%(ceili(100-condition)*2)]=49
				items["Locate vehicle"]=110
		_:
			description=life.page(page,items)
	var index := 0
	for label in items:
		var rect := Rect2(24+280*(index%2),139+63*floori(index/2.0),273,54)
		if chatting: rect=Rect2(23,177+index*67,400,57)
		key(screen,rect,label,phone_action.bind(items[label]),index==0)
		index+=1
	var info := caption(screen,Rect2(25,60,398,108) if chatting else Rect2(26,62,550,70),description,18 if chatting else 15,Color("c6dae7"))
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func phone_action(id: Variant) -> void:
	if id is Callable:
		close_phone()
		id.call()
		return
	if id is String:
		show_phone(id)
		return
	close_phone()
	if id>=48 and id<=56:
		deal(-1 if id==48 else (-2 if id==49 else id-50))
		return
	if id>=70 and id<=75:
		var i: int = (id-70)%3
		if id<73 and cash>=PROPERTY_BUY[i]:
			cash-=PROPERTY_BUY[i]
			rentals[i]+=1
			notice.text = PROPERTY_NAMES[i]+" acquired. Income posts at closing."
		elif id>=73 and rentals[i]>0:
			cash+=int(PROPERTY_BUY[i]*0.9)
			rentals[i]-=1
			notice.text="Property sold."
		else: notice.text="Insufficient funds or no property available."
		refresh()
		save_game()
		return
	if id>=60 and id<=65:
		daily_action(id)
		return
	if id>=100:
		destination = id-100
		notice.text = "Tracking "+str(nav_names[destination])
		if not driving and not interior: walk_route(destination)
		map_view.queue_redraw()
		return
	match id:
		30: save_game(); notice.text = "Saved on device"
		31: end_day()
		32: expansion_dialog()
		33: cash+=economy_reserve; economy_reserve=0; refresh(); save_game()
		34,35,36: camera_command(36-id)
		37: toggle_car()
		38:
			if not owned and not driving and not interior and nearest()==1: interact()
		_: menu_action(id)

func net_worth() -> int:
	var value := cash+savings+economy_reserve-debt+stock*15+(1500 if owned else 0)
	for i in 3:
		value += int(rentals[i])*int(PROPERTY_BUY[i])+int(orders[i])*15
		if i!=city and branches[i]: value+=1500+int(inventory[i])*15
		if ventures[i]: value+=int(VENTURE_COST[i])+int(venture_stock[i])*int(VENTURE_SUPPLY[i])
	for i in 2:
		if local_owned[i]: value+=2000+i*500+int(local_stock[i])*15
	return value+(900+kiosk_stock*8 if kiosk_owned else 0)+resale()

var route_grid: AStarGrid2D
var route_points := PackedVector2Array()
var route_step := 0
var blocked_seconds := 0.0
var orders := [0,0,0]
var counter_sales := 0
var daily_paid := false
var rentals := [0,0,0]
var auto_order := [false,false,false]
var seen_goal := false
const PROPERTY_NAMES := ["Studio","Beach house","Inn"]
const PROPERTY_BUY := [12000,45000,175000]
const PROPERTY_RATE := [135,480,2100]
const PROPERTY_FEES := [40,155,680]
var promotion := false
var campaign_city := 0
var market_event := 0
var training := [0,0,0]
var premium_display: Node3D
var customer_stage := 0
const NEWS := ["Normal trading","Convention visitors +25%","Storm advisory −20%","Student weekend +15%"]

func walk_route(index: int) -> void:
	if driving or interior:
		notice.text = "Leave your vehicle or shop to use walking directions."
		return
	if not route_grid:
		route_grid = AStarGrid2D.new()
		route_grid.region = Rect2i(-30,-198,139,385)
		route_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		route_grid.update()
		# Ocean cells stay outside the walking graph. Enter the raised deck from the ramp.
		route_grid.fill_solid_region(Rect2i(46,-198,63,222))
		route_grid.fill_solid_region(Rect2i(46,25,63,162))
		for side in [-1,1]:
			route_grid.fill_solid_region(Rect2i(25,24+side*2,21,1))
		route_grid.fill_solid_region(Rect2i(28,23,3,1))
		for obstacle in obstacles:
			for x in range(ceili(obstacle.position.x),ceili(obstacle.end.x)):
				for z in range(ceili(obstacle.position.y),ceili(obstacle.end.y)):
					var cell := Vector2i(x,z)
					if route_grid.is_in_boundsv(cell): route_grid.set_point_solid(cell)
	destination = index
	var target: Vector3 = destinations[index]
	var start := Vector2i(roundi(player.position.x),roundi(player.position.z))
	var goal := Vector2i(roundi(target.x),roundi(target.z))
	if index in [20,21]: goal.y=23 if index==20 else 25
	if shore.on_pier() and player.position.x>24.35: start.y=24
	elif start.x==46: start.x=45
	elif start.x>=25 and absi(start.y-24)<3: start.y=21 if start.y<24 else 27
	if not route_grid.is_in_boundsv(start):
		notice.text="Return to the boardwalk to start directions."
		return
	route_points = route_grid.get_point_path(start,goal)
	route_step = 0
	blocked_seconds = 0.0
	walk_velocity = Vector3.ZERO
	guiding = not route_points.is_empty()
	notice.text = "Move the stick to take over." if guiding else "Step closer to the street to start directions."

func guide_move(dt: float) -> Vector3:
	var pos := Vector2(player.position.x,player.position.z)
	while route_step<route_points.size() and pos.distance_to(route_points[route_step])<0.52:
		route_step+=1
	if route_step>=route_points.size() or (destination==1 and nearest()==1) or blocked_seconds>0.65:
		guiding = false
		walk_velocity = Vector3.ZERO
		notice.text = "Route obstructed. Move toward the street." if blocked_seconds>0.65 else "Arrived at "+str(nav_names[destination])
		return Vector3.ZERO
	var heading := (route_points[route_step]-pos).normalized()
	yaw = lerp_angle(yaw,atan2(-heading.x,-heading.y),1.0-exp(-6*dt))
	return Vector3(heading.x,0,heading.y)

func daily_action(id: int) -> void:
	match id:
		60:
			if not owned or int(orders[city])>0:
				notice.text = "Own a shop and wait for outstanding deliveries."
				return
			var cost := int(wholesale_cost()*1.65)
			if cash<cost:
				notice.text = "Bulk order requires $%d."%cost
				return
			cash -= cost
			orders[city]=20
			notice.text="20 items arriving tomorrow."
		61:
			if not staff or cash<200 or training[city]>=3:
				notice.text="Training requires staff and $200. Maximum level 3."
				return
			cash-=200
			training[city]+=1
			notice.text="Trained team • two extra sales of daily capacity."
		62:
			if not owned or cash<65 or promotion:
				notice.text="One local promotion per day. Requires a boutique and $65."
				return
			cash-=65
			promotion=true
			campaign_city=city
			notice.text="Promotion active through closing."
		63:
			if counter_sales<3 or daily_paid:
				notice.text="Serve three shoppers today. One bonus per day."
				return
			cash+=75
			daily_paid=true
			notice.text="Daily service bonus earned."
		65:
			if not owned:
				notice.text = "Buy a boutique to enable automatic orders."
				return
			auto_order[city]=not auto_order[city]
			notice.text="Order 20 at closing below 10 stock if affordable." if auto_order[city] else "Auto-order disabled."
		64:
			if staff:
				staff=false
				notice.text="Staff dismissed. Rehiring costs $300."
	refresh()
	save_game()

func reset_waiting_customer() -> void:
	waiting_stage=0
	waiting_pause=0.0
	waiting_customer.position=Vector3(-0.8,0,5.1)
	waiting_customer.hide()

func reset_customers() -> void:
	employee_checkout_elapsed=0.0
	customer_ready=false
	customer_stage=0
	customer_wait=0
	browsing_pause=0
	shop_customer.position=Vector3(0,0,5.1)
	shop_customer.show()
	reset_waiting_customer()
	checkout_parcel.hide()

func walk_shopper(n: Node3D,target: Vector3,dt: float) -> bool:
	var delta := target-n.position
	if delta.length()<=0.12:
		n.position=target
		animate_person(n,false)
		return true
	n.position=n.position.move_toward(target,dt*2.1)
	n.rotation.y=lerp_angle(n.rotation.y,atan2(-delta.x,-delta.z),minf(1,dt*12))
	animate_person(n,true,2.1)
	return false

func update_waiting_customer(dt: float) -> void:
	# A second shopper browses a separate rack, then waits behind the active sale.
	if not waiting_customer.visible:
		if customer_stage!=1 or checkout_stock()<2: return
		waiting_customer.show()
		waiting_stage=0
	var stops := [Vector3(-0.8,0,0.4),Vector3(-3.7,0,0.4),Vector3(-3.7,0,-0.65),Vector3(-3.7,0,0.4),Vector3(1.9,0,1.4)]
	if waiting_stage>=stops.size():
		waiting_customer.rotation.y=lerp_angle(waiting_customer.rotation.y,-PI*.5,minf(1,dt*8))
		animate_person(waiting_customer,false)
		return
	var target: Vector3=stops[waiting_stage]
	if not walk_shopper(waiting_customer,target,dt): return
	if waiting_stage==2:
		waiting_customer.rotation.y=0.0
		waiting_pause+=dt
		if waiting_pause<1.4: return
	waiting_stage+=1

func serve_queue(dt: float) -> void:
	# Preserve stage 1 as the single billable checkout and 2/3 as departure.
	# Stages 4–6 are an explicit rack visit before approaching the register.
	update_waiting_customer(dt)
	customer_wait=maxf(0.0,customer_wait-dt)
	if customer_wait>0: return
	shop_customer.show()
	var stops := [Vector3(0,0,0.4),Vector3(4.6,0,1.35),Vector3(0,0,0.4),Vector3(0,0,5.1),Vector3(0,0,-0.65),Vector3(0,0,-0.65),Vector3(0,0,0.4)]
	var target: Vector3=stops[customer_stage]
	if not walk_shopper(shop_customer,target,dt): return
	match customer_stage:
		0: customer_stage=4
		4:
			customer_stage=5
			browsing_pause=0.0
		5:
			shop_customer.rotation.y=0.0
			browsing_pause+=dt
			if browsing_pause>=1.4: customer_stage=6
		6: customer_stage=1
		1:
			customer_ready=true
			shop_customer.rotation.y=PI
		2: customer_stage=3
		3:
			# Promote the actual waiting shopper rather than charging two NPCs.
			if waiting_customer.visible and waiting_stage>=5:
				var departed := shop_customer
				shop_customer=waiting_customer
				waiting_customer=departed
				reset_waiting_customer()
				customer_stage=1
			else:
				customer_stage=0
				shop_customer.hide()
				customer_wait=0.65

func update_shop_employee(dt: float) -> void:
	shop_employee.visible=staffed_checkout()
	checkout_parcel.visible=customer_ready and checkout_stock()>0
	if not shop_employee.visible: return
	var target := Vector3(4,0,4.1)
	if not customer_ready:
		# Check supplies behind the register without walking through the counter.
		target.x=3.0 if fposmod(clock,8.0)<4.0 else 4.0
	if walk_shopper(shop_employee,target,dt):
		shop_employee.rotation.y=lerp_angle(shop_employee.rotation.y,0.0,minf(1,dt*8))
	# Only start the employee checkout timer once the employee reaches the register.
	if not customer_ready or shop_employee.position.distance_to(Vector3(4,0,4.1))<=0.15:
		update_employee_checkout(dt)

func checkout_shop_index() -> int:
	return 3+active_local if active_local>=0 else city

func staffed_checkout() -> bool:
	return bool(local_staff[active_local]) if active_local>=0 else staff

func checkout_stock() -> int:
	return int(local_stock[active_local]) if active_local>=0 else stock

func daily_shop_target(index: int, demand: float) -> int:
	if index>=3:
		return maxi(0,int(5*demand)) if local_staff[index-3] else 0
	if index!=city:
		return (4+int(training[index])*2 if employees[index] else 0)+(roundi(5*demand) if promotion and campaign_city==index else 0)
	var base := maxi(0,int((12-int(price/5.0)-int(rival/20.0)+int(reputation/10.0))*demand)) if staff else maxi(0,int(2*demand))
	return base+int(shop_levels[city])*2+(int(training[city])*2 if staff else 0)+(roundi(5*demand) if promotion and campaign_city==city else 0)

# All paid boutique transactions share this ledger, whether visible or simulated.
func record_shop_sale(index: int) -> bool:
	if index<0 or index>=5: return false
	if index>=3:
		var local := index-3
		if not local_owned[local] or int(local_stock[local])<=0: return false
		local_stock[local]-=1
		local_profit[local]+=price
	elif index==city:
		if not owned or stock<=0: return false
		stock-=1
	else:
		if not branches[index] or int(inventory[index])<=0: return false
		inventory[index]-=1
	cash+=price
	total_sales+=1
	shop_day_units[index]+=1
	shop_day_revenue+=price
	return true

func background_shop_sale(index: int) -> bool:
	if index<0 or index>=5: return false
	# Never simulate a sale in the store whose customers are being rendered.
	if interior and life.inside<0 and not touring and index==checkout_shop_index(): return false
	var has_staff: bool = bool(local_staff[index-3]) if index>=3 else (staff if index==city else bool(employees[index]))
	if not has_staff or int(shop_day_units[index])>=daily_shop_target(index,market_demand()): return false
	return record_shop_sale(index)

func tick_background_shops(dt: float) -> void:
	# No offline catch-up or burst sales after a suspended browser tab.
	if night_override or fposmod(clock+life.phase_offset,180.0)>=135.0:
		shop_background_elapsed=0.0
		return
	shop_background_elapsed+=clampf(dt,0.0,0.25)
	if shop_background_elapsed<SHOP_SALE_INTERVAL: return
	shop_background_elapsed=0.0
	var sold := 0
	for index in range(5):
		if background_shop_sale(index): sold+=1
	if sold>0:
		notice.text="Staff sales • %d items • +$%d" % [sold,sold*price]
		refresh()
		save_game()

func complete_checkout(by_employee: bool = false) -> bool:
	if not interior or touring or not customer_ready or customer_stage!=1 or checkout_stock()<=0:
		return false
	if active_local>=0:
		if not local_owned[active_local]: return false
	elif not owned: return false
	var index := checkout_shop_index()
	if by_employee and (not staffed_checkout() or int(shop_day_units[index])>=daily_shop_target(index,market_demand())):
		return false
	# Claim the customer before updating money or inventory.
	customer_ready=false
	customer_stage=2
	employee_checkout_elapsed=0.0
	if not by_employee: counter_sales+=1
	if not record_shop_sale(index): return false
	if active_local<0:
		life.state.regulars=mini(9,life.state.regulars+1)
	sound.play(sound.receipt)
	notice.text="+$%d • %s" % [price,"Employee sale" if by_employee else "Customer served"]
	refresh()
	save_game()
	return true

func update_employee_checkout(dt: float) -> void:
	if not customer_ready or not staffed_checkout():
		employee_checkout_elapsed=0.0
		return
	employee_checkout_elapsed+=dt
	if employee_checkout_elapsed>=2.0:
		if complete_checkout(true): return
		# A customer can leave without buying; never charge for unavailable stock.
		if employee_checkout_elapsed>=4.0:
			customer_ready=false
			customer_stage=2
			employee_checkout_elapsed=0.0

func boutique_door() -> Vector3:
	return sites[1] + Vector3(4,0,0)

func nearest() -> int:
	# Include the walking lane in front of the entrance.
	if player.position.distance_squared_to(boutique_door()) <= 9.0:
		return 1
	var best := -1
	var dist := 5.0
	var all_sites := sites + extra_sites
	for i in range(all_sites.size()):
		var d := player.position.distance_to(all_sites[i])
		if d < dist:
			dist = d
			best = i
	return best
func move_player_step(next: Vector3) -> void:
	if not interior and not driving:
		next=pier.move(player.position,next)
		player.position.y=next.y if next.y>0 else beach.elevation(next.x,next.z)
	else:
		next.x = clampf(next.x,-30,28)
	next.z = clampf(next.z,-198,186)
	if interior:
		next.x = clampf(next.x,-6,6)
		next.z = clampf(next.z,-5,5)
		if not room_blocked(Vector2(next.x,player.position.z)):
			player.position.x = next.x
		if not room_blocked(Vector2(player.position.x,next.z)):
			player.position.z = next.z
	else:
		if not travel_blocked(Vector2(next.x,player.position.z)):
			player.position.x = next.x
		if not travel_blocked(Vector2(player.position.x,next.z)):
			player.position.z = next.z

func _process(dt: float) -> void:
	if phone.visible: return
	clock += dt
	tick_background_shops(dt)
	shore.tick(dt)
	beach.tick(dt)
	if notice.text!=shown_notice:
		shown_notice=notice.text
		notice_seconds=5.5
	notice_seconds=maxf(0.0,notice_seconds-dt)
	notice.modulate.a=minf(1.0,notice_seconds*2.0)
	water.position.z=roundf(player.position.z/12.0)*12.0
	var night := night_override or fposmod(clock+life.phase_offset,180.0)>135.0
	sun_light.light_energy = lerpf(sun_light.light_energy,0.085 if night else (0.38 if market_event==2 else 0.82),minf(dt,1.0))
	sky.fog_density = 0.013 if market_event==2 else 0.0023
	# Avoid rebuilding the sky radiance map every frame in steady daylight.
	sky_elapsed += dt
	if sky_elapsed >= 0.12:
		var phase := fposmod(clock+life.phase_offset,180.0)
		materials[Color("fff1ba")].emission_energy_multiplier = 1.6 if night else 0.12
		var sunset := smoothstep(112.0,130.0,phase)*(1.0-smoothstep(135.0,146.0,phase))
		var dawn:=1.0-smoothstep(0.,18.,phase)
		atlantic.set_shader_parameter("storm",1.0 if market_event==2 else 0.0)
		atlantic.set_shader_parameter("dusk",sunset)
		atlantic.set_shader_parameter("sunrise",dawn)
		atlantic.set_shader_parameter("night",1.0 if night else 0.0)
		var sun_phase:=clampf(phase/135.,0.,1.)
		sun_light.rotation_degrees=Vector3(-22.-sin(sun_phase*PI)*45.,86.-sun_phase*172.,0.)
		sunset=maxf(sunset,dawn*.55)
		sun_light.light_color = Color("95b6ec") if night else Color("ffebd0").lerp(Color("ff9147"),sunset)
		sky.fog_light_color = Color("213450") if night else Color("bbd9e5").lerp(Color("f6a178"),sunset)
		var top := Color("14243d") if night else Color("3686c7")
		var horizon := Color("48566b") if night else Color("d3e6eb").lerp(Color("ffb276"),sunset)
		if coastal_sky.sky_top_color != top or coastal_sky.sky_horizon_color != horizon:
			var weight := 1.0-exp(-sky_elapsed)
			if absf(coastal_sky.sky_top_color.b-top.b) < 0.002: weight = 1.0
			coastal_sky.sky_top_color = coastal_sky.sky_top_color.lerp(top,weight)
			coastal_sky.sky_horizon_color = coastal_sky.sky_horizon_color.lerp(horizon,weight)
		sky_elapsed = 0.0
	sky.ambient_light_energy = lerpf(sky.ambient_light_energy,0.22 if night else 0.52,minf(dt,1.0))
	var v := direction + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var move := Vector3(v.x,0,v.y).rotated(Vector3.UP,yaw)
	if guiding:
		if v.length() > 0.1 or driving or interior:
			guiding = false
			walk_velocity = Vector3.ZERO
		else:
			move = guide_move(dt)
	var target_velocity := drive_input(v,minf(dt,0.1)) if driving else move.limit_length(1)*3.2
	if shore.riding: target_velocity=Vector3(0,0,clampf(v.y,-1,1)*6)
	if shore.stage!=shore.READY and move.length()>.12: shore.reset_cast()
	if shore.seated: target_velocity=Vector3.ZERO
	var previous_position := player.position
	# Integrate acceleration over elapsed time. Split slow frames for collisions.
	var remaining := minf(dt,0.2)
	var response := 12.0 if driving else (26.0 if move.is_zero_approx() else 16.0)
	while remaining > 0.0:
		var step := minf(remaining,0.04)
		var blend := 1.0-exp(-response*step)
		var displacement := target_velocity*step + (walk_velocity-target_velocity)*(blend/response)
		walk_velocity = walk_velocity.lerp(target_velocity,blend)
		move_player_step(player.position+displacement)
		remaining -= step
	var distance_walked := previous_position.distance_to(player.position)
	life.exert(distance_walked,dt)
	player.get_node("Contact").position.y = 0.035 if interior else 0.165
	if guiding: blocked_seconds = blocked_seconds+dt if distance_walked<0.001 else 0.0
	stride_phase += distance_walked*9.0
	sound.mix_world(self,dt,night)
	if not driving and not shore.riding and distance_walked>0.002:
		step_timer += distance_walked
		if step_timer>=0.65:
			step_timer = 0.0
			sound.step(self)
			beach.print_step()
	var travel := player.position-previous_position
	var speed := distance_walked/maxf(dt,0.001)
	if not driving and speed > 0.12:
		player.rotation.y = rotate_toward(player.rotation.y,atan2(-travel.x,-travel.z),dt*(10. if speed>2.4 else 8.))
	if shore.seated:
		var sitting := player.get_node("Resident/AnimationPlayer") as AnimationPlayer
		if sitting.current_animation!="Sitting_Idle": sitting.play("Sitting_Idle",.15)
		player.get_node("Resident").position.y=.08
	elif shore.riding or (driving and vehicle_id==Vehicle.BIKE):
		var rider := player.get_node("Resident/AnimationPlayer") as AnimationPlayer
		if rider.current_animation!="Driving": rider.play("Driving")
		player.get_node("Resident").position.y=0.36
	else:
		player.get_node("Resident").position.y=0.08
		animate_person(player,speed > 0.12 and not driving,speed)
	if driving:
		if distance_walked<0.001 and absf(road_speed)>0.8: road_speed=0.0
		condition = maxf(0.0,condition-distance_walked*0.007)
		Vehicle.roll(personal_car,travel.dot(-player.basis.z),steering,braking)
		personal_car.position = player.position
		personal_car.rotation.y = player.rotation.y
	personal_car.visible = car_owned and not interior
	speedometer.visible = driving
	if driving:
		speedometer.text = "%s   %d mph   /   %d%%" % ["R" if road_speed<0 else "D",roundi(absf(road_speed)*2.237),int(condition)]
	car_button.text = "Exit" if interior else ("Park & exit" if driving else ("Enter vehicle" if car_owned and personal_car.position.distance_to(player.position)<=4 else ("Locate vehicle" if car_owned else "Garage")))
	strain.visible=shore.stage==shore.REEL
	if strain.visible:
		strain.value=shore.tension*100.
		var bar:=strain.get_theme_stylebox("fill") as StyleBoxFlat
		bar.bg_color=Color("ff795a") if shore.tension>.57 else MINT
	car_button.visible=not strain.visible
	if shore.stage!=shore.READY: car_button.text="Stow rod"
	if driving and first_person:
		camera.position = player.position-player.basis.z*0.79+Vector3.UP*1.24
		camera.rotation = Vector3(-0.08,player.rotation.y,0)
		camera.fov = 82
		personal_car.hide()
		player.hide()
	elif first_person:
		player.hide()
		head_yaw = lerp_angle(head_yaw,yaw,minf(dt*14.0,1.0))
		var bob := sin(stride_phase)*0.017*minf(walk_velocity.length()/3.2,1.0)
		smooth_pitch = lerpf(smooth_pitch,head_pitch,minf(dt*14.0,1.0))
		camera.position = player.position+Vector3(0,1.62+bob,0)
		camera.rotation = Vector3(smooth_pitch,head_yaw,head_tilt+sin(stride_phase*0.5)*0.008*minf(walk_velocity.length()/3.2,1.0))
		head_tilt = lerpf(head_tilt,0.0,minf(dt*8.0,1.0))
		camera.fov = lerpf(camera.fov,clampf(75.0*zoom,48.0,95.0),minf(dt*10.0,1.0))
	else:
		player.visible = not driving or vehicle_id==Vehicle.BIKE
		camera.fov = lerpf(camera.fov,75.0,minf(dt*10.0,1.0))
		var desired := player.position + Vector3(0,camera_pitch if not driving else 3.15,6.7 if not driving else 5.7).rotated(Vector3.UP,yaw)*zoom
		if shore.on_pier() and not driving:
			var tilt:=smoothstep(4.8,12.,camera_pitch)
			desired=player.position+Vector3(0,lerpf(3.5,7.,tilt),lerpf(4.6,.22,tilt)).rotated(Vector3.UP,yaw)*zoom
		if shore.stage!=shore.READY:
			var offset:=Vector3(0,4.9,2.95) if shore.stage!=shore.LANDED else Vector3(0,2.42,1.65)
			desired=player.position+offset.rotated(Vector3.UP,yaw)*zoom
		if interior:
			desired = player.position+Vector3(0,4.7,4.2).rotated(Vector3.UP,yaw)
		else:
			for step in range(1,13):
				var sample := player.position.lerp(desired,float(step)/12.0)
				if blocked_at(Vector2(sample.x,sample.z)):
					desired = player.position.lerp(desired,maxf(0.18,float(step-1)/12.0))
					desired.y = maxf(desired.y,2.4)
					break
		camera.position = camera.position.lerp(desired,1.0-exp(-14.0*dt))
		var focus:=player.position+Vector3(0,.8,0)
		if shore.stage!=shore.READY:
			focus-=player.basis.z*(.82 if shore.stage==shore.LANDED else 2.8)
			focus.y-=.84 if shore.stage!=shore.LANDED else -.92
		camera.look_at(focus)
	pier.overhead.visible=not (player.position.x>26 and player.position.x<32 and camera.position.x<26 and absf(camera.position.z-24)<3.2)
	detail_timer -= dt
	if detail_timer<=0 and not interior:
		update_blocks()
		detail_timer=0.14
	map_elapsed += dt
	if map_elapsed >= 0.18:
		map_elapsed = 0.0
		map_view.queue_redraw()
	for i in range(walkers.size()):
		var walker := walkers[i]
		var pace := 0.8+i*0.03
		var forward := -walker.basis.z
		walker.position = Vector3(3.83 if i%2==0 else -3.83,0,fposmod(clock*pace*forward.z+i*23.25+4,372)-192)
		walker.visible = not interior and walker.position.distance_squared_to(player.position) < (625.0 if graphics_mode == 0 else 3025.0) and life.routine(i)
		if walker.visible:
			animate_person(walker,true,pace)
	var nearest_engine := 18.0
	for i in range(cars.size()):
		var car := cars[i]
		var junction := absf(car.position.z-roundf(car.position.z/12.0)*12.0)
		var pace := 2.15 if junction<2 else 4.1
		var target := car.position-car.basis.z*pace*minf(dt,0.15)
		target.z = fposmod(target.z+192,372)-192
		var blocked := not interior and target.distance_squared_to(player.position)<3.4
		if not interior and junction<2.5:
			for w in walkers:
				if w.visible and w.position.distance_squared_to(target)<2.4:
					blocked=true
					break
		if car_owned and absf(target.x-personal_car.position.x)<1.43 and absf(target.z-personal_car.position.z)<2.76: blocked=true
		for other in cars:
			if car!=other and target.x==other.position.x and (other.position.z-target.z)*(-car.basis.z.z)>0 and absf(other.position.z-target.z)<3.5: blocked=true
		if not blocked:
			var advance := (target-car.position).dot(-car.basis.z)
			if car.visible and absf(advance)<2.0: Vehicle.roll(car,advance)
			car.position = target
		elif car.visible: Vehicle.roll(car,0,0,true)
		car.visible = not interior and car.position.distance_squared_to(player.position)<view_limit*view_limit
		if car.visible and not blocked: nearest_engine=minf(nearest_engine,car.position.distance_to(player.position))
	traffic_audio.volume_db=lerpf(traffic_audio.volume_db,-60.0 if interior or driving else -25.0-nearest_engine*1.9,minf(1,dt*5))
	traffic_audio.pitch_scale=1.45-nearest_engine*0.021
	if interior:
		player.position.x = clampf(player.position.x,-6,6)
		player.position.z = clampf(player.position.z,-5,5)
		if life.inside>=0:
			action.text=life.prompt()
			action.disabled=action.text.is_empty()
			if action.disabled: action.text="Find counter"
			return
		if touring:
			shop_customer.hide()
			waiting_customer.hide()
			checkout_parcel.hide()
			shop_employee.hide()
			for item in display_items: item.show()
			action.text="Exit preview"
			action.disabled=false
			return
		serve_queue(dt)
		update_shop_employee(dt)
		premium_display.visible = active_local<0 and int(shop_levels[city])>=2
		upgrade_display.visible = active_local<0 and int(shop_levels[city])>0
		var theme_color: Color = [Color("648e88"),Color("b78c71"),Color("34465d")][int(shop_themes[city])]
		if active_local>=0: theme_color = Color("b78c71") if active_local==0 else Color("34465d")
		var wall_mat := theme_wall.material_override as StandardMaterial3D
		wall_mat.albedo_color = theme_color
		for j in range(display_items.size()):
			display_items[j].visible = j<(int(local_stock[active_local]) if active_local>=0 else stock)
		var at_exit := player.position.distance_to(Vector3(0,0,4.6)) < 1.4
		var at_counter := player.position.distance_to(Vector3(4,0,1.8)) < 1.8
		action.text = "Exit boutique" if at_exit else ("Go to checkout" if not at_counter else (("Help at checkout" if staffed_checkout() else "Serve customer") if customer_ready else "Customer browsing..."))
		action.disabled = not at_exit and (not at_counter or not customer_ready)
		return
	if driving:
		action.text = "Brake" if absf(road_speed)>0.1 else "Parked"
		action.disabled = absf(road_speed)<=0.1
		return
	if guiding:
		action.text="Stop walking"
		action.disabled=false
		return
	if shore.on_pier() and life.nearby() in [9,10]:
		action.text=life.prompt()
		action.disabled=false
		return
	if life.collectible()>=0 and not shore.riding:
		action.text="Collect postcard"
		action.disabled=false
		return
	var prompt: String=shore.prompt()
	if prompt=="": prompt=life.prompt()
	if prompt!="":
		action.text=prompt
		action.disabled=false
		return
	var venture_idx := nearby_venture()
	if venture_idx>=0:
		action.text = "Manage "+str(VENTURE_NAMES[venture_idx]) if ventures[venture_idx] else "Buy "+str(VENTURE_NAMES[venture_idx])
		action.disabled = driving
		return
	var local_idx := nearby_local_branch()
	if local_idx >= 0:
		action.text = "Manage branch" if local_owned[local_idx] else "Buy branch $%d" % (2000+local_idx*500)
		action.disabled = driving
		return
	var idx := nearest()
	action.text = (names + extra_names)[idx] if idx>=0 else "Walk near a shop"
	if idx == 1:
		action.text = "Enter boutique" if owned else "Inspect boutique"
	action.disabled = idx<0 or driving
	if idx < 0 and not driving and player.position.distance_to(boutique_door())<26:
		action.text = "Stop walking" if guiding else "Walk to boutique"
		action.disabled = false
func context_action() -> void:
	if touring:
		menu_action(5)
		return
	if not guiding and shore.on_pier() and life.nearby() in [9,10]:
		life.use()
		return
	if not driving and not guiding and not shore.riding and life.collectible()>=0:
		life.collect(life.collectible())
		return
	if not driving and not interior and not guiding and shore.prompt()!="":
		shore.use()
		return
	if not driving and not guiding and (not interior or life.inside>=0) and life.use(): return
	if not owned and not driving and not interior and not guiding and nearest()==1:
		show_phone("Boutique")
	else: interact()

func interact() -> void:
	if guiding:
		guiding=false
		walk_velocity=Vector3.ZERO
		return
	if driving:
		road_speed=0.0
		walk_velocity=Vector3.ZERO
		notice.text = "Release the stick to remain stopped."
		return
	if interior:
		if touring or player.position.distance_to(Vector3(0,0,4.6)) < 1.4:
			menu_action(5)
			return
		if player.position.distance_to(Vector3(4,0,1.8)) >= 1.8 or not customer_ready: return
		if not complete_checkout():
			notice.text="Out of stock. Restock from menu."
		return
	var venture_idx := nearby_venture()
	if venture_idx>=0:
		manage_venture(venture_idx)
		return
	var local_idx := nearby_local_branch()
	if local_idx >= 0:
		manage_local_branch(local_idx)
		return
	if nearest() < 0 and not driving:
		walk_route(1)
		return
	site_action(nearest())

func site_action(site:int) -> void:
	match site:
		0:
			shifts += 1
			cash += 120+life.shift_bonus()
			notice.text = "Retail shift complete. Day advanced."
			end_day(false)
		1:
			if not owned:
				if cash>=1500:
					cash-=1500
					owned=true
					notice.text="Boutique purchased! Order apparel in Phone > Inventory."
				else: notice.text="Need $1,500 to buy boutique."
			else:
				menu_action(5)
				return
		2:
			var cost := wholesale_cost()
			if owned and cash>=cost:
				cash-=cost
				stock+=10
				notice.text="Purchased 10 items for $%d." % cost
			else: notice.text="Need a boutique and $150."
		3:
			end_day()
		4:
			shifts += 1
			cash += 165
			notice.text = "Logistics shift: earned $165."
			end_day(false)
		5:
			if city != 0:
				notice.text = "Beach kiosk business is available in Virginia Beach."
			elif not kiosk_owned and cash >= 900:
				cash -= 900
				kiosk_owned = true
				notice.text = "Beach kiosk purchased!"
			elif kiosk_owned and cash >= 80:
				cash -= 80
				kiosk_stock += 10
				notice.text = "Kiosk restocked: 10 items."
			else: notice.text = "Kiosk purchase $900; restock $80."
		6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24:
			shifts += 1
			cash += 120+life.shift_bonus()
			notice.text = "Retail shift complete."
			end_day(false)
	refresh()
	save_game()
func end_day(show_message: bool = true) -> void:
	var demand := market_demand()
	day+=1
	life.next_day()
	var sales := mini(stock,maxi(0,daily_shop_target(city,demand)-int(shop_day_units[city]))) if owned else 0
	stock-=sales
	total_sales+=sales
	rival = clampi(rival + randi_range(-3,4) - int(reputation/10.0),5,90)
	savings += int(savings*0.0001)
	var expenses := 20 + (45 if staff else 0) + (15 if owned else 0)
	last_revenue = sales*price+shop_day_revenue
	last_expenses = expenses+int(ceil(debt*0.0005))
	last_sales = sales
	for units in shop_day_units: last_sales+=int(units)
	cash+=sales*price-last_expenses
	life.settle()
	for i in range(3):
		if i != city and branches[i]:
			var remote_sales := mini(int(inventory[i]),maxi(0,daily_shop_target(i,demand)-int(shop_day_units[i])))
			inventory[i] -= remote_sales
			cash += remote_sales*price-15-(45 if employees[i] else 0)
			total_sales += remote_sales
			last_sales += remote_sales
			last_revenue += remote_sales*price
			last_expenses += 15+(45 if employees[i] else 0)
	for i in range(2):
		if local_owned[i]:
			var local_sold := mini(int(local_stock[i]),maxi(0,daily_shop_target(i+3,demand)-int(shop_day_units[i+3])))
			local_stock[i] -= local_sold
			var net := local_sold*price-15-(45 if local_staff[i] else 0)
			cash += net
			local_profit[i] += net
			total_sales += local_sold
			last_sales += local_sold
			last_revenue += local_sold*price
			last_expenses += 15+(45 if local_staff[i] else 0)
	if kiosk_owned:
		var sold := mini(kiosk_stock, randi_range(2,5))
		kiosk_stock -= sold
		kiosk_sales += sold
		cash += sold*18-8
		last_revenue += sold*18
		last_expenses += 8
		last_sales += sold
	for i in range(3):
		if not ventures[i]: continue
		var sold := mini(maxi(0,int(venture_stock[i])-(venture_rentals if i==1 else 0)),maxi(0,int(int(VENTURE_LIMIT[i])*demand)-int(venture_manual[i]))) if venture_staff[i] else 0
		var revenue := sold*int(VENTURE_PRICE[i])
		var overhead := int(VENTURE_DAILY[i])+(45 if venture_staff[i] else 0)
		if i!=1: venture_stock[i] -= sold
		venture_profit[i] += revenue-overhead
		cash += revenue-overhead
		last_revenue += revenue
		last_expenses += overhead
		last_sales += sold
	venture_manual = [0,0,0]
	venture_rentals = 0
	for i in 3:
		var rent := roundi(PROPERTY_RATE[i]*demand)*int(rentals[i])
		var fees := int(PROPERTY_FEES[i])*int(rentals[i])
		cash+=rent-fees
		last_revenue+=rent
		last_expenses+=fees
		var remaining_stock := stock if city==i else int(inventory[i])
		var restock_cost := int(wholesale_cost(i)*1.65)
		if auto_order[i] and (owned if i==city else branches[i]) and remaining_stock<10 and not orders[i] and cash>=restock_cost:
			orders[i]=20
			cash-=restock_cost
			last_expenses+=restock_cost
		if i==city: stock+=int(orders[i])
		else: inventory[i]+=int(orders[i])
		orders[i]=0
	market_event = randi_range(1,3) if randf()<0.4 else 0
	promotion=false
	counter_sales=0
	shop_day_units=[0,0,0,0,0]
	shop_day_revenue=0
	shop_background_elapsed=0.0
	daily_paid=false
	if show_message: notice.text="Sales $%d   Costs $%d   /   %s" % [last_revenue,last_expenses,NEWS[market_event]]
	refresh()
	save_game()
func refresh() -> void:
	for i in bike_rack.size():
		bike_rack[i].visible = not ventures[1] or i<int(venture_stock[1])-venture_rentals
	for i in range(venture_signs.size()):
		venture_signs[i].text = str(VENTURE_NAMES[i]) + (" | OWNED" if ventures[i] else " | $%d" % VENTURE_COST[i])
		venture_signs[i].modulate = Color("58d68d") if ventures[i] else Color("f0a05a")
	for i in range(local_signs.size()):
		local_signs[i].text = "YOUR BRANCH" if local_owned[i] else "FOR SALE $%d" % (2000+i*500)
		local_signs[i].modulate = Color("58d68d") if local_owned[i] else Color("f0a05a")
	location_label.text = "V11.2.0   /   "+str(city_names[city]).to_upper()
	hud.text = "$%d" % cash
	summary.text = "DAY  %d" % day
	status_line.text = "Bank $%d    Debt $%d    Stock %d" % [savings,debt,stock]
	if last_cash != -1 and cash!=last_cash:
		if cash_tween: cash_tween.kill()
		balance_delta.text = ("+ $" if cash>last_cash else "− $")+str(absi(cash-last_cash))
		balance_delta.modulate = MINT if cash>last_cash else Color("ff876f")
		balance_delta.position.y = 166
		cash_tween = create_tween().set_parallel()
		cash_tween.tween_property(balance_delta,"position:y",139.0,1.2)
		cash_tween.tween_property(balance_delta,"modulate:a",0.0,0.6).set_delay(0.75)
	last_cash = cash
	if notice.text.is_empty(): notice.text="Welcome back. Explore the city and grow your empire."
	update_mission()
func save_game() -> void:
	var f := FileAccess.open("user://empire.json",FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"journal":life.history,"living":life.state,"cash":cash,"day":day,"stock":stock,"owned":owned,"staff":staff,"price":price,"debt":debt,"savings":savings,"city":city,"branches":branches,"inventory":inventory,"employees":employees,"total_sales":total_sales,"rival":rival,"reputation":reputation,"kiosk_owned":kiosk_owned,"kiosk_stock":kiosk_stock,"kiosk_sales":kiosk_sales,"shifts":shifts,"claimed":claimed,"shop_levels":shop_levels,"shop_themes":shop_themes,"car_owned":car_owned,"vehicle_id":vehicle_id,"condition":condition,"parking":[personal_car.position.x,personal_car.position.z,personal_car.rotation.y],"last_revenue":last_revenue,"last_expenses":last_expenses,"last_sales":last_sales,"local_owned":local_owned,"local_stock":local_stock,"local_staff":local_staff,"local_profit":local_profit,"ventures":ventures,"venture_stock":venture_stock,"venture_staff":venture_staff,"venture_profit":venture_profit,"venture_manual":venture_manual,"venture_rentals":venture_rentals,"graphics_mode":graphics_mode,"economy_reserve":economy_reserve,"auto_order":auto_order,"rentals":rentals,"seen_goal":seen_goal,"training":training,"orders":orders,"market_event":market_event,"promotion":promotion,"campaign_city":campaign_city,"counter_sales":counter_sales,"shop_day_units":shop_day_units,"shop_day_revenue":shop_day_revenue,"daily_paid":daily_paid}))
func load_game() -> void:
	if not FileAccess.file_exists("user://empire.json"): return
	var data = JSON.parse_string(FileAccess.get_file_as_string("user://empire.json"))
	if data is Dictionary:
		life.history.clear()
		life.restore(data.get("living",{}))
		if data.get("journal") is Array:
			life.history=data.journal.slice(0,6).filter(func(entry): return entry is String)
		cash=int(data.get("cash",1000))
		day=int(data.get("day",1))
		stock=int(data.get("stock",0))
		owned=bool(data.get("owned",false))
		staff=bool(data.get("staff",false))
		price=int(data.get("price",35))
		debt=int(data.get("debt",0))
		savings=int(data.get("savings",0))
		city=clampi(int(data.get("city",0)),0,2)
		branches=data.get("branches",[false,false,false])
		inventory=data.get("inventory",[0,0,0])
		employees=data.get("employees",[false,false,false])
		total_sales=int(data.get("total_sales",0))
		rival=int(data.get("rival",20))
		reputation=int(data.get("reputation",0))
		kiosk_owned=bool(data.get("kiosk_owned",false))
		kiosk_stock=int(data.get("kiosk_stock",0))
		kiosk_sales=int(data.get("kiosk_sales",0))
		shifts=int(data.get("shifts",0))
		claimed=int(data.get("claimed",0))
		shop_levels = safe_shop_values(data.get("shop_levels",[]))
		shop_themes = safe_shop_values(data.get("shop_themes",[]))
		car_owned = bool(data.get("car_owned",false))
		vehicle_id = clampi(int(data.get("vehicle_id",0)),0,Vehicle.COST.size()-1)
		condition = clampf(float(data.get("condition",100)),0,100)
		build_personal_car()
		var park = data.get("parking",[])
		if park is Array and park.size()==3 and park[0] is float and park[1] is float and park[2] is float:
			personal_car.position = Vector3(clampf(park[0],-16,2),0,clampf(park[1],-198,186))
			personal_car.rotation.y = park[2]
			destinations[10] = personal_car.position
		engine.stop()
		last_revenue = int(data.get("last_revenue",0))
		last_expenses = int(data.get("last_expenses",0))
		last_sales = int(data.get("last_sales",0))
		local_owned = data.get("local_owned",[false,false])
		local_stock = data.get("local_stock",[0,0])
		local_staff = data.get("local_staff",[false,false])
		local_profit = data.get("local_profit",[0,0])
		ventures = venture_values(data.get("ventures",[]),false)
		venture_stock = venture_values(data.get("venture_stock",[]),0)
		venture_staff = venture_values(data.get("venture_staff",[]),false)
		venture_profit = venture_values(data.get("venture_profit",[]),0)
		venture_manual = venture_values(data.get("venture_manual",[]),0)
		venture_rentals = maxi(0,int(data.get("venture_rentals",0)))
		graphics_mode = clampi(int(data.get("graphics_mode",graphics_mode)),0,2)
		auto_order=venture_values(data.get("auto_order",[]),false)
		rentals=venture_values(data.get("rentals",[]),0)
		seen_goal=bool(data.get("seen_goal",false))
		training=venture_values(data.get("training",[]),0)
		orders=venture_values(data.get("orders",[]),0)
		market_event=clampi(int(data.get("market_event",0)),0,3)
		counter_sales=maxi(0,int(data.get("counter_sales",0)))
		shop_day_units=[0,0,0,0,0]
		var saved_units: Variant = data.get("shop_day_units",[])
		if saved_units is Array and saved_units.size()==5:
			for i in range(5):
				shop_day_units[i]=maxi(0,int(saved_units[i]))
		shop_day_revenue=maxi(0,int(data.get("shop_day_revenue",0)))
		shop_background_elapsed=0.0
		daily_paid=bool(data.get("daily_paid",false))
		promotion=bool(data.get("promotion",false))
		campaign_city=clampi(int(data.get("campaign_city",0)),0,2)
		economy_reserve = maxi(0,int(data.get("economy_reserve",0)))
		driving = false
		player.show()
		decorate_city()
func open_menu() -> void:
	show_phone()

func menu_action(id: int) -> void:
	match id:
		0:
			if debt<=4500:
				debt+=500
				cash+=500
		1:
			var amount := mini(500,mini(debt,maxi(cash,0)))
			cash-=amount
			debt-=amount
		2:
			if cash>=100:
				cash-=100
				savings+=100
		3:
			if savings>=100:
				savings-=100
				cash+=100
		4:
			if cash>=50:
				cash-=50
				reputation=mini(50,reputation+5)
		5:
			if life.inside>=0:
				life.leave()
				return
			if interior and active_local>=0:
				leave_local_store()
				return
			if not driving and (interior or ((owned or touring) and nearest()==1)):
				interior=not interior
				if not interior: touring=false
				if interior:
					reset_customers()
					notice.text = "Walk to checkout to serve shoppers." if stock>0 else "Empty racks. Use Phone > Inventory to buy apparel."
				else:
					notice.text = "Back on Atlantic Avenue."
				yaw = 0.0
				head_yaw = yaw
				world.visible=not interior
				room.visible=interior
				for n in walkers+cars: n.visible=not interior
				player.position=Vector3(0,0,3) if interior else boutique_door()
				walk_velocity = Vector3.ZERO
			else: notice.text="Walk to your owned boutique first."
		6,7,8:
			travel(id-6)
		9:
			var coord: Vector2=city_coords[city]
			OS.shell_open("https://www.openstreetmap.org/#map=15/%s/%s" % [coord.x,coord.y])
		10:
			var cost := wholesale_cost()
			if owned and cash>=cost:
				cash-=cost
				stock+=10
		11:
			if owned and not staff and cash>=300:
				cash-=300
				staff=true
		12:
			price = mini(100,price+5)
		13:
			price = maxi(15,price-5)
		14:
			show_portfolio()
		15:
			claim_mission()
		16:
			night_override = not night_override
		17:
			export_save()
		18:
			import_save_dialog()
			return
		19:
			upgrade_boutique()
		20:
			if owned:
				shop_themes[city] = (int(shop_themes[city])+1)%3
				notice.text = "Boutique theme changed."
			else: notice.text = "Purchase a boutique first."
		21:
			market_report()
			return
		22:
			show_geo_preview()
			return
		23:
			show_geo_3d()
			return
		24:
			graphics_mode = (graphics_mode+1)%3
			apply_graphics()
		25:
			if cash>=100:
				cash-=100
				economy_reserve+=100
				notice.text = "Emergency reserve: $%d" % economy_reserve
			else: notice.text = "Need $100 to add to reserve."
		26:
			export_save()
			return
	refresh()
	save_game()
func travel(target: int) -> void:
	if target==city: return
	if interior or driving or cash<250:
		notice.text="Exit the store and have $250 to travel."
		return
	cash-=250
	branches[city]=owned
	inventory[city]=stock
	employees[city]=staff
	city=target
	owned=branches[city]
	stock=inventory[city]
	staff=employees[city]
	player.position=Vector3(-4,0,0)
	decorate_city()
	notice.text="Arrived in "+city_names[city]
func decorate_city() -> void:
	if not is_instance_valid(world): return
	var old := world.get_node_or_null("Landmark")
	if old: old.free()
	var landmark := Node3D.new()
	landmark.name="Landmark"
	world.add_child(landmark)
	if city==1:
		for i in range(4):
			cube(Vector3(-13,0.5+i*0.8,10),Vector3(4-i*0.8,0.6,4-i*0.8),Color("b66b46"),landmark)
	elif city==2:
		for i in range(3):
			cube(Vector3(-13+i*2,2+i,10),Vector3(1.6,4+i*2,1.6),Color("92b9c8"),landmark)
	else:
		cube(Vector3(13,2,12),Vector3(1,4,1),Color("f5eee0"),landmark)
		cube(Vector3(13,4.2,12),Vector3(1.5,0.5,1.5),Color("b34c48"),landmark)

var marker_tap := false
func route_marker(point: Vector2) -> void:
	if interior or city!=0: return
	var radius:=10.0
	var index:=-1
	for i in life.doors.size():
		var pos:=map_point(life.doors[i])
		var distance:=pos.distance_to(point)
		if distance<radius and pos.distance_to(Vector2(75,75))<62:
			radius=distance
			index=i
	if index>=0: phone_action(111+index)

func _input(event: InputEvent) -> void:
	if not sound.activated and (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey) and event.is_pressed():
		sound.activate()
	if life.photo and event.is_pressed() and (event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventKey):
		life.photo=false
		hud.get_parent().get_parent().show()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("ui_cancel"):
		if phone.visible: close_phone()
		else: open_menu()
		return
	if not is_instance_valid(joystick) or phone.visible: return
	if event is InputEventScreenTouch:
		if not event.pressed:
			camera_touches.erase(event.index)
			if map_touches.has(event.index):
				if marker_tap and event.position.distance_to(map_touches[event.index])<7:
					route_marker(event.position-map_view.global_position)
				marker_tap=false
				map_touches.erase(event.index)
				map_pinch_start = 0.0
			if event.index == stick_id:
				stick_id = -1
				direction = Vector2.ZERO
				knob.position = Vector2(48,48)
			return
		if map_view.get_global_rect().has_point(event.position) or (map_touches.size()==1 and event.position.x>690 and event.position.y<220):
			marker_tap=map_touches.is_empty()
			map_touches[event.index] = event.position
			if map_touches.size()==2:
				var points := map_touches.values()
				map_pinch_start = maxf(8.0,points[0].distance_to(points[1]))
				map_pinch_zoom = map_zoom
			get_viewport().set_input_as_handled()
			return
		if (event.position.x>649 and event.position.y<190) or event.position.x>710: return
		if stick_id == -1 and joystick.get_global_rect().has_point(event.position):
			stick_id = event.index
			move_stick(event.position)
		elif map_view.get_global_rect().has_point(event.position):
			map_touches[event.index] = event.position
		elif Rect2(0,105,740,435).has_point(event.position):
			camera_touches[event.index] = event.position
	elif event is InputEventScreenDrag:
		if event.index == stick_id:
			move_stick(event.position)
		elif map_touches.has(event.index):
			marker_tap=false
			map_touches[event.index] = event.position
			if map_touches.size()==2 and map_pinch_start>0.0:
				var points := map_touches.values()
				map_zoom = clampf(map_pinch_zoom*points[0].distance_to(points[1])/map_pinch_start,0.55,4.0)
			elif map_touches.size()==1:
				map_zoom = clampf(map_zoom*exp(-event.relative.y*0.012),0.55,4.0)
			map_view.queue_redraw()
			get_viewport().set_input_as_handled()
		elif camera_touches.has(event.index):
			if camera_touches.size()==2:
				zoom = clampf(zoom/gesture_ratio(camera_touches,event),0.45,2.0)
			else:
				yaw -= event.relative.x*0.008
				if first_person:
					head_pitch = clampf(head_pitch-event.relative.y*0.008,-1.553,1.1)
					head_tilt = clampf(-event.relative.x*0.001,-0.025,0.025)
				else:
					camera_pitch = clampf(camera_pitch+event.relative.y*0.035,2.0,12.0)
				camera_touches[event.index] = event.position

func gesture_ratio(touches: Dictionary,event: InputEventScreenDrag) -> float:
	var ratio := 1.0
	if touches.size()==2:
		for key in touches:
			if key==event.index: continue
			var other: Vector2 = touches[key]
			var previous: Vector2 = touches[event.index]
			ratio = maxf(5.0,event.position.distance_to(other))/maxf(5.0,previous.distance_to(other))
	touches[event.index] = event.position
	return ratio

func move_stick(p: Vector2) -> void:
	var offset := (p - joystick.global_position - Vector2(80,80)).limit_length(48)
	direction = offset.normalized()*clampf((offset.length()-4.0)/44.0,0.0,1.0)
	knob.position = Vector2(48,48) + offset

func camera_command(i: int) -> void:
	if i==0: map_zoom = maxf(0.55,map_zoom/1.3)
	elif i==1: map_zoom = minf(4.0,map_zoom*1.3)
	else:
		first_person = not first_person
		head_yaw = yaw
		head_pitch = 0.0
		zoom = 1.0
		notice.text = "First-person view" if first_person else "Third-person view"
	map_view.queue_redraw()
func map_point(p: Vector3) -> Vector2:
	return Vector2(75,75)+Vector2(p.x-player.position.x,p.z-player.position.z)*map_zoom*1.25

func map_line(a: Vector2,b: Vector2,color: Color,width: float) -> void:
	var center := Vector2(75,75)
	var d := b-a
	var offset := a-center
	var aa := d.length_squared()
	if aa<0.001: return
	var bb := 2.0*offset.dot(d)
	var cc := offset.length_squared()-65.0*65.0
	var disc := bb*bb-4.0*aa*cc
	if disc<0: return
	var lo := maxf(0.0,(-bb-sqrt(disc))/(2.0*aa))
	var hi := minf(1.0,(-bb+sqrt(disc))/(2.0*aa))
	if lo<hi: map_view.draw_line(a+d*lo,a+d*hi,color,width,true)

func draw_map() -> void:
	var center := Vector2(75,75)
	map_view.draw_circle(center,73,Color("142630"))
	map_view.draw_circle(center,68,Color("30454d"))
	for x in [0,-14,22]:
		map_line(map_point(Vector3(x,0,-198)),map_point(Vector3(x,0,186)),Color("70b4c9") if x==22 else Color("c2c9c9"),3.0)
	for i in range(32):
		var z := float(15-i)*12.0
		map_line(map_point(Vector3(-30,0,z)),map_point(Vector3(22,0,z)),Color("81969b"),1.5)
		var label_pos := map_point(Vector3(-20,0,z))
		if label_pos.distance_to(center)<51 and (map_zoom>1.4 or i%3==0):
			map_view.draw_string(ThemeDB.fallback_font,label_pos,str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,10,Color.WHITE)
	for p in sites+extra_sites:
		var pos := map_point(p)
		if pos.distance_to(center)<62: map_view.draw_circle(pos,2.8,Color("e5b95e"))
	if city==0:
		for i in range(2):
			var pos := map_point(local_sites[i])
			if pos.distance_to(center)<61: map_view.draw_circle(pos,4,Color("58d68d") if local_owned[i] else Color("f0a05a"))
	if city==0:
		for i in range(3):
			var marker := map_point(venture_sites[i])
			if marker.distance_to(center)<61:
				map_view.draw_circle(marker,4,Color("58d68d") if ventures[i] else Color("c79cf0"))
	if city==0 and not interior:
		for door in life.doors:
			var pos:=map_point(door)
			if pos.distance_to(center)<62: map_view.draw_rect(Rect2(pos-Vector2(3,3),Vector2(6,6)),MINT)
	map_line(map_point(Vector3(22,0,24)),map_point(Vector3(pier.END,0,24)),Color("b9a188"),3)
	var target := map_point(destinations[destination])
	if guiding:
		var last := center
		for k in range(route_step,route_points.size()):
			var point := map_point(Vector3(route_points[k].x,0,route_points[k].y))
			map_line(last,point,MINT,2.5)
			last=point
			if point.distance_to(center)>70: break
	var route := center+(target-center).limit_length(60)
	if not guiding: map_view.draw_line(center,route,MINT,2.0,true)
	map_view.draw_circle(route,5,MINT)
	map_view.draw_arc(center,70,0,TAU,64,MINT,1.4,true)
	map_view.draw_string(ThemeDB.fallback_font,Vector2(70,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	summary.text="D%d   %02d:00"%[day,life.hour()]
	gps.text = (life.PLACES[life.inside] if life.inside>=0 else "Inside shop") if interior else "%s  %d m" % [nav_names[destination],roundi(player.position.distance_to(destinations[destination]))]
	var forward := Vector2(-sin(player.rotation.y),-cos(player.rotation.y))
	var side := forward.orthogonal()
	map_view.draw_colored_polygon(PackedVector2Array([center+forward*8,center-forward*5+side*5,center-forward*5-side*5]),Color.WHITE)
	map_view.draw_arc(center,72,0,TAU,64,Color("a6c6cc"),2,true)
	map_view.draw_string(ThemeDB.fallback_font,Vector2(70,16),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color.WHITE)
	map_view.draw_string(ThemeDB.fallback_font,Vector2(54,139),"%.1fx" % map_zoom,HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color.WHITE)

func mission_done() -> bool:
	match claimed:
		0: return shifts >= 3
		1: return owned or branches.has(true) or local_owned.has(true)
		2: return total_sales >= 20
		3: return kiosk_owned
		4: return kiosk_sales >= 25
	return false
func update_mission() -> void:
	if net_worth()>=1000000:
		goal_label.text = "   MILLIONAIRE    $1M net worth reached"
		if not seen_goal:
			seen_goal=true
			notice.text="Millionaire milestone! Continue to grow your portfolio."
		return
	if claimed >= 5:
		goal_label.text = "   GOAL    "+("Buy a rental property" if rentals==[0,0,0] else "Build $1M net worth")
		return
	var goals := ["Complete 3 work shifts","Own a boutique","Sell 20 boutique items","Buy a beach kiosk","Sell 25 kiosk items"]
	goal_label.text = "   GOAL    " + ("Reward ready - claim in menu" if mission_done() else goals[claimed])
func claim_mission() -> void:
	if mission_done():
		var reward := int([100,200,300,200,400][claimed])
		cash += reward
		claimed += 1
		notice.text = "Mission complete! +$%d" % reward
	else: notice.text = "No mission reward available yet."

func show_portfolio() -> void:
	var branch_count := branches.count(true) + (1 if owned and not branches[city] else 0) - (1 if not owned and branches[city] else 0)
	branch_count += local_owned.count(true)
	var assets := net_worth()
	portfolio_dialog.dialog_text = "Cash: $%d\nSavings: $%d\nDebt: $%d\nEstimated net worth: $%d\nBoutiques: %d\nBoutique sales: %d\nKiosk: %s\nKiosk stock: %d\nKiosk sales: %d\nWork shifts: %d" % [cash,savings,debt,assets,branch_count,total_sales,"Owned" if kiosk_owned else "Not owned",kiosk_stock,kiosk_sales,shifts]
	portfolio_dialog.dialog_text += "\nOther businesses: %d" % ventures.count(true)
	portfolio_dialog.popup_centered(Vector2i(360,390))

func build_oceanfront() -> void:
	cube(Vector3(0,-0.3,-6),Vector3(68,0.5,400),Color("aaa79c"))

	build_water()
	cube(Vector3(22,0.02,-6),Vector3(5,0.15,400),Color("b9b7ae"))
	for x in [0,-14]:
		cube(Vector3(x,0,-6),Vector3(5,0.12,400),Color("424b52"))
		for i in range(100):
			cube(Vector3(x,0.08,-204+i*4),Vector3(0.12,0.02,1.8),Color("e9d68a"))
	for i in range(32):
		var z := float(15-i)*12.0
		cube(Vector3(-5,0.01,z),Vector3(42,0.12,3),Color("4b555d"))
		sign_at(Vector3(3,2.5,z),str(i+1)+" Street")
		if i%5==0:
			sign_at(Vector3(-2,2.8,z-3),"Atlantic Avenue")
			sign_at(Vector3(-16,2.8,z-3),"Pacific Avenue")
		for x in [-25,-7,8,15]:
			var p := Vector3(x,0,z-6)
			var skip := false
			for site in sites+extra_sites+local_sites+venture_sites:
				if p.distance_to(site)<8.0: skip = true
			if skip: continue
			obstacles.append(Rect2(p.x-2.8,p.z-3.8,5.6,7.6))
			if x != -25 or i%3 == 0:
				downtown_building(p,(i+int(x))%2 == 0)
				continue
			var h := float(3+(i*7+int(x+25))%9)
			if x==15: h += 5
			cube(p+Vector3(0,h/2,0),Vector3(5,h,7),colors[i%4].lerp(Color("ddd5c8"),0.65))
			cube(p+Vector3(0,h,0),Vector3(5.4,0.3,7.4),Color("59636b"))
			add_architecture(p,h,i)
			add_window_batch(p,int(h/2)-1)
		if i%2==0 and absf(z+180.0)>8.0:
			var post:=Vector3(20.75,0,z)
			var finish:=Color("485761")
			pier.box(post+Vector3.UP*1.88,Vector3(.09,3.65,.09),finish)
			pier.box(post+Vector3.UP*.37,Vector3(.22,.61,.22),finish)
			pier.box(post+Vector3(.33,3.68,0),Vector3(.82,.085,.11),finish)
			pier.box(post+Vector3(.65,3.6,0),Vector3(.38,.12,.33),finish)
			lamps.append(cube(post+Vector3(.65,3.47,0),Vector3(.26,.17,.24),Color("fff1ba")))
	var all_sites := sites+extra_sites
	var all_names := names+extra_names
	for i in range(all_sites.size()):
		var p: Vector3 = all_sites[i]
		obstacles.append(Rect2(p.x-2.8,p.z-2.8,5.6,5.6))
		if i in [12,14,16,17,21,22,23,24]:
			var h := 12.0 if i!=24 else 20.0
			cube(p+Vector3(0,h/2,0),Vector3(5,h,5),Color("c5b9a7"))
			for f in range(1,int(h/2)):
				cube(p+Vector3(-2.55,f*2,0),Vector3(0.12,0.9,4.4),Color("557e91"))
				cube(p+Vector3(-2.8,f*2-0.5,0),Vector3(0.65,0.15,4.8),Color("e0d8c9"))
			sign_at(p+Vector3(-3,2.8,0),all_names[i])
			continue
		build_retail_facade(p,i,all_names[i])

func street_details() -> void:
	for i in range(32):
		var z := float(15-i)*12.0
		for x in [0,-14]:
			for side in [-1,1]:
				cube(Vector3(x+side*3.65,0.045,z-6),Vector3(1.9,0.19,8.6),Color("b9b7ae"))
				cube(Vector3(x+side*2.35,0.075,z-6),Vector3(0.075,0.02,7.4),Color("ddd9ce"))
			if i%4==0:
				cube(Vector3(x+2.7,0.09,z-3.4),Vector3(0.28,0.035,0.65),Color("394b55"))
			for j in range(5):
				cube(Vector3(x-2+j,0.085,z+1.9),Vector3(0.48,0.02,1.0),Color("ddd9ce"))
			cube(Vector3(x-3.1,0.1,z-6),Vector3(0.24,0.18,8.0),Color("bdb6a7"))
			cube(Vector3(x+3.1,0.1,z-6),Vector3(0.24,0.18,8.0),Color("bdb6a7"))
		if i%2==0:
			var tree_pos := Vector3(3.02 if i%4==0 else -2.96,0.12,z-3.6)
			var pot := PLANTER.instantiate() as Node3D
			world.add_child(pot)
			pot.position = tree_pos
			pot.scale = Vector3.ONE*0.44
			build_coastal_palm(tree_pos)
			var p := Vector3(25,0,z-5 if z!=36 else 34)
			build_coastal_palm(p)
			# Keep the bike lane clear. All slats run parallel to the water.
			var seat:=Vector3(21,0,z-4)
			for j in 4:
				pier.box(seat+Vector3(-.21+j*.14,.5,0),Vector3(.122,.071,1.85),Color("b28761"))
				pier.box(seat+Vector3(-.28-.025*j,.62+j*.105,0),Vector3(.072,.091,1.85),Color("a87b57"),.2)
			for side in [-.71,.71]:
				pier.box(seat+Vector3(0,.29,side),Vector3(.44,.4,.08),Color("40515a"))
				pier.box(seat+Vector3(-.37,.74,side),Vector3(.065,.56,.063),Color("40515a"),.2)
		if i%8==0:
			var guest := Node3D.new()
			world.add_child(guest)
			guest.position = Vector3(21,0.04,z-4)
			guest.rotation.y = -PI/2
			person(guest,true)
			guest.get_node("Resident/AnimationPlayer").play("Sitting_Idle")
			guest.get_node("Resident/AnimationPlayer").advance(0.3)
			guest.get_node("Resident/AnimationPlayer").pause()
	for i in range(100):
		var z := -204.0+i*4.0
		cube(Vector3(22,0.11,z),Vector3(4.8,0.025,0.025),Color("aaa79c"))

func coastal_details() -> void:
	for i in range(32):
		var z := float(15-i)*12.0
		cube(Vector3(18,0.075,z-6),Vector3(1.7,0.04,11.7),Color("777d80"))
		if i%3==0:
			cube(Vector3(18,0.11,z-6),Vector3(0.07,0.02,2),Color("e9e4d6"))
	build_neptune()

func neptune_limb(a: Vector3,b: Vector3,width: float,tint: Color) -> void:
	var part := rounded((a+b)*0.5,Vector3(width,a.distance_to(b)+width*0.45,width),tint,world)
	part.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func build_neptune() -> void:
	var p := Vector3(24,0,-180)
	var bronze := Color("478c81")
	sign_at(p+Vector3(-2,1.5,0),"KING NEPTUNE")
	for j in 12:
		var angle := TAU*j/12.0
		var rim := cube(p+Vector3(cos(angle)*3.25,0.24,sin(angle)*3.25),Vector3(0.28,0.38,1.74),Color("ded3bb"))
		rim.rotation.y = -angle
	var dark := Color("52665d")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3100
	cube(p+Vector3(0,0.08,0),Vector3(7,0.16,7),Color("b5afa1"))
	for i in range(34):
		var angle := float(i)*2.39996
		var y := rng.randf_range(0.4,3.0)
		var radius := rng.randf_range(0.65,1.45)*(1.0-y*0.12)
		var rock := rounded(p+Vector3(cos(angle)*radius,y,sin(angle)*radius),Vector3(rng.randf_range(0.65,1.5),rng.randf_range(0.65,1.5),rng.randf_range(0.7,1.4)),Color("b29a7b").lerp(Color("655a4d"),rng.randf()*0.65),world)
		rock.rotation = Vector3(rng.randf(),angle,rng.randf())
	rounded(p+Vector3(0,3.15,0),Vector3(2.4,0.8,1.6),bronze,world)
	rounded(p+Vector3(0,4.05,0),Vector3(1.45,2.0,1.05),bronze,world)
	rounded(p+Vector3(0,4.8,0),Vector3(2.0,1.05,1.15),bronze,world)
	for side in [-1,1]:
		rounded(p+Vector3(-0.43,4.65,side*0.46),Vector3(0.5,0.64,0.9),bronze,world)
		for i in range(3):
			rounded(p+Vector3(-0.48,4.2-i*0.26,side*0.24),Vector3(0.26,0.29,0.42),bronze,world)
	rounded(p+Vector3(0,5.25,0),Vector3(0.66,0.65,0.66),bronze,world)
	rounded(p+Vector3(0,5.85,0),Vector3(0.95,1.05,0.9),bronze,world)
	rounded(p+Vector3(-0.48,5.86,0),Vector3(0.32,0.35,0.23),bronze,world)
	for side in [-1,1]:
		rounded(p+Vector3(-0.42,6.04,side*0.22),Vector3(0.23,0.15,0.36),dark,world)
		for i in range(7):
			var curl := rounded(p+Vector3(-0.43+0.045*i,5.65-i*0.075,side*(0.12+i*0.028)),Vector3(0.25,0.48,0.19),dark,world)
			curl.rotation.x = side*0.25
	for i in range(18):
		var a := float(i)*TAU/18.0
		rounded(p+Vector3(cos(a)*0.44,6.15+0.13*sin(a*3.0),sin(a)*0.44),Vector3(0.32,0.43,0.32),dark,world)
	neptune_limb(p+Vector3(0,4.85,-0.85),p+Vector3(-0.15,4.1,-1.5),0.65,bronze)
	neptune_limb(p+Vector3(-0.15,4.1,-1.5),p+Vector3(-0.8,4.7,-1.9),0.48,bronze)
	neptune_limb(p+Vector3(0,4.8,0.85),p+Vector3(-0.05,3.95,1.25),0.7,bronze)
	neptune_limb(p+Vector3(-0.05,3.95,1.25),p+Vector3(-0.95,3.35,0.75),0.5,bronze)
	rounded(p+Vector3(-0.95,3.35,0.75),Vector3(0.48,0.32,0.55),bronze,world)
	for i in range(4):
		neptune_limb(p+Vector3(-1.0,3.35,0.53+i*0.14),p+Vector3(-1.3,3.18,0.53+i*0.14),0.13,bronze)
	neptune_limb(p+Vector3(-0.8,2.9,-1.7),p+Vector3(-0.8,7.0,-2.2),0.12,dark)
	neptune_limb(p+Vector3(-0.8,6.65,-2.55),p+Vector3(-0.8,6.65,-1.85),0.12,dark)
	for j in [-1,0,1]:
		neptune_limb(p+Vector3(-0.8,6.65,-2.2+j*0.35),p+Vector3(-0.8,7.25+0.2*(1-abs(j)),-2.2+j*0.4),0.13,bronze)
	rounded(p+Vector3(-1.0,3.0,0.7),Vector3(1.5,0.55,1.1),dark,world)
	rounded(p+Vector3(-1.8,3.0,0.7),Vector3(0.48,0.35,0.4),bronze,world)
	for side in [-1,1]:
		for i in range(2):
			var fin := rounded(p+Vector3(-1.2+i*0.65,2.9,0.7+side*0.62),Vector3(0.65,0.16,0.36),bronze,world)
			fin.rotation.y = side*0.6
	for i in range(4):
		var a := float(i)*TAU/4.0
		var center := p+Vector3(cos(a)*1.4,1.2+i*0.38,sin(a)*1.4)
		var dolphin := rounded(center,Vector3(0.65,0.6,2.0),bronze,world)
		dolphin.rotation.y = -a
		var tail := rounded(center+Vector3(sin(a)*0.9,0.12,-cos(a)*0.9),Vector3(0.8,0.15,0.35),dark,world)
		tail.rotation.y = -a
	for i in range(12):
		var a := float(i)*TAU/12.0
		var post := p+Vector3(cos(a)*3.0,0.65,sin(a)*3.0)
		cube(post,Vector3(0.24,1.15,0.24),Color("c6b89a"))
		rounded(post+Vector3(0,0.66,0),Vector3(0.32,0.32,0.32),Color("c6b89a"),world)
		var next := p+Vector3(cos(a+TAU/12.0)*3.0,0.65,sin(a+TAU/12.0)*3.0)
		for h in [0.0,0.4]:
			neptune_limb(post+Vector3(0,h,0),next+Vector3(0,h,0),0.07,Color("969e9e"))
	obstacles.append(Rect2(p.x-2.1,p.z-2.1,4.2,4.2))
	sign_at(p+Vector3(0,7.8,0),"King Neptune - 31st Street")

func build_retail_facade(p: Vector3, idx: int, title: String) -> void:
	var palette := [Color("e5d8bf"),Color("e8e3d6"),Color("b78c71"),Color("d2c5b0"),Color("c7d1d0"),Color("ead6b6")]
	var trim := [Color("274b60"),Color("355c55"),Color("813e32"),Color("3e4c55"),Color("24667c"),Color("725440")]
	var wall: Color = palette[idx%palette.size()]
	var accent: Color = trim[idx%trim.size()]
	var h := 3.4 if idx%3!=0 else 4.2
	var front := -1.0 if p.x>0 and idx!=5 else 1.0
	var unit := COOLER.instantiate() as Node3D
	world.add_child(unit)
	unit.position = p+Vector3(-front,h+0.15,0.8)
	if idx%2 == 1:
		for j in 9:
			var canopy := cube(p+Vector3(front*2.94,2.56,j*0.52-2.08),Vector3(1.12,0.08,0.52),Color("f5e9cf") if j%2==0 else accent)
			canopy.rotation.z = -front*0.23
	for side in [-1,1]:
		var depth := float(side)*2.51
		for bay in [-1.38,0.0,1.38]:
			cube(p+Vector3(bay,1.59,depth),Vector3(1.16,1.79,0.045),accent)
			cube(p+Vector3(bay,1.62,depth+side*0.037),Vector3(1.03,1.59,0.045),Color("395967"))
			cube(p+Vector3(bay,2.05,depth+side*0.07),Vector3(1.13,0.059,0.045),wall)
			cube(p+Vector3(bay,0.68,depth),Vector3(1.22,0.12,0.22),wall.lightened(0.12))
		cube(p+Vector3(0,h-0.42,depth),Vector3(4.8,0.18,0.08),accent)
		if idx==1:
			var blade := Label3D.new()
			world.add_child(blade)
			blade.position=p+Vector3(0,2.81,side*2.62)
			blade.rotation.y=0.0 if side>0 else PI
			blade.text="ATLANTIC   /   GOODS"
			blade.font_size=50
			blade.pixel_size=0.007
			blade.visibility_range_end=23
	cube(p+Vector3(0,h/2,0),Vector3(4.8,h,5.0),wall)
	cube(p+Vector3(0,h,0),Vector3(5.1,0.24,5.2),accent)
	var glass := Color("395967")
	var style := idx%3
	cube(p+Vector3(front*2.43,h-0.45,0),Vector3(0.15,0.76,4.85),accent)
	cube(p+Vector3(front*2.46,0.22,0),Vector3(0.18,0.44,4.8),accent.darkened(0.15))
	for side in [-1,1]:
		var z := float(side)*1.43
		cube(p+Vector3(front*2.43,1.45,z),Vector3(0.09,1.95,1.72),glass)
		cube(p+Vector3(front*2.5,0.5,z),Vector3(0.24,0.12,1.85),wall)
		for edge in [-1,1]:
			cube(p+Vector3(front*2.5,1.45,z+edge*0.86),Vector3(0.13,2.0,0.075),accent)
		cube(p+Vector3(front*2.5,1.45,z),Vector3(0.13,2.0,0.055),accent)
		cube(p+Vector3(front*2.5,2.42,z),Vector3(0.13,0.08,1.8),accent)
		for j in range(3):
			var display := cube(p+Vector3(front*2.49,0.8,z-0.48+j*0.48),Vector3(0.035,0.42,0.32),palette[(idx+j+2)%palette.size()])
			display.visibility_range_end = 20.0
	cube(p+Vector3(front*2.48,1.12,0),Vector3(0.12,2.24,1.08),accent.darkened(0.3))
	cube(p+Vector3(front*2.55,1.42,0),Vector3(0.045,1.5,0.86),glass)
	cube(p+Vector3(front*2.58,1.05,0.38),Vector3(0.12,0.28,0.065),Color("d4b477"))
	cube(p+Vector3(front*2.66,0.11,0),Vector3(0.5,0.18,1.3),Color("aaa79c"))
	if style==0:
		for j in range(10):
			var awning := cube(p+Vector3(front*2.78,2.68,-2.16+j*0.48),Vector3(0.92,0.08,0.48),accent if j%2==0 else wall)
			awning.rotation.z = -front*0.23
	elif style==1:
		cube(p+Vector3(front*2.73,2.68,0),Vector3(0.8,0.18,4.8),accent)
		for z in [-1.9,1.9]:
			cube(p+Vector3(front*2.74,2.49,z),Vector3(0.65,0.1,0.1),Color("394b55"))
	else:
		for z in [-2.25,2.25]:
			cube(p+Vector3(front*2.5,1.45,z),Vector3(0.25,2.9,0.24),wall.lightened(0.15))
		cube(p+Vector3(front*2.55,2.65,0),Vector3(0.35,0.18,4.85),wall.lightened(0.15))
	for z in [-2.15,2.15]:
		cube(p+Vector3(front*2.6,2.8,z),Vector3(0.18,0.24,0.18),Color("fff1ba"))
	var label := Label3D.new()
	label.text = life.PLACES[life.SITES.find(idx)] if idx in life.SITES else title
	label.font_size = 32
	label.pixel_size = 0.007
	label.outline_size = 2
	label.modulate = Color.WHITE
	label.visibility_range_end = 30
	world.add_child(label)
	label.position = p+Vector3(front*2.53,h-0.45,0)
	label.rotation.y = front*PI/2

func blocked_at(p: Vector2) -> bool:
	for rect in obstacles:
		if rect.has_point(p): return true
	return false

func surface_texture(kind: String) -> Texture2D:
	if surface_textures.has(kind):
		return surface_textures[kind]
	var img := Image.create(256,256,false,Image.FORMAT_RGB8)
	var noise := FastNoiseLite.new()
	noise.seed = 713
	noise.frequency = 0.075
	var rng := RandomNumberGenerator.new()
	rng.seed = 713
	for y in range(256):
		for x in range(256):
			var shade := rng.randf_range(0.83,1.0)
			if kind == "brick":
				var row := int(y/16.0)
				if y%16<2 or (x+(row%2)*16)%32<2:
					shade = 0.57
				else:
					shade *= 0.92+0.08*sin(float(row)*2.0)
			elif kind == "wood":
				shade *= 0.91+0.09*sin(float(x)*0.8+sin(float(y)*0.08))
				if x%32<2: shade *= 0.65
			elif kind == "asphalt":
				shade = rng.randf_range(0.78,1.0)
				shade *= 0.94+0.06*sin(float(x)*0.17+sin(float(y)*0.13))
			elif kind == "concrete":
				shade = rng.randf_range(0.91,1.0)
				if x%64<2 or y%64<2: shade *= 0.72
			elif kind == "sand":
				shade = rng.randf_range(.84,1.08)*(1.+.029*sin(x*.57+noise.get_noise_2d(x,y)*5.))
			shade = clampf(shade*(0.91+noise.get_noise_2d(x,y)*0.12),0.0,1.0)
			img.set_pixel(x,y,Color(shade,shade,shade))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	surface_textures[kind] = tex
	return tex

func export_save() -> void:
	save_game()
	var data := FileAccess.get_file_as_string("user://empire.json")
	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(data.to_utf8_buffer(),"operation-millionaire-save.json","application/json")
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "Copy save backup"
	var field := TextEdit.new()
	field.custom_minimum_size = Vector2(460,180)
	field.text = data
	field.editable = false
	dialog.add_child(field)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.popup_centered()

func import_save_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	add_child(dialog)
	dialog.title = "Replace progress with backup?"
	var field := TextEdit.new()
	field.custom_minimum_size = Vector2(460,180)
	field.placeholder_text = "Paste exported JSON save here"
	dialog.add_child(field)
	dialog.confirmed.connect(func():
		var data = JSON.parse_string(field.text)
		if not data is Dictionary:
			notice.text = "Invalid backup."
			return
		for key in ["cash","day","stock","price"]:
			if not data.has(key) or not (data[key] is float or data[key] is int):
				notice.text = "Invalid backup."
				return
		for key in ["branches","inventory","employees"]:
			if not data.has(key) or not data[key] is Array or data[key].size()!=3:
				notice.text = "Invalid backup."
				return
		save_game()
		var old := FileAccess.get_file_as_string("user://empire.json")
		var backup := FileAccess.open("user://empire-before-import.json",FileAccess.WRITE)
		if backup:
			backup.store_string(old)
			backup.close()
		var f := FileAccess.open("user://empire.json",FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify(data))
			f.close()
			load_game()
			life.dress()
			sound.apply(life.state)
			for i in life.pins.size(): life.pins[i].visible=not life.state.cards & (1<<i)
			refresh()
			notice.text = "Backup imported."
		dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func room_blocked(p: Vector2) -> bool:
	if life.inside>=0:
		for obstacle in life.bounds:
			if obstacle.has_point(p): return true
		return false
	if upgrade_display.visible and Rect2(-6.5,-0.3,1.3,2.6).has_point(p): return true
	for rect in room_obstacles:
		if rect.has_point(p): return true
	return false

func shop_label(p: Vector3, value: String) -> void:
	var label := Label3D.new()
	label.text = value
	label.font_size = 36
	label.pixel_size = 0.0075
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	room.add_child(label)
	label.position = p

func build_shop_details() -> void:
	premium_display = Node3D.new()
	room.add_child(premium_display)
	var lighting := OmniLight3D.new()
	room.add_child(lighting)
	lighting.position = Vector3(0,4,0)
	lighting.light_color = Color("ffe9cc")
	lighting.omni_range = 10
	lighting.light_energy = 1.4
	for x in [-4,0,4]:
		cube(Vector3(x,2.0,-5.8),Vector3(3.45,3.8,0.19),Color("234039"),room)
		for row in 3:
			cube(Vector3(x,0.68+0.52*row,-5.38),Vector3(3.3,0.07,0.64),Color("c4ad92"),room)
			for stack in 4:
				var folded := Node3D.new()
				room.add_child(folded)
				display_items.append(folded)
				cube(Vector3(x-1.14+stack*0.76,0.8+row*0.52,-5.38),Vector3(0.62,0.16,0.41),colors[(row+stack)%4],folded)
		cube(Vector3(x,3.5,-5.65),Vector3(3.25,0.055,0.14),Color("fff1ba"),premium_display)
	cube(Vector3(0,0.013,1.0),Vector3(3,0.02,4.9),Color("ac5d3d"),premium_display)
	room_obstacles.append(Rect2(-6,-5.99,12,1.1))
	for x in [-4,0,4]:
		room_obstacles.append(Rect2(x-1.5,-2.75,3,1.5))
		for side in [-1,1]:
			cube(Vector3(x+side*1.05,1.45,-2),Vector3(0.08,1.3,0.08),Color("424b52"),room)
		cube(Vector3(x,2.08,-2),Vector3(2.2,0.08,0.08),Color("424b52"),room)
		for j in range(5):
			var px := float(x)-0.8+j*0.4
			var item := Node3D.new()
			room.add_child(item)
			display_items.push_front(item)
			cube(Vector3(px,1.75,-2),Vector3(0.30,0.46,0.09),colors[j%4],item)
			cube(Vector3(px,1.84,-2),Vector3(0.39,0.16,0.10),colors[j%4],item)
	for x in [-6.8,6.8]:
		cube(Vector3(x,1.5,0),Vector3(0.2,3,12),Color("e5d8bf"),room)
		cube(Vector3(x*0.95,0.55,-4),Vector3(0.5,1.1,2.5),Color("91694d"),room)
	room_obstacles.append(Rect2(2.25,2.25,3.5,1.5))
	cube(Vector3(4,1.3,3),Vector3(0.55,0.25,0.4),Color("292c30"),room)
	cube(Vector3(4,1.5,3.1),Vector3(0.48,0.32,0.08),Color("668e9f"),room)
	shop_label(Vector3(4,2.1,3),"CHECKOUT")
	shop_label(Vector3(0,2.62,-5.34),"ATLANTIC   /   GOODS")
	shop_label(Vector3(0,1.6,5.1),"EXIT")
	cube(Vector3(0,0.02,4.6),Vector3(2.2,0.04,1.2),Color("648e88"),room)
	shop_customer = Node3D.new()
	room.add_child(shop_customer)
	person(shop_customer)
	shop_customer.position = Vector3(0,0,0)
	shop_employee = Node3D.new()
	room.add_child(shop_employee)
	person(shop_employee,true)
	shop_employee.position = Vector3(4,0,4.1)
	shop_employee.hide()
	waiting_customer=Node3D.new()
	room.add_child(waiting_customer)
	person(waiting_customer,true)
	reset_waiting_customer()
	checkout_parcel=Node3D.new()
	room.add_child(checkout_parcel)
	cube(Vector3(3.55,1.29,2.8),Vector3(.42,.12,.32),Color("648e88"),checkout_parcel)
	checkout_parcel.hide()
	upgrade_display = Node3D.new()
	room.add_child(upgrade_display)
	cube(Vector3(-5.9,0.65,1),Vector3(0.65,1.3,2),Color("91694d"),upgrade_display)
	for i in range(4):
		cube(Vector3(-5.9,1.38,0.3+i*0.45),Vector3(0.4,0.12,0.35),colors[i],upgrade_display)
	upgrade_display.hide()
	theme_wall = cube(Vector3(0,2.35,-5.55),Vector3(8,0.65,0.12),Color("648e88"),room)
	theme_wall.material_override = theme_wall.material_override.duplicate()
	for i in range(6):
		cube(Vector3(-5.5+i*2.2,0.015,0),Vector3(0.025,0.02,10),Color("b8b0a0"),room)

func safe_shop_values(value: Variant) -> Array:
	var result := [0,0,0]
	if value is Array and value.size()==3:
		for i in range(3):
			if value[i] is int or value[i] is float:
				result[i] = clampi(int(value[i]),0,2)
	return result

func upgrade_boutique() -> void:
	if not owned:
		notice.text = "Purchase a boutique first."
		return
	var level := int(shop_levels[city])
	if level>=2:
		notice.text = "Boutique fully upgraded."
		return
	var cost := 500 if level==0 else 1200
	if cash<cost:
		notice.text = "Upgrade requires $%d." % cost
		return
	cash -= cost
	shop_levels[city] = level+1
	notice.text = "Boutique level %d: up to %d extra daily sales." % [level+1,(level+1)*2]

func travel_blocked(p: Vector2) -> bool:
	if not driving: return blocked_at(p)
	for w in walkers:
		var offset:=p-Vector2(w.position.x,w.position.z)
		if w.visible and offset.length_squared()<1.69 and offset.length_squared()<Vector2(player.position.x-w.position.x,player.position.z-w.position.z).length_squared():
			return true
	for car in cars:
		var delta := p-Vector2(car.position.x,car.position.z)
		if absf(delta.x)<1.27 and absf(delta.y)<2.23: return true
	if p.x < -16.0 or p.x > 2.0: return true
	var on_avenue := absf(p.x)<1.8 or absf(p.x+14.0)<1.8
	var on_cross := absf(p.y-roundf(p.y/12.0)*12.0)<0.95
	if not on_avenue and not on_cross: return true
	for offset in [Vector2.ZERO,Vector2(0.65,0),Vector2(-0.65,0),Vector2(0,0.65),Vector2(0,-0.65)]:
		if blocked_at(p+offset): return true
	return false

var vehicle_id := 0
var condition := 100.0
var road_speed := 0.0
var steering := 0.0
var braking := false
var engine := AudioStreamPlayer.new()
var traffic_audio := AudioStreamPlayer.new()

func resale() -> int:
	return int(Vehicle.COST[vehicle_id]*(0.35+0.0025*condition)) if car_owned else 0

func deal(index: int) -> void:
	if driving or interior:
		notice.text = "Park and leave the shop before trading."
		return
	if index == -1 and car_owned:
		cash += resale()
		car_owned = false
		personal_car.hide()
		notice.text = "Vehicle sold."
	elif index == -2 and car_owned:
		var cost := ceili(100-condition)*2
		if cash<cost:
			notice.text = "Service costs $%d" % cost
			return
		cash -= cost
		condition = 100.0
		notice.text = "Service complete."
	elif index >= 0 and index < Vehicle.COST.size():
		var cost: int = Vehicle.COST[index]-resale()
		if cash<cost:
			notice.text = "Need $%d more after trade-in." % (cost-cash)
			return
		cash-=cost
		car_owned = true
		vehicle_id = index
		condition = 100
		build_personal_car()
		destination = 10
		notice.text = "Collect your %s on 16th Street."%Vehicle.NAMES[index]
	refresh()
	save_game()

func drive_input(v: Vector2,dt: float) -> Vector3:
	var throttle := clampf(-v.y,-1.,1.)
	var limit := float(Vehicle.MAX_SPEED[vehicle_id])*(0.6+0.004*condition)
	braking = throttle*road_speed < -0.1
	var desired := throttle*(limit if throttle>0 else 4.5)
	if braking: desired=0.
	var accel := 15.0 if braking else (4.5 if absf(throttle)<0.05 else 7.0)
	road_speed = move_toward(road_speed,desired,accel*dt)
	var turn:=lerpf(.59,.32,smoothstep(4.,15.,absf(road_speed)))
	steering = lerpf(steering,-clampf(v.x,-1.,1.)*turn,1.0-exp(-9.0*dt))
	player.rotation.y += steering*clampf(road_speed,-4.0,4.0)*dt
	yaw = lerp_angle(yaw,player.rotation.y,1.0-exp(-7.0*dt))
	engine.pitch_scale = lerpf(engine.pitch_scale,.78+minf(1.43,absf(road_speed)*.115),1.-exp(-6.*dt))
	engine.volume_db = -24+absf(throttle)*5
	return -player.basis.z*road_speed

func build_personal_car() -> void:
	if is_instance_valid(personal_car): personal_car.queue_free()
	personal_car = vehicles.build(vehicle_id)
	add_child(personal_car)
	contact_shadow(personal_car,0.44 if vehicle_id==6 else 1.05,1.68)
	personal_car.rotation.y=PI
	for curb in [0.0,-3.0,3.0,-6.0,6.0]:
		personal_car.position = Vector3(-1.50,0,curb)
		var free_space := true
		for traffic_car in cars:
			if traffic_car.position.distance_to(personal_car.position)<2.7: free_space=false
		if free_space: break
	personal_car.visible = car_owned and not interior
	destinations[10] = personal_car.position

func toggle_car() -> void:
	if interior: return
	if driving:
		for offset in [Vector3(-2,0,0),Vector3(2,0,0),Vector3(0,0,2),Vector3(0,0,-2)]:
			var p: Vector3 = personal_car.position+offset
			var safe := true
			for traffic_car in cars:
				if traffic_car.position.distance_to(p)<1.65: safe=false
			if safe and not blocked_at(Vector2(p.x,p.z)) and p.z>=-198 and p.z<=186:
				driving = false
				engine.stop()
				road_speed = 0
				walk_velocity = Vector3.ZERO
				destinations[10] = personal_car.position
				Vehicle.roll(personal_car,0)
				player.position = p
				player.show()
				notice.text = "Parked. Use Garage to locate your vehicle."
				save_game()
				return
		notice.text = "No space to exit here."
		return
	if not car_owned:
		deal(0)
		return
	if player.position.distance_to(personal_car.position)>4.0:
		destination = 10
		walk_route(10)
		return
	player.position = personal_car.position
	player.rotation.y = personal_car.rotation.y
	yaw = player.rotation.y
	driving = true
	if destination==10: destination=1
	guiding = false
	steering = 0
	walk_velocity = Vector3.ZERO
	engine.play()
	player.hide()
	notice.text = "Push up to accelerate, pull back to brake or reverse."

func market_demand() -> float:
	var seasonal := [0.85,1.0,1.35,0.95]
	var season := int((day-1)/30.0)%4
	var weekend := 1.2 if day%7 in [6,0] else 1.0
	return float(seasonal[season])*weekend*float([1.0,1.25,0.8,1.15][market_event])

func wholesale_cost(branch: int = -1) -> int:
	return int(round(float([150,90,120][city if branch<0 else branch])*(1.0+0.12*sin(float(day)*0.19)))) - 10*mini(1,life.state.discount)

func market_report() -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "Market and daily report"
	dialog.dialog_text = "Season: %s\nDemand: %d%% of normal\nWholesale (10 items): $%d\n\nLast closing • units sold: %d\nRevenue: $%d\nExpenses at closing: $%d\nNet before inventory costs: $%d" % [["Winter","Spring","Summer","Fall"][int((day-1)/30.0)%4],int(market_demand()*100),wholesale_cost(),last_sales,last_revenue,last_expenses,last_revenue-last_expenses]
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func expansion_dialog() -> void:
	var chooser := AcceptDialog.new()
	add_child(chooser)
	chooser.title = "Business expansion"
	chooser.dialog_text = "Open a local branch or expand internationally."
	chooser.add_button("Virginia Beach branches",true,"local")
	chooser.add_button("Other cities",true,"travel")
	chooser.add_button("New industries",true,"ventures")
	chooser.custom_action.connect(func(value: StringName):
		chooser.queue_free()
		if value == &"local": local_branch_dialog()
		elif value == &"ventures": venture_picker()
		else: international_expansion()
	)
	chooser.confirmed.connect(chooser.queue_free)
	chooser.canceled.connect(chooser.queue_free)
	chooser.popup_centered(Vector2i(680,200))

func international_expansion() -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "Expand your business"
	dialog.dialog_text = "Buy a boutique in another city for $1,500. Travel costs $250.\nChoose a city below, then walk to Your boutique to purchase it.\nOnly one boutique per city is currently supported."
	for i in range(3):
		if i == city: continue
		var label_text := str(city_names[i]) + (" - Owned" if branches[i] else " - $1,750 total")
		dialog.add_button(label_text,true,str(i))
	dialog.custom_action.connect(func(value: StringName):
		travel(int(str(value)))
		refresh()
		save_game()
		dialog.queue_free()
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(600,220))

func local_branch_dialog() -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "Virginia Beach branches"
	dialog.dialog_text = "Choose a location to purchase or manage.\nStaffed branches sell automatically each day."
	for i in range(2):
		var label_text := str(local_names[i]) + (" - Manage" if local_owned[i] else " - $%d" % (2000+i*500))
		dialog.add_button(label_text,true,str(i))
	dialog.custom_action.connect(func(value: StringName):
		dialog.queue_free()
		manage_local_branch(int(str(value)))
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(650,220))

func manage_local_branch(i: int) -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = local_names[i]
	if not local_owned[i]:
		dialog.dialog_text = "Purchase this simulated storefront for $%d." % (2000+i*500)
		dialog.add_button("Purchase",true,"buy")
	else:
		dialog.dialog_text = "Stock: %d | Employee: %s\nDaily operating cost: $%d" % [local_stock[i],"Hired" if local_staff[i] else "None",60 if local_staff[i] else 15]
		dialog.dialog_text += "\nOperating cash flow: $%d" % local_profit[i]
		if nearby_local_branch()==i and not driving: dialog.add_button("Enter store",true,"enter")
		dialog.add_button("Restock 10 - $150",true,"stock")
		if not local_staff[i]: dialog.add_button("Hire - $300",true,"hire")
	dialog.custom_action.connect(func(value: StringName):
		match str(value):
			"enter":
				enter_local_store(i)
			"buy":
				if not local_owned[i] and cash>=2000+i*500:
					cash-=2000+i*500
					local_owned[i]=true
					notice.text="Local branch purchased."
				else: notice.text="Insufficient cash."
			"stock":
				if local_owned[i] and cash>=150:
					cash-=150
					local_stock[i]+=10
					local_profit[i]-=150
				else: notice.text="Insufficient cash."
			"hire":
				if local_owned[i] and not local_staff[i] and cash>=300:
					cash-=300
					local_staff[i]=true
					local_profit[i]-=300
				else: notice.text="Insufficient cash."
		refresh()
		save_game()
		dialog.queue_free()
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(520,200))

func nearby_local_branch() -> int:
	if city != 0 or interior: return -1
	for i in range(2):
		if player.position.distance_to(local_sites[i])<5.0: return i
	return -1

func build_local_storefronts() -> void:
	for i in range(2):
		var p: Vector3 = local_sites[i]
		obstacles.append(Rect2(p.x-2.8,p.z-2.8,5.6,5.6))
		build_retail_facade(p,26+i,local_names[i])
		var label := Label3D.new()
		world.add_child(label)
		label.position = p+Vector3(-2.9,3.9,0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 36
		label.pixel_size = 0.009
		label.outline_size = 4
		label.visibility_range_end = 35.0
		local_signs.append(label)

func enter_local_store(i: int) -> void:
	if driving or interior or nearby_local_branch()!=i or not local_owned[i]: return
	active_local=i
	interior=true
	world.hide()
	room.show()
	for n in walkers+cars: n.hide()
	player.position=Vector3(0,0,3)
	reset_customers()
	notice.text="Inside "+str(local_names[i])

func leave_local_store() -> void:
	var p: Vector3 = local_sites[active_local]
	active_local=-1
	interior=false
	world.show()
	room.hide()
	for n in walkers+cars: n.show()
	player.position=p+Vector3(-4,0,0)
	refresh()
	save_game()

func show_geo_preview() -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "Oceanfront geographic preview"
	var path := "res://data/oceanfront_compact.json"
	if not FileAccess.file_exists(path):
		dialog.dialog_text = "Map dataset unavailable in this build."
	else:
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if data is Dictionary:
			var view := Control.new()
			view.custom_minimum_size = Vector2(420,380)
			dialog.add_child(view)
			view.draw.connect(func():
				var origin := Vector2(210,190)
				var scale_factor := 0.92
				view.draw_rect(Rect2(Vector2.ZERO,Vector2(420,380)),Color("e6e0d1"))
				for kind in ["road","building"]:
					for f in data.get("features",[]):
						if f.get("kind")!=kind: continue
						var poly := PackedVector2Array()
						for p in f.get("points",[]):
							poly.append(origin+Vector2(float(p[0]),float(p[1]))*scale_factor)
						if kind=="road" and poly.size()>1:
							view.draw_polyline(poly,Color("777f87"),1.5,true)
						elif kind=="building" and poly.size()>3:
							if poly[0]==poly[poly.size()-1]: poly.remove_at(poly.size()-1)
							if Geometry2D.triangulate_polygon(poly).size()>0:
								view.draw_colored_polygon(poly,Color("9e7860"))
				view.draw_circle(origin,4,Color("c83f38"))
				view.draw_string(ThemeDB.fallback_font,Vector2(8,374),"OpenStreetMap contributors | ODbL | 16th St anchor",HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("26343d"))
			)
		else: dialog.dialog_text = "Map data could not be parsed."
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(460,440))

func show_geo_3d() -> void:
	var path := "res://data/oceanfront_compact.json"
	if not FileAccess.file_exists(path):
		notice.text = "Geographic data unavailable."
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary: return
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "3D Oceanfront | geographic reconstruction"
	var layout := VBoxContainer.new()
	dialog.add_child(layout)
	var holder := SubViewportContainer.new()
	holder.custom_minimum_size = Vector2(650,300)
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.stretch = true
	layout.add_child(holder)
	var viewport := SubViewport.new()
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.msaa_3d = Viewport.MSAA_DISABLED
	viewport.own_world_3d = true
	holder.add_child(viewport)
	var root := Node3D.new()
	viewport.add_child(root)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.position = Vector3(65,85,95)
	camera.look_at(Vector3(0,0,0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 95
	camera.far = 800
	camera.current = true
	var light := DirectionalLight3D.new()
	root.add_child(light)
	light.rotation_degrees = Vector3(-55,-35,0)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	var preview_sky := ProceduralSkyMaterial.new()
	preview_sky.sky_top_color = Color("477da8")
	preview_sky.sky_horizon_color = Color("d3e6eb")
	preview_sky.ground_bottom_color = Color("6f777b")
	preview_sky.ground_horizon_color = Color("c2cbd0")
	var sky_resource := Sky.new()
	sky_resource.sky_material = preview_sky
	env.environment.sky = sky_resource
	env.environment.background_mode = Environment.BG_SKY
	env.environment.background_color = Color("a9d9e8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("e4efff")
	env.environment.fog_enabled = true
	env.environment.fog_density = 0.004
	env.environment.fog_sky_affect = 0.15
	env.environment.fog_light_color = Color("b3d3df")
	env.environment.ambient_light_energy = 0.65
	root.add_child(env)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100,400)
	ground.mesh = plane
	var ground_mat := StandardMaterial3D.new()
	ground_mat.albedo_color = Color("d9d2bc")
	ground.material_override = ground_mat
	root.add_child(ground)
	var roads := SurfaceTool.new()
	var roofs := SurfaceTool.new()
	roofs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var buildings := SurfaceTool.new()
	roads.begin(Mesh.PRIMITIVE_TRIANGLES)
	buildings.begin(Mesh.PRIMITIVE_TRIANGLES)
	var routes: Array[PackedVector2Array] = []
	var footprints: Array[PackedVector2Array] = []
	var road_count := 0
	var building_count := 0
	for f in data.get("features",[]):
		var poly := PackedVector2Array()
		for p in f.get("points",[]):
			poly.append(Vector2(float(p[0]),float(p[1])))
		if f.get("kind")=="road":
			if f.get("name") in ["Atlantic Avenue","Pacific Avenue"] and poly.size()>1:
				routes.append(poly)
			for i in range(poly.size()-1):
				var a := poly[i]
				var b := poly[i+1]
				if a.distance_to(b)<0.01: continue
				if absf(a.x)>48 or absf(b.x)>48 or absf(a.y)>198 or absf(b.y)>198: continue
				var width := 1.1 if f.get("name") in ["Atlantic Avenue","Pacific Avenue"] else 0.55
				var n := (b-a).orthogonal().normalized()*width
				geo_triangle(roads,a+n,b+n,b-n,0.04)
				geo_triangle(roads,a+n,b-n,a-n,0.04)
				road_count+=1
		elif poly.size()>3:
			if poly[0]==poly[poly.size()-1]: poly.remove_at(poly.size()-1)
			var valid := true
			for p in poly:
				if absf(p.x)>48 or absf(p.y)>198: valid=false
			if not valid: continue
			var indices := Geometry2D.triangulate_polygon(poly)
			if indices.is_empty(): continue
			var h := clampf(float(f.get("height",6))*0.35,1.2,10.5)
			for i in range(0,indices.size(),3):
				geo_triangle(roofs,poly[indices[i]],poly[indices[i+1]],poly[indices[i+2]],h)
			for i in range(poly.size()):
				var a := poly[i]
				var b := poly[(i+1)%poly.size()]
				for v in [Vector3(a.x,0,a.y),Vector3(b.x,0,b.y),Vector3(b.x,h,b.y),Vector3(a.x,0,a.y),Vector3(b.x,h,b.y),Vector3(a.x,h,a.y)]:
					buildings.add_vertex(v)
			footprints.append(poly)
			building_count+=1
	if road_count>0: geo_mesh(root,roads,Color("59636b"))
	if building_count>0:
		geo_mesh(root,buildings,Color("c39b7b"))
		geo_mesh(root,roofs,Color("756f68"))
	var marker := MeshInstance3D.new()
	var marker_mesh := CapsuleMesh.new()
	marker_mesh.radius = 0.35
	marker_mesh.height = 1.5
	marker.mesh = marker_mesh
	var marker_mat := StandardMaterial3D.new()
	marker_mat.albedo_color = Color("156ed0")
	marker.material_override = marker_mat
	root.add_child(marker)
	marker.position = Vector3(0,0.75,0)
	var traffic: Array[Node3D] = []
	var traffic_routes: Array[PackedVector2Array] = []
	for route in routes:
		if traffic.size()>=12: break
		if route.size()<2: continue
		var car := vehicles.build(traffic.size()%6)
		car.scale = Vector3.ONE*0.5
		root.add_child(car)
		traffic.append(car)
		traffic_routes.append(route)
	var timer := Timer.new()
	timer.wait_time = 0.12
	root.add_child(timer)
	timer.timeout.connect(func():
		var t := Time.get_ticks_msec()*0.001
		for j in range(traffic.size()):
			var route := traffic_routes[j]
			var progress := fposmod(t*0.35+j, float(route.size()-1))
			var k := int(progress)
			var p := route[k].lerp(route[k+1],progress-k)
			traffic[j].visible = absf(p.x)<48 and absf(p.y)<198
			var position := Vector3(p.x,0.04,p.y)
			if traffic[j].visible: Vehicle.roll(traffic[j],traffic[j].position.distance_to(position))
			traffic[j].position = position
			var heading := route[k+1]-route[k]
			traffic[j].rotation.y = atan2(-heading.x,-heading.y)
	)
	timer.start()
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	controls.alignment = BoxContainer.ALIGNMENT_CENTER
	for label in ["North","South","West","East","Zoom +","Zoom -","Rotate"]:
		var button := Button.new()
		button.text = label
		button.custom_minimum_size = Vector2(65,36)
		controls.add_child(button)
		button.pressed.connect(func():
			match label:
				"North": geo_move_marker(marker,camera,footprints,Vector2(0,-2))
				"South": geo_move_marker(marker,camera,footprints,Vector2(0,2))
				"West": geo_move_marker(marker,camera,footprints,Vector2(-2,0))
				"East": geo_move_marker(marker,camera,footprints,Vector2(2,0))
				"Zoom +": camera.size = maxf(45,camera.size*0.8)
				"Zoom -": camera.size = minf(500,camera.size*1.25)
				"Rotate":
					camera.position = marker.position+(camera.position-marker.position).rotated(Vector3.UP,PI/4)
					camera.look_at(marker.position)
		)
	var summary := Label.new()
	summary.text = "%d buildings | %d road segments | approximate heights" % [building_count,road_count]
	layout.add_child(summary)
	dialog.get_ok_button().text = "Close preview | OpenStreetMap ODbL"
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(690,440))

func geo_triangle(st: SurfaceTool,a: Vector2,b: Vector2,c: Vector2,h: float) -> void:
	for p in [a,b,c]:
		st.add_vertex(Vector3(p.x,h,p.y))

func geo_mesh(root: Node3D,st: SurfaceTool,color: Color) -> void:
	st.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	root.add_child(mesh)

func geo_move_marker(marker: Node3D,camera: Camera3D,footprints: Array[PackedVector2Array],step: Vector2) -> void:
	var current := Vector2(marker.position.x,marker.position.z)
	var target := current+step
	if absf(target.x)>46 or absf(target.y)>195: return
	for poly in footprints:
		for j in range(1,5):
			if Geometry2D.is_point_in_polygon(current.lerp(target,j/4.0),poly): return
	var shift := Vector3(step.x,0,step.y)
	marker.position += shift
	camera.position += shift

# Keep static draws local to one stretch of road so offscreen blocks can be culled.
func batch_street_detail() -> void:
	var groups := {}
	for child in world.get_children():
		if not child is MeshInstance3D or not child.mesh is BoxMesh: continue
		if child.visibility_range_end!=48.0 or child in lamps: continue
		var group := Vector3i(floori(child.position.x/14),floori(child.position.z/24),child.material_override.get_instance_id() & 0x7fffffff)
		if not groups.has(group): groups[group]=[]
		groups[group].append(child)
	var unit := BoxMesh.new()
	var count := 0
	for group in groups.values():
		if group.size()<3: continue
		var node := MultiMeshInstance3D.new()
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = unit
		batch.instance_count = group.size()
		node.material_override = group[0].material_override
		node.position=group[0].position
		for i in group.size():
			var part: MeshInstance3D = group[i]
			batch.set_instance_transform(i,Transform3D(part.basis*Basis.from_scale(part.mesh.size),part.position-node.position))
			part.free()
		count+=group.size()-1
		node.multimesh = batch
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end=48.0
		world.add_child(node)
	print("Static mesh instances eliminated: ",count)

var palm_mesh: ArrayMesh
func build_coastal_palm(p: Vector3) -> void:
	if not palm_mesh:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 12:
			var angle := i*2.4
			var outward := Vector3(cos(angle),0,sin(angle))
			var side := outward.cross(Vector3.UP)
			var reach := 1.16+0.25*sin(i*4.3)
			for j in 6:
				var strip := []
				for step in [j,j+1]:
					var f := float(step)/6.0
					var center := outward*f*reach+Vector3.UP*(3.16+sin(f*PI)*0.43+f*(i*0.08-0.56))
					var width := 0.18*sin(PI*f)+0.012
					strip.append_array([center-side*width,center+side*width,center+Vector3.UP*width*0.42])
				for k in [0,2,3,3,2,5,2,1,5,5,1,4]:
					surface.set_color(Color("215745").lerp(Color("86b858"),(i%4+j)*0.1))
					surface.set_normal(Vector3.UP)
					surface.add_vertex(strip[k])
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		surface.set_material(mat)
		surface.index()
		palm_mesh=surface.commit()
	var leaves := MeshInstance3D.new()
	leaves.mesh=palm_mesh
	leaves.position=p
	leaves.rotation.y=p.z
	world.add_child(leaves)
	var trunk := rounded(p+Vector3.UP*1.56,Vector3(0.24,3.54,0.24),Color("84664c"),world)
	trunk.rotation.z=0.02

func venture_values(value: Variant, fallback: Variant) -> Array:
	var result: Array = [fallback,fallback,fallback]
	if value is Array and value.size()==3:
		for i in range(3):
			if typeof(value[i])==typeof(fallback) or (fallback is int and value[i] is float):
				result[i] = bool(value[i]) if fallback is bool else int(value[i])
	return result

func venture_picker() -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = "New industries"
	dialog.dialog_text = "Visit the coffee shop near 10th, bike rental near 22nd, or food truck near 30th Street. Purple map dots mark available ventures."
	for i in range(3):
		dialog.add_button(str(VENTURE_NAMES[i])+(" - Manage" if ventures[i] else " $%d" % VENTURE_COST[i]),true,str(i))
	dialog.custom_action.connect(func(value: StringName):
		dialog.queue_free()
		manage_venture(int(str(value)))
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(690,200))

func manage_venture(i: int) -> void:
	var dialog := AcceptDialog.new()
	add_child(dialog)
	dialog.title = VENTURE_NAMES[i]
	if not ventures[i]:
		dialog.dialog_text = "Purchase: $%d\nDaily overhead: $%d plus $45 staff\nRevenue per sale: $%d" % [VENTURE_COST[i],VENTURE_DAILY[i],VENTURE_PRICE[i]]
		dialog.add_button("Purchase",true,"buy")
	else:
		dialog.dialog_text = "Supplies: %d\nStaff: %s\nCumulative cash flow: $%d\nDaily overhead: $%d" % [venture_stock[i],"Hired" if venture_staff[i] else "None",venture_profit[i],int(VENTURE_DAILY[i])+(45 if venture_staff[i] else 0)]
		if i==1:
			dialog.dialog_text += "\nBikes rented today: %d | Returned overnight" % venture_rentals
			dialog.add_button("Buy 5 bikes $200",true,"stock")
		else:
			dialog.add_button("Buy 30 supplies $%d" % (30*int(VENTURE_SUPPLY[i])),true,"stock")
		dialog.dialog_text += "\nManual customers today: %d / %d" % [venture_manual[i],int(int(VENTURE_LIMIT[i])*market_demand())]
		if nearby_venture()==i and not driving:
			dialog.add_button(["Serve coffee","Rent bike","Serve meal"][i],true,"serve")
		if not venture_staff[i]: dialog.add_button("Hire $300",true,"hire")
	dialog.custom_action.connect(func(value: StringName):
		if value==&"serve":
			serve_venture(i)
			dialog.queue_free()
			manage_venture(i)
			return
		var cost: int = 0
		match value:
			&"buy": cost = VENTURE_COST[i]
			&"stock": cost = 200 if i==1 else 30*int(VENTURE_SUPPLY[i])
			&"hire": cost = 300
		if cash>=cost:
			cash -= cost
			match value:
				&"buy": ventures[i] = true
				&"stock": venture_stock[i] += 5 if i==1 else 30
				&"hire": venture_staff[i] = true
			venture_profit[i] -= cost
			notice.text = "Business updated."
		else: notice.text = "Not enough cash."
		refresh()
		save_game()
		dialog.queue_free()
		manage_venture(i)
	)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(700,290))

func nearby_venture() -> int:
	if city!=0 or interior: return -1
	for i in range(3):
		if player.position.distance_to(venture_sites[i])<5.0: return i
	return -1

func build_venture_sites() -> void:
	for i in range(3):
		var p: Vector3 = venture_sites[i]
		if i==0:
			build_retail_facade(p,27,"COASTAL COFFEE")
			obstacles.append(Rect2(p.x-2.8,p.z-2.8,5.6,5.6))
			for j in range(2):
				var table_z := -1.4+j*2.8
				for side in [-1,1]:
					var stool := p+Vector3(-3.38,0.0,table_z+side*0.67)
					cube(stool+Vector3.UP*0.48,Vector3(0.46,0.10,0.46),Color("a46143"))
					cube(stool+Vector3.UP*0.23,Vector3(0.12,0.44,0.12),Color("34465d"))
				var cup := CylinderMesh.new()
				cup.top_radius=0.084
				cup.bottom_radius=0.058
				cup.height=0.18
				cup.radial_segments=10
				vehicles.part(world,cup,p+Vector3(-3.32,0.9,table_z),Color("fff3d6"))
				cube(p+Vector3(-3.4,0.75,-1.4+j*2.8),Vector3(0.9,0.12,0.9),Color("9d8264"))
				cube(p+Vector3(-3.4,0.35,-1.4+j*2.8),Vector3(0.15,0.7,0.15),Color("34465d"))
		elif i==1:
			build_retail_facade(p,28,"BOARDWALK BIKE RENTALS")
			obstacles.append(Rect2(p.x-2.8,p.z-2.8,5.6,5.6))
			for j in range(4):
				var bike := Node3D.new()
				world.add_child(bike)
				bike.position = p+Vector3(-3.34,0.03,-1.72+j*1.15)
				bike.rotation.y=0.76
				bike_rack.append(bike)
				var rim := TorusMesh.new()
				rim.inner_radius=0.294
				rim.outer_radius=0.35
				rim.rings=16
				rim.ring_segments=6
				for offset in [-0.5,0.5]:
					var wheel := MeshInstance3D.new()
					wheel.mesh=rim
					wheel.position=Vector3(0,0.35,offset)
					wheel.rotation.z=PI/2
					wheel.material_override=materials[Color("424b52")]
					bike.add_child(wheel)
					var fork := cube(Vector3(0,0.58,offset*0.8),Vector3(0.055,0.54,0.055),colors[j],bike)
					fork.rotation.x=-offset*0.78
				cube(Vector3(0,0.43,0),Vector3(0.055,0.06,0.95),colors[j],bike)
				cube(Vector3(0,0.73,0),Vector3(0.055,0.06,0.71),colors[j],bike)
				cube(Vector3(0,0.88,-0.27),Vector3(0.16,0.075,0.24),Color("34465d"),bike)
				cube(Vector3(0,0.9,0.28),Vector3(0.45,0.065,0.07),Color("34465d"),bike)
		else:
			var van := vehicles.build(4)
			world.add_child(van)
			van.position=p+Vector3(0,0,0.42)
			van.rotation.y=PI
			van.scale=Vector3(1.82,1.85,1.88)
			cube(p+Vector3(0,2.17,-0.54),Vector3(2.56,1.55,3.43),Color("e3a447"))
			cube(p+Vector3(-1.32,1.86,-0.5),Vector3(0.08,0.92,2.44),Color("213849"))
			cube(p+Vector3(-1.57,1.4,-0.5),Vector3(0.58,0.1,2.5),Color("9d8264"))
			for stripe in 9:
				var awning := cube(p+Vector3(-1.77,2.54,-1.86+stripe*0.34),Vector3(1.05,0.08,0.34),Color("cc5840") if stripe%2 else Color("ffefd4"))
				awning.rotation.z=0.22
			obstacles.append(Rect2(p.x-1.4,p.z-2.5,2.8,6.1))
		var label := Label3D.new()
		world.add_child(label)
		label.position = p+Vector3(-2.9,3.9,0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 36
		label.pixel_size = 0.009
		label.outline_size = 4
		label.visibility_range_end = 35.0
		venture_signs.append(label)

func serve_venture(i: int) -> void:
	if not ventures[i] or nearby_venture()!=i or driving: return
	var limit := maxi(1,int(int(VENTURE_LIMIT[i])*market_demand()))
	if int(venture_manual[i])>=limit:
		notice.text = "No more customers today."
	elif int(venture_stock[i]) <= (venture_rentals if i==1 else 0):
		notice.text = "No available bikes." if i==1 else "Out of supplies."
	else:
		if i==1: venture_rentals += 1
		else: venture_stock[i] -= 1
		venture_manual[i] += 1
		var revenue := int(VENTURE_PRICE[i])
		cash += revenue
		venture_profit[i] += revenue
		notice.text = ["Coffee served","Bike rented until tomorrow","Meal served"][i]+" +$%d" % revenue
	refresh()
	save_game()

# One draw per building keeps frustum culling local to each lot.
func add_window_batch(p: Vector3, floors: int) -> void:
	if floors <= 0: return
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = BoxMesh.new()
	batch.instance_count = floors*8
	var index := 0
	for floor_i in range(1,floors+1):
		for side in [-1,1]:
			for bay in [-1,0,1]:
				var center := Vector3(side*2.53,floor_i*2,bay*1.9)
				batch.set_instance_transform(index,Transform3D(Basis.from_scale(Vector3(0.08,0.85,1.35)),center))
				index += 1
			batch.set_instance_transform(index,Transform3D(Basis.from_scale(Vector3(3.8,0.85,0.08)),Vector3(0,floor_i*2,side*3.53)))
			index += 1
	var windows := MultiMeshInstance3D.new()
	windows.multimesh = batch
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("668e9f").darkened(0.22)
	glass.roughness = 0.22
	glass.metallic = 0.18
	windows.material_override = glass
	windows.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	windows.position = p
	world.add_child(windows)

func add_architecture(p: Vector3,h: float,idx: int) -> void:
	var front := -1.0 if p.x>0 else 1.0
	var trim := Color("d4cec1") if idx%2==0 else Color("777e80")
	cube(p+Vector3(front*2.53,0.18,0),Vector3(0.16,0.36,7.0),trim)
	for floor_i in range(1,int(h/2)):
		var y := float(floor_i)*2.0
		cube(p+Vector3(front*2.58,y-0.55,0),Vector3(0.2,0.12,6.8),trim)
		if idx%3==0:
			cube(p+Vector3(front*2.84,y-0.6,0),Vector3(0.72,0.15,5.8),trim)
			cube(p+Vector3(front*3.15,y-0.12,0),Vector3(0.08,0.08,5.8),Color("394b55"))
			for z in [-2.7,0.0,2.7]:
				cube(p+Vector3(front*3.15,y-0.35,z),Vector3(0.08,0.5,0.08),Color("394b55"))
	for z in [-3.35,3.35]:
		cube(p+Vector3(front*2.56,h/2,z),Vector3(0.18,h,0.18),trim)
	cube(p+Vector3(front*2.57,1.0,0),Vector3(0.12,2.0,1.15),Color("395967"))
	if idx%3==1:
		cube(p+Vector3(0,h+0.35,0),Vector3(3.2,0.7,3.8),trim)

func apply_graphics() -> void:
	for mesh in world.get_children():
		if mesh is GeometryInstance3D and mesh.visibility_range_end in [48.0,24.0]:
			mesh.visibility_range_end = 24.0 if graphics_mode == 0 else 48.0
	sun_light.shadow_enabled = graphics_mode>0
	sun_light.directional_shadow_max_distance = [18.0,28.0,42.0][graphics_mode]
	view_limit = [48.0,78.0,110.0][graphics_mode]
	var plane:=water.mesh as PlaneMesh
	plane.subdivide_width=[68,90,110][graphics_mode]
	plane.subdivide_depth=[87,131,175][graphics_mode]
	atlantic.set_shader_parameter("mobile",graphics_mode==0)
	camera.far = 130.0
	for mesh in world.get_children():
		if mesh is GeometryInstance3D and mesh.visibility_range_end in [0.0,48.5,78.5,110.5]:
			if mesh==water or (mesh is MultiMeshInstance3D and mesh.multimesh.mesh==pier.unit): continue
			if mesh is MeshInstance3D and mesh.get_aabb().size.length()>22.: continue
			mesh.visibility_range_end=view_limit+.5
	update_blocks()
	get_viewport().scaling_3d_scale = 0.75 if graphics_mode == 0 else 1.0
	get_viewport().msaa_3d = Viewport.MSAA_2X if graphics_mode==2 else Viewport.MSAA_DISABLED
	if is_instance_valid(notice):
		notice.text = "Graphics: "+["Performance","Balanced","High"][graphics_mode]


var atlantic := ShaderMaterial.new()
var water := MeshInstance3D.new()

func build_water() -> void:
	var plane := PlaneMesh.new()
	plane.size=Vector2(70,176)
	plane.subdivide_width=68 if graphics_mode==0 else 90
	plane.subdivide_depth=87 if graphics_mode==0 else 131
	water.mesh=plane
	var noise:=FastNoiseLite.new()
	noise.seed=3614
	noise.frequency=.046
	noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.fractal_octaves=4
	var data:=noise.get_seamless_image(256,256)
	data.generate_mipmaps()
	atlantic.shader=preload("res://atlantic.gdshader")
	atlantic.set_shader_parameter("swell",ImageTexture.create_from_image(data))
	atlantic.set_shader_parameter("grain",surface_texture("sand"))
	water.material_override=atlantic
	world.add_child(water)
	water.position=Vector3(75,.009,-6)
	water.custom_aabb=AABB(Vector3(-36,-2,-340),Vector3(400,5,680))
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
