extends Node

var ambience_player: AudioStreamPlayer
var effect_player: AudioStreamPlayer
var crowd_player: AudioStreamPlayer
var crowd_playback: AudioStreamGeneratorPlayback
var crowd_frames := 0
var crowd_phase := 0.0
var crowd_timer := 3.0
var ambience_playback: AudioStreamGeneratorPlayback
var effect_playback: AudioStreamGeneratorPlayback
var phase := 0.0
var effect_frames := 0
var effect_kind := "step"
var rng := RandomNumberGenerator.new()
const RATE := 22050.0

func _ready() -> void:
 rng.randomize()
 ambience_player = AudioStreamPlayer.new()
 var ambience := AudioStreamGenerator.new()
 ambience.mix_rate = RATE
 ambience.buffer_length = 0.35
 ambience_player.stream = ambience
 ambience_player.volume_db = -14.0
 add_child(ambience_player)
 ambience_player.play()
 ambience_playback = ambience_player.get_stream_playback() as AudioStreamGeneratorPlayback
 effect_player = AudioStreamPlayer.new()
 var effects := AudioStreamGenerator.new()
 effects.mix_rate = RATE
 effects.buffer_length = 0.18
 effect_player.stream = effects
 effect_player.volume_db = -7.0
 add_child(effect_player)
 effect_player.play()
 effect_playback = effect_player.get_stream_playback() as AudioStreamGeneratorPlayback
 crowd_player=AudioStreamPlayer.new()
 var crowd_stream:=AudioStreamGenerator.new()
 crowd_stream.mix_rate=RATE
 crowd_stream.buffer_length=0.8
 crowd_player.stream=crowd_stream
 crowd_player.volume_db=-28.0
 add_child(crowd_player)
 crowd_player.play()
 crowd_playback=crowd_player.get_stream_playback() as AudioStreamGeneratorPlayback

func _process(_delta: float) -> void:
 if ambience_playback == null: return
 var frames := ambience_playback.get_frames_available()
 for i in range(frames):
  phase += TAU * 72.0 / RATE
  var traffic := sin(phase) * 0.018 + sin(phase * 0.47) * 0.012
  var air := rng.randf_range(-0.012,0.012)
  var sample := clampf(traffic * 2.2 + air * 1.8, -0.10, 0.10)
  ambience_playback.push_frame(Vector2(sample,sample))
 if effect_playback == null or effect_frames <= 0: return
 var available := mini(effect_playback.get_frames_available(),effect_frames)
 for i in range(available):
  var t := float(effect_frames) / RATE
  var envelope := clampf(float(effect_frames) / 900.0,0.0,1.0)
  var sample := rng.randf_range(-0.45,0.45) * envelope
  if effect_kind == "door":
   sample += sin(TAU * (115.0 + 65.0 * (1.0-envelope)) * t) * 0.24 * envelope
  else:
   sample += sin(TAU * 92.0 * t) * 0.28 * envelope + sin(TAU * 185.0 * t) * 0.10 * envelope
  effect_playback.push_frame(Vector2(sample,sample))
  effect_frames -= 1

func play_footstep() -> void:
 _play_effect("step",0.075)

func play_door() -> void:
 _play_effect("door",0.24)

func _play_effect(kind: String,duration: float) -> void:
 if effect_playback == null: return
 effect_kind = kind
 effect_frames = int(RATE * duration)
