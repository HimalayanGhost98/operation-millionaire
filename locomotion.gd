extends AnimationTree

# Manually advance only visible actors. Blends use measured world displacement,
# including partial stick travel and collision clipping.
var pace:=0.
var cadence:=1.
var duck:=0.
var bank:AnimationPlayer
var gait:AnimationNodeBlendSpace1D
var pose
var action_left:=0.
var action_name:=""
var last_mode:=""
var actor:Node3D

func space(clips:Dictionary)->AnimationNodeBlendSpace1D:
	var mix:=AnimationNodeBlendSpace1D.new()
	mix.min_space=0.
	mix.max_space=5.65
	for point in clips:
		var clip:=AnimationNodeAnimation.new()
		clip.animation=clips[point]
		mix.add_blend_point(clip,point)
	return mix

func setup(n:Node3D,hero:bool):
	name="Locomotion"
	actor=n
	bank=actor.get_node("Resident/AnimationPlayer")
	var graph:=AnimationNodeBlendTree.new()
	gait=space({0.:"Idle",1.55:"Walk",3.2:"Jog_Fwd",5.65:"Sprint"})
	graph.add_node("Stride",gait)
	var outlet:="Stride"
	if hero:
		graph.add_node("Low",space({0.:"Crouch_Idle",1.18:"Crouch_Fwd"}))
		graph.add_node("Posture",AnimationNodeBlend2.new())
		graph.connect_node("Posture",0,"Stride")
		graph.connect_node("Posture",1,"Low")
		outlet="Posture"
		pose=preload("res://stride_pose.gd").new()
		bank.get_parent().get_node("Armature/Skeleton3D").add_child(pose)
	graph.add_node("Cadence",AnimationNodeTimeScale.new())
	graph.connect_node("Cadence",0,outlet)
	graph.connect_node("output",0,"Cadence")
	tree_root=graph
	callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	bank.get_parent().add_child(self)
	anim_player="../AnimationPlayer"
	active=false

func act(clip:String,seconds:float):
	action_name=clip
	action_left=seconds
	special(clip,bank.get_animation(clip).length/seconds)

func special(clip:String,rate:=1.):
	active=false
	if pose: pose.active=false
	if bank.current_animation!=clip:
		bank.play(clip,.1)
	bank.speed_scale=rate
	last_mode=clip

func move(speed:float,dt:float,m=null):
	var hero:bool=m!=null
	if hero:
		action_left=maxf(0.,action_left-dt)
		if m.height>0:
			special("Jump_Start" if m.lift>2.7 else "Jump",3. if m.lift>2.7 else 1.)
			return
		if m.land_time>0 and not m.crouch:
			special("Jump_Land",4.85)
			actor.get_node("Resident").position.y-=.3*sin(m.land_time*PI/.26)
			return
		if action_left>0 and speed<.3:
			special(action_name,bank.speed_scale)
			return
		action_left=0.
		pose.active=true
		pose.lean=m.lean
		pose.side=m.lateral*(-1. if m.backwards else 1.)
		pose.look=clampf(m.heading_delta,-.9,.9)
		duck=move_toward(duck,1. if m.crouch else 0.,dt*5.5)
		set("parameters/Low/blend_position",minf(speed,1.18))
		set("parameters/Posture/blend_amount",duck)
		if speed<.12 and absf(m.turn)>1.: speed=.86
	if not active:
		bank.stop(true)
		bank.speed_scale=1.
		active=true
		pace=0.
	var w:=1.-exp(-dt*16.)
	pace=lerpf(pace,speed,w) if hero else speed
	if pace<.04: pace=0.
	var blend:=pace if pace>=1.55 else 1.55*smoothstep(0.,.72,pace)
	cadence=clampf(speed/1.32,.35,1.42) if pace<1.55 else lerpf(1.17,.84,smoothstep(1.55,3.2,pace))
	if pace>3.2: cadence=lerpf(.84,1.11,smoothstep(3.2,5.65,pace))
	if pace<.08: cadence=1.
	if hero and m.backwards: cadence=-cadence
	set("parameters/Stride/blend_position",blend)
	set("parameters/Cadence/scale",cadence)
	advance(dt)
	last_mode="ground"
	if not hero:
		bank.get_parent().position.y=.078-.17*smoothstep(1.45,3.2,speed)
