extends RefCounted

# The ground point stays authoritative for doors, routing and the economy. The
# visual root follows the steps and ballistic arc without changing floor identity.
var crouch:=false
var sprint:=false
var height:=0.
var lift:=0.
var land_time:=0.
var lean:=Vector2.ZERO
var ground_offset:=0.
var heading_delta:=0.
var lateral:=0.
var backwards:=false
var speed:=0.
var sprinting:=false
var turn:=0.

func on_foot(g)->bool:
	return not (g.driving or g.guiding or g.shore.riding or g.shore.seated or g.shore.stage!=0 or g.phone.visible)

func jump(g):
	if not on_foot(g) or height>0 or lift>0 or land_time>0: return
	crouch=false
	lift=3.95
	g.life.stamina=maxf(0,g.life.stamina-4)

func integrate(g,move:Vector3,v:Vector2,elapsed:float)->Vector3:
	var dt:=minf(elapsed,.2)
	var pos:Vector3=g.player.position
	var available:=on_foot(g)
	if not available:
		sprint=false
		crouch=false
		lift=0
		height=0
	var strength:=minf(1,move.length())
	var local:=move.rotated(Vector3.UP,-g.yaw)
	var strafe:bool=available and (g.first_person or strength<.76) and not sprint
	sprinting=available and not crouch and (sprint or Input.is_key_pressed(KEY_SHIFT)) and strength>.6 and g.life.stamina>0
	var pace:=5.65 if sprinting else (1.18 if crouch else 3.2)
	if strafe: pace=minf(pace,1.78 if local.z>.3 else (2.16 if absf(local.x)>.4 else pace))
	var desired:=move.limit_length(1)*pace
	if g.driving: desired=Vector3.ZERO
	elif g.shore.riding: desired=Vector3(0,0,clampf(v.y,-1,1)*6)
	elif g.shore.seated: desired=Vector3.ZERO
	if g.shore.stage!=0 and move.length()>.12: g.shore.reset_cast()
	var initial:Vector3=g.walk_velocity
	var remaining:=dt
	while remaining>.00001:
		var step:=minf(remaining,.025)
		var response:=11.0
		if g.driving:
			desired=g.drive.step(g,v,step)
			response=55.
		elif height>0: response=3.6
		elif strength<.01: response=14.5
		elif desired.dot(g.walk_velocity)<0: response=18.
		var blend:=1.-exp(-response*step)
		var shift:Vector3=desired*step+(g.walk_velocity-desired)*(blend/response)
		g.walk_velocity=g.walk_velocity.lerp(desired,blend)
		var old:Vector3=g.player.position
		g.move_player_step(old+shift)
		if is_equal_approx(old.x,g.player.position.x) and absf(shift.x)>.00001: g.walk_velocity.x=0
		if is_equal_approx(old.z,g.player.position.z) and absf(shift.z)>.00001: g.walk_velocity.z=0
		if height>0 or lift>0:
			height+=lift*step-5.9*step*step
			lift-=11.8*step
			if height<=0:
				height=0
				lift=0
				land_time=.26
				g.sound.step(g)
		if g.driving and shift.length()>.002 and old.distance_to(g.player.position)<shift.length()*.37:
			g.drive.collide(g)
		remaining-=step
	var travel:Vector3=g.player.position-pos
	var flat:=Vector3(travel.x,0,travel.z)
	speed=flat.length()/maxf(dt,.001)
	if sprinting: g.life.stamina=maxf(0.,g.life.stamina-speed*dt*1.4)
	ground_offset=clampf((ground_offset-travel.y)*exp(-dt*19.),-.13,.13)
	land_time=maxf(0,land_time-dt)
	var angle:float=g.player.rotation.y
	if not g.driving:
		var target:=angle
		if speed>.09:
			target=g.yaw if strafe else atan2(-flat.x,-flat.z)
		elif available and (g.first_person or absf(angle_difference(angle,g.yaw))>1.25):
			target=g.yaw
		g.player.rotation.y=rotate_toward(angle,target,dt*(10.5 if speed>1. else 5.8))
	turn=angle_difference(angle,g.player.rotation.y)/maxf(dt,.001)
	heading_delta=angle_difference(g.player.rotation.y,g.yaw)
	var relative:=flat.rotated(Vector3.UP,-g.player.rotation.y)
	backwards=strafe and relative.z>absf(relative.x)*.8 and speed>.12
	var side:=relative.normalized().x if strafe else 0.
	lateral=lerpf(lateral,side,1.-exp(-dt*13.))
	var accel:Vector3=(g.walk_velocity-initial).rotated(Vector3.UP,-g.player.rotation.y)/maxf(.001,dt)
	var body:=Vector2(clampf(accel.z*.005,-.095,.072)-.085*smoothstep(2.2,5.6,speed),clampf(-accel.x*.004+turn*speed*.004,-.105,.105))
	lean=lean.lerp(body if available else Vector2.ZERO,1.-exp(-dt*9.))
	return travel
