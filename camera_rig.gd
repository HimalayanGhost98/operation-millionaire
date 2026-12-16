extends RefCounted

var drag:=Vector2.ZERO
var reverse:=false
var arms:MeshInstance3D
var free_time:=0.
var drive_zoom:=1.
var eye_lift:=0.

func rotate(g,delta:Vector2):
	drag+=delta*.007*(.6+g.life.state.sensitivity*.2)
	free_time=1.6

func orbit(g,dt):
	var applied:=drag*(1.-exp(-20.*dt))
	drag-=applied
	g.yaw-=applied.x
	if g.first_person:
		g.head_pitch=clampf(g.head_pitch-applied.y,-1.553,1.21)
	else: g.camera_pitch=clampf(g.camera_pitch+applied.y*3.6,1.22,12.)
	free_time=maxf(0,free_time-dt)
	if g.driving and free_time<=0:
		g.head_pitch=lerpf(g.head_pitch,0.,1.-exp(-dt*5.2))
		g.yaw=lerp_angle(g.yaw,g.player.rotation.y,1.-exp(-dt*5.2))

func build_arms(g):
	# Keep the actual skin weights of the forearms. The two views share a rig.
	var skin:MeshInstance3D=g.player.get_node("Resident/Armature/Skeleton3D/SuperHero_Male")
	var data:=skin.mesh.surface_get_arrays(0)
	var idx:PackedInt32Array=data[Mesh.ARRAY_INDEX]
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var selected:=PackedInt32Array()
	for i in range(0,idx.size(),3):
		if absf(points[idx[i]].x)>.39:
			selected.append(idx[i])
			selected.append(idx[i+1])
			selected.append(idx[i+2])
	data[Mesh.ARRAY_INDEX]=selected
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	mesh.surface_set_material(0,skin.mesh.surface_get_material(0))
	arms=MeshInstance3D.new()
	arms.mesh=mesh
	arms.skin=skin.skin
	skin.get_parent().add_child(arms)
	arms.skeleton=skin.skeleton
	for m in g.player.find_children("*","MeshInstance3D",true,false):
		if m!=arms: m.layers=2
	arms.layers=4

func clearance(g,origin:Vector3,end:Vector3)->Vector3:
	# Cast again after damping so a rapid orbit can't sweep the camera through a corner.
	var ray:=end-origin
	var steps:=maxi(2,ceili(ray.length()/.29))
	for i in range(1,steps+1):
		var sample:=origin+ray*float(i)/steps
		var blocked:bool=g.blocked_at(Vector2(sample.x,sample.z))
		if sample.y<3.8 and absf(sample.x-29.)<1.1 and absf(sample.z-22.52)<1.: blocked=true
		if blocked:
			return origin+ray*maxf(.04,(i-1.15)/steps)
	return end

func frame(g,dt):
	var camera:Camera3D=g.camera
	var player:Node3D=g.player
	var m=g.motion
	var yaw:float=g.yaw+(PI if g.driving and reverse else 0.)
	var pitch:float=g.camera_pitch
	var zoom:float=drive_zoom if g.driving else g.zoom
	var fish:bool=g.shore.stage!=0
	var w:=1.-exp(-dt*12.)
	eye_lift=lerpf(eye_lift,m.height*.84-(.4 if m.crouch else 0.),w)
	camera.cull_mask=0xfffff & ~(2 if g.first_person else 4)
	if g.driving and g.first_person:
		camera.rotation.z=0.
		camera.position=player.position-player.basis.z*.37+Vector3.UP*1.23
		camera.rotation=Vector3(g.head_pitch-.065,yaw,0)
		camera.fov=g.life.state.fov+4
		g.personal_car.hide()
		player.hide()
	elif g.first_person:
		if not arms: build_arms(g)
		player.show()
		arms.material_override=player.get_node("Resident/Armature/Skeleton3D/SuperHero_Male").material_override
		g.head_yaw=lerp_angle(g.head_yaw,yaw,minf(dt*15.,1.))
		var bob:=sin(g.stride_phase)*.011*minf(m.speed/3.2,1.) if m.height==0 else 0.
		g.smooth_pitch=lerpf(g.smooth_pitch,g.head_pitch,minf(dt*14.,1.))
		camera.position=player.position+Vector3(0,1.68+eye_lift+bob-(.41 if g.shore.seated else 0.),0)
		camera.rotation=Vector3(g.smooth_pitch,g.head_yaw,0.)
		camera.fov=lerpf(camera.fov,clampf(g.life.state.fov*zoom,48.,98.),w)
	else:
		player.visible=not g.driving or g.vehicle_id==g.Vehicle.BIKE
		var shoulder:float=(g.life.state.shoulder-1)*.47
		var forward:=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		var right:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
		var focus:=player.position+Vector3.UP*(1.08+eye_lift*.56)+right*shoulder*.77+forward*.52
		var expand:=smoothstep(3.,5.65,m.speed)
		var bob:=.014*sin(g.stride_phase)*minf(m.speed/2.,1.)
		var offset:=Vector3(shoulder,pitch+bob+eye_lift*.6,3.56+expand*.44)
		var fov:=62.+expand*5.
		if g.driving:
			offset=Vector3(0,pitch+.26,5.05+.045*absf(g.road_speed))
			focus=player.position+Vector3.UP*.83+forward*1.47
			fov=62.+absf(g.road_speed)*.49
		elif g.shore.on_pier():
			var tilt:=smoothstep(3.,12.,pitch)
			offset=Vector3(shoulder*.6,lerpf(2.95,7.,tilt),lerpf(4.,.35,tilt))
			if fish:
				fov=75.
				offset=Vector3(0,4.9,2.95) if g.shore.stage!=4 else Vector3(0,2.42,1.65)
				focus=player.position-player.basis.z*(.82 if g.shore.stage==4 else 2.8)
				focus.y+=1.72 if g.shore.stage==4 else -.04
		elif g.interior:
			offset=Vector3(0,3.8,3.82)
			fov=73.
		camera.fov=lerpf(camera.fov,fov,w)
		var pivot:=player.position+Vector3.UP*(1.26+eye_lift*.59)
		var desired:=player.position+offset.rotated(Vector3.UP,yaw)*zoom
		if g.interior:
			desired.x=clampf(desired.x,-6.4,6.4)
			desired.z=maxf(-5.5,desired.z)
		else:
			desired=clearance(g,pivot,desired)
		var pos:=camera.position.lerp(desired,1. if reverse else w)
		if not g.interior: pos=clearance(g,pivot,pos)
		camera.position=pos
		if pos.distance_squared_to(pivot)<.53 and not g.driving:
			camera.cull_mask&=~2
			focus=pivot+forward*2.
		if (focus-pos).cross(Vector3.UP).length_squared()>.00001: camera.look_at(focus)
