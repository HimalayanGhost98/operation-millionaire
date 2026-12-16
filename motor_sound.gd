extends RefCounted
const HONKS:=[preload("res://assets/motors/honk_1.wav"),preload("res://assets/motors/honk_2.wav"),preload("res://assets/motors/honk_3.wav")]
const THUD:=preload("res://assets/motors/impact_2.wav")
var horn:=AudioStreamPlayer3D.new()
var event:=AudioStreamPlayer3D.new()
var road:=AudioStreamPlayer.new()
var slide:=AudioStreamPlayer.new()
var exhaust:=AudioStreamPlayer.new()
var moving:=false
var prev_gear:=1
var g
var hum:Array=[]
var bicycle:AudioStreamWAV
var tire:AudioStreamWAV

func loop(tone:int)->AudioStreamWAV:
	var wav:=AudioStreamWAV.new()
	wav.mix_rate=16000
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes:=PackedByteArray()
	bytes.resize(32000)
	var rng:=RandomNumberGenerator.new()
	rng.seed=153
	var filter:=0.
	for i in 16000:
		var t:=i/16000.
		filter=lerpf(filter,rng.randf_range(-1.,1.),.141)
		var x:=filter
		match tone:
			1: x=sin(t*TAU*640+2.*sin(t*TAU*7)+filter)*.31+filter
			2,3,4:
				var phase:float=t*TAU*[42,56,92][tone-2]
				x=.36*sin(phase)+.16*sin(phase*2.+.44)+.076*sin(phase*5.)+.05*filter
			5: x=exp(-fmod(t*16.,1.)*15.)*filter
		bytes.encode_s16(i*2,int(clampf(x,-1.,1.)*30000))
	wav.data=bytes
	wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wav.loop_end=16000
	return wav

func setup(game):
	g=game
	for p in [horn,event,road,slide,exhaust]:
		g.add_child(p)
		p.bus="Vehicles"
		p.volume_db=-21
	tire=loop(0)
	slide.stream=loop(1)
	bicycle=loop(5)
	for i in range(2,5): hum.append(loop(i))
	event.stream=THUD
	horn.unit_size=4
	event.unit_size=4

func honk():
	if not g.driving or horn.playing: return
	horn.stream=HONKS[2 if g.vehicle_id==6 else (1 if g.vehicle_id in [1,3,4] else 0)]
	horn.position=g.player.position
	horn.volume_db=-13
	horn.play()

func thump(pitch,db):
	event.position=g.personal_car.position
	event.volume_db=db
	event.pitch_scale=pitch
	event.play()

func mix(dt):
	var d=g.drive
	var active:bool=g.driving or g.shore.riding
	if active!=moving:
		moving=active
		if active:
			road.stream=bicycle if g.shore.riding else tire
			road.volume_db=-65
			road.play()
			if g.driving:
				exhaust.stream=hum[[1,0,2,0,0,1,2,1,0][g.vehicle_id]]
				exhaust.play()
				slide.volume_db=-70
				slide.play()
				thump(1.45,-21)
		else:
			exhaust.stop()
			road.stop()
			slide.stop()
	if not active: return
	var w:=1.-exp(-dt*9.)
	var speed:float=g.walk_velocity.length()
	road.volume_db=lerpf(road.volume_db,clampf(-46.+speed*2.,-51.,-22.),w)
	road.pitch_scale=clampf(.55+speed*.099,.55,2.2)
	if not g.driving: return
	var pitch:float=(.58+d.rpm/4080.)*(1.28 if g.vehicle_id==6 else .85 if g.vehicle_id in [3,4] else 1.)
	g.engine.pitch_scale=lerpf(g.engine.pitch_scale,pitch,w)
	g.engine.volume_db=lerpf(g.engine.volume_db,-24.+6.*d.gas-(5. if d.shift>0 else 0.),w)
	exhaust.pitch_scale=pitch*(.86 if d.shift>0 else 1.)
	exhaust.volume_db=-30.+d.gas*6.
	slide.volume_db=lerpf(slide.volume_db,-60.+41.*d.skid,w)
	slide.pitch_scale=.7+speed*.034
	if d.impact>0:
		thump(.82,-12)
		d.impact=0.
	elif prev_gear!=d.gear: thump(1.24,-32.)
	prev_gear=d.gear
