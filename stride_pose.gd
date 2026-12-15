extends SkeletonModifier3D

var lean:=Vector2.ZERO
var side:=0.
var look:=0.
var legs: Array=[]
var pelvis:int
var chest:int
var neck:int

func rotate_joint(sk:Skeleton3D,id:int,b:Basis):
	var t:=sk.get_bone_global_pose(id)
	t.basis=b*t.basis
	sk.set_bone_global_pose(id,t)

func _process_modification():
	var sk:=get_skeleton()
	if not sk: return
	if legs.is_empty():
		for suffix in ["_r","_l"]:
			legs.append([sk.find_bone("thigh"+suffix),sk.find_bone("foot"+suffix),sk.find_bone("ball"+suffix)])
		pelvis=sk.find_bone("pelvis")
		chest=sk.find_bone("spine_02")
		neck=sk.find_bone("neck_01")
	# Rotate each hip about its socket, leaving the torso facing the camera heading.
	var floor_y:=1.
	for chain in legs:
		if absf(side)>.01: rotate_joint(sk,chain[0],Basis(Vector3.UP,-side*1.44))
		var ankle:=sk.get_bone_global_pose(chain[1]).origin
		var toe:=sk.get_bone_global_pose(chain[2]).origin
		floor_y=minf(floor_y,minf(ankle.y-.055,toe.y))
	var root:=sk.get_bone_global_pose(pelvis)
	root.origin.y+=clampf(.047-floor_y,-.47,.075)
	sk.set_bone_global_pose(pelvis,root)
	rotate_joint(sk,chest,Basis.from_euler(Vector3(-lean.x,look*.23,-lean.y)))
	rotate_joint(sk,neck,Basis(Vector3.UP,look*.59))
