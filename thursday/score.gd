extends Node
var players = {}
var muted = false
var playing = false
var crowd = AudioStreamPlayer.new()
var loop
var lowpass = AudioEffectLowPassFilter.new()
var bus_id


func _ready():
	for key in ["tick", "step", "cash", "swish", "heavy", "body", "block", "beat"]:
		var p = AudioStreamPlayer.new()
		players[key] = p
		p.stream = load(
			("res://art/" if key in ["tick", "step", "cash"] else "res://thursday/") + key + ".wav"
		)
		add_child(p)
	add_child(crowd)
	crowd.stream = load("res://thursday/chatter.ogg")
	crowd.stream.loop = true
	crowd.volume_db = 5.
	players["crowd"] = crowd
	loop = players.beat
	bus_id = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus_id, "Dance Room")
	AudioServer.add_bus_effect(bus_id, lowpass)
	loop.bus = "Dance Room"
	loop.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.stream.loop_end = int(loop.stream.get_length() * loop.stream.mix_rate)
	loop.volume_db = -12


func play(key):
	if muted or DisplayServer.get_name() == "headless":
		return
	if not playing:
		crowd.play()
		loop.play()
		playing = true
	var p = players[key]
	p.pitch_scale = randf_range(.94, 1.06)
	p.play()


func toggle():
	muted = not muted
	loop.stream_paused = muted
	crowd.stream_paused = muted


func fade(target, dt):
	lowpass.cutoff_hz = lerpf(
		lowpass.cutoff_hz, 18000. if target > -10. else 4100., minf(dt * 4., 1.)
	)
	crowd.volume_db = move_toward(crowd.volume_db, 1. if target > -10. else 7., dt * 12.)
	loop.volume_db = move_toward(loop.volume_db, target, dt * 30.)


func _exit_tree():
	if bus_id != null and bus_id < AudioServer.bus_count:
		AudioServer.remove_bus(bus_id)
