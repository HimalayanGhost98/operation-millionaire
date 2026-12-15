extends RefCounted

var g
var seats: Array[Vector3]=[]
var seated:=false
var riding:=false
var cycle: Node3D
var joggers: Array[Node3D]=[]

func build(game):
	g=game
	pier_build()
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
	fishing_tick(dt)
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
	if on_pier(): return fish_prompt()
	if g.city!=0: return ""
	if seat()!=null: return "Sit • ocean view"
	if absf(g.player.position.x-19.78)<.76 and absf(g.player.position.z-24)>2: return "Ride bike • $6"
	return ""

func stop():
	riding=false
	cycle.hide()
	g.walk_velocity=Vector3.ZERO

func use():
	if on_pier() and not riding:
		fish()
		return
	if riding: stop()
	elif seated: seated=false
	elif seat()!=null:
		seated=true
		g.player.position=seat()
		g.walk_velocity=Vector3.ZERO
		g.yaw=-PI/2
	elif g.cash>=6:
		g.walk_velocity=Vector3.ZERO
		g.cash-=6
		g.refresh()
		g.save_game()
		riding=true
		g.player.position.x=19.78
		cycle.show()
		g.notice.text="Use up and down to ride the cycle lane."
	else: g.notice.text="Bike hire costs $6."

enum {READY, WAIT, BITE, REEL}
var stage:=READY
var timer:=0.0
var pulls:=0
var rod: Node3D
var angler: Node3D
const SPECIES=["Spot","Croaker","Flounder","Bluefish","Red drum","Striped bass"]

func pier_build():
	for i in 98:
		g.cube(Vector3(24+i*.48,1.28,24),Vector3(.025,.015,3.1),Color("785441"))
	g.cube(Vector3(28,1.87,22.7),Vector3(2.6,1.2,.5),Color("276361"))
	g.cube(Vector3(28,3.64,22.75),Vector3(3,.18,1.3),Color("df8251"))
	g.sign_at(Vector3(28,3.12,22.95),"TACKLE   /   DAY PASSES")
	angler=Node3D.new()
	g.world.add_child(angler)
	angler.position=Vector3(50,1.2,22.99)
	g.person(angler)
	rod=g.cube(Vector3(.35,1.4,-1),Vector3(.038,.038,2.2),Color("ffaa42"),g.player)
	rod.rotation.x=.45
	rod.hide()

func on_pier():
	return g.city==0 and not g.interior and not g.driving and g.player.position.x>=24 and absf(g.player.position.z-24)<1.2

func fishing_tick(dt):
	angler.visible=not g.interior and angler.position.distance_squared_to(g.player.position)<1000
	if stage==READY: return
	timer-=dt
	if not on_pier() or g.player.position.x<46 or g.guiding:
		reset_cast()
	elif timer<=0:
		if stage==WAIT:
			stage=BITE
			timer=3
			g.sound.play(g.sound.SPLASH)
		else:
			reset_cast()
			g.notice.text="It got away. Watch for the bite!"

func reset_cast():
	stage=READY
	rod.hide()

func fish_prompt():
	if stage==WAIT: return "Wait for bite…"
	if stage==BITE: return "Hook now!"
	if stage==REEL: return "Reel • %d left"%pulls
	if g.player.position.x<46 or not prepared(): return "Tackle shop"
	return "Cast line"

func prepared():
	var s=g.life.state
	return s.pass_day==g.day and (s.rod or s.rental==g.day) and s.bait>0

func fish():
	match stage:
		READY:
			if fish_prompt()=="Tackle shop":
				g.show_phone("Pier")
				return
			g.life.state.bait-=1
			g.save_game()
			stage=WAIT
			timer=randf_range(2,5)
			g.player.rotation.y=0
			rod.show()
			g.sound.play(g.sound.SPLASH)
		BITE:
			stage=REEL
			timer=5
			pulls=3
		REEL:
			pulls-=1
			rod.rotation.x=.45+pulls*.14
			if pulls==0:
				reset_cast()
				var s=g.life.state
				var species:=randi_range(0,1) if randf()>.25 else 2+int((g.day-1)/30.0)%4
				s.caught+=1
				s.daily_fish+=1
				g.life.record(SPECIES[species])
				s.cooler+=1
				s.value+=12 if species<2 else 35
				s.species|=1<<species
				g.sound.play(g.sound.SPLASH)
				g.save_game()
				g.show_phone(SPECIES[species])

func shop(name,items):
	var s=g.life.state
	if name in SPECIES:
		items["Keep catch"]=keep
		items["Sell cooler • $%d"%s.value]=sell
		return "Landed a "+name+"!   /   "+("Seasonal rare" if SPECIES.find(name)>1 else "Common")+"   /   Lifetime catches %d"%s.caught
	if name!="Pier": return ""
	if s.daily_fish>=3 and s.win!=g.day: items["Claim prize • $45"]=g.life.tournament
	if on_pier():
		if s.pass_day!=g.day: items["Day pass • $10"]=gear.bind("pass_day",10)
		if not s.rod and s.rental!=g.day: items["Rent rod • $5"]=gear.bind("rental",5)
		if not s.rod: items["Buy rod • $35"]=gear.bind("rod",35)
		items["5 bait • $5"]=gear.bind("bait",5)
		items["Ask Finn"]=g.life.talk.bind(16)
	else: items["Walk to pier"]=g.life.route.bind(5)
	if s.cooler: items["Sell cooler • $%d"%s.value]=sell
	return "Bait %d  •  Kept %d  •  Cash $%d  •  Challenge %d/3 for $45\nGet a pass, rod and bait on the deck. Cast over deep water past the sand."%[s.bait,s.cooler,g.cash,mini(3,s.daily_fish)]

func gear(key,cost):
	if not on_pier(): return
	if g.cash<cost:
		g.notice.text="Not enough cash."
		return
	g.cash-=cost
	g.life.state[key]=g.life.state.bait+5 if key=="bait" else g.day
	if key=="rod": g.life.state.rod=1
	g.refresh()
	g.save_game()
	g.show_phone("Pier")

func keep():
	g.notice.text="Stowed in cooler. Sell from More → Pier."

func sell():
	g.cash+=g.life.state.value
	g.life.state.value=0
	g.life.state.cooler=0
	g.refresh()
	g.save_game()
