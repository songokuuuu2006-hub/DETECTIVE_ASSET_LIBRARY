extends CharacterBody3D

var vehicle_type := "car"
var is_player_driven := false
var speed := 0.0
var cruise_speed := 5.0
var direction := -1.0
var body_color := Color(0.75,0.12,0.08)
var vehicle_label := "Car"
var signal_open_direction := -1.0
var signal_yellow := false
var imported_vehicle := false
var rotating_wheels: Array[MeshInstance3D] = []

func configure(kind: String, color: Color, lane_direction: float, start_speed: float) -> void:
 vehicle_type=kind
 body_color=color
 direction=lane_direction
 cruise_speed=start_speed
 name="Traffic_"+kind
 _build_vehicle()

func _ready() -> void:
 if get_child_count()==0: _build_vehicle()

func _build_vehicle() -> void:
 var chassis := CollisionShape3D.new()
 var shape := BoxShape3D.new()
 var dims := Vector3(1.65,0.85,3.3)
 if vehicle_type=="truck": dims=Vector3(2.0,1.45,5.0)
 elif vehicle_type=="motorcycle": dims=Vector3(0.75,0.9,1.9)
 elif vehicle_type=="taxi": dims=Vector3(1.7,0.9,3.4)
 shape.size=dims
 chassis.shape=shape
 chassis.position.y=dims.y*0.5+0.25
 add_child(chassis)
 if vehicle_type=="car" or vehicle_type=="taxi":
  imported_vehicle=_add_realistic_car()
 if not imported_vehicle:
  _build_procedural_vehicle(dims)

func _add_realistic_car() -> bool:
 const asset_path := "res://assets/vehicles/realistic-modern-car.glb"
 if not ResourceLoader.exists(asset_path):
  return false
 var packed := load(asset_path) as PackedScene
 if packed==null:
  return false
 var model := packed.instantiate() as Node3D
 if model==null:
  return false
 model.name="RealisticCarBody"
 model.scale=Vector3.ONE*2.0
 model.position.y=0.25
 if direction<0.0:
  model.rotation.y=PI
 add_child(model)
 return true

func _build_procedural_vehicle(dims: Vector3) -> void:
 _box("Chassis",Vector3(0,dims.y*0.5+0.25,0),dims,body_color)
 if vehicle_type=="truck":
  _box("Cab",Vector3(0,1.75,1.35),Vector3(1.85,1.1,1.5),Color(0.82,0.82,0.76))
  _box("Cargo",Vector3(0,1.65,-1.0),Vector3(1.9,1.35,2.4),Color(0.72,0.73,0.70))
 elif vehicle_type=="motorcycle":
  _box("Tank",Vector3(0,1.05,0.0),Vector3(0.55,0.38,0.75),Color(0.12,0.15,0.17))
  _box("Seat",Vector3(0,1.0,-0.52),Vector3(0.48,0.18,0.72),Color(0.06,0.06,0.06))
  _box("Handlebar",Vector3(0,1.32,0.68),Vector3(0.9,0.08,0.10),Color(0.15,0.15,0.15))
 else:
  _box("Cabin",Vector3(0,1.0,-0.05),Vector3(1.38,0.72,1.75),Color(0.16,0.23,0.27))
  _box("Windshield",Vector3(0,1.05,0.86),Vector3(1.2,0.52,0.06),Color(0.35,0.57,0.65))
  if vehicle_type=="taxi":
   _box("TaxiRoofSign",Vector3(0,1.48,-0.1),Vector3(0.55,0.15,0.3),Color(0.95,0.78,0.15))
 for side in [-1.0,1.0]:
  for z in [-0.58,0.58]:
   var wheel := MeshInstance3D.new()
   var mesh := CylinderMesh.new()
   mesh.top_radius=0.34 if vehicle_type!="motorcycle" else 0.28
   mesh.bottom_radius=mesh.top_radius
   mesh.height=0.18
   wheel.mesh=mesh
   wheel.rotation.z=PI/2
   wheel.position=Vector3(side*(dims.x*0.5+0.04),0.34,z*(dims.z*0.5-0.45))
   wheel.material_override=_mat(Color(0.035,0.035,0.04))
   add_child(wheel)
   rotating_wheels.append(wheel)

func _box(label: String,pos: Vector3,dims: Vector3,color: Color) -> void:
 var mesh_node:=MeshInstance3D.new()
 var mesh:=BoxMesh.new()
 mesh.size=dims
 mesh_node.mesh=mesh
 mesh_node.position=pos
 mesh_node.material_override=_mat(color)
 mesh_node.name=label
 add_child(mesh_node)

func _mat(color: Color) -> StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=color
 m.roughness=0.82
 return m

func _physics_process(delta: float) -> void:
 if is_player_driven:
  var throttle:=Input.get_action_strength("vehicle_accel")-Input.get_action_strength("vehicle_brake")
  var steer:=Input.get_action_strength("vehicle_right")-Input.get_action_strength("vehicle_left")
  speed=move_toward(speed,throttle*11.0,7.0*delta)
  rotation.y-=steer*delta*1.45*clampf(absf(speed)/5.0,0.15,1.0)
  var forward:Vector3=-global_transform.basis.z
  velocity=forward*speed
  move_and_slide()
 else:
  var stopped_for_signal:=false
  if direction<0.0 and global_position.z<=10.0 and global_position.z>=8.5 and signal_open_direction!=-1.0:
   stopped_for_signal=true
  elif direction>0.0 and global_position.z>=6.0 and global_position.z<=7.5 and signal_open_direction!=1.0:
   stopped_for_signal=true
  if not stopped_for_signal:
   global_position.z+=direction*cruise_speed*delta
  if global_position.z < -36.0: global_position.z=36.0
  if global_position.z > 36.0: global_position.z=-36.0
 for wheel in rotating_wheels:
  wheel.rotate_object_local(Vector3.RIGHT, speed*delta/0.34)
