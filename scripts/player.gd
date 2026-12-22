extends CharacterBody3D

@export var walk_speed: float = 4.0
@export var run_speed: float = 6.5
@export var gravity: float = 18.0

var body_visual: Node3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var gait_time := 0.0
var driving_vehicle
var animation_player: AnimationPlayer
var active_animation := ""
var touch_actions: Dictionary = {}

func _ready() -> void:
 var collision := CollisionShape3D.new()
 var capsule := CapsuleShape3D.new()
 capsule.radius=0.34
 capsule.height=1.82
 collision.shape=capsule
 add_child(collision)
 body_visual=Node3D.new()
 body_visual.name="CharacterVisual"
 add_child(body_visual)
 if not _load_realistic_character():
  _build_procedural_fallback()
 _add_name_tag()

func _load_realistic_character() -> bool:
 var female := str(get_meta("character_type","detective"))=="detective_female"
 var asset_path := "res://assets/characters/business-woman.glb" if female else "res://assets/characters/business-man.glb"
 if not ResourceLoader.exists(asset_path):
  return false
 var packed := load(asset_path) as PackedScene
 if packed == null:
  push_warning("Detective character asset could not be loaded: "+asset_path)
  return false
 var model := packed.instantiate() as Node3D
 if model == null:
  return false
 model.name="RealisticDetectiveModel"
 model.scale=Vector3(0.90,0.90,0.90)
 model.rotation.y=PI
 body_visual.add_child(model)
 var players := model.find_children("*","AnimationPlayer",true,false)
 if not players.is_empty():
  animation_player=players[0] as AnimationPlayer
  _play_locomotion("idle")
 return true

func _build_procedural_fallback() -> void:
 var female := str(get_meta("character_type","detective"))=="detective_female"
 var skin := _mat(Color(0.58,0.38,0.27))
 var jacket := _mat(Color(0.075,0.13,0.19))
 var trousers := _mat(Color(0.12,0.14,0.17))
 _part("Torso",Vector3(0,1.17,0),Vector3(0.48,0.68,0.28),jacket)
 _part("Shirt",Vector3(0,1.24,0.285),Vector3(0.16,0.40,0.025),_mat(Color(0.78,0.75,0.66)))
 _part("Neck",Vector3(0,1.67,0),Vector3(0.12,0.16,0.12),skin)
 _part("Head",Vector3(0,1.98,0),Vector3(0.23,0.30,0.22),skin)
 _part("Hair",Vector3(0,2.20,-0.025),Vector3(0.245,0.13,0.23),_mat(Color(0.075,0.055,0.045)))
 if female:
  _part("HairBack",Vector3(0,1.97,-0.16),Vector3(0.25,0.40,0.12),_mat(Color(0.075,0.055,0.045)))
  _part("HairSideL",Vector3(-0.20,1.98,0.02),Vector3(0.07,0.30,0.12),_mat(Color(0.075,0.055,0.045)))
  _part("HairSideR",Vector3(0.20,1.98,0.02),Vector3(0.07,0.30,0.12),_mat(Color(0.075,0.055,0.045)))
 _part("Nose",Vector3(0,1.98,0.205),Vector3(0.055,0.09,0.07),skin)
 for side in [-1.0,1.0]:
  _part("Eye",Vector3(side*0.085,2.06,0.195),Vector3(0.027,0.025,0.018),_mat(Color(0.035,0.025,0.02)))
  _part("Ear",Vector3(side*0.235,1.99,0),Vector3(0.055,0.10,0.07),skin)
  _part("Hand",Vector3(side*0.43,0.72,0.015),Vector3(0.10,0.13,0.09),skin)
  _part("Boot",Vector3(side*0.16,0.09,-0.07),Vector3(0.15,0.09,0.25),_mat(Color(0.055,0.05,0.045)))
 left_leg=_make_limb(Vector3(-0.16,0.72,0),Vector3(-0.16,0.20,0),0.13,trousers)
 right_leg=_make_limb(Vector3(0.16,0.72,0),Vector3(0.16,0.20,0),0.13,trousers)
 left_arm=_make_limb(Vector3(-0.34,1.36,0),Vector3(-0.42,0.82,0),0.105,jacket)
 right_arm=_make_limb(Vector3(0.34,1.36,0),Vector3(0.42,0.82,0),0.105,jacket)
 _part("Belt",Vector3(0,0.83,0),Vector3(0.43,0.07,0.27),_mat(Color(0.07,0.065,0.055)))
 _part("Badge",Vector3(0.28,1.42,0.15),Vector3(0.09,0.12,0.025),_mat(Color(0.78,0.62,0.28)))

func _add_name_tag() -> void:
 var name_tag:=Label3D.new()
 name_tag.name="DetectiveName"
 name_tag.text=str(get_meta("character_name","عامر"))
 name_tag.font_size=28
 name_tag.pixel_size=0.006
 name_tag.position=Vector3(0,2.30,0)
 name_tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
 name_tag.modulate=Color(0.96,0.86,0.62)
 name_tag.outline_size=7
 body_visual.add_child(name_tag)

func _play_locomotion(kind: String) -> void:
 if animation_player==null:
  return
 var wanted := kind.to_lower()
 for clip_name in animation_player.get_animation_list():
  var lower_name := clip_name.to_lower()
  if lower_name.contains(wanted):
   if active_animation!=clip_name:
    animation_player.play(clip_name,0.22)
    active_animation=clip_name
   return

func _mat(color: Color) -> StandardMaterial3D:
 var material := StandardMaterial3D.new()
 material.albedo_color=color
 material.roughness=0.78
 return material

func _part(label: String,pos: Vector3,dimensions: Vector3,material: Material) -> MeshInstance3D:
 var part := MeshInstance3D.new()
 var mesh := SphereMesh.new()
 mesh.radius=0.5
 mesh.height=1.0
 part.mesh=mesh
 part.name=label
 part.position=pos
 part.scale=dimensions*2.0
 part.material_override=material
 body_visual.add_child(part)
 return part

func _make_limb(a: Vector3,b: Vector3,radius: float,material: Material) -> MeshInstance3D:
 var limb := MeshInstance3D.new()
 var mesh := CylinderMesh.new()
 mesh.top_radius=radius*0.82
 mesh.bottom_radius=radius
 mesh.height=a.distance_to(b)
 limb.mesh=mesh
 limb.position=(a+b)*0.5
 limb.look_at(limb.position+(b-a),Vector3.UP)
 limb.rotate_object_local(Vector3.RIGHT,PI/2.0)
 limb.material_override=material
 body_visual.add_child(limb)
 return limb

func enter_vehicle(vehicle: CharacterBody3D) -> void:
 driving_vehicle=vehicle
 driving_vehicle.is_player_driven=true
 body_visual.visible=false
 velocity=Vector3.ZERO

func exit_vehicle() -> void:
 if is_instance_valid(driving_vehicle):
  driving_vehicle.is_player_driven=false
  driving_vehicle.speed=0.0
  global_position=driving_vehicle.global_position+Vector3(1.8,0.2,0)
 driving_vehicle=null
 body_visual.visible=true

func set_touch_action(action: String, pressed: bool) -> void:
 touch_actions[action] = pressed

func _physics_process(delta: float) -> void:
 if is_instance_valid(driving_vehicle):
  global_position=driving_vehicle.global_position+Vector3(0,0.2,0)
  return
 var input_vector := Input.get_vector("move_left","move_right","move_forward","move_back")
 var touch_vector := Vector2(float(touch_actions.get("move_right",false))-float(touch_actions.get("move_left",false)), float(touch_actions.get("move_back",false))-float(touch_actions.get("move_forward",false)))
 if touch_vector.length_squared() > 0.0:
  input_vector = touch_vector.limit_length(1.0)
 var direction := Vector3(input_vector.x,0,input_vector.y).normalized()
 var moving := direction.length()>0.05
 var speed := run_speed if Input.is_action_pressed("run_action") or Input.is_key_pressed(KEY_SHIFT) or bool(touch_actions.get("run_action",false)) else walk_speed
 if moving:
  velocity.x=direction.x*speed
  velocity.z=direction.z*speed
  rotation.y=lerp_angle(rotation.y,atan2(-direction.x,-direction.z),delta*8.0)
  gait_time += delta*(11.0 if speed==run_speed else 7.0)
  _play_locomotion("run" if speed==run_speed else "walk")
 else:
  velocity.x=move_toward(velocity.x,0,walk_speed*5.0*delta)
  velocity.z=move_toward(velocity.z,0,walk_speed*5.0*delta)
  _play_locomotion("idle")
 if animation_player==null and left_leg and right_leg:
  var swing := sin(gait_time)*0.48 if moving else 0.0
  left_leg.rotation.x=swing
  right_leg.rotation.x=-swing
  if left_arm and right_arm:
   left_arm.rotation.x=-swing*0.7
   right_arm.rotation.x=swing*0.7
 if not is_on_floor():
  velocity.y-=gravity*delta
 else:
  velocity.y=0
 move_and_slide()
