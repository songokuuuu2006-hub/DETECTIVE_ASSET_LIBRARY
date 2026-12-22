extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const SAVE_PATH := "user://detective_settings.cfg"

var player: CharacterBody3D
var ui_layer: CanvasLayer
var menu_root: Control
var hud_root: Control
var dialogue_label: Label
var evidence_collected := false
var witness_questioned := false
var second_clue_found := false
var objective_label: Label
var current_language := "ar"
var current_quality := "medium"
var current_fps := 30
var audio_enabled := true
var character_type := "detective"
var game_started := false

const TEXTS := {
 "ar":{"start":"ابدأ التحقيق","settings":"الإعدادات","language":"اللغة","quality":"جودة الرسومات","fps":"معدل الإطارات","low":"منخفض","medium":"متوسط","high":"عالٍ","back":"رجوع","intro":"اختفاء رجل الأعمال ياسين المريني. استكشف الشارع وابحث عن الصندوق المشبوه.","interact":"تفاعل","evidence":"جمعت الدليل الأول! افحصه في ملف القضية.","witness":"الشاهد: رأيت سيارة تغادر قرب المتجر. كان على بابها أثر ملصق أزرق.","too_far":"اقترب من الصندوق أو الشاهد أولاً.","found":"الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.","gender":"الشخصية","male":"محقق","female":"محققة","sound":"الصوت","on":"تشغيل","off":"إيقاف","controls":"الحركة بالأزرار أسفل اليسار • تفاعل أسفل اليمين","run":"جري","case":"ملف القضية","objective_find":"الهدف: ابحث عن الدليل قرب المتجر.","objective_witness":"الهدف: استجوب الشاهد قرب الزقاق.","objective_done":"اكتمل التحقيق الأولي: تم تسجيل الدليل والإفادة."},
 "fr":{"start":"Commencer l'enquête","settings":"Paramètres","language":"Langue","quality":"Qualité graphique","fps":"Images par seconde","low":"Faible","medium":"Moyenne","high":"Élevée","back":"Retour","intro":"Disparition de Yassine El Merini. Explorez la rue et trouvez la caisse suspecte.","interact":"Interagir","evidence":"Premier indice recueilli !","witness":"Témoin : une voiture a quitté le magasin. Une trace d'autocollant bleu était sur la porte.","too_far":"Approchez-vous de la caisse ou du témoin.","found":"Indice : un papier avec un symbole bleu et un numéro incomplet.","gender":"Personnage","male":"Enquêteur","female":"Enquêtrice","sound":"Son","on":"Activé","off":"Désactivé","controls":"Déplacement à gauche • interaction à droite","run":"Courir","case":"Dossier","objective_find":"Objectif : trouvez l’indice près du magasin.","objective_witness":"Objectif : interrogez le témoin près de la ruelle.","objective_done":"Enquête préliminaire terminée : indice et témoignage enregistrés."},
 "en":{"start":"Start Investigation","settings":"Settings","language":"Language","quality":"Graphics Quality","fps":"Frame Rate","low":"Low","medium":"Medium","high":"High","back":"Back","intro":"Yassine El Merini has disappeared. Explore the street and find the suspicious crate.","interact":"Interact","evidence":"First clue collected!","witness":"Witness: A car left near the shop. There was a blue sticker mark on its door.","too_far":"Move closer to the crate or witness first.","found":"Clue: a slip bearing a blue symbol and an incomplete number.","gender":"Character","male":"Detective","female":"Detective","sound":"Sound","on":"On","off":"Off","controls":"Move with left controls • interact on right","run":"Run","case":"Case file","objective_find":"Objective: find the clue near the shop.","objective_witness":"Objective: question the witness near the alley.","objective_done":"Initial investigation complete: clue and statement recorded."},
 "it":{"start":"Inizia l'indagine","settings":"Impostazioni","language":"Lingua","quality":"Qualità grafica","fps":"Fotogrammi","low":"Bassa","medium":"Media","high":"Alta","back":"Indietro","intro":"Yassine El Merini è scomparso. Esplora la strada e trova la cassa sospetta.","interact":"Interagisci","evidence":"Primo indizio raccolto!","witness":"Testimone: un'auto è partita vicino al negozio. Sulla portiera c'era un segno blu.","too_far":"Avvicinati alla cassa o al testimone.","found":"Indizio: un foglio con un simbolo blu e un numero incompleto.","gender":"Personaggio","male":"Detective","female":"Detective","sound":"Audio","on":"Attivo","off":"Disattivo","controls":"Movimento a sinistra • interazione a destra","run":"Corri","case":"Fascicolo","objective_find":"Obiettivo: trova l’indizio vicino al negozio.","objective_witness":"Obiettivo: interroga il testimone vicino al vicolo.","objective_done":"Indagine preliminare completata: indizio e testimonianza registrati."},
 "es":{"start":"Iniciar investigación","settings":"Ajustes","language":"Idioma","quality":"Calidad gráfica","fps":"Fotogramas","low":"Baja","medium":"Media","high":"Alta","back":"Volver","intro":"Yassine El Merini ha desaparecido. Explora la calle y encuentra la caja sospechosa.","interact":"Interactuar","evidence":"¡Primera pista recogida!","witness":"Testigo: un coche salió cerca de la tienda. Tenía una marca azul en la puerta.","too_far":"Acércate a la caja o al testigo.","found":"Pista: un papel con un símbolo azul y un número incompleto.","gender":"Personaje","male":"Detective","female":"Detective","sound":"Sonido","on":"Activado","off":"Desactivado","controls":"Movimiento a la izquierda • interacción a la derecha","run":"Correr","case":"Expediente","objective_find":"Objetivo: encuentra la pista cerca de la tienda.","objective_witness":"Objetivo: interroga al testigo junto al callejón.","objective_done":"Investigación inicial completada: pista y testimonio guardados."}
}

func _ready() -> void:
 _load_settings()
 _ensure_actions()
 _build_world()
 _build_ui()
 _show_splash()

func _ensure_actions() -> void:
 for action in ["move_forward","move_back","move_left","move_right","run_action","interact_action"]:
  if not InputMap.has_action(action):
   InputMap.add_action(action)

func _load_settings() -> void:
 var cfg := ConfigFile.new()
 if cfg.load(SAVE_PATH) == OK:
  current_language = str(cfg.get_value("settings","language","ar"))
  current_quality = str(cfg.get_value("settings","quality","medium"))
  current_fps = int(cfg.get_value("settings","fps",30))
  audio_enabled = bool(cfg.get_value("settings","audio",true))
  character_type = str(cfg.get_value("settings","character","detective"))
  evidence_collected = bool(cfg.get_value("case","evidence_collected",false))
  witness_questioned = bool(cfg.get_value("case","witness_questioned",false))
  second_clue_found = bool(cfg.get_value("case","second_clue_found",false))
 Engine.max_fps = current_fps
 AudioServer.set_bus_mute(0, not audio_enabled)
 _apply_quality()

func _save_settings() -> void:
 var cfg := ConfigFile.new()
 cfg.set_value("settings","language",current_language)
 cfg.set_value("settings","quality",current_quality)
 cfg.set_value("settings","fps",current_fps)
 cfg.set_value("settings","audio",audio_enabled)
 cfg.set_value("settings","character",character_type)
 cfg.set_value("case","evidence_collected",evidence_collected)
 cfg.set_value("case","witness_questioned",witness_questioned)
 cfg.set_value("case","second_clue_found",second_clue_found)
 cfg.save(SAVE_PATH)

func _build_world() -> void:
 var env := WorldEnvironment.new()
 var environment := Environment.new()
 environment.background_mode = Environment.BG_SKY
 environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
 environment.ambient_light_color = Color(0.58,0.64,0.72)
 environment.ambient_light_energy = 0.7
 env.environment = environment
 add_child(env)
 var sun := DirectionalLight3D.new()
 sun.rotation_degrees = Vector3(-48,-32,0)
 sun.light_energy = 1.1
 add_child(sun)
 _make_box("Road",Vector3(0,-0.15,0),Vector3(34,0.3,70),Color(0.16,0.17,0.18))
 _make_box("SidewalkLeft",Vector3(-5.8,0.02,0),Vector3(4,0.35,70),Color(0.48,0.45,0.39))
 _make_box("SidewalkRight",Vector3(5.8,0.02,0),Vector3(4,0.35,70),Color(0.48,0.45,0.39))
 for i in range(7):
  _make_box("LaneMark",Vector3(0,0.02,-27.0+float(i)*9.0),Vector3(0.18,0.04,3.2),Color(0.88,0.82,0.61))
 for i in range(5):
  var z := -25.0+float(i)*12.0
  _make_building(Vector3(-10.5,0,z),Color(0.66,0.48,0.32) if i%2==0 else Color(0.72,0.66,0.54))
  _make_building(Vector3(10.5,0,z+5.0),Color(0.58,0.57,0.51) if i%2==0 else Color(0.75,0.68,0.55))
 _make_box("ShopDoor",Vector3(-7.5,1.15,-2.0),Vector3(0.15,2.3,1.25),Color(0.20,0.12,0.08))
 _make_box("EvidenceCrate",Vector3(-3.0,0.5,-5.0),Vector3(0.8,1.0,0.8),Color(0.55,0.34,0.16))
 player = CharacterBody3D.new()
 player.name = "Player"
 player.set_script(PlayerScript)
 player.position = Vector3(0,1.1,12)
 add_child(player)
 for i in range(4):
  add_child(_make_person(Vector3(-3.0+float(i)*2.0,0,-8.0-float(i)*5.0),i))
 var camera := Camera3D.new()
 camera.name = "Camera3D"
 camera.position = Vector3(0,4.0,7.0)
 camera.rotation_degrees = Vector3(-16,0,0)
 player.add_child(camera)
 camera.current = true

func _make_box(label: String,pos: Vector3,size: Vector3,color: Color) -> MeshInstance3D:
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

func _make_building(pos: Vector3,color: Color) -> void:
 _make_box("MoroccanBuilding",pos+Vector3(0,3.2,0),Vector3(8,6.4,9),color)
 for level in range(2):
  for side in [-1.0,1.0]:
   _make_box("Window",pos+Vector3(side*2.2,2.2+float(level)*2.4,-4.56),Vector3(1.1,1.25,0.12),Color(0.12,0.19,0.24))

func _make_person(pos: Vector3,index: int) -> Node3D:
 var person := Node3D.new()
 person.name = "Civilian_%02d"%index
 person.position = pos
 var body := MeshInstance3D.new()
 var capsule := CapsuleMesh.new()
 capsule.radius = 0.32
 capsule.height = 1.45
 body.mesh = capsule
 body.position.y = 1.0
 body.material_override = _material([Color(0.18,0.22,0.28),Color(0.34,0.20,0.14),Color(0.22,0.30,0.22),Color(0.38,0.32,0.25)][index])
 person.add_child(body)
 var head := MeshInstance3D.new()
 var sphere := SphereMesh.new()
 sphere.radius = 0.23
 head.mesh = sphere
 head.position.y = 1.92
 head.material_override = _material(Color(0.55,0.36,0.25))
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
 var panel := _panel(menu_root,Vector2(0.5,0.5),Vector2(0.72,0.62))
 var logo := _label(panel,"U",72,Color(0.82,0.66,0.34))
 logo.position=Vector2(0,18); logo.size=Vector2(520,100); logo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var brand := _label(panel,"UMARUX  PRESENTS",22,Color.WHITE)
 brand.position=Vector2(0,116); brand.size=Vector2(520,42); brand.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var game := _label(panel,"DETECTIVE",38,Color.WHITE)
 game.position=Vector2(0,166); game.size=Vector2(520,54); game.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var subtitle := _label(panel,"الملف الأسود",25,Color(0.82,0.66,0.34))
 subtitle.position=Vector2(0,220); subtitle.size=Vector2(520,44); subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var progress := ProgressBar.new()
 progress.position=Vector2(65,286); progress.size=Vector2(390,18); progress.max_value=100
 panel.add_child(progress)
 var percent := _label(panel,"تهيئة المشهد...",15,Color.WHITE)
 percent.position=Vector2(0,310); percent.size=Vector2(520,28); percent.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 for value in range(101):
  progress.value=value
  percent.text="تهيئة المشهد... %d%%"%value
  await get_tree().create_timer(0.008).timeout
 panel.queue_free()
 _show_main_menu()

func _show_main_menu() -> void:
 for child in menu_root.get_children(): child.queue_free()
 menu_root.visible=true
 var panel := _panel(menu_root,Vector2(0.5,0.5),Vector2(0.72,0.66))
 var title := _label(panel,"DETECTIVE  |  الملف الأسود",32,Color.WHITE)
 title.position=Vector2(10,35); title.size=Vector2(500,58); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 _add_button(panel,tr_text("start"),Vector2(130,125),Vector2(260,50),_start_game)
 _add_button(panel,tr_text("settings"),Vector2(130,190),Vector2(260,50),_show_settings)
 _add_button(panel,tr_text("gender")+": "+tr_text("female" if character_type=="detective_female" else "male"),Vector2(130,255),Vector2(260,50),_cycle_character)

func _show_settings() -> void:
 for child in menu_root.get_children(): child.queue_free()
 var panel := _panel(menu_root,Vector2(0.5,0.5),Vector2(0.78,0.82))
 var title := _label(panel,tr_text("settings"),28,Color.WHITE)
 title.position=Vector2(10,12); title.size=Vector2(500,44); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 _add_button(panel,tr_text("language")+": "+current_language.to_upper(),Vector2(105,70),Vector2(310,42),_cycle_language)
 _add_button(panel,tr_text("quality")+": "+tr_text(current_quality),Vector2(105,122),Vector2(310,42),_cycle_quality)
 _add_button(panel,tr_text("fps")+": "+str(current_fps),Vector2(105,174),Vector2(310,42),_cycle_fps)
 _add_button(panel,tr_text("sound")+": "+tr_text("on" if audio_enabled else "off"),Vector2(105,226),Vector2(310,42),_toggle_audio)
 _add_button(panel,tr_text("gender")+": "+tr_text("female" if character_type=="detective_female" else "male"),Vector2(105,278),Vector2(310,42),_cycle_character)
 _add_button(panel,tr_text("back"),Vector2(105,330),Vector2(310,42),_show_main_menu)

func _cycle_language() -> void:
 var keys := ["ar","fr","en","it","es"]
 current_language=keys[(keys.find(current_language)+1)%keys.size()]
 _save_settings(); _show_settings()

func _cycle_quality() -> void:
 var keys := ["low","medium","high"]
 current_quality=keys[(keys.find(current_quality)+1)%keys.size()]
 _apply_quality(); _save_settings(); _show_settings()

func _cycle_fps() -> void:
 var keys := [15,30,60]
 current_fps=keys[(keys.find(current_fps)+1)%keys.size()]
 Engine.max_fps=current_fps
 _save_settings(); _show_settings()

func _toggle_audio() -> void:
 audio_enabled=not audio_enabled
 AudioServer.set_bus_mute(0,not audio_enabled)
 _save_settings(); _show_settings()

func _cycle_character() -> void:
 character_type="detective_female" if character_type=="detective" else "detective"
 _save_settings()
 if game_started:
  _show_main_menu()
 else:
  _show_main_menu()

func _apply_quality() -> void:
 if current_quality=="low": get_viewport().scaling_3d_scale=0.65
 elif current_quality=="medium": get_viewport().scaling_3d_scale=0.85
 else: get_viewport().scaling_3d_scale=1.0

func _start_game() -> void:
 menu_root.visible=false
 hud_root.visible=true
 game_started=true
 var intro := _label(hud_root,tr_text("intro"),20,Color.WHITE)
 intro.position=Vector2(24,18); intro.size=Vector2(780,72); intro.autowrap_mode=TextServer.AUTOWRAP_WORD
 dialogue_label=intro
 var controls := _label(hud_root,tr_text("controls"),15,Color.WHITE)
 controls.position=Vector2(24,92); controls.size=Vector2(550,32)
 objective_label = _label(hud_root,_objective_text(),18,Color(0.95,0.82,0.48))
 objective_label.position=Vector2(820,22); objective_label.size=Vector2(420,64); objective_label.autowrap_mode=TextServer.AUTOWRAP_WORD
 _add_button(hud_root,tr_text("case"),Vector2(24,-70),Vector2(150,48),_show_case_file,true)
 _add_hold_button(hud_root,"▲",Vector2(28,-174),Vector2(62,58),"move_forward")
 _add_hold_button(hud_root,"▼",Vector2(28,-54),Vector2(62,52),"move_back")
 _add_hold_button(hud_root,"◀",Vector2(0,-112),Vector2(62,58),"move_left")
 _add_hold_button(hud_root,"▶",Vector2(56,-112),Vector2(62,58),"move_right")
 _add_hold_button(hud_root,tr_text("run"),Vector2(-190,-70),Vector2(100,52),"run_action",true)
 _add_button(hud_root,tr_text("interact"),Vector2(-190,-132),Vector2(150,52),_interact,true)

func _interact() -> void:
 if not is_instance_valid(player): return
 if player.global_position.distance_to(Vector3(-3,0,-5))<3.0:
  if not evidence_collected:
   evidence_collected=true
   _save_settings()
   dialogue_label.text=tr_text("evidence")+"\n"+tr_text("found")
   _refresh_objective()
  else:
   dialogue_label.text=tr_text("found")
 elif player.global_position.distance_to(Vector3(-1,0,-13))<3.2:
  if not witness_questioned:
   witness_questioned=true
   _save_settings()
   dialogue_label.text=tr_text("witness")
  elif evidence_collected and not second_clue_found:
   second_clue_found=true
   _save_settings()
   dialogue_label.text="الشاهد: تذكرت شيئاً آخر؛ الرقم على القصاصة يبدأ بـ 27. ربما يقودنا إلى عنوان مخزن."
  else:
   dialogue_label.text=tr_text("witness")
  _refresh_objective()
 else:
  dialogue_label.text=tr_text("too_far")

func _objective_text() -> String:
 if second_clue_found:
  return tr_text("objective_done")
 if evidence_collected:
  return tr_text("objective_witness")
 return tr_text("objective_find")

func _refresh_objective() -> void:
 if is_instance_valid(objective_label):
  objective_label.text=_objective_text()

func _show_case_file() -> void:
 if not is_instance_valid(dialogue_label):
  return
 if not evidence_collected and not witness_questioned:
  dialogue_label.text="ملف القضية فارغ حالياً."
  return
 var lines := ["حالة الملف: "+("مكتمل" if second_clue_found else "قيد التحقيق")]
 if evidence_collected:
  lines.append("الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.")
 if witness_questioned:
  lines.append("الإفادة: سيارة غادرت قرب المتجر وعليها أثر ملصق أزرق.")
 if second_clue_found:
  lines.append("معلومة إضافية: الرقم على القصاصة يبدأ بـ 27.")
 dialogue_label.text="\\n".join(lines)

func _panel(parent: Control,anchor: Vector2,size_factor: Vector2) -> Control:
 var panel := Panel.new()
 panel.anchor_left=anchor.x-size_factor.x/2.0; panel.anchor_right=anchor.x+size_factor.x/2.0
 panel.anchor_top=anchor.y-size_factor.y/2.0; panel.anchor_bottom=anchor.y+size_factor.y/2.0
 panel.offset_left=0; panel.offset_right=0; panel.offset_top=0; panel.offset_bottom=0
 var style := StyleBoxFlat.new()
 style.bg_color=Color(0.035,0.045,0.06,0.96); style.border_color=Color(0.72,0.55,0.28)
 style.set_border_width_all(2); style.set_corner_radius_all(14)
 panel.add_theme_stylebox_override("panel",style)
 parent.add_child(panel)
 return panel

func _label(parent: Control,value: String,font_size: int,color: Color) -> Label:
 var label := Label.new()
 label.text=value; label.add_theme_font_size_override("font_size",font_size)
 label.add_theme_color_override("font_color",color)
 parent.add_child(label)
 return label

func _add_button(parent: Control,value: String,pos: Vector2,size: Vector2,action: Callable,anchored_bottom: bool=false) -> void:
 var button := Button.new()
 button.text=value; button.size=size
 if anchored_bottom:
  button.anchor_left=1.0; button.anchor_right=1.0; button.anchor_top=1.0; button.anchor_bottom=1.0
  button.position=pos
 else:
  button.position=pos
 button.add_theme_font_size_override("font_size",17)
 button.pressed.connect(action)
 parent.add_child(button)

func _add_hold_button(parent: Control,value: String,pos: Vector2,size: Vector2,action: String,anchored_bottom: bool=false) -> void:
 var button := Button.new()
 button.text=value; button.size=size
 if anchored_bottom:
  button.anchor_left=0.0 if pos.x>=0 else 1.0
  button.anchor_right=button.anchor_left
  button.anchor_top=1.0; button.anchor_bottom=1.0
  button.position=pos
 else:
  button.position=pos
 button.add_theme_font_size_override("font_size",16)
 button.button_down.connect(func(): Input.action_press(action))
 button.button_up.connect(func(): Input.action_release(action))
 parent.add_child(button)

func tr_text(key: String) -> String:
 return str(TEXTS.get(current_language,TEXTS["ar"]).get(key,key))
