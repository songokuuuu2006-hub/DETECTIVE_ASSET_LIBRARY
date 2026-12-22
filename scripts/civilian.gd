extends Node3D

@export var patrol_distance: float = 1.15
@export var walk_speed: float = 0.48
var home_position := Vector3.ZERO
var direction := 1.0
var pause_timer := 0.0
var rng := RandomNumberGenerator.new()

func _ready() -> void:
 home_position = position
 rng.randomize()
 direction = -1.0 if rng.randf() < 0.5 else 1.0
 pause_timer = rng.randf_range(0.2,1.5)

func _process(delta: float) -> void:
 if pause_timer > 0.0:
  pause_timer -= delta
  return
 position.x += direction * walk_speed * delta
 if absf(position.x-home_position.x) >= patrol_distance:
  position.x = home_position.x + signf(position.x-home_position.x) * patrol_distance
  direction *= -1.0
  pause_timer = rng.randf_range(0.5,2.0)
 rotation.y = -PI * 0.5 if direction > 0.0 else PI * 0.5
