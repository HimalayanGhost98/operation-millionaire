extends RefCounted

# One furnished room exists at a time. Coordinates are local to the V10 shop camera.
const PLACES = ["Market","Grocer","Apartment","Outfitters","Café","Grill","Hotel","Bank","Motors","Pier Tackle","Ocean Grill","T-Shirt Factory"]
const SITES = [0,2,3,6,7,9,12]
var doors := []
var inside := -1
var hall: Node3D
var bounds := []
const DEFAULTS := {"buttons":0,"shoulder":2,"sensitivity":2,"fov":76,"stick":1,"reach":1,"gain":1,"buzz":0,"run":1,"Vehicles":80,"drag":0,"master":0,"regulars":0,"partner":0,"win":0,"daily_fish":0,"cards":0,"pass_day":0,"rod":0,"rental":0,"bait":0,"species":0,"cooler":0,"value":0,"caught":0,"Master":100,"Environment":100,"Effects":100,"energy":80,"food":80,"style":0,"paint":0,"contacts":0,"delivery":0,"discount":0,"paid":0}
var state:=DEFAULTS.duplicate()
var g

func setup(game):
	g=game
	for i in PLACES.size():
		if i in [9,10]:
			doors.append(Vector3(36.,1.2,22.4 if i==9 else 25.6))
			g.destinations.append(doors.back())
			g.nav_names.append(PLACES[i])
			continue
		var p: Vector3 = (g.sites+g.extra_sites)[SITES[i]] if i<7 else Vector3(-25,0,54-(i-7)*12)
		if i==11: p=g.extra_sites[4]
		var side := -signf(p.x)
		var door := p+Vector3(side*2.66,0,0)
		doors.append(p+Vector3(side*4,0,0))
		g.destinations.append(doors.back())
		g.nav_names.append(PLACES[i])
		g.cube(door+Vector3.UP*1.09,Vector3(.11,2.18,1.37),Color("173342"))
		g.cube(door+Vector3(side*.07,1.33,0),Vector3(.05,1.49,1.18),Color("668e9f"))
		g.cube(door+Vector3(side*.14,1,.39),Vector3(.08,.52,.06),g.MINT)
		g.sign_at(door+Vector3(side*.4,2.3,0),"◆ "+PLACES[i])
		g.world.get_child(-1).visibility_range_begin=0

func restore(data):
	state=DEFAULTS.duplicate()
	if data is Dictionary:
		for k in state:
			if data.get(k) is float or data.get(k) is int:
				state[k]=clampi(int(data[k]),0,131071 if k=="contacts" else (10000000 if k in ["win","paid","value","rental","pass_day","caught","cooler","bait"] else 100))

	for k in ["stick","reach","gain","shoulder"]: state[k]=clampi(state[k],0,2)
	for k in ["run","buttons","buzz"]: state[k]=clampi(state[k],0,1)
	state.sensitivity=clampi(state.sensitivity,0,4)
	state.fov=clampi(state.fov,60,92)

func nearby():
	if g.city!=0: return -1
	for i in doors.size():
		if doors[i].distance_squared_to(g.player.position)<(1.62 if i in [9,10] else 3.24): return i
	return -1

func fixture(x,z,w,d,h,color):
	bounds.append(Rect2(x-w*.5-.28,z-d*.5-.28,w+.56,d+.56))
	return g.cube(Vector3(x,h*.5,z),Vector3(w,h,d),color,hall)

func build_room():
	hall=Node3D.new()
	g.add_child(hall)
	var accent := Color(["25595d","395880","945849","674762","3c6653","934435","354461","1e5266","343949","155378","216568","b65a40"][inside])
	if inside==2 and state.paint: accent=Color("147c86")
	var ivory := Color("f6eada")
	var wood := Color("996548")
	g.cube(Vector3(0,-.11,0),Vector3(14,.22,12),Color("dfc9aa"),hall)
	g.cube(Vector3(0,1.8,-6),Vector3(14,3.6,.18),accent,hall)
	var title := Label3D.new()
	hall.add_child(title)
	title.position=Vector3(0,2.5,-5.86)
	title.text="OCEANFRONT   /   "+PLACES[inside].to_upper()
	title.pixel_size=.008
	# Shared wood floor, inlaid runner, lit display wall and potted greenery.
	var floor_material:=StandardMaterial3D.new()
	floor_material.albedo_texture=g.surface_texture("wood")
	floor_material.uv1_scale=Vector3(4,4,4)
	floor_material.albedo_color=Color("e7caaa")
	hall.get_child(0).material_override=floor_material
	g.cube(Vector3(0,.014,1.95),Vector3(2.64,.02,4.22),accent,hall)
	g.cube(Vector3(0,.028,1.95),Vector3(2.48,.01,4.08),ivory,hall)
	g.cube(Vector3(0,.037,1.95),Vector3(2.41,.01,3.99),accent.lightened(.12),hall)
	for side in [-1,1]:
		var pot=g.PLANTER.instantiate()
		hall.add_child(pot)
		pot.scale=Vector3.ONE*.52
		pot.position=Vector3(side*2.5,0,-3.9)
		bounds.append(Rect2(side*2.5-.55,-4.45,1.1,1.1))
		var xx:float=side*4.45
		g.cube(Vector3(xx,1.84,-5.83),Vector3(3.46,2.1,.07),ivory,hall)
		g.cube(Vector3(xx,1.84,-5.77),Vector3(3.28,1.92,.07),Color("86c4d0"),hall)
		g.cube(Vector3(xx,1.4,-5.71),Vector3(3.28,1.04,.06),Color("297688"),hall)
		g.cube(Vector3(xx,1.16,-5.67),Vector3(3.28,.55,.04),Color("edc493"),hall)
		g.cube(Vector3(xx,1.84,-5.6),Vector3(.08,2.1,.08),ivory,hall)
		g.cube(Vector3(side*1.28,.6,-1.48),Vector3(.06,.78,.04),ivory,hall)
	for side in [-1,1]:
		g.cube(Vector3(side*6.85,.63,0),Vector3(.22,1.26,12),accent,hall)
		g.cube(Vector3(side*3,3.15,-5.85),Vector3(5,.07,.12),Color("fff1ba"),hall)
	fixture(0,-2,3,1,1,accent)
	g.cube(Vector3(0,1.04,-2),Vector3(3.1,.08,1.1),ivory,hall)
	g.cube(Vector3(.8,1.3,-2),Vector3(.55,.44,.11),Color("213341"),hall)
	g.cube(Vector3(.8,1.3,-1.93),Vector3(.46,.29,.03),g.MINT,hall)
	g.cube(Vector3(0,.012,4.8),Vector3(2,.02,.9),accent,hall)
	if inside!=2:
		var clerk := Node3D.new()
		hall.add_child(clerk)
		clerk.position=Vector3(0,0,-3.25)
		g.person(clerk,inside%2==0)
		clerk.rotation.y=PI
		g.animate_person(clerk,false)
	for side in [-1,1]:
		var x: float=side*4.4
		if inside in [2,6] and side<0:
			fixture(x,-2,2.7,4,.55,wood)
			g.cube(Vector3(x,.68,-2),Vector3(2.68,.26,4),ivory,hall)
			g.cube(Vector3(x,.84,-1.1),Vector3(2.7,.08,2.2),accent,hall)
			g.cube(Vector3(x,.89,-3.35),Vector3(2,.2,.75),Color.WHITE,hall)
		elif inside==8:
			var car=g.vehicles.build(0 if side<0 else 2)
			hall.add_child(car)
			car.position=Vector3(x,0,0)
			bounds.append(Rect2(x-1.3,-2.4,2.6,4.8))
		elif inside==9:
			fixture(x,-2,2.44,1,.58,wood)
			for j in 6:
				var pole=Vector3(x-.96+j*.38,1.72,-2)
				g.cube(pole,Vector3(.04,2.31,.04),Color("223342"),hall)
				g.cube(pole+Vector3.DOWN*.76,Vector3(.071,.41,.071),Color("e6b354"),hall)
				g.rounded(pole+Vector3(0,-.53,.09),Vector3(.18,.18,.15),ivory,hall)
			for j in 4:
				g.cube(Vector3(x-.8+j*.49,.66,-1.63),Vector3(.41,.14,.21),Color("ef6d3c") if j%2 else Color("84bdc8"),hall)
		elif inside in [3,11]:
			fixture(x,-2,2.8,.85,.15,wood)
			for end in [-1.28,1.28]: g.cube(Vector3(x+end,1,-2),Vector3(.055,1.98,.055),ivory,hall)
			g.cube(Vector3(x,1.94,-2),Vector3(2.65,.06,.055),ivory,hall)
			for j in 3:
				var c=[Color("58b4bf"),Color("faf1e0"),Color("ed8f66")][j]
				var shirt:=Vector3(x-.84+.84*j,1.4,-2)
				g.cube(shirt,Vector3(.52,.72,.16),c,hall)
				g.cube(shirt+Vector3.UP*.423,Vector3(.025,.181,.025),ivory,hall)
				for sleeve in [-1,1]:
					g.cube(shirt+Vector3(.3*sleeve,.21,0),Vector3(.186,.255,.16),c,hall).rotation.z=sleeve*.48
		elif inside in [0,1]:
			for row in 3:
				var y:=.45+row*.52
				g.cube(Vector3(x,y,-2),Vector3(2.6,.09,.9),wood,hall)
				for j in 5:
					g.cube(Vector3(x-1+j*.5,y+.21,-2),Vector3(.35,.32,.5),[accent,ivory,Color("eea552")][(row+j)%3],hall)
			bounds.append(Rect2(x-1.6,-2.8,3.2,1.6))
		else:
			fixture(x,-1,2,1,.8,wood)
			if inside in [4,5,10]:
				for cover in [-.52,.52]:
					g.rounded(Vector3(x+cover,.82,-1),Vector3(.45,.062,.45),ivory,hall)
					g.rounded(Vector3(x+cover,.88,-1),Vector3(.29,.112,.21),Color("dd8541"),hall)
					g.cube(Vector3(x+cover+.25,.92,-1.29),Vector3(.14,.23,.14),Color("5f9eac"),hall)
			for z in [-2.2,.2]:
				fixture(x,z,1.6,.74,.52,accent)
				g.cube(Vector3(x,.78,z+signf(z+1)*.35),Vector3(1.6,.65,.11),accent,hall)

func enter(i):
	if g.interior or g.driving or i<0: return
	inside=i
	g.sound.play(g.sound.OPEN)
	g.gait_for(g.player).act("Interact",.65)
	g.interior=true
	g.world.hide()
	build_room()
	g.player.position=Vector3(0,0,3)
	g.camera.position=Vector3(0,4.7,7.2)
	g.walk_velocity=Vector3.ZERO
	g.yaw=0
	g.head_yaw=0
	g.notice.text="Walk to the counter • Leave via the front mat"

func leave():
	g.sound.play(g.sound.CLOSE)
	g.gait_for(g.player).act("Interact",.65)
	hall.queue_free()
	bounds.clear()
	g.world.show()
	g.interior=false
	g.player.position=doors[inside]
	g.camera.position=g.player.position+Vector3(0,4,6).rotated(Vector3.UP,g.yaw)
	g.walk_velocity=Vector3.ZERO
	inside=-1

func prompt():
	if inside>=0:
		if g.player.position.distance_to(Vector3(0,0,4.6))<1.5: return "Exit"
		if g.player.position.distance_to(Vector3(0,0,-2))<2.45: return PLACES[inside]+" • Service"
		return ""
	var i=nearby()
	if i>=0: return "Enter "+PLACES[i] if is_open(i) else "Closed • Hours"
	if g.city==0 and absf(absf(g.player.position.x)-3.83)<2.0 and g.nearest()<0 and g.nearby_venture()<0 and g.nearby_local_branch()<0:
		var n=neighbor()
		if n>=0: return "Talk • "+FIRST[n]
	return ""

func use():
	if prompt().begins_with("Talk"):
		talk(neighbor())
		return true
	if inside>=0:
		if prompt()=="Exit": leave()
		elif prompt()!="": g.show_phone(PLACES[inside])
		return true
	var i=nearby()
	if i>=0:
		if not is_open(i): g.show_phone("Hours")
		else: enter(i)
		return true
	return false

func page(name,items):
	if name=="Hours" and nearby()>=0:
		var i=nearby()
		items["Wait until open"]=wait_until.bind(i)
		return "%s   /   %02d:00 – %02d:00   /   Local time %02d:00"%[PLACES[i],HOURS[i][0],HOURS[i][1],hour()]
	var details=lifestyle(name,items)
	if details!="": return details
	var fish_info=g.shore.shop(name,items)
	if fish_info!="": return fish_info
	if name=="Audio":
		for bus in ["Master","Environment","Effects","Vehicles"]:
			for delta in [-10,10]: items[bus+"  "+("−" if delta<0 else "+")]=volume.bind(bus,delta)
		return "Master %d%%    /    Environment %d%%    /    Effects %d%%    /    Cars %d%%"%[state.Master,state.Environment,state.Effects,state.Vehicles]
	var message=conversation(name,items)
	if message!="": return message
	if name=="Café" and state.delivery: items["Deliver parcel"]=deliver
	if name=="Oceanfront":
		for i in range(9,12): items[PLACES[i]]=route.bind(11+i)
		return "Walk to the door, then use the register inside."
	if name=="Explore":
		if g.city!=0: return "Return to Virginia Beach to visit these venues."
		for i in 9: items[PLACES[i]]=route.bind(11+i)
		items["Pier & apparel"]="Oceanfront"
		return "Walk to a mint door. Use the counter inside for service."
	if inside<0 or name!=PLACES[inside]: return ""
	if inside==9: return g.shore.shop("Pier",items)
	if inside==7: items["Banking"]="Bank"
	elif inside==8: items["Showroom"]="Garage"
	elif inside in [2,6]:
		items["Sleep • $45" if inside==6 else "Rest until morning"]=buy.bind("Rest",45 if inside==6 else 0)
		if inside==2: items["Change décor"]=buy.bind("Decor",0)
	elif inside in [3,11]: items["Coastal tee • $25"]=buy.bind("Tee",25)
	else:
		items["Lunch • $12"]=buy.bind("Lunch",12)
		items["Coffee • $4"]=buy.bind("Coffee",4)
	if inside in [10,11]: items["Work shift • +$120"]=original.bind(9 if inside==10 else 8)
	if inside==1: items["Wholesale order"]=original.bind(2)
	elif inside in [0,3,4,5,6]: items["Work shift • +$120"]=original.bind(SITES[inside])
	return "Cash $%d   /   Energy %d   /   Fullness %d"%[g.cash,state.energy,state.food]

func original(site):
	leave()
	g.site_action(site)

func route(i):
	g.phone_action(100+i)

func buy(item,cost):
	if g.cash<cost:
		g.notice.text="Insufficient cash."
		return
	g.cash-=cost
	g.gait_for(g.player).act("PickUp_Table",.85)
	record(item)
	if cost>0: g.sound.play(g.sound.receipt)
	match item:
		"Rest":
			state.energy=100
			g.end_day()
		"Decor":
			state.paint=1-state.paint
			hall.queue_free()
			bounds.clear()
			build_room()
		"Tee":
			state.style=1
			dress()
		"Lunch": state.food=mini(100,state.food+35)
		"Coffee": state.energy=mini(100,state.energy+20)
	g.refresh()
	g.save_game()

func dress():
	if not state.style:
		g.player.get_node("Resident/Armature/Skeleton3D/SuperHero_Male").material_override=null
	elif state.style:
		var body=g.player.get_node("Resident/Armature/Skeleton3D/SuperHero_Male")
		var cloth=body.mesh.surface_get_material(0).duplicate()
		cloth.albedo_color=Color("83dfea")
		body.material_override=cloth

const FIRST=["Theo","Liv","Sam","Kai","Ellis","Eva","Bo","Ren","June","Lee","Ray","Ali","Jay","Joy","Paz","Max","Finn"]
const ROLES=["Visitor","Chef","Courier","Supplier","Local","Angler"]
const TIPS=["I follow the crowds. Weekends are great for sales.","Lunch rush is real. Stock up before a convention.","Order ahead. Bulk deliveries arrive tomorrow.","Bring me a steady order and we can talk discounts.","Check the weather before you spend on ads.","Try the far side of the pier. Wait for a bite."]
var speaker:=-1

func neighbor():
	if g.city!=0 or g.interior: return -1
	var best:=-1
	var distance:=4.0
	for i in g.walkers.size():
		var w=g.walkers[i]
		if not w.visible: continue
		var d:float=w.position.distance_squared_to(g.player.position)
		if d<distance:
			distance=d
			best=i
	return best

func talk(i):
	speaker=i
	if not state.contacts & (1<<i):
		state.contacts|=1<<i
		g.reputation=mini(50,g.reputation+1)
		g.refresh()
		g.save_game()
	g.show_phone(FIRST[i])

func conversation(name,items):
	if name=="Offer":
		items["Accept • +$500"]=partner
		return "For boutique owners with four contacts. Pay $60 each closing for 10 days, even on loss days. Total cost $600."
	if name in ["Contacts","More contacts"]:
		if name=="Contacts": items["Next contacts"]="More contacts"
		for i in range(0,9) if name=="Contacts" else range(9,FIRST.size()):
			if state.contacts & (1<<i): items[FIRST[i]+" • "+ROLES[role_of(i)]]=talk.bind(i)
		return "Meet people on Atlantic Avenue to unlock their contact cards."
	if speaker<0 or name!=FIRST[speaker]: return ""
	var role:int=role_of(speaker)
	items["What’s biting?" if role==5 else "Any tips for me?"]=advice.bind(role)
	if not g.shore.on_pier(): items["Where’s the pier?"]=route.bind(5)
	items["Where can I eat?"]=route.bind(16)
	if speaker==16: items["Tackle and passes"]="Pier"
	if role==3: items["Discuss pricing"]=negotiate
	if role==4 and not state.partner: items["Partner advance"]=g.show_phone.bind("Offer")
	if role==2: items["Take delivery"]=accept_job
	return line_for(speaker)

func advice(role):
	if role==5:
		var species=[5,2,3,4][int((g.day-1)/30.)%4]
		g.notice.text=g.shore.SPECIES[species]+" this season. Try dawn or dusk for a better chance."
	else: g.notice.text=TIPS[role]

func negotiate():
	g.notice.text="Meet three locals first."
	if count_people()>=3:
		state.discount=1
		g.notice.text="Supplier deal • $10 off wholesale orders."
		g.save_game()

func count_people():
	var total:=0
	for i in FIRST.size():
		if state.contacts & (1<<i): total+=1
	return total

func accept_job():
	if state.paid==g.day:
		g.notice.text="Come back tomorrow."
		return
	state.delivery=1
	g.save_game()
	route(15)
	g.notice.text="Take this parcel to the café counter for $65."

func deliver():
	if not state.delivery or inside!=4: return
	state.delivery=0
	state.paid=g.day
	g.cash+=65
	g.refresh()
	g.save_game()
	g.notice.text="Parcel delivered • +$65"

func volume(bus,delta):
	state[bus]=clampi(state[bus]+delta,0,100)
	g.sound.apply(state)
	g.save_game()
	g.show_phone("Audio")

var photo:=false
var stamina:=100.0
var history: Array=[]
var pins: Array[Node3D]=[]
const LOCATIONS=[Vector3(23,0,30),Vector3(38,0,24),Vector3(22,0,-175)]
const POSTCARDS=["Dune walk","Pier lights","Neptune"]

func postcards():
	for i in LOCATIONS.size():
		var card=g.cube(LOCATIONS[i]+Vector3.UP*1.25,Vector3(.67,.45,.08),Color("ffc464"))
		pins.append(card)
		card.visible=not state.cards & (1<<i)

func collectible():
	if g.city!=0 or g.interior: return -1
	for i in pins.size():
		if pins[i].visible and g.player.position.distance_squared_to(LOCATIONS[i])<5: return i
	return -1

func collect(i):
	state.cards|=1<<i
	pins[i].hide()
	record(POSTCARDS[i])
	g.notice.text="Postcard • "+POSTCARDS[i]
	if state.cards==7:
		g.cash+=75
		g.notice.text="Complete set • +$75"
	g.refresh()
	g.save_game()

func record(event):
	history.push_front("Day %d   /   "%g.day+event)
	history.resize(mini(6,history.size()))

func lifestyle(name,items):
	match name:
		"Calendar":
			items["History"]="History"
			items["Photo mode"]=take_photo
			items["Postcards"]="Postcards"
			items["Go fishing"]="Pier"
			items["Rest at home"]=route.bind(3)
			items["Find food"]=route.bind(11)
			return "Day %d  •  %s  /  %s  /  %s\nEnergy %d   •   Fullness %d   •   Stamina %d   •   Fish %d"%[g.day,["Mon","Tue","Wed","Thu","Fri","Sat","Sun"][(g.day-1)%7],["Winter","Spring","Summer","Fall"][int((g.day-1)/30.0)%4],g.NEWS[g.market_event],state.energy,state.food,stamina,state.caught]
		"History": return "\n".join(history.slice(0,3)) if history else "Collect a postcard, catch a fish or buy a meal."
		"Postcards":
			for i in pins.size():
				if pins[i].visible: items[POSTCARDS[i]]=route.bind([5,5,6][i])
			return "Find gold cards near the pier entrance, halfway along the deck and south of Neptune. Full set pays $75."
	return ""

func take_photo():
	photo=true
	g.hud.get_parent().get_parent().hide()

func exert(distance,dt):
	if g.driving or g.shore.riding: return
	stamina=clampf(stamina+(dt*9 if distance<.01 else -distance*.3),0,100)

func next_day():
	state.daily_fish=0
	phase_offset=fposmod(22.5-g.clock,180)
	state.food=maxi(0,state.food-12)
	state.energy=maxi(0,int(state.energy)-10)
	record("Closed for the day")

func shift_bonus():
	if state.food>=90 and state.energy>=90 and stamina>20: return 15
	return 0

# Match the V10 light cycle. Financial days still close only at the player's request.
const HOURS=[[0,24],[7,22],[0,24],[9,21],[6,18],[10,23],[0,24],[9,17],[9,20],[0,24],[10,23],[9,22]]
var phase_offset:=0.0

func hour():
	return int(fmod(g.clock+phase_offset,180)/7.5+6)%24

func is_open(i):
	return hour()>=HOURS[i][0] and hour()<HOURS[i][1]

func wait_until(i):
	phase_offset=fposmod((HOURS[i][0]-6)*7.5-g.clock,180)
	g.notice.text=PLACES[i]+" is open. Tap Enter."

func routine(i):
	var h=hour()
	if h<6 or h>=22: return i%3==0
	if g.market_event==2 and i%2==0: return false
	if i%6==1 and h>=10 and h<16: return false
	if i%6==0 and h<9: return false
	return true

func repeat_sales():
	if not g.owned: return 0
	var units:int=mini(g.stock,mini(3,state.regulars/3))
	g.stock-=units
	g.cash+=units*g.price
	g.total_sales+=units
	g.last_sales+=units
	g.last_revenue+=units*g.price
	return units

func partner():
	if state.partner or count_people()<4 or not g.owned:
		g.notice.text="Own a boutique and meet four locals first."
		return
	state.partner=1
	g.cash+=500
	g.refresh()
	g.save_game()
	g.notice.text="Received $500. Ten $60 payments start next closing."

func settle():
	if state.partner>0 and state.partner<=10:
		state.partner+=1
		g.cash-=60
		g.last_expenses+=60
	repeat_sales()

func tournament():
	if state.win==g.day or state.daily_fish<3: return
	state.win=g.day
	g.cash+=45
	g.refresh()
	record("Pier challenge +$45")
	g.save_game()
var talking:Node3D
var old_camera:Transform3D
var old_fov:=0.
var old_actor_yaw:=0.
var old_visible:=false
var stored_controls:=[]

func role_of(i):
	return 5 if i==16 else i%6

func close_portrait():
	if not is_instance_valid(talking): return
	g.camera.transform=old_camera
	g.camera.fov=old_fov
	g.player.visible=old_visible
	talking.rotation.y=old_actor_yaw
	var anim=talking.get_node("Resident/AnimationPlayer")
	anim.process_mode=Node.PROCESS_MODE_INHERIT
	anim.play("Idle",.15)
	for c in stored_controls: c.show()
	stored_controls.clear()
	g.phone.color=Color("04111bbb")
	talking=null

func portrait(page):
	if speaker<0 or page!=FIRST[speaker]: return false
	var npc=g.shore.angler if speaker==16 else g.walkers[speaker]
	if not npc.is_visible_in_tree() or npc.position.distance_to(g.player.position)>2.6: return false
	talking=npc
	old_camera=g.camera.transform
	old_fov=g.camera.fov
	old_actor_yaw=npc.rotation.y
	old_visible=g.player.visible
	for c in g.phone.get_parent().get_children():
		if c!=g.phone and c.visible:
			stored_controls.append(c)
			c.hide()
	g.phone.color=Color("04111b30")
	g.player.hide()
	var front:=Vector3.BACK if speaker==16 else (Vector3.LEFT if npc.position.x>0 else Vector3.RIGHT)
	npc.rotation.y=atan2(-front.x,-front.z)
	var anim=npc.get_node("Resident/AnimationPlayer")
	anim.process_mode=Node.PROCESS_MODE_ALWAYS
	anim.speed_scale=1.
	g.gait_for(npc).special("Idle_Talking")
	var right:=Vector3.UP.cross(front)
	g.camera.position=npc.position+front*1.7+Vector3.UP*1.59
	g.camera.fov=43
	g.camera.look_at(npc.position+Vector3.UP*1.33+right*.59)
	return true

func line_for(i):
	var greeting:="Morning!" if hour()<12 else ("Evening!" if hour()>=17 else "Hey there.")
	if g.market_event==2: greeting="Rough weather today."
	var voices:=[
		"I came down for a weekend. Now I'm looking for a place to stay near the pier.",
		"We get a rush as soon as everyone heads in from the beach. Looking for lunch?",
		"The café is waiting for a parcel. Could you take it over for $65?" if state.paid!=g.day else "Thanks for the delivery. Come see me tomorrow.",
		"I can take $10 off a wholesale order if three locals can vouch for you." if not state.discount else "You're on my preferred list. Your discount is already in the price.",
		"I help small shops get through the quiet weeks. Have you bought a boutique yet?",
		"Cast from either side. When the float dips, hook it, then let the tension drop between pulls."]
	if i==16 and g.shore.on_pier():
		greeting="I'm Finn. I've spent half my life on this pier."
	return greeting+" "+voices[role_of(i)]
