extends Node3D

var g
var wheel:Node3D
var dash:Node3D
var bike:Node3D
var needle:Node3D
var lamp:SpotLight3D
var trim:=Color("303746")
var leather:=Color("141923")
var silver:=Color("a1a6ad")
var mint:=Color("5bedc4")

func part(parent,p,size,color):
	var mesh:=BoxMesh.new()
	mesh.size=size
	return g.vehicles.part(parent,mesh,p,color)

func hoop(parent,p,radius,band,color):
	var mesh:=TorusMesh.new()
	mesh.rings=28
	mesh.ring_segments=6
	mesh.inner_radius=radius-band
	mesh.outer_radius=radius
	var ring=g.vehicles.part(parent,mesh,p,color)
	ring.rotation.x=PI/2
	return ring

func build(game):
	g=game
	game.add_child(self)
	name="Cockpit"
	dash=Node3D.new()
	bike=Node3D.new()
	add_child(dash)
	add_child(bike)
	# Local origin is the driver's eye. Keep geometry fixed to the chassis when looking around.
	part(dash,Vector3(.26,-.465,-.765),Vector3(1.86,.364,.46),leather).rotation.x=.08
	part(dash,Vector3(.26,-.323,-.525),Vector3(1.86,.015,.031),silver)
	part(dash,Vector3(.32,-.255,-1.41),Vector3(1.7,.045,.98),trim).rotation.x=-.081
	for side in [-1,1]:
		var x:float=.32+side*.84
		part(dash,Vector3(x,-.08,-.749),Vector3(.073,1.01,.092),leather).rotation.x=.594
		part(dash,Vector3(x,-.099,-.734),Vector3(.079,.94,.017),trim).rotation.x=.594
		part(dash,Vector3(.314+.282*side,.243,-.675),Vector3(.27,.025,.13),leather)
		var seat=part(dash,Vector3(.34+.34*side,-.44,.3),Vector3(.49,.6,.16),leather)
		seat.rotation.x=.21
		part(dash,Vector3(.34+.34*side,-.022,.377),Vector3(.235,.24,.122),leather)
		part(bike,Vector3(side*.216,-.235,-.462),Vector3(.27,.032,.04),trim)
		part(bike,Vector3(side*.296,-.235,-.462),Vector3(.136,.048,.048),leather)
		part(bike,Vector3(side*.302,-.135,-.472),Vector3(.012,.212,.012),silver).rotation.z=-side*.4
		part(bike,Vector3(side*.35,-.044,-.48),Vector3(.14,.067,.034),trim)
		part(bike,Vector3(side*.35,-.043,-.461),Vector3(.123,.051,.012),Color("6689a1"))
	part(dash,Vector3(.31,.119,-.76),Vector3(.242,.064,.049),leather)
	part(dash,Vector3(.31,.119,-.733),Vector3(.227,.053,.011),Color("587388"))
	part(dash,Vector3(.36,-.287,-.584),Vector3(.292,.17,.05),leather)
	part(dash,Vector3(.36,-.287,-.556),Vector3(.275,.15,.01),Color("224857"))
	for i in 5:
		part(dash,Vector3(.31,-.248-i*.019,-.546),Vector3(.123 if i==0 else .091,.006,.006),mint if i==0 else silver)
	for side in [-1,1]:
		var p:=Vector3(side*.082,-.237,-.597)
		hoop(self,p,.083,.01,silver)
		var dial:=CylinderMesh.new()
		dial.top_radius=.077
		dial.bottom_radius=.077
		dial.height=.012
		dial.radial_segments=24
		g.vehicles.part(self,dial,p,leather).rotation.x=PI/2
		for i in 11:
			var a:float=-2.18+i*.436
			part(self,p+Vector3(sin(a)*.06,cos(a)*.06,.01),Vector3(.004,.014,.004),mint if i<8 else Color("fc6851")).rotation.z=-a
		var hand:=Node3D.new()
		add_child(hand)
		hand.position=p+Vector3.BACK*.014
		part(hand,Vector3.UP*.026,Vector3(.005,.056,.005),Color("fc684f"))
		if side<0: needle=hand
		else: hand.rotation.z=.54
	wheel=Node3D.new()
	dash.add_child(wheel)
	wheel.position=Vector3(0,-.265,-.414)
	hoop(wheel,Vector3.ZERO,.174,.023,leather)
	hoop(wheel,Vector3.ZERO,.15,.004,silver)
	part(wheel,Vector3.ZERO,Vector3(.33,.038,.027),trim)
	part(wheel,Vector3.DOWN*.09,Vector3(.037,.135,.029),silver)
	part(wheel,Vector3.ZERO,Vector3(.13,.085,.054),leather)
	lamp=SpotLight3D.new()
	g.add_child(lamp)
	lamp.light_energy=3.
	lamp.light_color=Color("fff1d2")
	lamp.spot_angle=34.
	lamp.spot_range=17.
	lamp.shadow_enabled=false
	lamp.hide()
	hide()

func update():
	visible=g.driving and g.first_person and not g.view.reverse
	lamp.visible=g.driving and g.drive.lamps_on
	if lamp.visible:
		lamp.transform=g.player.transform*Transform3D(Basis(Vector3.RIGHT,-.12),Vector3(0,.82,-1.71))
	if not visible: return
	dash.visible=g.vehicle_id!=6
	bike.visible=not dash.visible
	transform=g.player.transform*Transform3D(Basis.IDENTITY,Vector3(-.29 if dash.visible else 0.,1.28 if dash.visible else 1.48,-.16))
	g.camera.position=position
	g.camera.rotation.z=-g.drive.spring.z*.33
	wheel.rotation.z=g.steering*2.3
	needle.rotation.z=2.18-absf(g.road_speed)*.179
