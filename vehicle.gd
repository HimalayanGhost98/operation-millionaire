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
	for item in [[0.5,0.05,0.48,0.55,1.08,"26293a"],[0.82,0.23,0.5,0.38,0.75,"cd3925"],[0.82,-0.43,0.42,0.17,0.86,"251f29"],[1.12,0.47,0.87,0.065,0.07,"414553"],[0.97,0.73,0.22,0.2,0.13,"fff1b6"]]:
		var shape := BoxMesh.new()
		shape.size = Vector3(item[2],item[3],item[4])
		part(bike,shape,Vector3(0,item[0],item[1]),Color(item[5]))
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
