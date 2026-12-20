extends Node

const SAMPLE_RATE: int = 22050
var music_player: AudioStreamPlayer

func _ready() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.name = "BackgroundMusic"
	music_player.volume_db = -16.0
	music_player.stream = _make_music()
	add_child(music_player)
	music_player.play()


func play_jump() -> void:
	_play_effect(520.0, 0.12, -7.0)

func play_hazard() -> void:
	_play_effect(180.0, 0.22, -8.0)

func _play_effect(frequency: float, duration: float, volume_db: float) -> void:
	var player := AudioStreamPlayer.new()
	player.volume_db = volume_db
	player.stream = _make_tone(frequency, duration, 0.28)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func play_coin() -> void:
	var player := AudioStreamPlayer.new()
	player.name = "CoinSound"
	player.volume_db = -5.0
	player.stream = _make_tone(880.0, 0.16, 0.22)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func _make_music() -> AudioStreamWAV:
	var notes: Array[float] = [523.25, 659.25, 783.99, 659.25, 587.33, 698.46, 880.0, 698.46]
	var note_length := 0.32
	var frames := int(SAMPLE_RATE * note_length * notes.size())
	var data := PackedByteArray()
	data.resize(frames * 2)
	for frame in range(frames):
		var note_index := int(frame / (SAMPLE_RATE * note_length))
		var local_time := float(frame % int(SAMPLE_RATE * note_length)) / SAMPLE_RATE
		var frequency := notes[min(note_index, notes.size() - 1)]
		var fade: float = minf(1.0, local_time * 18.0) * (1.0 - local_time / note_length * 0.45)
		var sample := int(sin(TAU * frequency * local_time) * fade * 1700.0)
		data.encode_s16(frame * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _make_tone(frequency: float, duration: float, volume: float) -> AudioStreamWAV:
	var frames := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(frames * 2)
	for frame in range(frames):
		var time := float(frame) / SAMPLE_RATE
		var envelope: float = (1.0 - float(frame) / frames) * minf(1.0, time * 40.0)
		var sample := int(sin(TAU * frequency * time) * envelope * volume * 32767.0)
		data.encode_s16(frame * 2, sample)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream
