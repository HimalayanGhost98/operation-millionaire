extends RefCounted

# Acceleration, braking, lateral grip, sprung body response, wheelbase.
const TUNE:=[
	[5.8,11.8,9.,.94,2.38],[5.2,11.,8.3,1.33,2.49],[9.4,15.,12.2,.57,2.41],
	[4.85,10.7,7.9,1.25,2.65],[4.1,9.4,7.6,1.47,2.75],[5.5,11.8,9.2,.97,2.36],
	[8.7,13.2,10.4,.45,1.42],[5.2,11.9,9.4,1.,1.99],[7.5,13.,10.,.87,2.62]]
var handbrake:=false
var headlights:=false
var gas:=0.
var slip:=0.
var rpm:=840.
var gear:=1
var shift:=0.
var reverse_delay:=0.
var spring:=Vector3.ZERO
var spring_rate:=Vector3.ZERO
var fuel:=100.
var damage_delay:=0.
var distance:=0.
var impact:=0.
var skid:=0.
var flash:=0.
var blinker:=0.
var lamps_on:=false

func reset():
	gas=0.
	slip=0.
	spring=Vector3.ZERO
	spring_rate=Vector3.ZERO
	rpm=840.
	gear=1
	shift=0.
	damage_delay=0.
	impact=0.
	reverse_delay=0.
	handbrake=false
	skid=0.

func step(g,input:Vector2,dt:float)->Vector3:
	var id:int=g.vehicle_id
	var t:Array=TUNE[id]
	var old:float=g.road_speed
	var speed:=absf(old)
	var throttle:=clampf(-input.y,-1.,1.)
	var wheel:float=-input.x
	var brake:bool=handbrake or Input.is_key_pressed(KEY_SPACE)
	gas=move_toward(gas,absf(throttle),dt*(4.7 if absf(throttle)>gas else 8.))
	g.braking=brake or throttle*old<-.025
	var top:float=g.Vehicle.MAX_SPEED[id]*(.63+.0037*g.condition)
	var acceleration:float=t[0]*(1.-.56*clampf(speed/top,0.,1.))
	reverse_delay=maxf(0.,reverse_delay-dt)
	if g.braking:
		g.road_speed=move_toward(old,0.,dt*t[1]*(.82 if brake else 1.))
		if old>0. and is_zero_approx(g.road_speed): reverse_delay=.19
	elif absf(throttle)<.045 or fuel<=0 or reverse_delay>0:
		g.road_speed=move_toward(old,0.,dt*(1.25+speed*.115))
	else:
		var wanted:float=throttle*(top if throttle>0 else 4.4)
		g.road_speed=move_toward(old,wanted,dt*acceleration*(.25+.75*gas))
	var lock:=lerpf(.64,.184,smoothstep(1.,16.,speed))
	var turn:=clampf(wheel,-1,1)
	g.steering=lerpf(g.steering,lock*turn*(.65+.35*absf(turn)),1.-exp(-dt*(9.8 if absf(turn)>.02 else 13.)))
	var angular:float=g.road_speed*tan(g.steering)/t[4]
	var grip:float=t[2]*(.73 if g.market_event==2 else 1.)*(.47 if brake else 1.)
	var force:=angular*speed
	var excess:=maxf(0.,absf(force)-grip)
	skid=clampf(excess/10.+(.55 if brake and speed>4 else 0.),0.,1.)
	var torque:=clampf(angular,-grip/maxf(speed,1.),grip/maxf(speed,1.))
	g.player.rotation.y+=lerpf(torque,angular,.44 if brake else .12)*dt
	slip=lerpf(slip,signf(force)*minf(excess*.22,speed*.32)*signf(g.road_speed),1.-exp(-dt*(3.1 if brake else 7.6)))
	var accel:float=(g.road_speed-old)/dt
	var target:=Vector3(clampf(-accel*.006,-.065,.087),0,clampf(-force*.009,-.12,.12))*float(t[3])
	if id==6: target.z=clampf(force*.053,-.43,.43)
	spring_rate+=((target-spring)*113.-spring_rate*15.)*dt
	spring+=spring_rate*dt
	shift=maxf(shift-dt,0.)
	if speed>gear*4.8 and gear<5 and shift==0:
		gear+=1
		shift=.16
	elif speed<(gear-1)*4.8-1.2 and gear>1 and shift==0:
		gear-=1
		shift=.12
	var desired_rpm:float=(850.+speed*630./(.72+gear*.28)+gas*520.)*(.73 if shift>0 else 1.)
	rpm=lerpf(rpm,minf(7100.,desired_rpm),1.-exp(-dt*10.))
	damage_delay=maxf(0.,damage_delay-dt)
	return -g.player.basis.z*g.road_speed+g.player.basis.x*slip

func collide(g):
	if absf(g.road_speed)>3. and damage_delay<=0:
		impact=absf(g.road_speed)
		damage_delay=.65
		g.condition=maxf(0.,g.condition-impact*.31)
		spring_rate.x=.72
	g.road_speed*=.18
	slip=0.
	g.walk_velocity*=.18

func display(g,travel:Vector3,dt:float,night:bool):
	var car:Node3D=g.personal_car
	distance+=travel.length()
	fuel=maxf(0.,fuel-travel.length()*(.010+.007*gas)*(.71 if g.vehicle_id==6 else 1.))
	var frame:Node3D=car.get_node("Frame")
	if g.vehicle_id!=6:
		var shell:Node3D=frame.get_node("Body")
		shell.rotation=spring
		shell.position.y=sin(distance*2.7)*.008*minf(1.,absf(g.road_speed)*.22)
	else:
		frame.rotation.z=spring.z
		g.player.get_node("Resident").rotation.z=-spring.z
	lamps_on=headlights or night
	flash=fposmod(flash+dt,.76)
	if absf(g.steering)>.11: blinker=signf(g.steering)
	elif absf(g.steering)<.04: blinker=0.
	var paint=car.get_meta("paint")
	paint.set_shader_parameter("signal",blinker if flash<.4 else 0.)
	paint.set_shader_parameter("beam",float(lamps_on))
	var letter:="R" if g.road_speed<-.01 else ("P" if absf(g.road_speed)<.02 else "D%d"%gear)
	g.speedometer.text="%s   %d mph   •   %d%% fuel"%[letter,roundi(absf(g.road_speed)*2.237),ceili(fuel)]
	if fuel<=0: g.speedometer.text="Empty  •  Garage → Refuel"
