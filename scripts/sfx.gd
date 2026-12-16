extends Node
# Effets sonores synthétisés par code (aucun fichier audio nécessaire).

const RATE := 22050
const POOL_2D := 8
const POOL_3D := 14

var sounds: Dictionary = {}
var pool_2d: Array = []
var pool_3d: Array = []
var next_2d := 0
var next_3d := 0

func _ready() -> void:
	_generate_all()
	for i in range(POOL_2D):
		var player := AudioStreamPlayer.new()
		add_child(player)
		pool_2d.append(player)
	for i in range(POOL_3D):
		var player3d := AudioStreamPlayer3D.new()
		player3d.unit_size = 12.0
		player3d.max_distance = 80.0
		add_child(player3d)
		pool_3d.append(player3d)

func play(sound_name: String, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not sounds.has(sound_name) or pool_2d.is_empty():
		return
	var player: AudioStreamPlayer = pool_2d[next_2d]
	next_2d = (next_2d + 1) % POOL_2D
	player.stream = sounds[sound_name]
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.play()

func play_at(sound_name: String, pos: Vector3, volume_db: float = 0.0, pitch: float = 1.0) -> void:
	if not sounds.has(sound_name) or pool_3d.is_empty():
		return
	var player: AudioStreamPlayer3D = pool_3d[next_3d]
	next_3d = (next_3d + 1) % POOL_3D
	player.stream = sounds[sound_name]
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.position = pos
	player.play()

# ------------------------------------------------------------ synthèse

func _generate_all() -> void:
	#               durée, bruit, déclin, filtre, grave(Hz), grave vol, claquement
	sounds["shot_ar"] = _gun(0.22, 0.9, 16.0, 0.55, 130.0, 0.7, 0.8)
	sounds["shot_smg"] = _gun(0.14, 0.8, 24.0, 0.7, 170.0, 0.45, 0.7)
	sounds["shot_shotgun"] = _gun(0.55, 1.0, 8.0, 0.35, 85.0, 1.0, 0.9)
	sounds["shot_sniper"] = _gun(0.85, 1.0, 5.5, 0.30, 70.0, 1.0, 1.0)
	sounds["shot_pistol"] = _gun(0.20, 0.85, 18.0, 0.6, 150.0, 0.55, 0.75)
	sounds["impact"] = _gun(0.07, 0.6, 50.0, 0.9, 400.0, 0.2, 0.4)
	sounds["step"] = _gun(0.10, 0.7, 35.0, 0.18, 70.0, 0.5, 0.0)
	sounds["land"] = _gun(0.16, 0.8, 22.0, 0.15, 60.0, 0.9, 0.0)
	sounds["hurt"] = _gun(0.28, 0.6, 12.0, 0.2, 95.0, 1.0, 0.3)
	sounds["slide"] = _gun(0.55, 0.9, 4.5, 0.22, 55.0, 0.15, 0.0)
	sounds["reload"] = _clicks([0.0, 0.55, 0.9], 1.25)
	sounds["switch"] = _clicks([0.0], 0.2)
	sounds["empty"] = _clicks([0.0], 0.1)
	sounds["click"] = _tone(900.0, 0.05, 60.0, 0.0)
	sounds["hit"] = _tone(1500.0, 0.09, 30.0, 0.0)
	sounds["tick"] = _tone(760.0, 0.09, 25.0, 0.0)
	sounds["go"] = _sweep(500.0, 1100.0, 0.35, 5.0)
	sounds["die"] = _sweep(420.0, 70.0, 0.7, 3.5)
	sounds["win"] = _arpeggio([523.0, 659.0, 784.0, 1046.0], 0.16)
	sounds["lose"] = _arpeggio([392.0, 330.0, 262.0, 196.0], 0.2)

func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var peak := 0.0001
	for v in samples:
		peak = maxf(peak, absf(v))
	var gain := 0.9 / peak
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		data.encode_s16(i * 2, int(clampf(samples[i] * gain, -1.0, 1.0) * 32767.0))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	return wav

func _gun(duration: float, noise_amount: float, decay: float, lowpass: float,
		thump_hz: float, thump_amount: float, crack_amount: float) -> AudioStreamWAV:
	var count := int(duration * RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(duration * 1000.0 + thump_hz)
	var filtered := 0.0
	for i in range(count):
		var t := float(i) / RATE
		var white := rng.randf_range(-1.0, 1.0)
		filtered += (white - filtered) * lowpass
		var sample := filtered * noise_amount * exp(-t * decay)
		sample += sin(TAU * thump_hz * t) * thump_amount * exp(-t * 26.0)
		sample += white * crack_amount * exp(-t * 420.0)
		out[i] = sample
	return _to_wav(out)

func _tone(freq: float, duration: float, decay: float, noise: float) -> AudioStreamWAV:
	var count := int(duration * RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	for i in range(count):
		var t := float(i) / RATE
		out[i] = (sin(TAU * freq * t) + sin(TAU * freq * 2.0 * t) * 0.3) * exp(-t * decay)
	return _to_wav(out)

func _sweep(from_hz: float, to_hz: float, duration: float, decay: float) -> AudioStreamWAV:
	var count := int(duration * RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / RATE
		var freq := lerpf(from_hz, to_hz, t / duration)
		phase += TAU * freq / RATE
		out[i] = sin(phase) * exp(-t * decay) + sin(phase * 0.5) * 0.4 * exp(-t * decay)
	return _to_wav(out)

func _arpeggio(notes: Array, step: float) -> AudioStreamWAV:
	var count := int((step * notes.size() + 0.4) * RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	for n in range(notes.size()):
		var start := int(n * step * RATE)
		for i in range(int(0.45 * RATE)):
			var index := start + i
			if index >= count:
				break
			var t := float(i) / RATE
			out[index] += (sin(TAU * float(notes[n]) * t) + sin(TAU * float(notes[n]) * 2.0 * t) * 0.25) * exp(-t * 7.0)
	return _to_wav(out)

func _clicks(times: Array, total: float) -> AudioStreamWAV:
	var count := int((total * 0.5 + 0.2) * RATE)
	var out := PackedFloat32Array()
	out.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for click_time in times:
		var start := int(float(click_time) * 0.5 * RATE)
		for i in range(int(0.04 * RATE)):
			var index := start + i
			if index >= count:
				break
			var t := float(i) / RATE
			out[index] += (rng.randf_range(-1.0, 1.0) * 0.6 + sin(TAU * 1800.0 * t) * 0.5) * exp(-t * 140.0)
	return _to_wav(out)
