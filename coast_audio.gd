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
const WATER = [
	preload("res://assets/coast/env_sounds_water.1.ogg"),
	preload("res://assets/coast/env_sounds_water.2.ogg"),
	preload("res://assets/coast/env_sounds_water.3.ogg"),
	preload("res://assets/coast/env_sounds_water.4.ogg")]
var effects:=AudioStreamPlayer.new()
var side:=0
var clip:=0

func setup(g):
	for bus in ["Environment","Effects"]:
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
	wave(g.coast_audio)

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
	if g.interior or (p.x>20 and absf(p.z-24)<1.6): index=2
	elif p.x>24.5: index=4
	side=1-side
	g.foot_audio.stream=STEPS[index+side]
	g.foot_audio.pitch_scale=(.83 if index==0 and (absf(p.x)<2.5 or absf(p.x+14)<2.5) else 1.0)+randf_range(-.05,.05)
	g.foot_audio.play()

func apply(state):
	for bus in ["Master","Environment","Effects"]:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus),linear_to_db(maxf(.0001,state[bus]*.01)))
