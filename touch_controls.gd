extends RefCounted

var g
var pads:={}
var fingers:={}
var size:=1.
var gain:=1.
const CAR:=["Left","Right","Brake / R","Gas","E-brake","Rear","Horn","Lights"]

func build(game,root):
	g=game
	add(root,"Sprint",Rect2(209,383,94,56))
	add(root,"Crouch",Rect2(606,449,102,60))
	add(root,"Jump",Rect2(654,390,102,48))
	add(root,"Left",Rect2(29,421,100,78))
	add(root,"Right",Rect2(139,421,100,78))
	add(root,"E-brake",Rect2(596,439,98,65))
	add(root,"Brake / R",Rect2(705,417,114,87))
	add(root,"Gas",Rect2(829,396,98,108))
	add(root,"Rear",Rect2(657,331,82,53))
	add(root,"Horn",Rect2(750,331,82,53))
	add(root,"Lights",Rect2(843,331,84,53))
	layout()

func add(root,label:String,rect:Rect2):
	var pad=g.caption(root,rect,label,16)
	pad.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	pad.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pad.add_theme_stylebox_override("normal",g.tile(Color("10283dda"),19))
	pad.hide()
	pads[label]=pad

func layout():
	var s=g.life.state
	size=[.82,1.,1.17][s.stick]
	gain=[.76,1.,1.36][s.gain]
	g.joystick.scale=Vector2.ONE*size
	g.joystick.position=Vector2([15.,34.,69.][s.reach],507.-160*size)
	pads.Sprint.position.x=g.joystick.position.x+size*160+10

func reset():
	fingers.clear()
	g.view.reverse=false
	g.view.free_time=0.
	g.drive.handbrake=false
	g.stick_id=-1
	g.direction=Vector2.ZERO
	g.knob.position=Vector2(48,48)
	g.camera_touches.clear()
	g.map_touches.clear()
	g.marker_tap=false
	g.map_pinch_start=0

func sample(v:Vector2)->Vector2:
	if not g.driving: return v
	var press=fingers.values()
	g.view.reverse=press.has("Rear")
	g.drive.handbrake=press.has("E-brake")
	if press.has("Gas"): v.y=-1.
	if press.has("Brake / R"): v.y=1.
	if press.has("Left"): v.x=-1.
	if press.has("Right"): v.x=1.
	return v

func update():
	var drive:bool=g.driving
	var inset:=maxf(214.,g.joystick.position.x+size*160+10)
	g.notice.position.x=maxf(260.,inset) if drive else inset
	g.notice.size.x=590.-g.notice.position.x
	g.notice.position.y=399. if drive else 451.
	g.action.visible=not drive
	g.car_button.position=Vector2(766,221) if drive else Vector2(766,390)
	g.joystick.visible=not drive or g.life.state.buttons==0
	for k in CAR:
		pads[k].visible=drive and (k not in ["Left","Right"] or g.life.state.buttons!=0)
		if drive: pads[k].modulate=g.MINT if k in fingers.values() or (k=="Lights" and g.drive.lamps_on) else Color.WHITE
	if not drive: g.view.reverse=false
	var can:bool=not g.driving and not g.interior and g.shore.stage==0 and not g.shore.riding and not g.shore.seated and not g.guiding
	pads.Sprint.visible=can and g.life.state.run!=0
	pads.Jump.visible=can
	pads.Crouch.visible=can
	pads.Crouch.text="Stand" if g.motion.crouch else "Crouch"
	pads.Sprint.text="Jog" if g.motion.sprint else "Sprint"
	pads.Sprint.modulate=g.MINT if g.motion.sprint else Color.WHITE
	if not can: g.motion.sprint=false

func handle(id:int,pos:Vector2,pressed:bool)->bool:
	if not pressed:
		if fingers.has(id):
			fingers.erase(id)
			return true
		return false
	for k in pads:
		var pad:Label=pads[k]
		if not pad.is_visible_in_tree() or not pad.get_global_rect().has_point(pos): continue
		fingers[id]=k
		if g.life.state.buzz: Input.vibrate_handheld(16)
		match k:
			"Lights": g.drive.headlights=not g.drive.headlights
			"Horn": g.motor.honk()
			"Jump": g.motion.jump(g)
			"Crouch":
				g.motion.crouch=not g.motion.crouch
				g.motion.sprint=false
			"Sprint":
				g.motion.sprint=not g.motion.sprint
				g.motion.crouch=false
		return true
	return false

func menu(items):
	var s=g.life.state
	for row in [["shoulder","Shoulder",["Left","Middle","Right"]],["sensitivity","Look",["60%","80%","100%","120%","140%"]],["fov","Eye FOV",["60","68","76","84","92"]],["gain","Stick gain",["Low","Normal","High"]],["stick","Stick size",["Small","Normal","Large"]],["reach","Stick inset",["Near","Center","Far"]],["buzz","Haptics",["Off","On"]],["run","Sprint key",["Off","On"]],["buttons","Steering",["Analog","Buttons"]]]:
		var index:int=s[row[0]] if row[0]!="fov" else roundi((s.fov-60.)/8)
		items[row[1]+"  ·  "+row[2][index]]=change.bind(row[0],(index+1)%row[2].size())
	return "Tap a setting to cycle. Pinch the scene to zoom. Haptics require device support."

func change(k,value):
	g.life.state[k]=60+8*value if k=="fov" else value
	layout()
	g.save_game()
	g.show_phone("Controls")
