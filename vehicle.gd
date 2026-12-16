extends RefCounted

const FINISH := preload("res://auto_finish.gdshader")
static var finish: ShaderMaterial
const MODELS := [
	preload("res://assets/kenney/sedan.glb"),
	preload("res://assets/kenney/suv.glb"),
	preload("res://assets/kenney/sedan-sports.glb"),
	preload("res://assets/kenney/truck.glb"),
	preload("res://assets/kenney/van.glb"),
	preload("res://assets/kenney/taxi.glb"), null, preload("res://assets/kenney/hatchback.glb"),preload("res://assets/kenney/sedan.glb")
]
const FLEET=preload("res://assets/motors/fleet.glb")
const PAINT=preload("res://coachwork.gdshader")
const NAMES := ["Sedan","SUV","Sport GT","Pickup","Cargo van","Taxi","Motorcycle","Hatchback","Executive"]
const SHELLS:=["Touring","SUV","GT","Pickup","Van","Taxi","","Compact","Executive"]
const DEFAULT_PAINT:=["2a6190","e8e4dc","c72537","802b30","e2e8ec","eca323","db4129","2f9882","242e42"]
const TRACK:=[.82,.88,.976,.89,.89,.82,.1,.749,.851]
const AXLE:=[1.382,1.45,1.4,1.54,1.597,1.371,.78,1.161,1.525]
const RADIUS:=[.348,.39,.384,.394,.385,.35,.3,.317,.356]
static var meshes:={}

const COST := [800,2400,7800,3300,4500,1850,1250,625,16200]
const MAX_SPEED := [17,16,24,15,14,17,21,16,22]
const BIKE := 6

func part(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.32
	n.mesh = mesh
	n.material_override = mat
	n.position = pos
	parent.add_child(n)
	return n

func motorcycle() -> Node3D:
	var bike := Node3D.new()
	for end in [-1,1]:
		var pivot := Node3D.new()
		bike.add_child(pivot)
		pivot.name = "wheel-front" if end==1 else "wheel-back"
		pivot.position = Vector3(0,0.30,0.78*end)
		var tire := TorusMesh.new()
		tire.inner_radius = 0.17
		tire.outer_radius = 0.30
		tire.rings = 16
		tire.ring_segments = 8
		part(pivot,tire,Vector3.ZERO,Color("161922")).rotation.z = PI/2
		var hub := CylinderMesh.new()
		hub.top_radius = 0.185
		hub.bottom_radius = 0.185
		hub.height = 0.09
		hub.radial_segments = 16
		part(pivot,hub,Vector3.ZERO,Color("76838e")).rotation.z = PI/2
		for side in [-1,1]:
			var fork := BoxMesh.new()
			fork.size = Vector3(0.045,0.79,0.06)
			part(bike,fork,Vector3(side*0.10,0.61,end*0.60),Color("495466")).rotation.x = -end*0.5
	# Change cross-section along the bike to form a tapered tank and tail.
	var shell:=SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile:=[[ -.91,.87,.071,.07],[-.72,.82,.172,.10],[-.35,.77,.199,.11],[-.1,.74,.21,.124],[.12,.78,.253,.209],[.34,.8,.244,.23],[.55,.78,.126,.135]]
	var previous: Array[Vector3]=[]
	for row in range(profile.size()):
		var ring: Array[Vector3]=[]
		var values:Array=profile[row]
		for j in 12:
			var a:=TAU*j/12.
			ring.append(Vector3(values[2]*cos(a),values[1]+values[3]*sin(a),values[0]))
		if row>0:
			for j in 12:
				var nxt:=(j+1)%12
				shell.set_color(Color("212737") if row in [2,3] and j<6 else Color.WHITE)
				for point in [previous[j],ring[j],ring[nxt],previous[j],ring[nxt],previous[nxt]]: shell.add_vertex(point)
		previous=ring
	shell.generate_normals()
	var fairing:=part(bike,shell.commit(),Vector3.ZERO,Color.WHITE)
	fairing.name="Fairing"
	var paint:=fairing.material_override as StandardMaterial3D
	paint.albedo_color=Color("be3724")
	paint.vertex_color_use_as_albedo=true
	paint.cull_mode=BaseMaterial3D.CULL_DISABLED
	paint.metallic=.32
	var motor:=CylinderMesh.new()
	motor.height=.39
	motor.top_radius=.235
	motor.bottom_radius=.235
	motor.radial_segments=14
	part(bike,motor,Vector3(0,.49,.01),Color("303545")).rotation.z=PI*.5
	var pipe:=CylinderMesh.new()
	pipe.height=.85
	pipe.top_radius=.055
	pipe.bottom_radius=.072
	for s in [-1,1]:
		part(bike,pipe,Vector3(s*.204,.38,-.43),Color("9ba5a6")).rotation.x=1.8
	part(bike,pipe,Vector3(0,1.1,.48),Color("292d34")).rotation.z=PI*.5
	var lens:=SphereMesh.new()
	lens.radius=.114
	lens.height=.211
	lens.radial_segments=14
	lens.rings=6
	var headlamp:=part(bike,lens,Vector3(0,1,.666),Color("fff2ba"))
	var glow:=headlamp.material_override as StandardMaterial3D
	glow.emission_enabled=true
	glow.emission=Color("fff2ba")
	return bike

static func load_fleet():
	if not meshes.is_empty(): return
	var root=FLEET.instantiate()
	for m in root.get_children(): meshes[str(m.name)]=m.mesh
	root.free()

func build(index:int,detail:=true)->Node3D:
	load_fleet()
	var car:=Node3D.new()
	var model:=motorcycle() if index==BIKE else Node3D.new()
	model.name="Frame"
	car.add_child(model)
	model.rotation.y=PI
	model.position.y=.065
	var ratio:=.86 if index!=BIKE else .91
	model.scale=Vector3.ONE*ratio
	var wheels:=[]
	var mat:=ShaderMaterial.new()
	mat.shader=PAINT
	mat.set_shader_parameter("lacquer",Color(DEFAULT_PAINT[index]))
	car.set_meta("paint",mat)
	car.set_meta("type",index)
	car.set_meta("radius",RADIUS[index]*ratio)
	if index==BIKE:
		for n in model.get_children():
			if n.name.begins_with("wheel-"): wheels.append(n)
	else:
		var body:=MeshInstance3D.new()
		body.mesh=meshes[SHELLS[index]]
		body.material_override=mat
		body.name="Body"
		model.add_child(body)
		for side in [-1,1]:
			for end in [1,-1]:
				var pivot:=MeshInstance3D.new()
				pivot.mesh=meshes.Alloy
				pivot.material_override=mat
				pivot.name=("wheel-front" if end==1 else "wheel-back")+str(side)
				model.add_child(pivot)
				if side<0: pivot.rotation.y=PI
				pivot.position=Vector3(side*TRACK[index],RADIUS[index],end*AXLE[index])
				pivot.scale=Vector3(.83,1.,1.)*float(RADIUS[index])/.384
				pivot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				wheels.append(pivot)
		if not detail:
			var distant=MODELS[index].instantiate()
			distant.name="Distant"
			car.add_child(distant)
			distant.rotation.y=PI
			distant.scale=Vector3(.98,.98,1.24)
			distant.position.y=.062
			distant.hide()
			if not finish:
				finish=ShaderMaterial.new()
				finish.shader=FINISH
				finish.set_shader_parameter("palette",distant.get_node("body").mesh.surface_get_material(0).albedo_texture)
			distant.get_node("body").material_override=finish
	for wheel in wheels: wheel.set_meta("rest",wheel.basis)
	car.set_meta("wheels",wheels)
	car.set_meta("angle",0.)
	var lens:=BoxMesh.new()
	lens.size=Vector3(.31,.044,.042)
	var stop:=part(car,lens,Vector3(0,.75,.86),Color.RED)
	stop.name="Brake"
	if index!=BIKE:
		var bounds:AABB=meshes[SHELLS[index]].get_aabb()
		stop.position=Vector3(0,.69,-bounds.position.z*ratio)
		if index==2: stop.position=Vector3(0,.89,1.51)
	var led:=stop.material_override as StandardMaterial3D
	led.emission_enabled=true
	led.emission=Color("ff1505")
	led.emission_energy_multiplier=3.
	stop.hide()
	return car

static func detail_level(car:Node3D,close:bool):
	var proxy=car.get_node_or_null("Distant")
	if not proxy or proxy.visible!=close: return
	proxy.visible=not close
	car.get_node("Frame").visible=close

static func roll(car:Node3D,distance:float,steer:=0.,braking:=false):
	var angle:=fposmod(float(car.get_meta("angle"))+distance/float(car.get_meta("radius")),TAU)
	car.set_meta("angle",angle)
	for wheel in car.get_meta("wheels"):
		var turn:=steer if wheel.name.begins_with("wheel-front") else 0.
		wheel.basis=Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,angle)*wheel.get_meta("rest")
	var light=car.get_node("Brake")
	if light.visible!=braking:
		light.visible=braking
		car.get_meta("paint").set_shader_parameter("stop_light",float(braking))
