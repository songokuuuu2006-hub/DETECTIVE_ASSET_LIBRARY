extends Node3D

const PlayerScript = preload("res://scripts/player.gd")

var player: CharacterBody3D
var ui_layer: CanvasLayer
var menu_root: Control
var hud_root: Control
var dialogue_label: Label
var current_language := "ar"
var current_quality := "medium"
var current_fps := 30
var game_started := false

const TEXTS := {
	"ar": {"start":"ابدأ التحقيق", "settings":"الإعدادات", "language":"اللغة", "quality":"جودة الرسومات", "fps":"معدل الإطارات", "low":"منخفض", "medium":"متوسط", "high":"عالٍ", "resume":"متابعة", "close":"إغلاق", "intro":"الملف الأسود — اختفاء رجل الأعمال ياسين المريني. ابحث عن أول دليل قرب المتجر.", "interact":"تفاعل", "back":"رجوع"},
	"fr": {"start":"Commencer l'enquête", "settings":"Paramètres", "language":"Langue", "quality":"Qualité graphique", "fps":"Images par seconde", "low":"Faible", "medium":"Moyenne", "high":"Élevée", "resume":"Continuer", "close":"Fermer", "intro":"Le Dossier Noir — disparition de l'homme d'affaires Yassine El Merini. Cherchez le premier indice près du magasin.", "interact":"Interagir", "back":"Retour"},
	"en": {"start":"Start Investigation", "settings":"Settings", "language":"Language", "quality":"Graphics Quality", "fps":"Frame Rate", "low":"Low", "medium":"Medium", "high":"High", "resume":"Resume", "close":"Close", "intro":"The Black File — businessman Yassine El Merini has disappeared. Find the first clue near the shop.", "interact":"Interact", "back":"Back"},
	"it": {"start":"Inizia l'indagine", "settings":"Impostazioni", "language":"Lingua", "quality":"Qualità grafica", "fps":"Fotogrammi al secondo", "low":"Bassa", "medium":"Media", "high":"Alta", "resume":"Continua", "close":"Chiudi", "intro":"Il Fascicolo Nero — l'imprenditore Yassine El Merini è scomparso. Cerca il primo indizio vicino al negozio.", "interact":"Interagisci", "back":"Indietro"},
	"es": {"start":"Iniciar investigación", "settings":"Ajustes", "language":"Idioma", "quality":"Calidad gráfica", "fps":"Fotogramas por segundo", "low":"Baja", "medium":"Media", "high":"Alta", "resume":"Continuar", "close":"Cerrar", "intro":"El Expediente Negro — ha desaparecido el empresario Yassine El Merini. Busca la primera pista cerca de la tienda.", "interact":"Interactuar", "back":"Volver"}
}

func _ready() -> void:
	_build_world()
	_build_ui()
	_show_splash()

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.65
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)

	_make_box("Street", Vector3(0, -0.15, 0), Vector3(34, 0.3, 70), Color(0.16, 0.17, 0.18))
	_make_box("SidewalkLeft", Vector3(-5.8, 0.02, 0), Vector3(4, 0.35, 70), Color(0.48, 0.45, 0.39))
	_make_box("SidewalkRight", Vector3(5.8, 0.02, 0), Vector3(4, 0.35, 70), Color(0.48, 0.45, 0.39))

	for i in range(7):
		var z := -27.0 + float(i) * 9.0
		_make_box("LaneMark", Vector3(0, 0.02, z), Vector3(0.18, 0.04, 3.2), Color(0.88, 0.82, 0.61))

	for i in range(5):
		var z := -25.0 + float(i) * 12.0
		_make_building(Vector3(-10.5, 0, z), Color(0.66, 0.48, 0.32) if i % 2 == 0 else Color(0.72, 0.66, 0.54))
		_make_building(Vector3(10.5, 0, z + 5.0), Color(0.58, 0.57, 0.51) if i % 2 == 0 else Color(0.75, 0.68, 0.55))

	_make_box("ShopDoor", Vector3(-7.5, 1.15, -2.0), Vector3(0.15, 2.3, 1.25), Color(0.20, 0.12, 0.08))
	_make_box("EvidenceCrate", Vector3(-3.0, 0.5, -5.0), Vector3(0.8, 1.0, 0.8), Color(0.55, 0.34, 0.16))

	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(PlayerScript)
	player.position = Vector3(0, 1.1, 12)
	add_child(player)

	for i in range(4):
		var npc := _make_person(Vector3(-3.0 + float(i) * 2.0, 0, -8.0 - float(i) * 5.0), i)
		add_child(npc)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0, 4.0, 7.0)
	camera.rotation_degrees = Vector3(-16, 0, 0)
	player.add_child(camera)
	camera.current = true

func _make_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(color)
	body.add_child(mesh_instance)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	return mesh_instance

func _make_building(pos: Vector3, color: Color) -> void:
	_make_box("MoroccanBuilding", pos + Vector3(0, 3.2, 0), Vector3(8, 6.4, 9), color)
	for level in range(2):
		for side in [-1.0, 1.0]:
			_make_box("Window", pos + Vector3(side * 2.2, 2.2 + float(level) * 2.4, -4.56), Vector3(1.1, 1.25, 0.12), Color(0.12, 0.19, 0.24))

func _make_person(pos: Vector3, index: int) -> Node3D:
	var person := Node3D.new()
	person.name = "Civilian_%02d" % index
	person.position = pos
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.45
	body.mesh = capsule
	body.position.y = 1.0
	body.material_override = _material([Color(0.18,0.22,0.28), Color(0.34,0.20,0.14), Color(0.22,0.30,0.22), Color(0.38,0.32,0.25)][index])
	person.add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.23
	head.mesh = sphere
	head.position.y = 1.92
	head.material_override = _material(Color(0.55, 0.36, 0.25))
	person.add_child(head)
	return person

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	return mat

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(menu_root)
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(hud_root)
	hud_root.visible = false

func _show_splash() -> void:
	var panel := _panel(menu_root, Vector2(0.5, 0.5), Vector2(0.72, 0.62))
	var logo := _label(panel, "U", 72, Color(0.82, 0.66, 0.34))
	logo.position = Vector2(0, 18)
	logo.size = Vector2(520, 100)
	logo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var brand := _label(panel, "UMARUX  PRESENTS", 22, Color.WHITE)
	brand.position = Vector2(0, 116)
	brand.size = Vector2(520, 42)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var game := _label(panel, "DETECTIVE", 38, Color.WHITE)
	game.position = Vector2(0, 166)
	game.size = Vector2(520, 54)
	game.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var subtitle := _label(panel, "الملف الأسود", 25, Color(0.82, 0.66, 0.34))
	subtitle.position = Vector2(0, 220)
	subtitle.size = Vector2(520, 44)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var progress := ProgressBar.new()
	progress.position = Vector2(65, 286)
	progress.size = Vector2(390, 18)
	progress.max_value = 100
	panel.add_child(progress)
	var percent := _label(panel, "0%", 15, Color.WHITE)
	percent.position = Vector2(0, 310)
	percent.size = Vector2(520, 28)
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for value in range(101):
		progress.value = value
		percent.text = "%d%%" % value
		await get_tree().create_timer(0.012).timeout
	panel.queue_free()
	_show_main_menu()

func _show_main_menu() -> void:
	var panel := _panel(menu_root, Vector2(0.5, 0.5), Vector2(0.72, 0.62))
	var title := _label(panel, "DETECTIVE  |  الملف الأسود", 34, Color.WHITE)
	title.position = Vector2(20, 42)
	title.size = Vector2(480, 58)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_button(panel, tr_text("start"), Vector2(130, 135), Vector2(260, 52), _start_game)
	_add_button(panel, tr_text("settings"), Vector2(130, 202), Vector2(260, 52), _show_settings)

func _show_settings() -> void:
	menu_root.get_child(0).queue_free()
	var panel := _panel(menu_root, Vector2(0.5, 0.5), Vector2(0.76, 0.76))
	var title := _label(panel, tr_text("settings"), 30, Color.WHITE)
	title.position = Vector2(20, 18)
	title.size = Vector2(480, 48)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_add_button(panel, "AR / FR / EN / IT / ES", Vector2(110, 88), Vector2(300, 44), _cycle_language)
	_add_button(panel, tr_text("quality") + ": " + tr_text(current_quality), Vector2(110, 145), Vector2(300, 44), _cycle_quality)
	_add_button(panel, tr_text("fps") + ": " + str(current_fps), Vector2(110, 202), Vector2(300, 44), _cycle_fps)
	_add_button(panel, "الصوت: تشغيل / إيقاف", Vector2(110, 259), Vector2(300, 44), func(): pass)
	_add_button(panel, tr_text("back"), Vector2(110, 316), Vector2(300, 44), _show_main_menu)

func _cycle_language() -> void:
	var keys := ["ar", "fr", "en", "it", "es"]
	current_language = keys[(keys.find(current_language) + 1) % keys.size()]
	_show_settings()

func _cycle_quality() -> void:
	var keys := ["low", "medium", "high"]
	current_quality = keys[(keys.find(current_quality) + 1) % keys.size()]
	_apply_quality()
	_show_settings()

func _cycle_fps() -> void:
	var keys := [15, 30, 60]
	current_fps = keys[(keys.find(current_fps) + 1) % keys.size()]
	Engine.max_fps = current_fps
	_show_settings()

func _apply_quality() -> void:
	if current_quality == "low":
		get_viewport().scaling_3d_scale = 0.65
	elif current_quality == "medium":
		get_viewport().scaling_3d_scale = 0.85
	else:
		get_viewport().scaling_3d_scale = 1.0

func _start_game() -> void:
	menu_root.visible = false
	hud_root.visible = true
	game_started = true
	var label := _label(hud_root, tr_text("intro"), 22, Color.WHITE)
	label.position = Vector2(28, 24)
	label.size = Vector2(850, 90)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	dialogue_label = label
	var help := _label(hud_root, "WASD / Touch joystick", 16, Color.WHITE)
	help.position = Vector2(28, 120)
	help.size = Vector2(350, 32)

func _panel(parent: Control, anchor: Vector2, size_factor: Vector2) -> Control:
	var panel := Panel.new()
	panel.anchor_left = anchor.x - size_factor.x / 2.0
	panel.anchor_right = anchor.x + size_factor.x / 2.0
	panel.anchor_top = anchor.y - size_factor.y / 2.0
	panel.anchor_bottom = anchor.y + size_factor.y / 2.0
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = 0
	panel.offset_bottom = 0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.06, 0.96)
	style.border_color = Color(0.72, 0.55, 0.28)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	panel.add_theme_stylebox_override("panel", style)
	parent.add_child(panel)
	return panel

func _label(parent: Control, value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _add_button(parent: Control, value: String, pos: Vector2, size: Vector2, action: Callable) -> void:
	var button := Button.new()
	button.text = value
	button.position = pos
	button.size = size
	button.add_theme_font_size_override("font_size", 19)
	button.pressed.connect(action)
	parent.add_child(button)

func tr_text(key: String) -> String:
	return str(TEXTS.get(current_language, TEXTS["ar"]).get(key, key))
