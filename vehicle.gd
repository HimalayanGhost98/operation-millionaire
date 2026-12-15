extends RefCounted

# Local forward is -Z. Bake all trim into one vertex-coloured body surface.
const PAINT := ["c74432","188581","f1ae28","ece7db","225599"]
const BLACK := Color("151c26")
const GLASS := Color("304c62")
const ALLOY := Color("bccbd2")
static var bodies := {}
static var axle: ArrayMesh
var surface := SurfaceTool.new()

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,color: Color,outward: Vector3) -> void:
	var normal := (b-a).cross(c-a).normalized()
	var flip := normal.dot(outward)<0
	surface.set_normal(-normal if flip else normal)
	surface.set_color(color)
	for vertex in ([a,b,c,a,c,d] if flip else [a,c,b,a,d,c]):
		surface.add_vertex(vertex)

func box(center: Vector3,size: Vector3,color: Color) -> void:
	var half := size*0.5
	for axis in 3:
		var u := Vector3.ZERO
		var v := Vector3.ZERO
		u[(axis+1)%3] = half[(axis+1)%3]
		v[(axis+2)%3] = half[(axis+2)%3]
		for side in [-1,1]:
			var normal := Vector3.ZERO
			normal[axis] = side
			var p := center+normal*half
			quad(p-u-v,p+u-v,p+u+v,p-u+v,color,normal)

func band(bottom: Vector3,top: Vector3,front: Color,side: Color) -> void:
	# Each section stores half-width, height and half-length.
	for signum in [-1.0,1.0]:
		var a := Vector3(bottom.x,bottom.y,signum*bottom.z)
		var b := Vector3(top.x,top.y,signum*top.z)
		quad(a,a*Vector3(-1,1,1),b*Vector3(-1,1,1),b,front,Vector3(0,0,signum))
		a = Vector3(signum*bottom.x,bottom.y,bottom.z)
		b = Vector3(signum*top.x,top.y,top.z)
		quad(a,a*Vector3(1,1,-1),b*Vector3(1,1,-1),b,side,Vector3(signum,0,0))

func finish() -> ArrayMesh:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.roughness = 0.39
	mat.metallic = 0.18
	surface.set_material(mat)
	surface.index()
	return surface.commit()

func body(index: int) -> ArrayMesh:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paint := Color(PAINT[index])
	var wagon := index == 1 or index == 3
	var roof := 1.18 if wagon else 1.05
	var rear := 1.17 if wagon else 0.92
	var back := 1.03 if wagon else 0.56
	var low := Vector3(0.57,0.24,1.28)
	var belt := Vector3(0.64,0.52,1.39)
	var hood := Vector3(0.58,0.67,1.29)
	band(low,belt,paint.darkened(0.12),paint)
	band(belt,hood,paint,paint.lightened(0.08))
	box(Vector3(0,0.66,0),Vector3(1.16,0.025,2.58),paint)
	box(Vector3(0,0.235,0),Vector3(1.16,0.08,2.53),BLACK)
	# Raked windscreen, rear glass and split side windows.
	for s in [-1.0,1.0]:
		var z := -0.79 if s<0 else rear
		var top_z := -0.34 if s<0 else back
		quad(Vector3(-0.56,0.67,z),Vector3(0.56,0.67,z),Vector3(0.46,roof,top_z),Vector3(-0.46,roof,top_z),GLASS,Vector3(0,0,s))
		var a := Vector3(s*0.56,0.67,-0.79)
		var b := Vector3(s*0.56,0.67,rear)
		var c := Vector3(s*0.46,roof,back)
		var d := Vector3(s*0.46,roof,-0.34)
		var normal := Vector3(s,0,0)
		quad(a,b,c,d,paint,normal)
		for limits in [Vector2(0.055,0.512),Vector2(0.55,0.92)]:
			var offset := normal*0.005
			quad(a.lerp(b,limits.x)+offset,a.lerp(b,limits.y)+offset,d.lerp(c,limits.y)+offset,d.lerp(c,limits.x)+offset,GLASS,normal)
		box(Vector3(s*0.63,0.74,-0.53),Vector3(0.17,0.08,0.12),BLACK)
		box(Vector3(s*0.61,0.61,0.02),Vector3(0.026,0.026,0.14),ALLOY)
		box(Vector3(s*0.62,0.34,0),Vector3(0.025,0.055,1.12),BLACK)
		box(Vector3(s*0.423,0.543,-1.37),Vector3(0.32,0.102,0.062),Color("fff6ca"))
		box(Vector3(s*0.438,0.55,1.36),Vector3(0.32,0.12,0.09),Color("dc192c"))
		box(Vector3(s*0.49,0.56,1.41),Vector3(0.15,0.035,0.015),Color("ff9570"))
	box(Vector3(0,roof,(back-0.34)/2),Vector3(0.94,0.055,back+0.36),paint)
	box(Vector3(0,0.46,-1.38),Vector3(0.53,0.21,0.06),BLACK)
	for y in [0.415,0.48,0.545]:
		box(Vector3(0,y,-1.415),Vector3(0.49,0.014,0.012),ALLOY)
	box(Vector3(0,0.45,1.385),Vector3(0.29,0.105,0.024),Color("f2ecde"))
	return finish()

func wheels() -> ArrayMesh:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0,1.0]:
		var hub := Vector3(s*0.68,0,0)
		var depth := Vector3(s*0.17,0,0)
		for i in 20:
			var a := Vector3(0,cos(i*PI/10),sin(i*PI/10))*0.245
			var b := a.rotated(Vector3.RIGHT,PI/10)
			quad(hub+a,hub+b,hub+b-depth,hub+a-depth,BLACK,a+b)
			quad(hub+a,hub+b,hub+b*0.68,hub+a*0.68,BLACK,hub)
			quad(hub+a*0.68,hub+b*0.68,hub+b*0.56,hub+a*0.56,ALLOY,hub)
			quad(hub+a*0.56,hub+b*0.56,hub+b*0.21,hub+a*0.21,ALLOY if i%4==0 else BLACK,hub)
		box(hub,Vector3(0.025,0.105,0.105),ALLOY)
	return finish()

func build(index: int) -> MeshInstance3D:
	if not bodies.has(index): bodies[index] = body(index)
	if not axle: axle = wheels()
	var car := MeshInstance3D.new()
	car.mesh = bodies[index]
	for z in [-0.88,0.88]:
		var wheels_node := MeshInstance3D.new()
		wheels_node.mesh = axle
		wheels_node.position = Vector3(0,0.305,z)
		car.add_child(wheels_node)
	return car

static func roll(car: Node3D, distance: float) -> void:
	for pair in car.get_children():
		pair.rotate_x(-distance/0.245)
