extends RefCounted

const Cars=preload("res://vehicle.gd")
const COLORS:=["Factory","Lagoon","Garnet","Pearl","Graphite","Gold"]
const PAINT:=["","086c76","ad253e","e7e7e1","262c38","e5a232"]
const METALS:=["Bright","Graphite","Bronze"]
const ALLOY:=["d5dcdf","424655","c28d56"]

var g
var paint:=0
var rim:=0
var stored:=[]
var trial:={}
var left:=0.
var selected:=0

func active()->Array:
	return [g.vehicle_id,g.condition,g.drive.fuel,paint,rim]

func read_car(value)->Array:
	if not value is Array or value.size()!=5: return []
	for x in value:
		if typeof(x) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(x): return []
	if value[0]<0 or value[0]>=Cars.COST.size(): return []
	return [int(value[0]),clampf(value[1],0,100),clampf(value[2],0,100),clampi(value[3],0,5),clampi(value[4],0,2)]

func load_record(data):
	stored.clear()
	paint=0
	rim=0
	g.drive.fuel=100.
	if not data is Dictionary: return
	var current:=read_car(data.get("active",[]))
	if current and current[0]==g.vehicle_id:
		g.drive.fuel=current[2]
		paint=current[3]
		rim=current[4]
	if data.get("cars") is Array:
		for row in data.cars.slice(0,4):
			var info:=read_car(row)
			if info: stored.append(info)

func save_record()->Dictionary:
	return {"active":active(),"cars":stored}

func custom():
	var car:Node3D=g.personal_car
	var tint:=Color(Cars.DEFAULT_PAINT[g.vehicle_id] if paint==0 else PAINT[paint])
	var mat=car.get_meta("paint")
	mat.set_shader_parameter("lacquer",tint)
	mat.set_shader_parameter("alloy",Color(ALLOY[rim]))
	if g.vehicle_id==6:
		car.get_node("Frame/Fairing").material_override.albedo_color=tint

func load_car(row:Array):
	g.vehicle_id=row[0]
	g.condition=row[1]
	g.drive.fuel=row[2]
	paint=row[3]
	rim=row[4]
	g.car_owned=true
	g.build_personal_car()
	g.destination=10

func value()->int:
	var amount:=0
	for row in stored: amount+=int(Cars.COST[row[0]]*(.35+.0025*row[1]))
	return amount

func refuel_cost()->int:
	return ceili((100.-g.drive.fuel)*.52)

func service(task:String):
	if not g.car_owned: return
	if g.driving and (absf(g.road_speed)>.15 or task!="Fuel"):
		g.notice.text="Come to a stop to refuel. Park before making changes."
		return
	var cost:=refuel_cost() if task=="Fuel" else (25 if task=="Paint" else 16)
	if g.cash<cost:
		g.notice.text="You need $%d for that service."%cost
		return
	g.cash-=cost
	match task:
		"Fuel": g.drive.fuel=100.
		"Paint": paint=(paint+1)%COLORS.size()
		"Wheels": rim=(rim+1)%ALLOY.size()
	custom()
	g.refresh()
	g.save_game()
	g.notice.text="Service complete • $%d"%cost

func market(used:bool,trade:bool):
	if g.driving or (g.interior and g.life.inside!=8): return
	if g.car_owned and not trade and stored.size()>=4:
		g.notice.text="All four storage spaces are occupied."
		return
	var cost:int=price(used)-(g.resale() if trade else 0)
	if g.cash<cost:
		g.notice.text="You need another $%d."%(cost-g.cash)
		return
	if g.interior: g.life.leave()
	if g.car_owned and not trade: stored.append(active())
	g.cash-=cost
	load_car([selected,68. if used else 100.,54. if used else 100.,0,0])
	g.notice.text="Collect your %s on 16th Street."%Cars.NAMES[selected]
	g.refresh()
	g.save_game()

func swap(i:int):
	if g.driving or i>=stored.size() or i<0: return
	if g.interior: g.life.leave()
	var row=stored.pop_at(i)
	if g.car_owned: stored.append(active())
	load_car(row)
	g.refresh()
	g.save_game()
	g.notice.text="Vehicle ready on 16th Street."

func price(used:bool)->int:
	return ceili(Cars.COST[selected]*(.72 if used else 1.))

func begin_trial():
	if not trial.is_empty() or g.driving or (g.interior and g.life.inside!=8): return
	if g.interior: g.life.leave()
	g.save_game()
	trial={"row":active(),"owned":g.car_owned,"pose":g.personal_car.transform,"at":g.player.transform,"yaw":g.yaw,"nav":g.destination,"view":g.first_person}
	left=45.
	load_car([selected,100.,100.,0,0])
	g.player.position=g.personal_car.position
	g.toggle_car()
	g.notice.text="45-second test drive • Exit to return"

func finish_trial():
	if trial.is_empty(): return
	g.engine.stop()
	g.controls.reset()
	g.driving=false
	g.road_speed=0.
	g.drive.reset()
	g.walk_velocity=Vector3.ZERO
	load_car(trial.row)
	g.car_owned=trial.owned
	g.personal_car.transform=trial.pose
	g.personal_car.visible=g.car_owned
	g.destinations[10]=g.personal_car.position
	g.destination=trial.nav
	g.player.transform=trial.at
	g.player.get_node("Resident").rotation.z=0.
	g.player.show()
	g.first_person=trial.view
	g.yaw=trial.yaw
	g.head_yaw=g.yaw
	trial={}
	g.refresh()
	g.notice.text="Vehicle returned • No charge"

func page(name:String,items:Dictionary)->String:
	if name=="Trial":
		items["Return car"]=finish_trial
		return "%s  /  %d seconds left. Exit to return without charge."%[Cars.NAMES[selected],ceili(left)]
	if name=="Garage":
		if not g.driving and (not g.interior or g.life.inside==8):
			for i in Cars.COST.size():
				items["%s   $%d"%[Cars.NAMES[i],Cars.COST[i]]]="Model"+str(i)
		if g.car_owned or stored: items["My vehicles"]="My vehicles"
		if g.driving: items["Refuel • $%d"%refuel_cost()]=service.bind("Fuel")
		if items.is_empty(): return "Leave this building to trade vehicles."
		return "Atlantic Motors   /   Cash $%d\nChoose a model for used prices and a free test drive."%g.cash if not g.driving else "Stop to refuel. Park and exit to trade."
	if name.begins_with("Model"):
		selected=int(name.trim_prefix("Model"))
		for used in [false,true]:
			var mode:="Used" if used else "New"
			items["%s  $%d"%[mode,price(used)]]=market.bind(used,false)
			if g.car_owned: items["Trade for "+mode.to_lower()]=market.bind(used,true)
		items["Test drive • 45s"]=begin_trial
		items["All models"]="Garage"
		return "%s  /  New 100%%  •  Used 68%%  /  Cash $%d\nTrade applies $%d credit. Buying stores your current car."%[Cars.NAMES[selected],g.cash,g.resale()]
	if name=="My vehicles":
		if stored: items["Stored vehicles"]="Stored"
		if not g.car_owned: return "Choose a stored vehicle to drive."
		if not g.driving:
			items["Locate vehicle"]=110
			items["Sell   $%d"%g.resale()]=48
			items["Service   $%d"%(ceili(100-g.condition)*2)]=49
			items["Paint %s • $25"%COLORS[(paint+1)%6]]=service.bind("Paint")
			if g.vehicle_id!=6: items["Rims %s • $16"%METALS[(rim+1)%3]]=service.bind("Wheels")
		items["Refuel • $%d"%refuel_cost()]=service.bind("Fuel")
		return "%s  /  %d%% condition  /  %d%% fuel\n%s  •  Cash $%d  •  %d of 4 garage spaces used"%[Cars.NAMES[g.vehicle_id],g.condition,g.drive.fuel,COLORS[paint],g.cash,stored.size()]
	if name=="Stored":
		for i in stored.size():
			items["%d   %s   %d%%"%[i+1,Cars.NAMES[stored[i][0]],stored[i][1]]]=swap.bind(i)
		return "Select a car to swap with your current vehicle at no cost."
	return ""
