extends SkeletonModifier3D

# Solve each two-bone chain after the imported idle clip. Targets are relative to the actor.
var right:=Vector3(.12,1.28,-.31)
var left:=Vector3(-.04,1.26,-.28)
var arms: Array=[]

func _process_modification():
	var sk:=get_skeleton()
	if not sk: return
	if arms.is_empty():
		for suffix in ["_r","_l"]:
			arms.append([sk.find_bone("upperarm"+suffix),sk.find_bone("lowerarm"+suffix),sk.find_bone("hand"+suffix)])
	var actor:=sk.get_node("../../..") as Node3D
	var local:=sk.global_transform.affine_inverse()*actor.global_transform
	for i in 2:
		var chain=arms[i]
		var shoulder:Vector3=sk.get_bone_global_pose(chain[0]).origin
		var elbow:Vector3=sk.get_bone_global_pose(chain[1]).origin
		var wrist:Vector3=sk.get_bone_global_pose(chain[2]).origin
		var target:=local*(right if i==0 else left)
		var upper:=elbow.distance_to(shoulder)
		var lower:=wrist.distance_to(elbow)
		var reach:=clampf(shoulder.distance_to(target),absf(upper-lower)+.001,upper+lower-.001)
		var direction:=shoulder.direction_to(target)
		var along:=(upper*upper-lower*lower+reach*reach)/(2.*reach)
		var pole:=local.basis*Vector3(.65 if i==0 else -.65,-1,.25)
		var bend:=pole.slide(direction).normalized()*sqrt(maxf(0,upper*upper-along*along))
		var joint:=shoulder+along*direction+bend
		aim(sk,chain[0],elbow-shoulder,joint-shoulder)
		var adjusted:=sk.get_bone_global_pose(chain[2]).origin
		aim(sk,chain[1],adjusted-joint,shoulder+direction*reach-joint)

func aim(sk:Skeleton3D,bone:int,current:Vector3,goal:Vector3):
	var pose:=sk.get_bone_global_pose(bone)
	pose.basis=Basis(Quaternion(current.normalized(),goal.normalized()))*pose.basis
	sk.set_bone_global_pose(bone,pose)
