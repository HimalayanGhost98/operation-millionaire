extends RefCounted

const Pose:=preload("res://angling_pose.gd")
var pose:=Pose.new()
var gear:=Node3D.new()
var pole:=Node3D.new()
var crank:=Node3D.new()
var float_root:=Node3D.new()
var trophy:=Node3D.new()
var strand:MeshInstance3D
var line_mat:=StandardMaterial3D.new()
var fish_mat:StandardMaterial3D
var actor:Node3D
var body:MeshInstance3D
var t:=0.
var pulse:=0.
var turn:=0.
var advance:=0.
var cast_origin:=Vector3.ZERO
var aim:=Vector3.ZERO
var landing:=0.
var active:=false

func build(game,character):
	actor=character
	character.get_node("Resident/Armature/Skeleton3D").add_child(pose)
	game.world.add_child(gear)
	gear.add_child(pole)
	gear.add_child(float_root)
	gear.add_child(trophy)
	var cork:=Color("cf9552")
	var carbon:=Color("233041")
	var brass:=Color("efb644")
	var silver:=Color("ceddde")
	game.cube(Vector3(0,0,.13),Vector3(.055,.055,.52),cork,pole)
	for i in 4:
		var thick:=.039-.005*i
		game.cube(Vector3(0,0,-.375-i*.55),Vector3(thick,thick,.555),carbon,pole)
		game.cube(Vector3(0,0,-.622-i*.55),Vector3(.046,.046,.054),brass,pole)
	game.cube(Vector3(0,-.075,.03),Vector3(.025,.13,.03),carbon,pole)
	game.rounded(Vector3(0,-.135,.03),Vector3(.114,.146,.15),silver,pole)
	pole.add_child(crank)
	crank.position=Vector3(-.067,-.135,.03)
	game.cube(Vector3(0,.036,0),Vector3(.024,.082,.019),brass,crank)
	game.cube(Vector3(-.041,.065,0),Vector3(.104,.028,.028),carbon,crank)
	game.rounded(Vector3.ZERO,Vector3(.13,.185,.13),Color("fa421c"),float_root)
	game.rounded(Vector3(0,-.033,0),Vector3(.136,.091,.136),Color.WHITE,float_root)
	game.cube(Vector3(0,.117,0),Vector3(.017,.121,.017),brass,float_root)
	line_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	line_mat.albedo_color=Color("d9e3d8")
	strand=game.cube(Vector3.ZERO,Vector3.ONE,Color.WHITE,gear)
	strand.material_override=line_mat
	# Lobed tail, dorsal and pectoral fins on a tapered, silver-bellied body.
	body=game.rounded(Vector3(0,-.29,0),Vector3(.17,.59,.27),Color("7297a3"),trophy)
	fish_mat=body.material_override
	game.rounded(Vector3(0,-.285,-.049),Vector3(.158,.51,.185),silver,trophy)
	for side in [-1,1]:
		var tail=game.rounded(Vector3(0,-.625,side*.064),Vector3(.034,.233,.096),cork,trophy)
		tail.rotation.x=-side*.65
		game.rounded(Vector3(side*.065,-.126,0),Vector3(.033,.042,.042),carbon,trophy)
		var fin=game.rounded(Vector3(.087*side,-.325,-.011),Vector3(.044,.149,.062),brass,trophy)
		fin.rotation.z=side*.48
	game.rounded(Vector3(0,-.29,.136),Vector3(.022,.253,.079),carbon,trophy)
	hide()

func hide():
	gear.hide()
	pose.active=false
	active=false

func begin():
	active=true
	t=0
	pulse=0
	turn=0
	advance=0
	landing=0
	pose.active=true
	gear.show()
	trophy.hide()
	float_root.scale=Vector3.ONE*1.45
	float_root.show()
	cast_origin=actor.position
	aim=actor.position-actor.basis.z*6.8
	aim.y=.095
	update(0)

func lift(species:int):
	landing=.001
	fish_mat.albedo_color=[Color("7eab98"),Color("ab9565"),Color("897557"),Color("649db4"),Color("cd8054"),Color("6e7f90")][species]
	trophy.scale=Vector3.ONE*(1.24 if species>1 else .94)
	trophy.show()
	float_root.hide()

func update(dt:float):
	if not active: return
	t+=dt
	pulse=maxf(0,pulse-dt*2.4)
	turn+=pulse*dt*26.
	var windup:=smoothstep(.04,.34,t)*(1.-smoothstep(.34,.67,t))
	var angle:=.38+windup*1.92+.044*sin(t*2.2)+.45*sin(pulse*PI)
	if landing>0:
		landing=minf(1,landing+dt*1.75)
		angle+=.6*landing
	var grip:=Vector3(.098,1.32+windup*.31+sin(angle)*.063,-.318+.22*windup)
	pole.transform=actor.transform*Transform3D(Basis(Vector3.RIGHT,angle),grip)
	crank.rotation.x=turn
	pose.right=grip
	pose.left=grip+Basis(Vector3.RIGHT,angle)*Vector3(-.185,-.128+cos(turn)*.06,.05+sin(turn)*.06)
	var tip:=pole.transform*Vector3(0,0,-2.30)
	var flight:=smoothstep(.47,1.14,t)
	var bobber:=aim+actor.basis.z*advance
	bobber.y+=sin(t*1.9)*.089+.048*sin(t*4.)
	bobber=(tip-Vector3.UP*.36).lerp(bobber,flight)+Vector3.UP*sin(PI*flight)*1.26
	if landing>0:
		bobber=bobber.lerp(tip-Vector3.UP*1.53,landing)
		trophy.position=bobber
		trophy.rotation=Vector3(.25*sin(t*14.),actor.rotation.y+1.34+.37*sin(t*3.3),.18*sin(t*9))
	float_root.position=bobber
	strand.position=(bobber+tip)*.5
	strand.quaternion=Quaternion(Vector3.UP,tip.direction_to(bobber))
	strand.scale=Vector3(.016,tip.distance_to(bobber),.016)
