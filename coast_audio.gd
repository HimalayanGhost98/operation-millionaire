extends RefCounted

const OPEN = preload("res://assets/coast/doors_glass_door_open.ogg")
const CLOSE = preload("res://assets/coast/doors_glass_door_close.ogg")
const SPLASH = preload("res://assets/coast/default_water_footstep.1.ogg")
const STEPS = [
	preload("res://assets/coast/default_hard_footstep.1.ogg"),
	preload("res://assets/coast/default_hard_footstep.2.ogg"),
	preload("res://assets/coast/default_wood_footstep.1.ogg"),
	preload("res://assets/coast/default_wood_footstep.2.ogg"),
	preload("res://assets/coast/default_sand_footstep.1.ogg"),
	preload("res://assets/coast/default_sand_footstep.2.ogg")]
const WATER = [preload("res://assets/coast/wave_21.ogg"),preload("res://assets/coast/wavecrash_21.ogg")]
const WIND = preload("res://assets/coast/wind_11.ogg")
const GULL = preload("res://assets/coast/gull.ogg")
const TRADE = preload("res://assets/coast/market.ogg")
var wind:=AudioStreamPlayer.new()
var room:=AudioStreamPlayer3D.new()
var gull:=AudioStreamPlayer3D.new()
var splash:=AudioStreamPlayer3D.new()
var next_gull:=6.
var activated:=false
var reel:AudioStreamWAV
var receipt:AudioStreamWAV
var coast:AudioStreamPlayer3D
var effects:=AudioStreamPlayer.new()
var side:=0
var clip:=0

func setup(g):
	for bus in ["Environment","Effects","Vehicles"]:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
	g.add_child(effects)
	effects.bus="Effects"
	effects.volume_db=-13
	g.foot_audio=AudioStreamPlayer.new()
	g.add_child(g.foot_audio)
	g.foot_audio.bus="Effects"
	g.foot_audio.volume_db=-14
	g.coast_audio=AudioStreamPlayer3D.new()
	g.add_child(g.coast_audio)
	g.coast_audio.bus="Environment"
	g.coast_audio.max_distance=43
	g.coast_audio.unit_size=9
	g.coast_audio.finished.connect(wave.bind(g.coast_audio))
	coast=g.coast_audio
	reel=clicks(false)
	receipt=clicks(true)
	for source in [wind,gull,splash,room]:
		g.add_child(source)
		source.bus="Environment"
		source.volume_db=-70
	wind.stream=WIND
	room.stream=TRADE
	room.position=Vector3(0,1,-2)
	room.unit_size=4
	gull.stream=GULL
	gull.max_distance=46
	gull.unit_size=6
	splash.stream=SPLASH
	splash.unit_size=5
	splash.bus="Effects"
	splash.volume_db=-10
	wind.finished.connect(wind.play)
	room.finished.connect(room.play)

func wave(source):
	source.stream=WATER[clip]
	clip=(clip+1)%WATER.size()
	source.play()

func play(sound):
	effects.stream=sound
	effects.play()

func step(g):
	var p:Vector3=g.player.position
	var index:=0
	if g.interior or g.shore.on_pier() or (p.x>22.36 and p.x<=24 and absf(p.z-24)<2.35): index=2
	elif p.x>24.5: index=4
	side=1-side
	g.foot_audio.stream=STEPS[index+side]
	g.foot_audio.pitch_scale=(.83 if index==0 and (absf(p.x)<2.5 or absf(p.x+14)<2.5) else 1.0)+randf_range(-.05,.05)
	g.foot_audio.play()

func apply(state):
	for bus in ["Master","Environment","Effects","Vehicles"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),linear_to_db(maxf(.0001,state[bus]*.01)))

func activate():
	# Defer streaming until the web user has interacted with the canvas.
	if activated: return
	activated=true
	wave(coast)

func hit_water(at:Vector3):
	splash.position=at
	splash.play()

func mix_world(g,dt,night):
	if not activated: return
	var p:Vector3=g.player.position
	var sea:=smoothstep(9.,46.,p.x)
	var storm:bool=g.market_event==2
	var blend:=1.-exp(-dt*2.4)
	coast.position=Vector3(maxf(p.x,45),0,p.z)
	coast.volume_db=lerpf(coast.volume_db,-62. if g.interior else (-12. if night else -7.),blend)
	wind.volume_db=lerpf(wind.volume_db,-70. if g.interior else lerpf(-35.,-4. if storm else -13.,sea),blend)
	if wind.volume_db> -42. and not wind.playing: wind.play()
	if wind.volume_db< -54. and wind.playing: wind.stop()
	var busy:bool=g.interior and g.life.inside not in [2,6,7,8]
	room.volume_db=lerpf(room.volume_db,-19. if busy else -70.,blend)
	if busy and not room.playing: room.play()
	if room.volume_db< -54. and room.playing: room.stop()
	next_gull-=dt
	gull.volume_db=lerpf(gull.volume_db,-14. if not g.interior else -70.,blend)
	if next_gull<0 and not night and sea>.18 and not g.interior:
		next_gull=randf_range(18,38)
		gull.position=Vector3(maxf(34,p.x+4),6,p.z+randf_range(-10,10))
		gull.pitch_scale=randf_range(.91,1.09)
		gull.play()

# Short original ratchet and register cues. The recordings above provide the sustained layers.
func clicks(chime:bool)->AudioStreamWAV:
	var wav:=AudioStreamWAV.new()
	wav.mix_rate=22050
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var data:=PackedByteArray()
	data.resize(15436)
	for i in 7718:
		var time:=float(i)/wav.mix_rate
		var t:=fmod(time,.032)
		var sample:=.46*sin(t*13200.)*exp(-t*430.)*(1.-time/.35)
		if chime:
			sample=.28*sin(time*5220.)*exp(-time*19.)
			if time>.083: sample+=.28*sin(time*7830.)*exp(-(time-.083)*15.)
		data.encode_s16(i*2,int(sample*32767))
	wav.data=data
	return wav
