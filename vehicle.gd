extends RefCounted

const FINISH := preload("res://auto_finish.gdshader")
static var finish: ShaderMaterial
const MODELS := [
	preload("res://assets/kenney/sedan.glb"),
	preload("res://assets/kenney/suv.glb"),
	preload("res://assets/kenney/sedan-sports.glb"),
	preload("res://assets/kenney/truck.glb"),
	preload("res://assets/kenney/van.glb"),
	preload("res://assets/kenney/taxi.glb")
]
const NAMES := ["Sedan","SUV","Sport","Pickup","Cargo van","Taxi","Motorcycle"]
const COST := [800,2400,7800,3300,4500,1850,1250]
const MAX_SPEED := [13,12,19,12,10,14,16]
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
				shell.set_color(Color("212737") if row in [2,3] and j<6 else Color("be3724"))
				for point in [previous[j],ring[j],ring[nxt],previous[j],ring[nxt],previous[nxt]]: shell.add_vertex(point)
		previous=ring
	shell.generate_normals()
	var fairing:=part(bike,shell.commit(),Vector3.ZERO,Color.WHITE)
	var paint:=fairing.material_override as StandardMaterial3D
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

func build(index: int) -> Node3D:
	var car := Node3D.new()
	var model := motorcycle() if index==BIKE else MODELS[index].instantiate() as Node3D
	car.add_child(model)
	model.rotation.y = PI
	model.position.y = 0.065
	model.scale = Vector3.ONE*0.91
	var wheels := []
	for n in model.get_children():
		if n.name.begins_with("wheel-"):
			wheels.append(n)
			n.set_meta("rest",n.basis)
	car.set_meta("wheels",wheels)
	car.set_meta("angle",0.0)
	var lens := BoxMesh.new()
	lens.size = Vector3(0.35,0.048,0.055)
	var stop := part(car,lens,Vector3(0,0.72,1.16),Color.RED)
	stop.name = "Brake"
	if index!=BIKE:
		var body := model.get_node("body") as MeshInstance3D
		if not finish:
			finish=ShaderMaterial.new()
			finish.shader=FINISH
			finish.set_shader_parameter("palette",body.mesh.surface_get_material(0).albedo_texture)
		body.material_override=finish
		stop.position.z = -0.91*(body.position.z+body.get_aabb().position.z)
	else:
		stop.position = Vector3(0,0.82,0.86)
	var mat := stop.material_override as StandardMaterial3D
	mat.emission_enabled = true
	mat.emission = Color("ff1505")
	mat.emission_energy_multiplier = 3.0
	stop.hide()
	return car

static func roll(car: Node3D, distance: float, steer: float = 0.0, braking: bool = false) -> void:
	var angle := fposmod(float(car.get_meta("angle"))+distance/0.273,TAU)
	car.set_meta("angle",angle)
	for wheel in car.get_meta("wheels"):
		var turn := steer if wheel.name.begins_with("wheel-front") else 0.0
		wheel.basis = Basis(Vector3.UP,turn)*Basis(Vector3.RIGHT,angle)*wheel.get_meta("rest")
	car.get_node("Brake").visible = braking
