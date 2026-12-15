extends RefCounted

var g
var seats: Array[Vector3]=[]
var seated:=false
var riding:=false
var cycle: Node3D
var joggers: Array[Node3D]=[]

func build(game):
	g=game
	# The OSM Boardwalk is concrete and pedestrian-only. Keep bicycles inland.
	g.cube(Vector3(19.78,.104,-6),Vector3(1.4,.07,394),Color("447c79"))
	for i in 32:
		var z:=180.0-12*i
		g.cube(Vector3(19.78,.15,z),Vector3(.07,.02,1.2),Color("f4e6ba"))
		g.cube(Vector3(24.25,.48,z-6),Vector3(.09,.09,7),Color("f5e9cf"))
		for offset in [-9,-6,-3]:
			g.cube(Vector3(24.25,.26,z+offset),Vector3(.09,.52,.09),Color("f5e9cf"))
		if i%2==0 and i%8!=0: seats.append(Vector3(21,0,z-4))
		if i%4==1 and z!=24:
			g.cube(Vector3(26,.045,z),Vector3(4,.09,2.5),Color("bdb6a7"))
			for j in 4:
				g.cube(Vector3(28+.35*j,.035-.008*j,z),Vector3(.35,.07,2.5),Color("c4ad92"))
	g.sign_at(Vector3(19.8,2,18),"Cycle lane   /   $6")
	cycle=g.bike_rack[0].duplicate()
	g.player.add_child(cycle)
	cycle.position=Vector3.ZERO
	cycle.rotation.y=PI
	cycle.hide()
	for i in 3:
		var n:=Node3D.new()
		g.world.add_child(n)
		g.person(n,i%2==0)
		n.rotation.y=PI
		joggers.append(n)

func tick(dt):
	for i in joggers.size():
		var n:=joggers[i]
		n.position=Vector3(22.5,.08,fposmod(g.clock*2.8+i*124+185,372)-186)
		n.visible=not g.interior and n.position.distance_squared_to(g.player.position)<900 and g.market_event!=2
		if n.visible: g.animate_person(n,true,2.8)
	if seated and (g.guiding or g.driving or g.interior or g.direction.length()>.1):
		seated=false
	if riding and (g.guiding or g.driving or g.interior):
		stop()
	if seated:
		g.life.state.energy=minf(100,g.life.state.energy+dt*2)
		g.player.rotation.y=-PI/2

func seat():
	for p in seats:
		if p.distance_squared_to(g.player.position)<2.5: return p
	return null

func prompt():
	if seated: return "Stand up"
	if riding: return "Return bike"
	if g.city!=0: return ""
	if seat()!=null: return "Sit • ocean view"
	if absf(g.player.position.x-19.78)<.76 and absf(g.player.position.z-24)>2: return "Ride bike • $6"
	return ""

func stop():
	riding=false
	cycle.hide()
	g.walk_velocity=Vector3.ZERO

func use():
	if riding: stop()
	elif seated: seated=false
	elif seat()!=null:
		seated=true
		g.player.position=seat()
		g.walk_velocity=Vector3.ZERO
		g.yaw=-PI/2
	elif g.cash>=6:
		g.cash-=6
		g.refresh()
		g.save_game()
		riding=true
		g.player.position.x=19.78
		cycle.show()
		g.notice.text="Use up and down to ride the cycle lane."
	else: g.notice.text="Bike hire costs $6."
