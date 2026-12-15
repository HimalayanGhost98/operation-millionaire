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
	for handle in [-.12,.12]:
		box(Vector3(36.07+handle,2.24,edge-side*.031),Vector3(.05,.46,.045),Color("83edc7"))
	label(Vector3(36,3.48,edge-side*.08),"BAIT  &  TACKLE" if side<0 else "OCEAN GRILL",3.26,0 if side<0 else PI)
func level(x:float)->float:
	if x<22.35: return 0.
	if x<24: return (x-22.35)*1.2/1.65
	return 1.2+clampf((x-43)*.14,0.,1.12)

func width(x:float)->float:
	if x<43: return 2.56
	if x>103: return 3.1
	return 1.76

func deck():
	var rng:=RandomNumberGenerator.new()
	rng.seed=1405
	for i in range(7):
		box(Vector3(22.47+.236*i,.086+i*.1714,24),Vector3(.24,.172,4.98),Color("988472"),0.,true)
	for i in 420:
		var x:=24.1+i*.2
		var w:=width(x)
		var angle:float=.139 if x>43 and x<51 else 0.
		var color:=Color("b39d86").lerp(Color("897867"),rng.randf())
		box(Vector3(x,level(x)-.046,24),Vector3(.198,.095,w*2),color,angle,true)
	for i in 42:
		var x:=24.+i*2
		var w:=width(x+.4)
		var h:=level(x)
		var slope:=atan((level(x+2)-h)*.5)
		var y:=(h+level(x+2))*.5
		var length:=2./cos(slope)
		var trim:=WHITE if x<44 else Color("67584a")
		box(Vector3(x+1,y-.2,24),Vector3(length,.22,w*1.96),TIMBER,slope)
		for s in [-1,1]:
			var z:float=24+s*(w-.09)
			box(Vector3(x+1,y-.25,z),Vector3(length,.4,.16),TIMBER,slope)
			if x<30 or x>=44:
				if not (x==24 and s<0):
					box(Vector3(x,h+.49,z),Vector3(.14,1.14,.15),trim)
					for rail in [.32,.67,1.]:
						box(Vector3(x+1,y+rail,z),Vector3(length,.118,.105 if rail<1 else .21),trim,slope)
			if i%2==0:
				box(Vector3(x,h*.5-.46,z),Vector3(.26,h+.86,.27),TIMBER)
				box(Vector3(x+.45,h*.5-.39,z),Vector3(.135,h+1.01,.155),Color("423b36"),.31)
				box(Vector3(x,h-.41,24),Vector3(.29,.25,w*2),Color("564537"))
			if x==44 or x==104:
				box(Vector3(x,h+.5,24+s*(w+.27 if x==44 else 2.35)),Vector3(.12,1.,.82 if x==44 else 1.4),trim)
		if i%5==2 and x>43:
			box(Vector3(x,h+1.84,25.6),Vector3(.085,3.8,.085),STEEL)
			box(Vector3(x,h+3.72,25.26),Vector3(.08,.08,.77),STEEL)
			box(Vector3(x,h+3.57,24.93),Vector3(.33,.16,.36),STEEL)
			g.lamps.append(g.cube(Vector3(x,h+3.46,24.93),Vector3(.28,.09,.32),Color("fff1ba")))
		if i%6==3 and x>=54:
			var p:=Vector3(x,h,25.24)
			box(p+Vector3.UP*.45,Vector3(1.45,.08,.38),Color("957761"))
			for offset in [-.53,.53]:
				box(p+Vector3(offset,.2,0),Vector3(.08,.4,.32),STEEL)
			g.shore.seats.append(p)
			box(p+Vector3(0,.94,-2.71),Vector3(.95,.07,.41),Color("b6a993"))
			for offset in [-.29,.29]:
				box(p+Vector3(offset,.48,-2.71),Vector3(.06,.92,.06),STEEL)
	for y in [.32,.67,1.0]:
		box(Vector3(107.88,2.32+y,24),Vector3(.14,.13,6.2),TIMBER)
	for z in [21,23,25,27]:
		box(Vector3(107.88,1.29,z),Vector3(.2,4.26,.21),TIMBER)
	for s in [-1,1]:
		if s>0:
			for y in [.38,.72,1.0]:
				box(Vector3(23.2,y+.6,26.42),Vector3(2.12,.105,.1),WHITE,.63)
		g.obstacles.append(Rect2(30.6,14.2 if s<0 else 26.37,12.85,7.45))

func move(p:Vector3,n:Vector3)->Vector3:
	# Keep the deck and dry sand as separate traversable areas joined by stairs.
	n.x=clampf(n.x,-30.,END-.42)
	var pier:bool=p.x>=24.35 and absf(p.z-24)<3.12 and (p.y>1.0 or p.x>46.)
	if pier:
		var limit:=minf(width(n.x+.02),width(n.x-.02))-.32
		if n.x>=43 and n.x<=44.3: limit=1.4
		if n.x>=102.8 and n.x<=104.25: limit=1.4
		n.z=clampf(n.z,24-limit,24+limit)
		if n.x>28 and n.x<30.1: n.z=maxf(n.z,23.62)
		if n.x>=104 and p.x>=104 and absf(p.z-24)>1.44 and n.x<104.26:
			n.z=clampf(n.z,22.56,25.44)
	elif n.x>24.36:
		if absf(n.z-24)<2.83:
			if p.x<=24.36 and absf(p.z-24)<2.23:
				n.z=clampf(n.z,21.8,26.2)
			elif absf(p.z-24)>=2.83:
				n.z=24+signf(p.z-24)*2.83
			else: n.x=24.35
		if absf(n.z-24)>2.25: n.x=minf(n.x,45.75)
	if n.x>=22.58 and n.x<=24.35 and n.z>=18.88 and n.z<=21.78:
		n.y=clampf((n.z-18.9)*.44,0.,1.2)
	elif absf(n.z-24)<2.5 or (pier and n.x>103): n.y=level(n.x)
	else: n.y=0
	return n
