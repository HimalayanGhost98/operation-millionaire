extends RefCounted

# Compact local axes: +X offshore, +Z south. The deck centreline meets 14th Street.
const END:=108.0
const WHITE:=Color("f3eee2")
const TIMBER:=Color("544437")
const STEEL:=Color("242831")
const GLASS:=Color("285164")
const ARCH:=preload("res://assets/coast/arch.svg")
var g
var unit:=BoxMesh.new()
var paint:=StandardMaterial3D.new()
var wood:=StandardMaterial3D.new()
var groups:={}
var overhead:Node3D

func build(game):
	g=game
	paint.vertex_color_use_as_albedo=true
	paint.roughness=.89
	wood.vertex_color_use_as_albedo=true
	wood.albedo_texture=g.surface_texture("wood")
	wood.uv1_scale=Vector3(.11,1.6,1)
	wood.roughness=.98
	overhead=Node3D.new()
	g.world.add_child(overhead)
	entrance()
	for side in [-1,1]: shops(side)
	deck()
	flush()

# Group static timbers by location for mobile culling. No per-plank nodes.
func box(p:Vector3,size:Vector3,c:Color,angle:=0.0,grain:=false):
	var key:=Vector3i(floori(p.x/16),floori(p.z/24),int(grain))
	if not groups.has(key): groups[key]=[]
	groups[key].append([Transform3D(Basis(Vector3.BACK,angle)*Basis.from_scale(size),p),c])

func flush():
	for key in groups:
		var pieces:Array=groups[key]
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=unit
		mm.instance_count=pieces.size()
		var origin:=Vector3(key.x*16,0,key.y*24)
		for i in pieces.size():
			var pose:Transform3D=pieces[i][0]
			pose.origin-=origin
			mm.set_instance_transform(i,pose)
			mm.set_instance_color(i,pieces[i][1])
		var node:=MultiMeshInstance3D.new()
		node.multimesh=mm
		node.material_override=wood if key.z else paint
		node.position=origin
		g.world.add_child(node)
	groups.clear()

func label(at:Vector3,value:String,width:float,rotation:float,tint:=WHITE,parent=null):
	var l:=Label3D.new()
	l.text=value
	l.font_size=60
	l.pixel_size=width/maxf(1,ThemeDB.fallback_font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,60).x)
	l.outline_size=2
	l.modulate=tint
	l.rotation.y=rotation
	l.position=at
	l.visibility_range_end=34
	(parent if parent else g.world).add_child(l)

func entrance():
	var arch:=MeshInstance3D.new()
	var quad:=QuadMesh.new()
	quad.size=Vector2(5.92,1.38)
	arch.mesh=quad
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=ARCH
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	arch.material_override=mat
	arch.position=Vector3(26,4.69,24)
	arch.rotation.y=-PI/2
	overhead.add_child(arch)
	label(Vector3(25.97,5.087,24),"VIRGINIA BEACH",3.34,-PI/2,Color.WHITE,overhead)
	label(Vector3(25.97,4.66,24),"FISHING PIER",2.94,-PI/2,Color.WHITE,overhead)
	for s in [-1,1]:
		box(Vector3(26.14,2.63,24+s*2.77),Vector3(.23,5.22,.23),TIMBER)
		# Open black iron gate leaves sit parallel to the rails.
		var z:float=24+s*2.32
		for i in 19:
			box(Vector3(26.2+i*.113,2.53,z),Vector3(.036,2.65,.04),STEEL)
		for y in [1.38,3.52,3.67]:
			box(Vector3(27.22,y,z),Vector3(2.16,.066,.065),STEEL)
	box(Vector3(25.53,5.52,24),Vector3(1.44,.09,.12),STEEL,-.21)
	box(Vector3(24.88,5.56,24),Vector3(.29,.24,.45),STEEL,.46)
	# Visitor window tucked against the north railing.
	var b:=Vector3(29,1.2,22.52)
	box(b+Vector3.UP*.51,Vector3(1.62,1.02,1.52),Color("33748f"))
	box(b+Vector3.UP*1.06,Vector3(1.93,.1,1.88),WHITE)
	for x in [-.73,.73]:
		for z in [-.67,.67]:
			box(b+Vector3(x,1.7,z),Vector3(.095,1.5,.095),WHITE)
	box(b+Vector3(.73,1.67,0),Vector3(.05,1.2,1.45),GLASS)
	box(b+Vector3.UP*2.46,Vector3(2.23,.16,2.09),TIMBER)
	box(b+Vector3(-1.1,2.46,0),Vector3(.12,.25,2.1),WHITE)
	label(b+Vector3(-1.17,2.46,0),"VISITOR INFORMATION",1.95,-PI/2,GLASS)
	label(b+Vector3(-.83,.6,0),"DAY PASSES",1.31,-PI/2)
	for i in 8:
		box(Vector3(23.45,.075+i*.15,19.02+.33*i),Vector3(1.7,.15,.35),TIMBER)
	for side in [-1,1]:
		for i in 4:
			box(Vector3(23.45+side*.87,.52+i*.15,19.1+.77*i),Vector3(.09,1.02+i*.3,.09),WHITE)
		var rail=g.cube(Vector3(23.45+side*.87,1.58,20.23),Vector3(.09,.09,2.94),WHITE)
		rail.rotation.x=-.46

func shops(side:int):
	var blue:=Color("55a9cc") if side<0 else Color("79bade")
	var edge:=24.+side*2.54
	var center:=edge+side*3.46
	box(Vector3(37, .57,center),Vector3(12,1.13,6.9),TIMBER)
	box(Vector3(37,1.15,center),Vector3(12.4,.1,7.1),Color("c6b29e"))
	box(Vector3(37,2.58,center),Vector3(10.7,2.76,4.84),blue)
	box(Vector3(37,4,center),Vector3(11.1,.22,5.26),WHITE)
	for i in 34:
		box(Vector3(31.85+.31*i,4.13,center),Vector3(.035,.04,5.06),Color("dedbd2"))
	for j in 4:
		var vent=g.COOLER.instantiate()
		g.world.add_child(vent)
		vent.position=Vector3(33+j*2.61,4.15,center+side*1.59)
		vent.scale=Vector3.ONE*.56
	for s in [-1,1]:
		var face:float=center+s*2.45
		box(Vector3(37,3.57,face+s*.51),Vector3(11.85,.12,1.16),WHITE)
		box(Vector3(37,3.47,face+s*1.04),Vector3(11.85,.23,.09),Color("d39492") if s==-side else WHITE)
		for i in 7:
			var x:=31.42+1.86*i
			box(Vector3(x,2.35,face+s*.95),Vector3(.08,2.34,.08),WHITE)
			if i==6: continue
			var door:bool=i==2
			box(Vector3(x+.93,2.37,face),Vector3(1.7,2.32 if door else 1.55,.08),WHITE)
			box(Vector3(x+.93,2.37,face+s*.05),Vector3(1.56,2.19 if door else 1.42,.06),GLASS)
			box(Vector3(x+.93,2.37,face+s*.1),Vector3(.044,2.18 if door else 1.46,.045),WHITE)
			if s==side and i%2==1:
				box(Vector3(x+.8,1.6,face+s*.55),Vector3(.7,.09,.66),TIMBER)
				box(Vector3(x+.8,1.4,face+s*.55),Vector3(.16,.4,.16),WHITE)
		if s==side:
			for y in [1.46,1.8,2.11]:
				box(Vector3(37,y,face+s),Vector3(12,.09,.09),WHITE)
	box(Vector3(31.61,3.1,center),Vector3(.14,.76,4.5),WHITE)
	label(Vector3(31.51,3.1,center),"PIER TACKLE" if side<0 else "SEAFOOD  •  GIFTS",3.83,-PI/2,GLASS)
	for s in [-1,1]:
		box(Vector3(31.59,2.11,center+s*1.06),Vector3(.1,.88,1.28),GLASS)
		box(Vector3(31.52,1.65,center+s*1.06),Vector3(.25,.08,1.42),WHITE)
	for y in [1.42,1.76,2.1]:
		box(Vector3(30.84,y,center),Vector3(.1,.12,7.06),WHITE)
	for i in 6:
		box(Vector3(30.84,1.7,center-3.5+1.4*i),Vector3(.13,1.1,.13),WHITE)
	box(Vector3(36,3.48,edge),Vector3(3.7,.45,.12),Color("165675"))
	label(Vector3(36,3.48,edge-side*.08),"BAIT  &  TACKLE" if side<0 else "OCEAN GRILL",3.26,0 if side<0 else PI)
func deck():
	pass
