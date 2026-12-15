extends RefCounted

var g
var builder
var footprints:Array[MeshInstance3D]=[]
var step_index:=0
var guests:Array[Node3D]=[]
var birds:Array[Node3D]=[]
var shade_material:=StandardMaterial3D.new()
var seed_rng:=RandomNumberGenerator.new()
var cyclist:Node3D
var visitor_timer:=0.
var rack_bikes:Array[Node3D]=[]

func elevation(x:float,z:float)->float:
	if x<=24.35 or x>=40: return 0.
	var base:=.095*(1.-smoothstep(26.,40.,x))
	var crest:=1.-smoothstep(.1,2.95,absf(x-27.5-.62*sin(z*.4)))
	var paths:=smoothstep(1.5,3.7,absf(z-roundf(z/12.)*12.))
	var protected:=smoothstep(3.,6.,absf(z-24.))
	return base+crest*paths*protected*(.5+.22*sin(z*.61)+.1*sin(z*1.9))

func build(game):
	g=game
	builder=g.pier
	seed_rng.seed=1415
	the_sand()
	shade_material.vertex_color_use_as_albedo=true
	shade_material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var palette:=[Color("d45f49"),Color("286c96"),Color("269784"),Color("ecab38")]
	for i in 32:
		var z:=180.-12*i
		if absf(z-24)>12:
			var x:=seed_rng.randf_range(31.,37.3)
			parasol(Vector3(x,0,z+2.4),palette[(i*7)%4])
			if i%3==1: parasol(Vector3(x+2.2,0,z-1.4),palette[(i+2)%4])
		if i%5==1 and z!=24: tower(z+2)
		if i%3==1:
			# Split litter and recycling barrels beside the pedestrian path.
			for s in [-1,1]:
				var p:=Vector3(23.73,.59,z+s*.31+2.75)
				builder.box(p,Vector3(.46,.91,.49),Color("375268") if s<0 else Color("287167"))
				builder.box(p+Vector3.UP*.47,Vector3(.5,.075,.52),Color("c8d6ce"))
				builder.box(p+Vector3.UP*.52,Vector3(.29,.035,.32),Color("26373d"))
			var bike=g.bike_rack[i%4].duplicate()
			g.world.add_child(bike)
			bike.position=Vector3(18.77,.12,z+3)
			bike.rotation.y=.44
			rack_bikes.append(bike)
			builder.box(Vector3(18.78,.61,z+3),Vector3(.055,.06,1.58),Color("425361"))
			for d in [-.72,.72]:
				builder.box(Vector3(18.78,.34,z+3+d),Vector3(.055,.58,.055),Color("425361"))
		if absf(z-24)>7:
			for tuft in 5:
				var x:=seed_rng.randf_range(26.1,28.6)
				var zz:=z-3.6-.91*tuft
				var y:=elevation(x,zz)
				for leaf in 4:
					var offset:=seed_rng.randf_range(-.26,.26)
					builder.box(Vector3(x+offset,y+.13,zz+leaf*.09),Vector3(.046,.49,.043),Color("82834b") if leaf%2 else Color("a6a263"),-offset*3.1)
	for z in [5.,-70.,92.]: volleyball(z)
	builder.flush()
	for i in 16:
		var m=g.rounded(Vector3.ZERO,Vector3(.108,.012,.235),Color("aa8e6e"),g.world)
		m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.hide()
		footprints.append(m)
	for i in 8:
		var guest:=Node3D.new()
		g.world.add_child(guest)
		g.person(guest,i%2==0)
		var on_deck:=i<3
		guest.position=Vector3(67.+i*13.,2.32,25.15 if i%2==0 else 22.85) if on_deck else Vector3(36+i%3,0.,[-40.,-3.,11.,39.,44.,5.,-80.,93.][i])
		guest.rotation.y=PI if on_deck and i%2==0 else (0. if on_deck else -PI/2)
		guest.hide()
		guests.append(guest)
	cyclist=Node3D.new()
	g.world.add_child(cyclist)
	var bike=g.bike_rack[1].duplicate()
	cyclist.add_child(bike)
	bike.position=Vector3.ZERO
	bike.rotation.y=PI
	g.person(cyclist,true)
	cyclist.get_node("Resident").position.y=.36
	cyclist.get_node("Resident/AnimationPlayer").play("Driving")
	for i in 4:
		var bird:=Node3D.new()
		g.world.add_child(bird)
		g.rounded(Vector3.ZERO,Vector3(.14,.14,.39),Color("e6e8e0"),bird)
		for s in [-1,1]:
			var wing=g.cube(Vector3(s*.25,.08,0),Vector3(.51,.035,.165),Color("f6f3ef"),bird)
			wing.rotation.z=s*.34
			g.cube(Vector3(.57*s,-.08,0),Vector3(.26,.027,.095),Color("53616a"),wing).position=Vector3(.35*s,-.065,0)
			wing.get_child(0).rotation.z=-.55*s
		birds.append(bird)

func the_sand():
	var mat:=StandardMaterial3D.new()
	mat.albedo_texture=g.surface_texture("sand")
	mat.albedo_color=Color("e8d2a0")
	mat.roughness=1
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	for chunk in 9:
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(mat)
		for j in 49:
			for i in 18:
				var x:=23.5+float(i)*.98
				var z:float=-216+48*chunk+j
				st.set_uv(Vector2(x,z)*.52)
				st.add_vertex(Vector3(x,elevation(x,z),z))
				if i*j>0:
					var k:=j*18+i
					for offset in [-19,0,-1,-19,-18,0]: st.add_index(k+offset)
		st.generate_normals()
		var beach:=MeshInstance3D.new()
		beach.mesh=st.commit()
		beach.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.world.add_child(beach)

func parasol(p:Vector3,c:Color):
	builder.box(p+Vector3.UP*.94,Vector3(.052,1.88,.052),Color("ece4d5"))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(shade_material)
	for i in 12:
		var a:=i*TAU/12.
		var b:=(i+1)*TAU/12.
		var left:=Vector3(cos(a),0,sin(a))
		var right:=Vector3(cos(b),0,sin(b))
		var mid:=Vector3(cos((b+a)/2.),0,sin((a+b)/2.))
		var u:=Vector3.UP
		var edge:=[u*2.16,left*.74+u*2.,right*.74+u*2.,left*1.21+u*1.67,right*1.21+u*1.67,mid*1.19+u*1.52]
		st.set_color(c if i%2 else Color("fff6dd"))
		for k in [0,1,2,1,3,4,1,4,2,3,5,4]: st.add_vertex(edge[k])
	st.generate_normals()
	var shade:=MeshInstance3D.new()
	shade.mesh=st.commit()
	g.world.add_child(shade)
	shade.position=p
	shade.visibility_range_end=48
	for d in [-.62,.62]:
		builder.box(p+Vector3(.39,.32,d),Vector3(1.24,.094,.52),c)
		builder.box(p+Vector3(-.4,.55,d),Vector3(.77,.094,.52),c,-.78)
		for leg in [-.12,.78]:
			builder.box(p+Vector3(leg,.16,d),Vector3(.05,.32,.48),Color("efeee4"))

func tower(z:float):
	var base:=Vector3(38.,0,z)
	var red:=Color("c74938")
	var white:=Color("fff4df")
	for x in [-.64,.64]:
		for side in [-1,1]:
			builder.box(base+Vector3(x,.94,side*.68),Vector3(.11,1.98,.11),white,x*.29)
			builder.box(base+Vector3(x,2.55,side*.68),Vector3(.061,1.6,.061),white)
	builder.box(base+Vector3.UP*1.84,Vector3(1.83,.19,1.8),white)
	builder.box(base+Vector3.UP*3.36,Vector3(2.18,.14,2.06),red,-.09)
	builder.box(base+Vector3(.71,2.18,0),Vector3(.07,.48,1.51),red)
	builder.box(base+Vector3(-.43,2.09,0),Vector3(.39,.38,1.04),white)
	for i in 6:
		builder.box(base+Vector3(-1.66+i*.15,.18+i*.28,0),Vector3(.23,.081,.78),white)
	for side in [-1,1]:
		builder.box(base+Vector3(-1.22,.99,side*.41),Vector3(.081,2.23,.081),red,-.46)
		builder.box(base+Vector3(0,2.17,side*.68),Vector3(1.45,.4,.068),red)
	builder.label(base+Vector3(.76,2.18,0),"LIFEGUARD",1.33,PI/2)

func volleyball(z:float):
	var white:=Color("fef7e6")
	for s in [-1,1]:
		builder.box(Vector3(34+s*3,1.25,z),Vector3(.081,2.52,.081),Color("e29438"))
	for i in 5:
		builder.box(Vector3(34,1.55+i*.19,z),Vector3(6,.024 if i<4 else .081,.024),white)
	for i in 25:
		builder.box(Vector3(31+i*.25,1.93,z),Vector3(.017,.76,.017),white)
	g.rounded(Vector3(35,.185,z+1.4),Vector3.ONE*.32,Color("f3c55d"),g.world)

func print_step():
	var p:Vector3=g.player.position
	if p.x<25 or p.x>44.5 or g.interior or p.y>1 or absf(p.z-24.)<2.8: return
	var m:=footprints[step_index]
	m.position=p+g.player.basis.x*(.095 if step_index%2 else -.095)
	m.position.y=elevation(m.position.x,m.position.z)+.018
	m.rotation.y=g.player.rotation.y
	m.show()
	step_index=(step_index+1)%footprints.size()

func tick(dt):
	if g.interior: return
	var p:Vector3=g.player.position
	visitor_timer-=dt
	if visitor_timer<0:
		visitor_timer=.21
		for bike in rack_bikes: bike.visible=bike.position.distance_squared_to(p)<484
		var cold:bool=int((g.day-1)/30.)%4==0
		for i in guests.size():
			var n:=guests[i]
			n.visible=(i%2==0 or not cold) and g.market_event!=2 and p.distance_squared_to(n.position)<(576. if g.graphics_mode==0 else 1600.)
		cyclist.visible=g.market_event!=2 and absf(cyclist.position.z-24)>3. and absf(p.x-20.)<29 and absf(cyclist.position.z-p.z)<26
	cyclist.position=Vector3(19.78,.15,fposmod(51.-g.clock*3.6+192.,372.)-192.)
	for i in birds.size():
		var a:float=g.clock*.27+i
		var b:=birds[i]
		b.position=Vector3(43.+cos(a)*8,5.9+i*.46+sin(2*a),23.+sin(a)*14)
		b.rotation.y=-a+PI
		b.visible=b.position.distance_squared_to(p)<1800.
