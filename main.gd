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
var city_names := ["Virginia Beach", "Kathmandu", "Manila"]
var city_coords := [Vector2(36.852,-75.977),Vector2(27.7172,85.324),Vector2(14.5995,120.9842)]
var branches := [false,false,false]
var inventory := [0,0,0]
var employees := [false,false,false]
var mission := 0
var status_line: Label
var menu: PopupMenu
var day: int = 1
var stock: int = 0
var owned: bool = false
var staff: bool = false
var price: int = 35
var player: Node3D
var camera: Camera3D
var hud: Label
var notice: Label
var action: Button
var panel: VBoxContainer
var direction := Vector2.ZERO
var joystick: Control
var knob: Panel
var stick_id := -1
var facing := Vector3(0,0,-1)
var walkers: Array[Node3D] = []
var cars: Array[Node3D] = []
var clock := 0.0
var sites := [Vector3(-8,0,-6),Vector3(8,0,-6),Vector3(-8,0,6),Vector3(8,0,6)]
var names := ["Work cafe", "Your boutique", "Wholesale market", "Apartment"]
var colors := [Color("e8a66b"),Color("55b9a3"),Color("e3c66f"),Color("829dc7")]
func cube(pos: Vector3, size: Vector3, color: Color, parent: Node3D = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	if parent == null: parent = world if is_instance_valid(world) else self
	parent.add_child(m)
	m.position = pos
	return m
func sign_at(pos: Vector3, value: String) -> void:
	var l := Label3D.new()
	l.text = value
	l.font_size = 48
	l.pixel_size = 0.015
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.outline_size = 10
	world.add_child(l)
	l.position = pos
func _ready() -> void:
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("9bd5e8")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.65
	add_child(env)
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-55,-35,0)
	sun.shadow_enabled = true
	world = Node3D.new()
	add_child(world)
	cube(Vector3(0,-0.3,0),Vector3(40,0.5,64),Color("91b884"))
	cube(Vector3(17,-0.02,0),Vector3(6,0.15,64),Color("e9d5a1"))
	cube(Vector3(24,-0.1,0),Vector3(9,0.2,64),Color("43a9c6"))
	cube(Vector3(0,0,0),Vector3(4,0.12,64),Color("52616b"))
	cube(Vector3(0,0,0),Vector3(32,0.12,4),Color("52616b"))
	for i in range(-14,15,3):
		cube(Vector3(i,0.08,0),Vector3(1.3,0.03,0.12),Color.WHITE)
		cube(Vector3(0,0.08,i),Vector3(0.12,0.03,1.3),Color.WHITE)
	for i in range(4):
		var p: Vector3 = sites[i]
		cube(p+Vector3(0,0.05,0),Vector3(7,0.2,6),Color("d7d3c6"))
		cube(p+Vector3(0,1.6,0),Vector3(5.5,3,4),colors[i])
		cube(p+Vector3(0,3.2,0),Vector3(5.9,0.35,4.4),Color("354b58"))
		cube(p+Vector3(0,0.9,2.03),Vector3(0.9,1.8,0.1),Color("273d49"))
		cube(p+Vector3(0,2.4,2.35),Vector3(5.5,0.25,0.9),Color("e9d6b1"))
		for x in [-1.7,1.7]:
			cube(p+Vector3(x,1.5,2.04),Vector3(1.3,1.1,0.1),Color("b5e6ed"))
		sign_at(p+Vector3(0,4,0),names[i])
	for i in range(8):
		var p := Vector3(-15,0,-13+i*3.5)
		cube(p+Vector3(0,0.7,0),Vector3(0.25,1.4,0.25),Color("806044"))
		cube(p+Vector3(0,1.8,0),Vector3(1.5,1.5,1.5),Color("478653"))
	for i in range(7):
		var z := -12.0 + i*4.0
		cube(Vector3(13,0.1,z),Vector3(2,0.2,1),Color("bba17d"))
		cube(Vector3(13,0.7,z),Vector3(2,0.15,0.5),Color("855b42"))
		cube(Vector3(11,1.5,z),Vector3(0.12,3,0.12),Color("394b55"))
		cube(Vector3(11,3,z),Vector3(0.6,0.2,0.6),Color("fff1ba"))
	for z in [-24,24]:
		for x in [-9,9]:
			var h := 7.0 + absf(float(x))/3.0
			cube(Vector3(x,h/2,z),Vector3(6,h,7),Color("d8c8b5"))
			for floor_i in range(1,4):
				for wx in [-1.8,0,1.8]:
					cube(Vector3(x+wx,floor_i*2.0,z+3.51),Vector3(1.1,1.2,0.08),Color("49778a"))
	for z in range(-28,29,4):
		cube(Vector3(13,0.08,z),Vector3(3,0.12,3.9),Color("c6a780"))
		cube(Vector3(15,0.65,z),Vector3(0.12,1.3,0.12),Color("eee6d4"))
		cube(Vector3(15,1.1,z),Vector3(0.12,0.12,4),Color("eee6d4"))
	room = Node3D.new()
	add_child(room)
	cube(Vector3(0,-0.1,0),Vector3(14,0.2,12),Color("e0c8a2"),room)
	cube(Vector3(0,1.5,-6),Vector3(14,3,0.2),Color("648e88"),room)
	for x in [-4,0,4]:
		cube(Vector3(x,0.6,-2),Vector3(2.5,1.2,1),Color("91694d"),room)
		for j in range(4):
			cube(Vector3(x-0.9+j*0.6,1.35,-2),Vector3(0.4,0.3,0.6),colors[j],room)
	cube(Vector3(4,0.6,3),Vector3(3,1.2,1),Color("355e65"),room)
	room.hide()
	player = Node3D.new()
	add_child(player)
	player.position = Vector3(-4,0,0)
	person(player,Color("f4b742"))
	for i in range(10):
		var n := Node3D.new()
		add_child(n)
		person(n,colors[i%4])
		walkers.append(n)
	for i in range(4):
		var n := Node3D.new()
		add_child(n)
		cube(Vector3(0,0.4,0),Vector3(1.1,0.6,2),colors[i],n)
		cube(Vector3(0,0.85,0),Vector3(0.9,0.4,1),Color("b8dce5"),n)
		cars.append(n)
	camera = Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 68
	camera.position = player.position + Vector3(0,4,7)
	camera.current = true
	load_game()
	decorate_city()
	make_ui()
	refresh()
func person(n: Node3D,c: Color) -> void:
	cube(Vector3(0,0.65,0),Vector3(0.45,0.65,0.32),c,n)
	cube(Vector3(0,1.13,0),Vector3(0.32,0.32,0.32),Color("d6a47e"),n)
	for x in [-0.12,0.12]:
		cube(Vector3(x,0.22,0),Vector3(0.15,0.44,0.22),Color("354052"),n)
func make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud = Label.new()
	root.add_child(hud)
	hud.position = Vector2(16,10)
	hud.add_theme_font_size_override("font_size",22)
	hud.add_theme_color_override("font_color",Color.WHITE)
	hud.add_theme_color_override("font_outline_color",Color("142d39"))
	hud.add_theme_constant_override("outline_size",8)
	notice = Label.new()
	root.add_child(notice)
	notice.position = Vector2(16,43)
	notice.add_theme_color_override("font_color",Color.WHITE)
	notice.add_theme_constant_override("outline_size",6)
	joystick = Control.new()
	root.add_child(joystick)
	joystick.position = Vector2(28,350)
	joystick.size = Vector2(160,160)
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var base := Panel.new()
	joystick.add_child(base)
	base.size = Vector2(160,160)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06,0.12,0.18,0.65)
	style.set_corner_radius_all(80)
	base.add_theme_stylebox_override("panel",style)
	knob = Panel.new()
	joystick.add_child(knob)
	knob.size = Vector2(64,64)
	knob.position = Vector2(48,48)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ks := StyleBoxFlat.new()
	ks.bg_color = Color(0.95,0.78,0.38,0.9)
	ks.set_corner_radius_all(32)
	knob.add_theme_stylebox_override("panel",ks)
	panel = VBoxContainer.new()
	root.add_child(panel)
	panel.position = Vector2(730,210)
	action = add_button("Interact",interact)
	add_button("Price + $5",func(): price += 5; refresh())
	add_button("Price - $5",func(): price = maxi(15,price-5); refresh())
	add_button("End day",func(): end_day())
	add_button("More / Bank / Travel",open_menu)
	add_button("Save",func(): save_game(); notice.text = "Saved on device")
	status_line = Label.new()
	root.add_child(status_line)
	status_line.position = Vector2(16,72)
	status_line.add_theme_color_override("font_color",Color.WHITE)
	status_line.add_theme_constant_override("outline_size",6)
	menu = PopupMenu.new()
	root.add_child(menu)
	for t in ["Borrow $500", "Repay $500", "Deposit $100", "Withdraw $100", "Marketing $50", "Enter / exit boutique", "Travel: Virginia Beach", "Travel: Kathmandu", "Travel: Manila", "Real geography (online map)", "Restock 10 items", "Hire employee"]:
		menu.add_item(t)
	menu.id_pressed.connect(menu_action)
func add_button(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(200,44)
	panel.add_child(b)
	b.pressed.connect(cb)
	return b
func nearest() -> int:
	var best := -1
	var dist := 5.0
	for i in range(sites.size()):
		var d := player.position.distance_to(sites[i])
		if d < dist:
			dist = d
			best = i
	return best
func _process(dt: float) -> void:
	clock += dt
	var v := direction + Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var next := player.position + Vector3(v.x,0,v.y).limit_length(1)*dt*5
	next.x = clampf(next.x,-15,15)
	next.z = clampf(next.z,-28,28)
	if not interior and absf(next.x)>4.5 and absf(next.z)>16.5:
		next.x = clampf(next.x,-4.5,4.5)
	var blocked := false
	for p in sites:
		if not interior and absf(next.x-p.x)<2.9 and absf(next.z-p.z)<2.2:
			blocked = true
	if not blocked:
		player.position = next
	if v.length() > 0.1:
		player.rotation.y = atan2(-v.x,-v.y)
	camera.position = camera.position.lerp(player.position + Vector3(0,4.8,8), minf(dt*8,1.0))
	camera.look_at(player.position + Vector3(0,1.1,-2))
	for i in range(walkers.size()):
		walkers[i].position = Vector3(2.8 if i%2==0 else -2.8,0,fposmod(clock*(0.8+i*0.03)+i*3,28)-14)
	for i in range(cars.size()):
		cars[i].position = Vector3(0.9 if i%2==0 else -0.9,0,fposmod(clock*3+i*8,30)-15)
	if interior:
		player.position.x = clampf(player.position.x,-6,6)
		player.position.z = clampf(player.position.z,-5,5)
		action.text = "Serve customer"
		action.disabled = false
		return
	var idx := nearest()
	action.text = "Interact: "+names[idx] if idx>=0 else "Walk near a shop"
	action.disabled = idx<0
func interact() -> void:
	if interior:
		if stock > 0:
			stock -= 1
			cash += price
			total_sales += 1
			notice.text = "Customer served!"
		else: notice.text = "Out of stock. Restock from menu."
		refresh()
		save_game()
		return
	match nearest():
		0:
			cash += 120
			notice.text = "Cafe shift: earned $120; day advanced."
			end_day(false)
		1:
			if not owned:
				if cash>=1500:
					cash-=1500
					owned=true
					notice.text="Boutique purchased!"
				else: notice.text="Need $1,500 to buy boutique."
			elif not staff and cash>=300:
				cash-=300
				staff=true
				notice.text="Employee hired. Daily wage $45."
			elif stock>0:
				stock-=1
				cash+=price
				total_sales+=1
				notice.text="Served one customer."
			else: notice.text="Visit wholesale market for inventory."
		2:
			if owned and cash>=150:
				cash-=150
				stock+=10
				notice.text="Purchased 10 items for $150."
			else: notice.text="Need a boutique and $150."
		3:
			end_day()
	refresh()
	save_game()
func end_day(show_message: bool = true) -> void:
	day+=1
	var sales := mini(stock, maxi(0, 12-int(price/5.0)-int(rival/20.0)+int(reputation/10.0)) if staff else 2) if owned else 0
	stock-=sales
	total_sales+=sales
	rival = clampi(rival + randi_range(-3,4) - int(reputation/10.0),5,90)
	savings += int(savings*0.0001)
	var expenses := 20 + (45 if staff else 0) + (15 if owned else 0)
	cash+=sales*price-expenses-int(ceil(debt*0.0005))
	for i in range(3):
		if i != city and branches[i]:
			var remote_sales := mini(int(inventory[i]),4 if employees[i] else 0)
			inventory[i] -= remote_sales
			cash += remote_sales*price-15-(45 if employees[i] else 0)
			total_sales += remote_sales
	if show_message: notice.text="Daily sales $%d | Expenses $%d" % [sales*price,expenses]
	refresh()
	save_game()
func refresh() -> void:
	hud.text="DAY %d   CASH $%d   STOCK %d   PRICE $%d" % [day,cash,stock,price]
	if is_instance_valid(status_line):
		var goal := "Buy a boutique" if not owned and not branches.has(true) else ("Sell 20 items" if total_sales<20 else ("Open a second branch" if branches.count(true)+(1 if owned and not branches[city] else 0)<2 else "Reach $1M net worth"))
		status_line.text = "%s | Debt $%d | Bank $%d | Rival %d%% | %s" % [city_names[city],debt,savings,rival,goal]
	if notice.text.is_empty(): notice.text="Mission: earn $1,500 and purchase your first boutique."
func save_game() -> void:
	var f := FileAccess.open("user://empire.json",FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"cash":cash,"day":day,"stock":stock,"owned":owned,"staff":staff,"price":price,"debt":debt,"savings":savings,"city":city,"branches":branches,"inventory":inventory,"employees":employees,"total_sales":total_sales,"rival":rival,"reputation":reputation}))
func load_game() -> void:
	if not FileAccess.file_exists("user://empire.json"): return
	var data = JSON.parse_string(FileAccess.get_file_as_string("user://empire.json"))
	if data is Dictionary:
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
		decorate_city()
func open_menu() -> void:
	direction = Vector2.ZERO
	menu.popup_centered(Vector2i(340,420))
func menu_action(id: int) -> void:
	match id:
		0:
			if debt<5000:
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
			if interior or (owned and nearest()==1):
				interior=not interior
				world.visible=not interior
				room.visible=interior
				for n in walkers+cars: n.visible=not interior
				player.position=Vector3(0,0,3) if interior else Vector3(8,0,-3)
			else: notice.text="Walk to your owned boutique first."
		6,7,8:
			travel(id-6)
		9:
			var coord: Vector2=city_coords[city]
			OS.shell_open("https://www.openstreetmap.org/#map=15/%s/%s" % [coord.x,coord.y])
		10:
			var cost := int([150,90,120][city])
			if owned and cash>=cost:
				cash-=cost
				stock+=10
		11:
			if owned and not staff and cash>=300:
				cash-=300
				staff=true
	refresh()
	save_game()
func travel(target: int) -> void:
	if target==city: return
	if interior or cash<250:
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

func _input(event: InputEvent) -> void:
	if not is_instance_valid(joystick): return
	if event is InputEventScreenTouch:
		if event.pressed and stick_id == -1 and joystick.get_global_rect().has_point(event.position):
			stick_id = event.index
			move_stick(event.position)
		elif not event.pressed and event.index == stick_id:
			stick_id = -1
			direction = Vector2.ZERO
			knob.position = Vector2(48,48)
	elif event is InputEventScreenDrag and event.index == stick_id:
		move_stick(event.position)
func move_stick(p: Vector2) -> void:
	var offset := (p - joystick.global_position - Vector2(80,80)).limit_length(48)
	direction = offset / 48.0
	knob.position = Vector2(48,48) + offset
