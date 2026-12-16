extends RefCounted

# The playable grid is compressed to twelve units per block. A crossing phase
# covers both directions. Drivers already inside finish clearing the junction.
var g
var lights:=[]
var speeds:=PackedFloat32Array()
var waiting:=PackedFloat32Array()
var last_stop:=[]
var crossing:=[]
var last_cross:=[]
var signals:=[Color("62eaad"),Color("ffba4a"),Color("ff413d")]
var lamps:=[]
var time:=0.
var quiet:=false

func in_service(i:int)->bool:
	return not (quiet and i in [1,4,6,7])


func setup(game):
	g=game
	for tint in signals:
		var lens:=StandardMaterial3D.new()
		lens.albedo_color=tint
		lens.emission_enabled=true
		lens.emission=tint
		lamps.append(lens)
	for row in range(-5,6):
		var z:=float(row*36)
		for sign in [-1,1]:
			var x:float=sign*2.72
			var base:=Vector3(x,0,z+sign*2.47)
			g.cube(base+Vector3.UP*1.98,Vector3(.09,3.9,.09),Color("33414a"))
			g.cube(base+Vector3(-sign*.83,3.88,0),Vector3(1.76,.095,.1),Color("33414a"))
			var at:=base+Vector3(-sign*1.52,3.5,0)
			g.cube(at,Vector3(.41,.86,.28),Color("263742"))
			var bulb=g.rounded(at,Vector3(.234,.234,.102),Color.BLACK,g.world)
			bulb.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			bulb.visibility_range_end=38.
			lights.append([bulb,at+Vector3.BACK*.15*sign,z])
	speeds.resize(g.cars.size())
	waiting.resize(g.cars.size())
	for i in g.cars.size():
		last_stop.append(-999.)
		if i in [4,7,8,9]: g.cars[i].position.x-=14.
	for i in g.walkers.size():
		g.walkers[i].position=Vector3(3.83 if i%2==0 else -3.83,0,-188.+i*23.25)
		crossing.append(0.)
		last_cross.append(-999.)

func phase(z:float)->float:
	return fposmod(time+roundf(z/36.)*4.,22.)

func state(z:float)->int:
	var t:=phase(z)
	return 0 if t<12. else (1 if t<14. else 2)

func safe_walk(z:float)->bool:
	if g.car_owned and absf(g.personal_car.position.x)<3. and absf(g.personal_car.position.z-z)<4.5: return false
	for car in g.cars:
		if absf(car.position.x)<3 and absf(car.position.z-z)<3.05: return false
	return true

func pedestrians(dt:float):
	for i in g.walkers.size():
		var n:Node3D=g.walkers[i]
		var forward:=1. if i%2==0 else -1.
		var pace:float=.8+i*.03
		var z:=roundf(n.position.z/36.)*36.
		if i%3==0 and absf(n.position.z-z-1.9)<.2 and last_cross[i]!=z:
			if phase(z)>14. and phase(z)<16. and safe_walk(z+1.9):
				crossing[i]=-signf(n.position.x)*3.83
				last_cross[i]=z
		var heading:=Vector3(0,0,forward)
		if crossing[i]!=0:
			heading=Vector3(signf(crossing[i]),0,0)
			pace=1.53
			if absf(n.position.x-crossing[i])<pace*dt:
				n.position.x=crossing[i]
				crossing[i]=0.
				heading=Vector3(0,0,forward)
		var proposed:=n.position+heading*pace*dt
		if crossing[i]!=0. and g.car_owned and proposed.distance_to(g.personal_car.position)<2.1:
			pace=0.
		else: n.position=proposed
		n.position.z=fposmod(n.position.z+192.,372.)-192.
		n.rotation.y=rotate_toward(n.rotation.y,atan2(-heading.x,-heading.z),dt*10.)
		n.visible=not g.interior and n.position.distance_squared_to(g.player.position)<(625. if g.graphics_mode==0 else 3025.) and g.life.routine(i)
		if n.visible: g.animate_person(n,pace>0,pace)

func tick(dt:float,night:bool):
	dt=minf(dt,.2)
	quiet=night
	time+=dt
	pedestrians(dt)
	for entry in lights:
		if absf(g.player.position.z-entry[2])>42: continue
		var color:=state(entry[2])
		entry[0].material_override=lamps[color]
		entry[0].position=entry[1]+Vector3.UP*(color-1)*.247
	var best:=26.
	for i in g.cars.size():
		var car:Node3D=g.cars[i]
		if not in_service(i):
			car.hide()
			continue
		var sign_z:=1. if i%2==0 else -1.
		var atlantic:bool=i not in [4,7,8,9]
		var lane:float=(-1.01*sign_z)+(0. if atlantic else -14.)
		var z:=car.position.z
		var next:=ceilf(z*sign_z/36.)*36.*sign_z
		var dist:float=(next-z)*sign_z
		var gap:=50.
		var goal:float=4.3+.47*(i%4)
		if atlantic and state(next)!=0 and dist>3.7:
			gap=minf(gap,dist-4.06)
		# A cargo van or cab pulls over at the next midpoint once per block.
		if i in [3,5]:
			var stop:=roundf((z-6.)/36.)*36.+6.
			var away:float=(stop-z)*sign_z
			if away>-.2 and away<6. and last_stop[i]!=stop:
				lane=-1.59*sign_z
				gap=minf(gap,away)
				if away<.33:
					waiting[i]=3.3
					last_stop[i]=stop
		if waiting[i]>0:
			waiting[i]=maxf(0.,waiting[i]-dt)
			lane=-1.59*sign_z
			gap=0.
		car.position.x=move_toward(car.position.x,lane,dt*.55)
		for j in g.cars.size():
			if not in_service(j): continue
			var other:Node3D=g.cars[j]
			if other==car or absf(car.position.x-other.position.x)>1.63: continue
			var separation:=fposmod((other.position.z-z)*sign_z,372.)
			gap=minf(gap,separation-4.23)
		if g.car_owned and absf(g.personal_car.position.x-car.position.x)<1.74:
			var ahead:float=(g.personal_car.position.z-z)*sign_z
			if ahead>0: gap=minf(gap,ahead-4.28)
		if not g.interior and not g.driving and absf(g.player.position.x-car.position.x)<1.35:
			var ahead:float=(g.player.position.z-z)*sign_z
			if ahead>0: gap=minf(gap,ahead-2.55)
		if atlantic:
			for j in crossing.size():
				if crossing[j]==0. or not g.walkers[j].visible: continue
				var ahead:float=(g.walkers[j].position.z-z)*sign_z
				if ahead>0: gap=minf(gap,ahead-2.85)
		var target:=minf(goal,sqrt(7.5*maxf(0.,gap)))
		var braking:=target<speeds[i]-.05 or target<.1
		speeds[i]=move_toward(speeds[i],target,dt*(5.6 if braking else 2.55))
		var travel:=minf(maxf(0.,gap),speeds[i]*dt)
		car.position.z=fposmod(z+sign_z*travel+192.,372.)-192.
		var d:=car.position.distance_squared_to(g.player.position)
		car.visible=not g.interior and d<g.view_limit*g.view_limit
		if car.visible:
			var close:bool=d<(324. if g.graphics_mode==0 else 961.)
			g.Vehicle.detail_level(car,close)
			if close:
				g.Vehicle.roll(car,travel,0.,braking)
				car.get_meta("paint").set_shader_parameter("beam",float(night))
			if travel>.01 and d<best*best:
				best=sqrt(d)
				g.traffic_audio.position=car.position
	g.traffic_audio.volume_db=lerpf(g.traffic_audio.volume_db,-65. if g.interior or g.driving else -19.-best*1.45,minf(1,dt*5))
	g.traffic_audio.pitch_scale=1.37-best*.016
