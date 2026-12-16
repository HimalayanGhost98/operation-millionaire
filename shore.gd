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
		if p.distance_squared_to(g.player.position)<(.38 if p.x>46 else 2.5): return p
	return null

func prompt():
	if stage!=READY: return fish_prompt()
	if seated: return "Stand up"
	if riding: return "Return bike"
	if g.city!=0: return ""
	if seat()!=null: return "Sit • ocean view"
	if on_pier() and g.player.position.distance_to(angler.position)<1.56: return "Talk • Finn"
	if on_pier(): return fish_prompt()
	if absf(g.player.position.x-19.78)<.76 and absf(g.player.position.z-24)>2: return "Ride bike • $6"
	return ""

func stop():
	riding=false
	cycle.hide()
	g.walk_velocity=Vector3.ZERO

func use():
	if prompt()=="Talk • Finn":
		g.life.talk(16)
		return
	if stage!=READY or (on_pier() and not riding and seat()==null and not seated):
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

enum {READY, WAIT, BITE, REEL, LANDED}
var stage:=READY
var timer:=0.0
var pulls:=0
const Rig:=preload("res://fishing_rig.gd")
var rig:=Rig.new()
var finn:=Rig.new()
var last_fish:=0
var tension:=0.
var splash:=false
var angler: Node3D
const SPECIES=["Spot","Croaker","Flounder","Bluefish","Red drum","Striped bass"]

func pier_build():
	g.pier.build(g)
	angler=Node3D.new()
	g.world.add_child(angler)
	angler.position=Vector3(50,g.pier.level(50),22.99)
	g.person(angler)
	rig.build(g,g.player)
	finn.build(g,angler)
	finn.begin()
	finn.t=3

func on_pier():
	return g.city==0 and not g.interior and not g.driving and g.player.position.x>=24 and g.player.position.y>1. and absf(g.player.position.z-24)<g.pier.width(g.player.position.x)

func fishing_tick(dt):
	angler.visible=not g.interior and angler.position.distance_squared_to(g.player.position)<576
	finn.gear.visible=angler.visible
	if angler.visible: finn.update(dt)
	if stage==READY: return
	timer-=dt
	tension=maxf(0,tension-dt*.53)
	if not on_pier() or g.player.position.x<46 or g.guiding or rig.cast_origin.distance_to(g.player.position)>.35:
		reset_cast()
		return
	var air:=minf(dt,.18)
	rig.update(air)
	if not splash and rig.t>=1.1:
		splash=true
		g.sound.hit_water(rig.aim)
	if stage==LANDED: return
	if timer<=0:
		if stage==WAIT:
			stage=BITE
			timer=3
			rig.pulse=.81
			g.sound.hit_water(rig.aim)
		else:
			reset_cast()
			g.notice.text="It got away. Watch for the bite!"

func reset_cast():
	stage=READY
	rig.hide()
	tension=0

func fish_prompt():
	if stage==WAIT: return "Casting…" if rig.t<1.1 else "Watch the float"
	if stage==BITE: return "Hook now!"
	if stage==REEL: return ("Ease off" if tension>.61 else "Reel ×%d"%pulls)+" • %d%%"%roundi(100*tension)
	if stage==LANDED: return "Keep or sell"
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
			splash=false
			timer=randf_range(3.1,5.0)
			g.walk_velocity=Vector3.ZERO
			g.player.rotation.y=PI if g.player.position.z>24.0 else 0.
			g.yaw=g.player.rotation.y-.48
			g.head_pitch=-.43
			rig.begin()
		BITE:
			stage=REEL
			timer=7
			pulls=3
			rig.pulse=1
			tension=.16
		REEL:
			tension+=.31 if g.life.state.drag else .43
			if tension>1:
				reset_cast()
				g.notice.text="Line snapped. Pause between pulls to release tension."
				return
			g.sound.play(g.sound.reel)
			pulls-=1
			rig.pulse=1
			rig.advance+=1.08
			if pulls==0: land()
		LANDED:
			reset_cast()
			g.show_phone(SPECIES[last_fish])

func land():
	stage=LANDED
	var s=g.life.state
	var hour:int=g.life.hour()
	var rare:=.32 if hour in [5,6,7,17,18,19] else .21
	if g.market_event==2: rare*=.66
	var seasonal:=[5,2,3,4]
	last_fish=randi_range(0,1) if randf()>rare else seasonal[int((g.day-1)/30.0)%4]
	rig.lift(last_fish)
	s.caught+=1
	s.daily_fish+=1
	s.cooler+=1
	s.value+=12 if last_fish<2 else 35
	s.species|=1<<last_fish
	g.life.record(SPECIES[last_fish])
	g.sound.hit_water(rig.aim)
	g.notice.text="Landed a "+SPECIES[last_fish]+" • Stored in cooler"
	if s.species==63 and not s.master:
		s.master=1
		g.reputation=mini(50,g.reputation+5)
		g.notice.text="All six species • Master angler • +5 reputation"
	g.refresh()
	g.save_game()

func shop(name,items):
	var s=g.life.state
	if name in SPECIES:
		items["Keep catch"]=keep
		items["Sell cooler • $%d"%s.value]=sell
		return "Landed a "+name+"!   /   "+("Seasonal rare" if SPECIES.find(name)>1 else "Common")+"   /   Lifetime catches %d"%s.caught
	if name!="Pier": return ""
	if s.daily_fish>=3 and s.win!=g.day: items["Claim prize • $45"]=g.life.tournament
	if on_pier() or g.life.inside==9:
		if s.pass_day!=g.day: items["Day pass • $10"]=gear.bind("pass_day",10)
		if not s.rod and s.rental!=g.day: items["Rent rod • $5"]=gear.bind("rental",5)
		if not s.rod: items["Buy rod • $35"]=gear.bind("rod",35)
		if s.rod and not s.drag: items["Reel upgrade • $25"]=gear.bind("drag",25)
		items["5 bait • $5"]=gear.bind("bait",5)
		items["Ask Finn"]=g.life.talk.bind(16)
	else: items["Walk to pier"]=g.life.route.bind(5)
	if s.cooler: items["Sell cooler • $%d"%s.value]=sell
	return "Bait %d  •  Kept %d  •  Cash $%d  •  Challenge %d/3 for $45\nGet a pass, rod and bait on the deck. Cast past the sand. Space pulls to stay below 100%%."%[s.bait,s.cooler,g.cash,mini(3,s.daily_fish)]

func gear(key,cost):
	if not on_pier() and g.life.inside!=9: return
	if g.cash<cost:
		g.notice.text="Not enough cash."
		return
	g.sound.play(g.sound.receipt)
	g.cash-=cost
	g.life.state[key]=g.life.state.bait+5 if key=="bait" else g.day
	if key in ["rod","drag"]: g.life.state[key]=1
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

func pedal(distance:float):
	for wheel in [cycle.get_node("Front"),cycle.get_node("Back")]:
		wheel.rotate_y(distance/.35)
