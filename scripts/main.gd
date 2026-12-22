extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const AudioManagerScript = preload("res://scripts/audio_manager.gd")
const MiniMapScript = preload("res://scripts/mini_map.gd")
const TrafficVehicleScript = preload("res://scripts/traffic_vehicle.gd")
const CivilianScript = preload("res://scripts/civilian.gd")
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
var audio_manager: Node
var mini_map: Control
var waypoint := Vector3(-3,0,-5)
var witness_car_info := false
var witness_time_info := false
var choice_root: Control
var step_timer := 0.0
var step_distance_accum := 0.0
var last_step_position := Vector3.ZERO
var chapter_one_complete := false
var traffic_vehicles: Array = []
var driving := false
var vehicle_hint_label: Label
var clock_label: Label
var weather_label: Label
var world_environment: Environment
var sun_light: DirectionalLight3D
var world_minutes := 8 * 60 + 15
var clock_tick := 0.0
var weather_tick := 0.0
var current_weather := "sunny"
var traffic_signal_lights: Array[MeshInstance3D] = []
var traffic_open_direction := -1.0
var weather_particles: GPUParticles3D
var shop_entries: Array = []
var inside_shop := false
var shop_return_position := Vector3.ZERO
var active_shop_name := ""
var shop_interior_sign: Label3D
var character_catalog: Dictionary = {}
var case_database: Dictionary = {}

const TEXTS := {
 "ar":{"start":"ابدأ التحقيق","settings":"الإعدادات","language":"اللغة","quality":"جودة الرسومات","fps":"معدل الإطارات","low":"منخفض","medium":"متوسط","high":"عالٍ","back":"رجوع","intro":"اختفاء رجل الأعمال ياسين المريني. استكشف الشارع وابحث عن الصندوق المشبوه.","interact":"تفاعل","evidence":"جمعت الدليل الأول! افحصه في ملف القضية.","witness":"الشاهد: رأيت سيارة تغادر قرب المتجر. كان على بابها أثر ملصق أزرق.","too_far":"اقترب من الصندوق أو الشاهد أولاً.","found":"الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.","gender":"الشخصية","male":"محقق","female":"محققة","sound":"الصوت","on":"تشغيل","off":"إيقاف","controls":"الحركة بالأزرار أسفل اليسار • تفاعل أسفل اليمين","run":"جري","case":"ملف القضية","objective_find":"الهدف: ابحث عن الدليل قرب المتجر.","objective_witness":"الهدف: استجوب الشاهد قرب الزقاق.","objective_done":"اكتمل التحقيق الأولي: تم تسجيل الدليل والإفادة.","splash_subtitle":"الملف الأسود","loading":"تهيئة المشهد...","game_title":"DETECTIVE | الملف الأسود","case_status_complete":"حالة الملف: مكتمل","case_status_progress":"حالة الملف: قيد التحقيق","case_evidence":"الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.","case_statement":"الإفادة: سيارة غادرت قرب المتجر وعليها أثر ملصق أزرق.","case_extra":"معلومة إضافية: الرقم على القصاصة يبدأ بـ 27."},
 "fr":{"start":"Commencer l'enquête","settings":"Paramètres","language":"Langue","quality":"Qualité graphique","fps":"Images par seconde","low":"Faible","medium":"Moyenne","high":"Élevée","back":"Retour","intro":"Disparition de Yassine El Merini. Explorez la rue et trouvez la caisse suspecte.","interact":"Interagir","evidence":"Premier indice recueilli !","witness":"Témoin : une voiture a quitté le magasin. Une trace d'autocollant bleu était sur la porte.","too_far":"Approchez-vous de la caisse ou du témoin.","found":"Indice : un papier avec un symbole bleu et un numéro incomplet.","gender":"Personnage","male":"Enquêteur","female":"Enquêtrice","sound":"Son","on":"Activé","off":"Désactivé","controls":"Déplacement à gauche • interaction à droite","run":"Courir","case":"Dossier","objective_find":"Objectif : trouvez l’indice près du magasin.","objective_witness":"Objectif : interrogez le témoin près de la ruelle.","objective_done":"Enquête préliminaire terminée : indice et témoignage enregistrés.","splash_subtitle":"Le dossier noir","loading":"Préparation de la scène...","game_title":"DETECTIVE | Le dossier noir","case_status_complete":"Dossier : terminé","case_status_progress":"Dossier : enquête en cours","case_evidence":"Indice : un papier avec un symbole bleu et un numéro incomplet.","case_statement":"Témoignage : un véhicule a quitté le magasin avec une trace d'autocollant bleu.","case_extra":"Information : le numéro sur le papier commence par 27."},
 "en":{"start":"Start Investigation","settings":"Settings","language":"Language","quality":"Graphics Quality","fps":"Frame Rate","low":"Low","medium":"Medium","high":"High","back":"Back","intro":"Yassine El Merini has disappeared. Explore the street and find the suspicious crate.","interact":"Interact","evidence":"First clue collected!","witness":"Witness: A car left near the shop. There was a blue sticker mark on its door.","too_far":"Move closer to the crate or witness first.","found":"Clue: a slip bearing a blue symbol and an incomplete number.","gender":"Character","male":"Detective","female":"Detective","sound":"Sound","on":"On","off":"Off","controls":"Move with left controls • interact on right","run":"Run","case":"Case file","objective_find":"Objective: find the clue near the shop.","objective_witness":"Objective: question the witness near the alley.","objective_done":"Initial investigation complete: clue and statement recorded.","splash_subtitle":"The Black File","loading":"Preparing scene...","game_title":"DETECTIVE | The Black File","case_status_complete":"Case status: complete","case_status_progress":"Case status: investigation in progress","case_evidence":"Evidence: a slip with a blue symbol and an incomplete number.","case_statement":"Statement: a vehicle left near the shop with a blue sticker mark.","case_extra":"Additional detail: the number on the slip begins with 27."},
 "it":{"start":"Inizia l'indagine","settings":"Impostazioni","language":"Lingua","quality":"Qualità grafica","fps":"Fotogrammi","low":"Bassa","medium":"Media","high":"Alta","back":"Indietro","intro":"Yassine El Merini è scomparso. Esplora la strada e trova la cassa sospetta.","interact":"Interagisci","evidence":"Primo indizio raccolto!","witness":"Testimone: un'auto è partita vicino al negozio. Sulla portiera c'era un segno blu.","too_far":"Avvicinati alla cassa o al testimone.","found":"Indizio: un foglio con un simbolo blu e un numero incompleto.","gender":"Personaggio","male":"Detective","female":"Detective","sound":"Audio","on":"Attivo","off":"Disattivo","controls":"Movimento a sinistra • interazione a destra","run":"Corri","case":"Fascicolo","objective_find":"Obiettivo: trova l’indizio vicino al negozio.","objective_witness":"Obiettivo: interroga il testimone vicino al vicolo.","objective_done":"Indagine preliminare completata: indizio e testimonianza registrati.","splash_subtitle":"Il dossier nero","loading":"Preparazione della scena...","game_title":"DETECTIVE | Il dossier nero","case_status_complete":"Stato del caso: completato","case_status_progress":"Stato del caso: indagine in corso","case_evidence":"Prova: un foglio con un simbolo blu e un numero incompleto.","case_statement":"Testimonianza: un veicolo è partito vicino al negozio con un segno blu.","case_extra":"Dettaglio: il numero sul foglio inizia con 27."},
 "es":{"start":"Iniciar investigación","settings":"Ajustes","language":"Idioma","quality":"Calidad gráfica","fps":"Fotogramas","low":"Baja","medium":"Media","high":"Alta","back":"Volver","intro":"Yassine El Merini ha desaparecido. Explora la calle y encuentra la caja sospechosa.","interact":"Interactuar","evidence":"¡Primera pista recogida!","witness":"Testigo: un coche salió cerca de la tienda. Tenía una marca azul en la puerta.","too_far":"Acércate a la caja o al testigo.","found":"Pista: un papel con un símbolo azul y un número incompleto.","gender":"Personaje","male":"Detective","female":"Detective","sound":"Sonido","on":"Activado","off":"Desactivado","controls":"Movimiento a la izquierda • interacción a la derecha","run":"Correr","case":"Expediente","objective_find":"Objetivo: encuentra la pista cerca de la tienda.","objective_witness":"Objetivo: interroga al testigo junto al callejón.","objective_done":"Investigación inicial completada: pista y testimonio guardados.","splash_subtitle":"El expediente negro","loading":"Preparando la escena...","game_title":"DETECTIVE | El expediente negro","case_status_complete":"Estado del caso: completado","case_status_progress":"Estado del caso: investigación en curso","case_evidence":"Prueba: un papel con un símbolo azul y un número incompleto.","case_statement":"Declaración: un vehículo salió cerca de la tienda con una marca azul.","case_extra":"Detalle adicional: el número del papel empieza por 27."}
}

const EXTRA_TEXTS := {
 "ar":{"vehicle_enter":"ركوب / نزول","vehicle_exited":"نزلت من المركبة","vehicle_near":"اقترب من مركبة أولاً","vehicle_driving":"أنت تقود الآن • استعمل أزرار الاتجاه","vehicle_exit_hint":"اضغط ركوب / نزول للخروج من المركبة","map_title":"الخريطة • النقطة الحمراء وجهتك","witness_prompt":"الشاهد متردد. اختر سؤالاً محدداً:","ask_car":"1 • اسأله عن السيارة","ask_time":"2 • اسأله عن وقت المغادرة","show_evidence":"3 • اعرض عليه الدليل","car_answer":"الشاهد: كانت سيارة توصيل بيضاء وعلى بابها أثر ملصق أزرق. لم أرَ رقم اللوحة كاملاً.","time_answer":"الشاهد: غادرت السيارة بعد إغلاق المتجر بقليل. كان السائق يحمل ظرفاً بنياً.","evidence_answer":"الشاهد: رأيت الرمز على ظرف عند باب المتجر. الرقم 27-04 على الإيصال. افحص باب المتجر.","no_evidence":"لا تملك دليلاً بعد. اتبع العلامة الحمراء.","ask_first":"اسألني أولاً عن السيارة أو وقت مغادرتها.","door_result":"فحصت باب المتجر. وجدت أثراً للظرف وختم شركة نقل محلية. تم توثيق الأدلة وإغلاق المعاينة الأولى.","empty_case":"ملف القضية فارغ حالياً.","objective_final":"اكتملت المعاينة الأولى. تم حفظ ملف القضية.","objective_door":"الهدف: افحص باب المتجر عند النقطة الحمراء.","objective_witness":"الهدف: استجوب الشاهد عند الزقاق (النقطة الحمراء).","objective_crate":"الهدف: توجه إلى الصندوق قرب المتجر (النقطة الحمراء).","map_player":"أنت","map_target":"الوجهة","splash_subtitle":"الملف الأسود","loading":"تهيئة المشهد...","game_title":"DETECTIVE | الملف الأسود","case_status_complete":"حالة الملف: مكتمل","case_status_progress":"حالة الملف: قيد التحقيق","case_evidence":"الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.","case_statement":"الإفادة: سيارة غادرت قرب المتجر وعليها أثر ملصق أزرق.","case_extra":"معلومة إضافية: الرقم على القصاصة يبدأ بـ 27."},
 "fr":{"vehicle_enter":"Monter / Descendre","vehicle_exited":"Vous êtes descendu du véhicule","vehicle_near":"Approchez-vous d'un véhicule","vehicle_driving":"Vous conduisez • utilisez les flèches","vehicle_exit_hint":"Appuyez sur Monter / Descendre pour sortir","map_title":"Carte • le point rouge indique l'objectif","witness_prompt":"Le témoin hésite. Choisissez une question :","ask_car":"1 • Questionner sur la voiture","ask_time":"2 • Questionner sur l'heure","show_evidence":"3 • Montrer l'indice","car_answer":"Témoin : une camionnette blanche avec la trace d'un autocollant bleu. Je n'ai pas vu toute la plaque.","time_answer":"Témoin : le véhicule est parti peu après la fermeture. Le conducteur portait une enveloppe brune.","evidence_answer":"Témoin : j'ai vu ce symbole sur une enveloppe près de la porte. Le reçu porte le numéro 27-04. Examinez la porte.","no_evidence":"Vous n'avez pas encore d'indice. Suivez le point rouge.","ask_first":"Interrogez-moi d'abord sur la voiture ou l'heure de départ.","door_result":"La porte du magasin porte une trace récente d'enveloppe et un cachet d'une société de transport. Première inspection enregistrée.","empty_case":"Le dossier est encore vide.","objective_final":"Première inspection terminée. Dossier sauvegardé.","objective_door":"Objectif : examinez la porte du magasin au point rouge.","objective_witness":"Objectif : interrogez le témoin dans la ruelle (point rouge).","objective_crate":"Objectif : rejoignez la caisse près du magasin (point rouge).","map_player":"Vous","map_target":"Objectif","splash_subtitle":"Le dossier noir","loading":"Préparation de la scène...","game_title":"DETECTIVE | Le dossier noir","case_status_complete":"Dossier : terminé","case_status_progress":"Dossier : enquête en cours","case_evidence":"Indice : un papier avec un symbole bleu et un numéro incomplet.","case_statement":"Témoignage : un véhicule a quitté le magasin avec une trace d'autocollant bleu.","case_extra":"Information : le numéro sur le papier commence par 27."},
 "en":{"vehicle_enter":"Enter / Exit Vehicle","vehicle_exited":"You left the vehicle","vehicle_near":"Move closer to a vehicle first","vehicle_driving":"Driving • use the direction controls","vehicle_exit_hint":"Press Enter / Exit Vehicle to get out","map_title":"Map • red marker is your objective","witness_prompt":"The witness is hesitant. Choose a specific question:","ask_car":"1 • Ask about the vehicle","ask_time":"2 • Ask about departure time","show_evidence":"3 • Show the clue","car_answer":"Witness: a white delivery van with a blue sticker outline on its door. I could not read the full plate.","time_answer":"Witness: it left shortly after the shop closed. The driver carried a brown envelope.","evidence_answer":"Witness: I saw this symbol on an envelope by the shop door. The receipt showed 27-04. Examine the door.","no_evidence":"You have no clue to show yet. Follow the red marker.","ask_first":"Ask me about the vehicle or departure time first.","door_result":"The shop door has a fresh envelope trace and a local transport-company stamp. First inspection recorded.","empty_case":"The case file is empty for now.","objective_final":"First inspection complete. Case file saved.","objective_door":"Objective: inspect the shop door at the red marker.","objective_witness":"Objective: question the witness in the alley (red marker).","objective_crate":"Objective: reach the crate by the shop (red marker).","map_player":"You","map_target":"Objective","splash_subtitle":"The Black File","loading":"Preparing scene...","game_title":"DETECTIVE | The Black File","case_status_complete":"Case status: complete","case_status_progress":"Case status: investigation in progress","case_evidence":"Evidence: a slip with a blue symbol and an incomplete number.","case_statement":"Statement: a vehicle left near the shop with a blue sticker mark.","case_extra":"Additional detail: the number on the slip begins with 27."},
 "it":{"vehicle_enter":"Sali / Scendi","vehicle_exited":"Sei sceso dal veicolo","vehicle_near":"Avvicinati prima a un veicolo","vehicle_driving":"Stai guidando • usa i comandi direzionali","vehicle_exit_hint":"Premi Sali / Scendi per uscire","map_title":"Mappa • il punto rosso indica l'obiettivo","witness_prompt":"Il testimone è esitante. Scegli una domanda:","ask_car":"1 • Chiedi dell'auto","ask_time":"2 • Chiedi dell'orario","show_evidence":"3 • Mostra l'indizio","car_answer":"Testimone: un furgone bianco con il segno di un adesivo blu sulla portiera. Non ho letto tutta la targa.","time_answer":"Testimone: è partito poco dopo la chiusura. Il conducente aveva una busta marrone.","evidence_answer":"Testimone: ho visto il simbolo su una busta vicino alla porta. La ricevuta riportava 27-04. Esamina la porta.","no_evidence":"Non hai ancora indizi. Segui il punto rosso.","ask_first":"Chiedimi prima dell'auto o dell'orario di partenza.","door_result":"Sulla porta del negozio c'è una traccia recente di busta e un timbro di una società di trasporti. Prima ispezione registrata.","empty_case":"Il fascicolo è ancora vuoto.","objective_final":"Prima ispezione completata. Fascicolo salvato.","objective_door":"Obiettivo: esamina la porta del negozio al punto rosso.","objective_witness":"Obiettivo: interroga il testimone nel vicolo (punto rosso).","objective_crate":"Obiettivo: raggiungi la cassa vicino al negozio (punto rosso).","map_player":"Tu","map_target":"Obiettivo","splash_subtitle":"Il dossier nero","loading":"Preparazione della scena...","game_title":"DETECTIVE | Il dossier nero","case_status_complete":"Stato del caso: completato","case_status_progress":"Stato del caso: indagine in corso","case_evidence":"Prova: un foglio con un simbolo blu e un numero incompleto.","case_statement":"Testimonianza: un veicolo è partito vicino al negozio con un segno blu.","case_extra":"Dettaglio: il numero sul foglio inizia con 27."},
 "es":{"vehicle_enter":"Subir / Bajar","vehicle_exited":"Has bajado del vehículo","vehicle_near":"Acércate primero a un vehículo","vehicle_driving":"Conduciendo • usa los controles direccionales","vehicle_exit_hint":"Pulsa Subir / Bajar para salir","map_title":"Mapa • el punto rojo marca tu objetivo","witness_prompt":"El testigo duda. Elige una pregunta concreta:","ask_car":"1 • Preguntar por el vehículo","ask_time":"2 • Preguntar por la hora de salida","show_evidence":"3 • Mostrar la pista","car_answer":"Testigo: una furgoneta blanca con la marca de una pegatina azul en la puerta. No vi la matrícula completa.","time_answer":"Testigo: salió poco después del cierre. El conductor llevaba un sobre marrón.","evidence_answer":"Testigo: vi ese símbolo en un sobre junto a la puerta. El recibo tenía el número 27-04. Examina la puerta.","no_evidence":"Aún no tienes una pista. Sigue el punto rojo.","ask_first":"Pregúntame primero por el vehículo o la hora de salida.","door_result":"La puerta de la tienda tiene una marca reciente de sobre y un sello de una empresa local de transporte. Primera inspección registrada.","empty_case":"El expediente está vacío por ahora.","objective_final":"Primera inspección completada. Expediente guardado.","objective_door":"Objetivo: examina la puerta de la tienda en el punto rojo.","objective_witness":"Objetivo: interroga al testigo en el callejón (punto rojo).","objective_crate":"Objetivo: llega a la caja junto a la tienda (punto rojo).","map_player":"Tú","map_target":"Objetivo","splash_subtitle":"El expediente negro","loading":"Preparando la escena...","game_title":"DETECTIVE | El expediente negro","case_status_complete":"Estado del caso: completado","case_status_progress":"Estado del caso: investigación en curso","case_evidence":"Prueba: un papel con un símbolo azul y un número incompleto.","case_statement":"Declaración: un vehículo salió cerca de la tienda con una marca azul.","case_extra":"Detalle adicional: el número del papel empieza por 27."}
}



func _process(delta: float) -> void:
 if game_started and is_instance_valid(player):
  if driving and is_instance_valid(player.driving_vehicle):
   player.global_position=player.driving_vehicle.global_position+Vector3(0,0.2,0)
  if is_instance_valid(mini_map):
   mini_map.player_position=Vector2(player.global_position.x,player.global_position.z)
   mini_map.target_position=Vector2(waypoint.x,waypoint.z)
   mini_map.queue_redraw()
  var frame_distance := player.global_position.distance_to(last_step_position)
  if not driving and frame_distance > 0.005:
   step_distance_accum += frame_distance
   step_timer += delta
   if step_distance_accum >= 1.15 and step_timer >= 0.28:
    audio_manager.play_footstep()
    step_distance_accum = 0.0
    step_timer = 0.0
  elif driving:
   step_distance_accum = 0.0
  last_step_position=player.global_position
 if game_started:
  _tick_world_clock(delta)
  if is_instance_valid(weather_particles) and is_instance_valid(player):
   weather_particles.global_position=player.global_position+Vector3(0,9,0)

func _ready() -> void:
 _load_settings()
 _load_character_database()
 _load_case_database()
 AudioServer.set_bus_mute(0,not audio_enabled)
 audio_manager = AudioManagerScript.new()
 add_child(audio_manager)
 _ensure_actions()
 _build_world()
 _build_ui()
 _show_splash()

func _ensure_actions() -> void:
 for action in ["move_forward","move_back","move_left","move_right","run_action","interact_action","vehicle_accel","vehicle_brake","vehicle_left","vehicle_right"]:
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
  witness_car_info = bool(cfg.get_value("case","witness_car_info",false))
  witness_time_info = bool(cfg.get_value("case","witness_time_info",false))
  chapter_one_complete = bool(cfg.get_value("case","chapter_one_complete",false))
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
 cfg.set_value("case","witness_car_info",witness_car_info)
 cfg.set_value("case","witness_time_info",witness_time_info)
 cfg.set_value("case","chapter_one_complete",chapter_one_complete)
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
 world_environment=environment
 sun_light=DirectionalLight3D.new()
 sun_light.rotation_degrees=Vector3(-48,-32,0)
 sun_light.light_energy=1.1
 add_child(sun_light)
 _make_box("Road",Vector3(0,-0.15,0),Vector3(34,0.3,70),Color(0.16,0.17,0.18))
 _make_box("SidewalkLeft",Vector3(-5.8,0.02,0),Vector3(4,0.35,70),Color(0.62,0.56,0.45))
 _make_box("SidewalkRight",Vector3(5.8,0.02,0),Vector3(4,0.35,70),Color(0.62,0.56,0.45))
 for i in range(7):
  _make_box("LaneMark",Vector3(0,0.02,-27.0+float(i)*9.0),Vector3(0.18,0.04,3.2),Color(0.88,0.82,0.61))
 for i in range(5):
  var z := -25.0+float(i)*12.0
  _make_moroccan_building(Vector3(-10.5,0,z),Color(0.72,0.53,0.36) if i%2==0 else Color(0.78,0.70,0.56),i)
  _make_moroccan_building(Vector3(10.5,0,z+5.0),Color(0.63,0.59,0.50) if i%2==0 else Color(0.82,0.73,0.59),i+5)
 _make_box("ShopDoor",Vector3(-7.5,1.15,-2.0),Vector3(0.15,2.3,1.25),Color(0.20,0.12,0.08))
 _make_box("ShopSign",Vector3(-7.45,3.0,-2.0),Vector3(0.18,0.42,2.8),Color(0.08,0.25,0.28))
 _make_box("EvidenceCrate",Vector3(-3.0,0.5,-5.0),Vector3(0.8,1.0,0.8),Color(0.55,0.34,0.16))
 _make_street_lamp(Vector3(-7.2,0,-11))
 _make_street_lamp(Vector3(7.2,0,-23))
 _make_palm(Vector3(7.0,0,-5))
 _make_palm(Vector3(-7.0,0,-30))
 _setup_shop_entries()
 _add_road_safety_and_signage()
 _build_shop_interior()
 _choose_weather(true)
 _spawn_traffic()
 player = CharacterBody3D.new()
 player.name = "Player"
 player.set_script(PlayerScript)
 player.set_meta("character_type",character_type)
 player.set_meta("character_name",_character_display_name())
 player.position = Vector3(0,1.1,12)
 add_child(player)
 for i in range(4):
  var civilian := _make_person(Vector3(-3.0+float(i)*2.0,0,-8.0-float(i)*5.0),i)
  add_child(civilian)
 var sidewalk_crowd=[Vector3(-5.4,0,-22),Vector3(5.4,0,-18),Vector3(-5.4,0,-5),Vector3(5.4,0,2),Vector3(-5.4,0,17),Vector3(5.4,0,22)]
 for i in range(sidewalk_crowd.size()):
  var pedestrian:=_make_person(sidewalk_crowd[i],i+4)
  add_child(pedestrian)
 var camera := Camera3D.new()
 camera.name = "Camera3D"
 camera.position = Vector3(0,4.0,7.0)
 camera.rotation_degrees = Vector3(-16,0,0)
 player.add_child(camera)
 camera.current = true

func _spawn_traffic() -> void:
 var kinds=["car","taxi","truck","motorcycle","car","taxi","truck"]
 var colors=[Color(0.72,0.10,0.08),Color(0.88,0.76,0.18),Color(0.12,0.32,0.68),Color(0.08,0.08,0.08),Color(0.72,0.72,0.68),Color(0.82,0.74,0.14),Color(0.76,0.78,0.80)]
 for i in range(kinds.size()):
  var vehicle=TrafficVehicleScript.new()
  vehicle.configure(kinds[i],colors[i],-1.0 if i%2==0 else 1.0,3.0+float(i%3)*1.2)
  vehicle.position=Vector3(-2.7 if i%2==0 else 2.7,0,-30.0+float(i)*9.0)
  add_child(vehicle)
  traffic_vehicles.append(vehicle)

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

func _make_moroccan_building(pos: Vector3,color: Color,index: int) -> void:
 _make_box("MoroccanFacade",pos+Vector3(0,3.2,0),Vector3(8,6.4,9),color)
 # Recessed dark windows, pale stone surrounds and a roof parapet.
 for level in range(2):
  for side in [-1.0,1.0]:
   var wx: float = side*2.15
   var wy := 2.15+float(level)*2.35
   _make_box("WindowGlass",pos+Vector3(wx,wy,-4.57),Vector3(1.18,1.42,0.10),Color(0.09,0.17,0.22))
   _make_box("WindowLeftFrame",pos+Vector3(wx-0.66,wy,-4.65),Vector3(0.12,1.62,0.12),Color(0.88,0.78,0.62))
   _make_box("WindowRightFrame",pos+Vector3(wx+0.66,wy,-4.65),Vector3(0.12,1.62,0.12),Color(0.88,0.78,0.62))
   _make_box("WindowTopFrame",pos+Vector3(wx,wy+0.80,-4.65),Vector3(1.42,0.12,0.12),Color(0.88,0.78,0.62))
   _make_box("WindowSill",pos+Vector3(wx,wy-0.80,-4.72),Vector3(1.52,0.16,0.28),Color(0.88,0.78,0.62))
 _make_box("RoofParapet",pos+Vector3(0,6.55,0),Vector3(8.2,0.3,9.2),Color(0.84,0.75,0.61))
 _make_box("FacadeTileBand",pos+Vector3(0,0.65,-4.62),Vector3(7.9,0.22,0.18),Color(0.20,0.42,0.40))
 # Small projecting balcony with metal-look rails on alternating buildings.
 if index%2==0:
  _make_box("BalconySlab",pos+Vector3(0,3.65,-5.0),Vector3(3.4,0.18,1.0),Color(0.78,0.70,0.58))
  _make_box("BalconyRail",pos+Vector3(0,4.12,-5.42),Vector3(3.4,0.72,0.10),Color(0.12,0.16,0.16))
  for post in range(7):
   _make_box("BalconyBaluster",pos+Vector3(-1.55+float(post)*0.52,4.12,-5.42),Vector3(0.055,0.72,0.12),Color(0.18,0.22,0.20))
 # A fabric shop awning gives the street a lived-in Moroccan souk feel.
 if index==0 or index==5:
  _make_box("ShopAwning",pos+Vector3(0,2.25,-5.35),Vector3(4.0,0.16,1.35),Color(0.64,0.17,0.13))
  for stripe in range(5):
   _make_box("AwningStripe",pos+Vector3(-1.6+float(stripe)*0.8,2.16,-5.35),Vector3(0.06,0.08,1.32),Color(0.92,0.83,0.67))


func _add_road_safety_and_signage() -> void:
 # Zebra crossing across the main road.
 for i in range(11):
  _make_box("PedestrianCrossingStripe",Vector3(-5.0+float(i)*1.0,0.035,8.0),Vector3(0.58,0.045,2.2),Color(0.91,0.91,0.86))
 # Stop line and simple traffic-light poles at both sides.
 _make_box("StopLine",Vector3(0,0.04,6.45),Vector3(11.0,0.05,0.18),Color(0.92,0.90,0.82))
 for side in [-1.0,1.0]:
  var pole_x: float = side*6.4
  _make_box("TrafficSignalPole",Vector3(pole_x,2.0,5.2),Vector3(0.16,4.0,0.16),Color(0.12,0.13,0.14))
  _make_box("TrafficSignalHousing",Vector3(pole_x,3.55,5.2),Vector3(0.48,1.25,0.38),Color(0.055,0.06,0.065))
  for lamp_i in range(3):
   var lamp:=MeshInstance3D.new()
   var sphere:=SphereMesh.new()
   sphere.radius=0.14
   sphere.height=0.28
   lamp.mesh=sphere
   lamp.position=Vector3(pole_x,3.95-float(lamp_i)*0.39,4.98)
   lamp.material_override=_material(Color(0.45,0.06,0.04) if lamp_i==0 else (Color(0.48,0.34,0.05) if lamp_i==1 else Color(0.04,0.36,0.12)))
   add_child(lamp)
   traffic_signal_lights.append(lamp)
  _make_box("PedestrianSign",Vector3(side*5.8,2.4,7.2),Vector3(0.75,0.75,0.12),Color(0.08,0.30,0.56))
  var sign_text:=Label3D.new()
  sign_text.text="🚶"
  sign_text.font_size=48
  sign_text.position=Vector3(side*5.8,2.38,7.11)
  add_child(sign_text)
 # Moroccan-style small business signs with randomized local names.
 for i in range(10):
  var side:= -1.0 if i%2==0 else 1.0
  var building_index:=int(i/2)
  var building_z:=-25.0+float(building_index)*12.0+(5.0 if side>0 else 0.0)
  var sign:=Label3D.new()
  sign.text=str(shop_entries[i]["name"])
  sign.font_size=34
  sign.pixel_size=0.012
  sign.modulate=Color(1.0,0.92,0.72)
  sign.outline_size=8
  sign.position=Vector3(side*10.5,2.55,building_z-4.72)
  sign.rotation_degrees.y=0
  add_child(sign)
 # Street-name plates and speed-limit boards.
 for side in [-1.0,1.0]:
  _make_box("StreetNamePlate",Vector3(side*7.55,3.0,-17.0),Vector3(0.16,0.65,2.8),Color(0.05,0.34,0.28))
  var street_name:=Label3D.new()
  street_name.text="شارع الوحدة"
  street_name.font_size=28
  street_name.position=Vector3(side*7.43,3.0,-17.0)
  street_name.rotation_degrees.y=90 if side<0 else -90
  add_child(street_name)

func _tick_world_clock(delta: float) -> void:
 clock_tick+=delta
 weather_tick+=delta
 if clock_tick>=3.0:
  clock_tick=0.0
  world_minutes=(world_minutes+1)%1440
  _apply_day_night()
  _refresh_clock_labels()
 if weather_tick>=75.0:
  weather_tick=0.0
  _choose_weather(false)
 _animate_traffic_signals()

func _apply_day_night() -> void:
 var hour:=int(world_minutes/60)
 var daylight:=1.0
 if hour<6 or hour>=19:
  daylight=0.12
 elif hour<8:
  daylight=0.12+float(hour-6)*0.38
 elif hour>=17:
  daylight=1.0-float(hour-17)*0.42
 daylight=clampf(daylight,0.10,1.0)
 if is_instance_valid(sun_light):
  var weather_light:=0.62 if current_weather=="fog" or current_weather=="rain" or current_weather=="cloudy" else (0.78 if current_weather=="winter" else 1.0)
  sun_light.light_energy=daylight*weather_light*1.05
  sun_light.rotation_degrees=Vector3(-18.0- daylight*48.0,-32,0)
 if world_environment:
  world_environment.ambient_light_energy=0.18+daylight*0.58
  world_environment.ambient_light_color=Color(0.20,0.25,0.38).lerp(Color(0.68,0.70,0.72),daylight)
  world_environment.fog_enabled=current_weather=="fog"
  world_environment.fog_light_color=Color(0.58,0.63,0.68)
  world_environment.fog_density=0.018 if current_weather=="fog" else 0.0

func _choose_weather(initial: bool) -> void:
 var options=["sunny","windy","cloudy","fog","rain","winter"]
 var rng:=RandomNumberGenerator.new()
 rng.randomize()
 current_weather=options[rng.randi_range(0,options.size()-1)]
 _configure_precipitation()
 _apply_day_night()
 _refresh_clock_labels()

func _configure_precipitation() -> void:
 var should_precipitate=current_weather=="rain" or current_weather=="winter"
 if not should_precipitate:
  if is_instance_valid(weather_particles):
   weather_particles.queue_free()
   weather_particles=null
  return
 if not is_instance_valid(weather_particles):
  weather_particles=GPUParticles3D.new()
  weather_particles.name="WeatherParticles"
  weather_particles.amount=150
  weather_particles.lifetime=1.6
  weather_particles.position=Vector3(0,9,0)
  weather_particles.visibility_aabb=AABB(Vector3(-20,-12,-42),Vector3(40,24,84))
  var particle_material:=ParticleProcessMaterial.new()
  particle_material.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
  particle_material.emission_box_extents=Vector3(17,0.2,34)
  particle_material.direction=Vector3(-0.12,-1.0,0.0) if current_weather=="rain" else Vector3(0.0,-1.0,0.0)
  particle_material.spread=7.0 if current_weather=="rain" else 22.0
  particle_material.initial_velocity_min=13.0 if current_weather=="rain" else 2.2
  particle_material.initial_velocity_max=17.0 if current_weather=="rain" else 4.0
  particle_material.gravity=Vector3(0,-1.0,0) if current_weather=="rain" else Vector3(0,-0.8,0)
  weather_particles.process_material=particle_material
  var quad:=QuadMesh.new()
  quad.size=Vector2(0.025,0.48) if current_weather=="rain" else Vector2(0.10,0.10)
  var particle_look:=StandardMaterial3D.new()
  particle_look.albedo_color=Color(0.65,0.78,0.9,0.72) if current_weather=="rain" else Color(0.96,0.98,1.0,0.92)
  particle_look.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  particle_look.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  quad.material=particle_look
  weather_particles.draw_pass_1=quad
  add_child(weather_particles)
 else:
  var pm:=weather_particles.process_material as ParticleProcessMaterial
  if pm:
   pm.direction=Vector3(-0.12,-1.0,0.0) if current_weather=="rain" else Vector3(0.0,-1.0,0.0)
   pm.initial_velocity_min=13.0 if current_weather=="rain" else 2.2
   pm.initial_velocity_max=17.0 if current_weather=="rain" else 4.0
  weather_particles.draw_pass_1.size=Vector2(0.025,0.48) if current_weather=="rain" else Vector2(0.10,0.10)
 weather_particles.emitting=true

func _animate_traffic_signals() -> void:
 if traffic_signal_lights.is_empty(): return
 var phase:=int(Time.get_ticks_msec()/1000)%18
 traffic_open_direction=-1.0 if phase<8 else (0.0 if phase<10 else 1.0)
 for i in range(traffic_signal_lights.size()):
  var lamp:=traffic_signal_lights[i]
  if not is_instance_valid(lamp): continue
  var side_index:=int(i/3)
  var lamp_index:=i%3
  var active_lamp:=2 if side_index==0 and phase<8 else (0 if side_index==0 and phase>=10 else (1 if side_index==0 else (0 if phase<8 else (1 if phase<10 else 2))))
  var color:=Color(0.95,0.08,0.04) if lamp_index==0 else (Color(0.95,0.65,0.06) if lamp_index==1 else Color(0.05,0.9,0.18))
  var mat:=lamp.material_override as StandardMaterial3D
  if mat:
   mat.albedo_color=color if lamp_index==active_lamp else Color(0.10,0.11,0.12)
   mat.emission_enabled=true
   mat.emission=mat.albedo_color
   mat.emission_energy_multiplier=0.7
 for vehicle in traffic_vehicles:
  if is_instance_valid(vehicle):
   vehicle.signal_open_direction=traffic_open_direction

func _refresh_clock_labels() -> void:
 if not is_instance_valid(clock_label): return
 var hour:=int(world_minutes/60)
 var minute:=world_minutes%60
 clock_label.text="%02d:%02d"%[hour,minute]
 if is_instance_valid(weather_label):
  var names={"ar":{"sunny":"مشمس","windy":"رياح","cloudy":"غائم","fog":"ضباب","rain":"ممطر","winter":"شتاء"},"fr":{"sunny":"Ensoleillé","windy":"Vent","cloudy":"Nuageux","fog":"Brouillard","rain":"Pluie","winter":"Hiver"},"en":{"sunny":"Sunny","windy":"Windy","cloudy":"Cloudy","fog":"Fog","rain":"Rain","winter":"Winter"},"it":{"sunny":"Soleggiato","windy":"Ventoso","cloudy":"Nuvoloso","fog":"Nebbia","rain":"Pioggia","winter":"Inverno"},"es":{"sunny":"Soleado","windy":"Ventoso","cloudy":"Nublado","fog":"Niebla","rain":"Lluvia","winter":"Invierno"}}
  weather_label.text=str(names.get(current_language,names["ar"]).get(current_weather,current_weather))

func _make_street_lamp(pos: Vector3) -> void:
 _make_box("LampPost",pos+Vector3(0,2.0,0),Vector3(0.12,4.0,0.12),Color(0.12,0.15,0.16))
 _make_box("LampArm",pos+Vector3(0.45,3.75,0),Vector3(0.95,0.10,0.10),Color(0.12,0.15,0.16))
 _make_box("LampHead",pos+Vector3(0.88,3.62,0),Vector3(0.42,0.18,0.38),Color(0.91,0.78,0.48))

func _make_palm(pos: Vector3) -> void:
 var trunk := MeshInstance3D.new()
 var cylinder := CylinderMesh.new()
 cylinder.top_radius=0.16
 cylinder.bottom_radius=0.24
 cylinder.height=3.8
 trunk.mesh=cylinder
 trunk.position=pos+Vector3(0,1.9,0)
 trunk.material_override=_material(Color(0.39,0.25,0.14))
 add_child(trunk)
 for i in range(7):
  var leaf := MeshInstance3D.new()
  var leaf_mesh := SphereMesh.new()
  leaf_mesh.radius=0.72
  leaf_mesh.height=0.18
  leaf.mesh=leaf_mesh
  leaf.position=pos+Vector3(cos(float(i)*TAU/7.0)*0.72,3.75,sin(float(i)*TAU/7.0)*0.72)
  leaf.scale=Vector3(1.0,0.45,0.28)
  leaf.rotation.y=float(i)*TAU/7.0
  leaf.material_override=_material(Color(0.16,0.34,0.18))
  add_child(leaf)

func _load_character_database() -> void:
 var file := FileAccess.open("res://data/characters.json",FileAccess.READ)
 if file == null:
  push_warning("Character database is missing; using built-in fallback profiles.")
  return
 var parsed = JSON.parse_string(file.get_as_text())
 if parsed is Dictionary:
  character_catalog = parsed

func _load_case_database() -> void:
 var file := FileAccess.open("res://data/case_chapter_01.json",FileAccess.READ)
 if file == null:
  push_warning("Chapter 1 case data is missing; built-in story text will be used.")
  return
 var parsed = JSON.parse_string(file.get_as_text())
 if parsed is Dictionary:
  case_database = parsed

func _talk_to_nearest_civilian() -> bool:
 var nearest: Node3D = null
 var nearest_distance := 2.8
 for candidate in get_children():
  if candidate is Node3D and candidate.has_meta("dialogue_ar"):
   var distance := player.global_position.distance_to(candidate.global_position)
   if distance < nearest_distance:
    nearest = candidate
    nearest_distance = distance
 if nearest == null:
  return false
 var person_name := str(nearest.get_meta("character_name","شخص من الحي"))
 var person_role := str(nearest.get_meta("character_role","مدني"))
 var line := str(nearest.get_meta("dialogue_ar","ما عنديش معلومات إضافية."))
 dialogue_label.text = person_name+" • "+person_role+"\n"+line
 return true

func _civilian_profile(index: int) -> Dictionary:
 var people: Array = character_catalog.get("civilians",[])
 if index >= 0 and index < people.size() and people[index] is Dictionary:
  return people[index]
 return {"id":"npc_%02d"%(index+1),"name":"شخص من الحي","role":"مدني","ar":"ما عنديش معلومات إضافية دابا."}

func _make_person(pos: Vector3,index: int) -> Node3D:
 var profile := _civilian_profile(index)
 var person := Node3D.new()
 person.set_script(CivilianScript)
 person.name = str(profile.get("id","Civilian_%02d"%index))
 person.position = pos
 person.set_meta("character_name",str(profile.get("name","شخص من الحي")))
 person.set_meta("character_role",str(profile.get("role","مدني")))
 person.set_meta("dialogue_ar",str(profile.get("ar","")))
 var female := index in [1,3,5,8]
 var model_path := "res://assets/characters/business-woman.glb" if female else "res://assets/characters/business-man.glb"
 var model_loaded := false
 if ResourceLoader.exists(model_path):
  var packed := load(model_path) as PackedScene
  if packed != null:
   var model := packed.instantiate() as Node3D
   if model != null:
    model.name = "Civilian3DModel"
    model.scale = Vector3(0.82,0.82,0.82)
    model.rotation.y = PI
    person.add_child(model)
    var animators := model.find_children("*","AnimationPlayer",true,false)
    if not animators.is_empty():
     var animator := animators[0] as AnimationPlayer
     var animation_names := animator.get_animation_list()
     var selected_clip := ""
     for clip in animation_names:
      if clip.to_lower().contains("walk"):
       selected_clip = clip
       break
     if selected_clip == "":
      for clip in animation_names:
       if clip.to_lower().contains("idle"):
        selected_clip = clip
        break
     if selected_clip != "":
      animator.play(selected_clip)
    model_loaded = true
 if not model_loaded:
  var skin := _material([Color(0.48,0.29,0.20),Color(0.63,0.42,0.30),Color(0.54,0.34,0.24),Color(0.67,0.47,0.34)][index%4])
  var clothes := _material([Color(0.16,0.22,0.30),Color(0.42,0.19,0.13),Color(0.20,0.30,0.22),Color(0.40,0.34,0.25)][index%4])
  _add_ellipsoid(person,"Torso",Vector3(0,1.12,0),Vector3(0.48,0.68,0.27),clothes)
  _add_ellipsoid(person,"Head",Vector3(0,2.02,0),Vector3(0.23,0.30,0.22),skin)
  _add_ellipsoid(person,"Hair",Vector3(0,2.25,-0.025),Vector3(0.24,0.13,0.23),_material(Color(0.10,0.075,0.055)))
  for side in [-1.0,1.0]:
   _add_limb(person,"Arm",Vector3(side*0.34,1.30,0),Vector3(side*0.48,0.78,0.02),0.105,skin if index==1 else clothes)
   _add_limb(person,"Leg",Vector3(side*0.16,0.68,0),Vector3(side*0.17,0.16,0.02),0.13,clothes)
   _add_ellipsoid(person,"Shoe",Vector3(side*0.17,0.08,-0.07),Vector3(0.14,0.08,0.24),_material(Color(0.08,0.07,0.06)))
  _add_ellipsoid(person,"Nose",Vector3(0,2.00,0.205),Vector3(0.055,0.09,0.07),skin)
  for side in [-1.0,1.0]:
   _add_ellipsoid(person,"Eye",Vector3(side*0.085,2.07,0.194),Vector3(0.027,0.025,0.018),_material(Color(0.045,0.035,0.03)))
 var name_tag := Label3D.new()
 name_tag.name = "CivilianName"
 name_tag.text = str(profile.get("name","شخص من الحي"))
 name_tag.font_size = 22
 name_tag.pixel_size = 0.007
 name_tag.position = Vector3(0,2.55,0)
 name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
 name_tag.modulate = Color(0.95,0.88,0.72)
 name_tag.outline_size = 5
 person.add_child(name_tag)
 return person

func _add_limb(parent: Node3D,label: String,a: Vector3,b: Vector3,radius: float,mat: Material) -> void:
 var limb := MeshInstance3D.new()
 var mesh := CylinderMesh.new()
 mesh.top_radius=radius*0.82
 mesh.bottom_radius=radius
 mesh.height=a.distance_to(b)
 limb.mesh=mesh
 limb.position=(a+b)*0.5
 limb.look_at(limb.position+(b-a),Vector3.UP)
 limb.rotate_object_local(Vector3.RIGHT,PI/2.0)
 limb.material_override=mat
 parent.add_child(limb)

func _add_ellipsoid(parent: Node3D,label: String,pos: Vector3,dimensions: Vector3,mat: Material) -> void:
 var part := MeshInstance3D.new()
 var mesh := SphereMesh.new()
 mesh.radius=0.5
 mesh.height=1.0
 part.mesh=mesh
 part.position=pos
 part.scale=dimensions*2.0
 part.material_override=mat
 part.name=label
 parent.add_child(part)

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
 for child in menu_root.get_children():
  child.queue_free()
 menu_root.visible=true
 var black:=ColorRect.new()
 black.color=Color.BLACK
 black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 menu_root.add_child(black)
 var logo:=_label(menu_root,"U",112,Color(0.91,0.72,0.34))
 logo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 logo.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 logo.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 logo.add_theme_color_override("font_shadow_color",Color(0.72,0.45,0.12,0.85))
 logo.add_theme_constant_override("shadow_offset_y",4)
 logo.scale=Vector2(0.72,0.72)
 var intro_tween:=create_tween()
 intro_tween.tween_property(logo,"scale",Vector2.ONE,0.65).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 await intro_tween.finished
 await get_tree().create_timer(0.35).timeout
 var brand:=_label(menu_root,"UMARUX",58,Color(0.91,0.72,0.34))
 brand.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 brand.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 brand.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 brand.modulate.a=0.0
 var brand_tween:=create_tween()
 brand_tween.set_parallel(true)
 brand_tween.tween_property(logo,"modulate:a",0.0,0.32)
 brand_tween.tween_property(brand,"modulate:a",1.0,0.55)
 await brand_tween.finished
 await get_tree().create_timer(0.65).timeout
 var fade:=create_tween()
 fade.tween_property(brand,"modulate:a",0.0,0.45)
 await fade.finished
 logo.queue_free()
 brand.queue_free()
 _show_detective_loading()

func _show_detective_loading() -> void:
 var stage := Control.new()
 stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 stage.modulate.a = 0.0
 stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
 menu_root.add_child(stage)

 # This artwork is committed to the repository; it is not an optional external download.
 var artwork := TextureRect.new()
 artwork.name = "DetectiveLoadingArtwork"
 artwork.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 artwork.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 artwork.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 artwork.texture = load("res://assets/images/detective_loading_background.svg") as Texture2D
 stage.add_child(artwork)

 var shade := ColorRect.new()
 shade.color = Color(0.015,0.025,0.04,0.22)
 shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(shade)

 var brand := _label(stage,"UMARUX",34,Color(0.93,0.76,0.47))
 brand.anchor_left = 0.0
 brand.anchor_right = 1.0
 brand.anchor_top = 0.77
 brand.anchor_bottom = 0.83
 brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 brand.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
 brand.add_theme_color_override("font_shadow_color",Color.BLACK)
 brand.add_theme_constant_override("shadow_offset_y",3)

 var bar_back := ColorRect.new()
 bar_back.name = "LoadingBarBackground"
 bar_back.anchor_left = 0.24
 bar_back.anchor_right = 0.76
 bar_back.anchor_top = 0.86
 bar_back.anchor_bottom = 0.885
 bar_back.color = Color(0.035,0.045,0.06,0.94)
 bar_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(bar_back)

 var bar_border := Panel.new()
 bar_border.anchor_left = 0.24
 bar_border.anchor_right = 0.76
 bar_border.anchor_top = 0.86
 bar_border.anchor_bottom = 0.885
 var border_style := StyleBoxFlat.new()
 border_style.bg_color = Color(0,0,0,0)
 border_style.border_color = Color(0.82,0.65,0.36,0.95)
 border_style.set_border_width_all(2)
 border_style.set_corner_radius_all(5)
 bar_border.add_theme_stylebox_override("panel",border_style)
 bar_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(bar_border)

 var bar_fill := ColorRect.new()
 bar_fill.name = "LoadingProgress"
 bar_fill.anchor_left = 0.245
 bar_fill.anchor_right = 0.245
 bar_fill.anchor_top = 0.865
 bar_fill.anchor_bottom = 0.88
 bar_fill.color = Color(0.91,0.69,0.32,1)
 bar_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
 stage.add_child(bar_fill)

 var percent := _label(stage,"LOADING  0%",18,Color(0.98,0.92,0.80))
 percent.anchor_left = 0.2
 percent.anchor_right = 0.8
 percent.anchor_top = 0.895
 percent.anchor_bottom = 0.945
 percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
 percent.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

 var reveal := create_tween()
 reveal.tween_property(stage,"modulate:a",1.0,0.55)
 for value in range(101):
  bar_fill.anchor_right = 0.245 + 0.51 * float(value) / 100.0
  percent.text = "LOADING  %d%%" % value
  await get_tree().create_timer(0.025).timeout
 await get_tree().create_timer(0.35).timeout
 stage.queue_free()
 _show_main_menu()

func _splash_rect(parent: Node, pos: Vector2, rect_size: Vector2, color: Color) -> ColorRect:
 var rect:=ColorRect.new()
 rect.position=pos
 rect.size=rect_size
 rect.color=color
 parent.add_child(rect)
 return rect

func _splash_polygon(parent: Node, points: PackedVector2Array, color: Color) -> Polygon2D:
 var polygon:=Polygon2D.new()
 polygon.polygon=points
 polygon.color=color
 parent.add_child(polygon)
 return polygon

func _show_main_menu() -> void:
 for child in menu_root.get_children(): child.queue_free()
 menu_root.visible=true
 var panel := _panel(menu_root,Vector2(0.5,0.5),Vector2(0.72,0.66))
 var title := _label(panel,tr_text("game_title"),32,Color.WHITE)
 title.position=Vector2(10,35); title.size=Vector2(500,58); title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 _add_button(panel,tr_text("start"),Vector2(130,125),Vector2(260,50),_start_game)
 _add_button(panel,tr_text("settings"),Vector2(130,190),Vector2(260,50),_show_settings)
 _add_button(panel,tr_text("gender")+": "+_character_display_name(),Vector2(130,255),Vector2(260,50),_cycle_character)
 var detective_profiles: Dictionary = character_catalog.get("detectives",{})
 var selected_profile: Dictionary = detective_profiles.get(character_type,{})
 var selected_role: Dictionary = selected_profile.get("role",{})
 var selected_bio: Dictionary = selected_profile.get("bio",{})
 var profile_text := str(selected_role.get(current_language,selected_role.get("ar","محقق")))+"\\n"+str(selected_bio.get(current_language,selected_bio.get("ar","")))
 var profile_label := _label(panel,profile_text,15,Color(0.88,0.83,0.72))
 profile_label.position=Vector2(55,325)
 profile_label.size=Vector2(650,75)
 profile_label.autowrap_mode=TextServer.AUTOWRAP_WORD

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
 if is_instance_valid(player) and not game_started:
  _rebuild_player()
 _show_main_menu()

func _character_display_name() -> String:
 var detectives: Dictionary = character_catalog.get("detectives",{})
 var profile: Dictionary = detectives.get(character_type,detectives.get("detective",{}))
 var names: Dictionary = profile.get("name",{})
 return str(names.get(current_language,names.get("ar","عامر")))

func _rebuild_player() -> void:
 var spawn_position=player.global_position
 player.queue_free()
 player=CharacterBody3D.new()
 player.name="Player"
 player.set_script(PlayerScript)
 player.set_meta("character_type",character_type)
 player.set_meta("character_name",_character_display_name())
 player.position=spawn_position
 add_child(player)
 var camera:=Camera3D.new()
 camera.name="Camera3D"
 camera.position=Vector3(0,4.0,7.0)
 camera.rotation_degrees=Vector3(-16,0,0)
 player.add_child(camera)
 camera.current=true

func _apply_quality() -> void:
 if current_quality=="low": get_viewport().scaling_3d_scale=0.65
 elif current_quality=="medium": get_viewport().scaling_3d_scale=0.85
 else: get_viewport().scaling_3d_scale=1.0

func _start_game() -> void:
 if chapter_one_complete: waypoint=Vector3(-7.5,0,-2.0)
 elif evidence_collected: waypoint=Vector3(-1,0,-13)
 else: waypoint=Vector3(-3,0,-5)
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
 clock_label=_label(hud_root,"08:15",18,Color.WHITE)
 clock_label.position=Vector2(820,112); clock_label.size=Vector2(140,28)
 weather_label=_label(hud_root,"",15,Color(0.95,0.82,0.48))
 weather_label.position=Vector2(820,142); weather_label.size=Vector2(160,26)
 vehicle_hint_label=_label(hud_root,"",15,Color(0.95,0.82,0.48))
 vehicle_hint_label.position=Vector2(420,630); vehicle_hint_label.size=Vector2(430,34)
 _refresh_clock_labels()
 _add_button(hud_root,tr_text("case"),Vector2(24,-70),Vector2(150,48),_show_case_file,true)
 _add_hold_button(hud_root,"▲",Vector2(28,-174),Vector2(62,58),"move_forward")
 _add_hold_button(hud_root,"▼",Vector2(28,-54),Vector2(62,52),"move_back")
 _add_hold_button(hud_root,"◀",Vector2(0,-112),Vector2(62,58),"move_left")
 _add_hold_button(hud_root,"▶",Vector2(56,-112),Vector2(62,58),"move_right")
 _add_hold_button(hud_root,tr_text("run"),Vector2(-190,-70),Vector2(100,52),"run_action",true)
 _add_button(hud_root,tr_text("interact"),Vector2(-190,-132),Vector2(150,52),_interact,true)
 _add_button(hud_root,tr_text("vehicle_enter"),Vector2(-190,-194),Vector2(150,48),_toggle_vehicle,true)
 _add_hold_button(hud_root,"▲",Vector2(-355,-174),Vector2(62,58),"vehicle_accel",true)
 _add_hold_button(hud_root,"▼",Vector2(-355,-110),Vector2(62,52),"vehicle_brake",true)
 _add_hold_button(hud_root,"◀",Vector2(-420,-140),Vector2(62,58),"vehicle_left",true)
 _add_hold_button(hud_root,"▶",Vector2(-290,-140),Vector2(62,58),"vehicle_right",true)
 mini_map=Control.new()
 mini_map.set_script(MiniMapScript)
 mini_map.position=Vector2(1010,105)
 mini_map.size=Vector2(220,170)
 hud_root.add_child(mini_map)
 var map_title=_label(hud_root,tr_text("map_title"),14,Color(0.95,0.82,0.48))
 map_title.position=Vector2(970,72); map_title.size=Vector2(285,28)
 last_step_position=player.global_position

func _toggle_vehicle() -> void:
 if driving:
  player.exit_vehicle()
  driving=false
  vehicle_hint_label.text=tr_text("vehicle_exited")
  return
 var nearest:CharacterBody3D
 var best:=4.0
 for vehicle in traffic_vehicles:
  if not is_instance_valid(vehicle): continue
  var distance=player.global_position.distance_to(vehicle.global_position)
  if distance<best:
   best=distance
   nearest=vehicle
 if nearest==null:
  vehicle_hint_label.text=tr_text("vehicle_near")
  return
 player.enter_vehicle(nearest)
 driving=true
 vehicle_hint_label.text=tr_text("vehicle_driving")

func _interact() -> void:
 if not is_instance_valid(player): return
 if inside_shop:
  inside_shop=false
  player.global_position=shop_return_position
  dialogue_label.text=_shop_text("exit")+" "+active_shop_name
  return
 if player.global_position.distance_to(Vector3(-3,0,-5))<3.0:
  if not evidence_collected:
   evidence_collected=true
   waypoint=Vector3(-1,0,-13)
   _save_settings()
   dialogue_label.text=tr_text("evidence")+"\\n"+tr_text("found")
   _refresh_objective()
  else:
   dialogue_label.text=tr_text("found")
 elif player.global_position.distance_to(Vector3(-1,0,-13))<3.2:
  _show_witness_choices()
 elif player.global_position.distance_to(Vector3(-7.5,0,-2.0))<3.0 and second_clue_found:
  audio_manager.play_door()
  chapter_one_complete=true
  dialogue_label.text=tr_text("door_result")
  _save_settings()
  _refresh_objective()
 else:
  if not _talk_to_nearest_civilian() and not _try_enter_shop():
   dialogue_label.text=tr_text("too_far")

func _setup_shop_entries() -> void:
 shop_entries.clear()
 var names=["بقال كمال","حلاق سعيد","حمام النخيل","مخبزة الأمل","متجر الياسمين","مقهى الأطلس","صيدلية الشفاء","خياطة فاطمة","جزارة الحي","مكتبة المعرفة"]
 var rng:=RandomNumberGenerator.new()
 rng.randomize()
 names.shuffle()
 for i in range(5):
  var left_center=-25.0+float(i)*12.0
  var right_center=left_center+5.0
  shop_entries.append({"name":names[i],"position":Vector3(-5.85,0,left_center-4.35)})
  shop_entries.append({"name":names[i+5],"position":Vector3(5.85,0,right_center-4.35)})

func _build_shop_interior() -> void:
 var origin:=Vector3(80,0,0)
 _make_box("ShopInteriorFloor",origin+Vector3(0,-0.12,0),Vector3(10,0.24,12),Color(0.48,0.40,0.30))
 _make_box("ShopInteriorBackWall",origin+Vector3(0,2.0,-5.9),Vector3(10,4,0.2),Color(0.78,0.69,0.55))
 _make_box("ShopInteriorLeftWall",origin+Vector3(-4.9,2.0,0),Vector3(0.2,4,12),Color(0.78,0.69,0.55))
 _make_box("ShopInteriorRightWall",origin+Vector3(4.9,2.0,0),Vector3(0.2,4,12),Color(0.78,0.69,0.55))
 _make_box("ShopFrontLeft",origin+Vector3(-3.8,2.0,5.9),Vector3(2.4,4,0.2),Color(0.78,0.69,0.55))
 _make_box("ShopFrontRight",origin+Vector3(3.8,2.0,5.9),Vector3(2.4,4,0.2),Color(0.78,0.69,0.55))
 _make_box("ShopCounter",origin+Vector3(0,0.65,-2.0),Vector3(5.0,1.3,0.8),Color(0.32,0.19,0.10))
 for i in range(4):
  _make_box("ShopShelf",origin+Vector3(-3.7+float(i%2)*7.4,1.8,-3.8+float(i/2)*2.2),Vector3(0.65,2.6,0.45),Color(0.34,0.24,0.15))
 shop_interior_sign=Label3D.new()
 shop_interior_sign.text="متجر الحي"
 shop_interior_sign.font_size=38
 shop_interior_sign.position=origin+Vector3(0,3.25,-5.72)
 shop_interior_sign.modulate=Color(0.96,0.84,0.59)
 add_child(shop_interior_sign)

func _try_enter_shop() -> bool:
 if inside_shop: return false
 for entry in shop_entries:
  var entry_position:Vector3=entry["position"]
  if player.global_position.distance_to(entry_position)<2.8:
   shop_return_position=player.global_position
   active_shop_name=str(entry["name"])
   inside_shop=true
   player.global_position=Vector3(80,1.1,3.2)
   if is_instance_valid(shop_interior_sign):
    shop_interior_sign.text=active_shop_name
   dialogue_label.text=_shop_text("enter")+" "+active_shop_name+"\n"+_shop_text("exit_hint")
   return true
 return false

func _shop_text(key: String) -> String:
 var messages={
  "ar":{"enter":"دخلت إلى","exit":"خرجت من","exit_hint":"اضغط تفاعل مرة أخرى للخروج.","splash_subtitle":"الملف الأسود","loading":"تهيئة المشهد...","game_title":"DETECTIVE | الملف الأسود","case_status_complete":"حالة الملف: مكتمل","case_status_progress":"حالة الملف: قيد التحقيق","case_evidence":"الدليل: قصاصة تحمل رمزاً أزرق ورقماً ناقصاً.","case_statement":"الإفادة: سيارة غادرت قرب المتجر وعليها أثر ملصق أزرق.","case_extra":"معلومة إضافية: الرقم على القصاصة يبدأ بـ 27."},
  "fr":{"enter":"Vous êtes entré dans","exit":"Vous êtes sorti de","exit_hint":"Appuyez encore sur Interagir pour sortir.","splash_subtitle":"Le dossier noir","loading":"Préparation de la scène...","game_title":"DETECTIVE | Le dossier noir","case_status_complete":"Dossier : terminé","case_status_progress":"Dossier : enquête en cours","case_evidence":"Indice : un papier avec un symbole bleu et un numéro incomplet.","case_statement":"Témoignage : un véhicule a quitté le magasin avec une trace d'autocollant bleu.","case_extra":"Information : le numéro sur le papier commence par 27."},
  "en":{"enter":"You entered","exit":"You left","exit_hint":"Press Interact again to leave.","splash_subtitle":"The Black File","loading":"Preparing scene...","game_title":"DETECTIVE | The Black File","case_status_complete":"Case status: complete","case_status_progress":"Case status: investigation in progress","case_evidence":"Evidence: a slip with a blue symbol and an incomplete number.","case_statement":"Statement: a vehicle left near the shop with a blue sticker mark.","case_extra":"Additional detail: the number on the slip begins with 27."},
  "it":{"enter":"Sei entrato in","exit":"Sei uscito da","exit_hint":"Premi di nuovo Interagisci per uscire.","splash_subtitle":"Il dossier nero","loading":"Preparazione della scena...","game_title":"DETECTIVE | Il dossier nero","case_status_complete":"Stato del caso: completato","case_status_progress":"Stato del caso: indagine in corso","case_evidence":"Prova: un foglio con un simbolo blu e un numero incompleto.","case_statement":"Testimonianza: un veicolo è partito vicino al negozio con un segno blu.","case_extra":"Dettaglio: il numero sul foglio inizia con 27."},
  "es":{"enter":"Has entrado en","exit":"Has salido de","exit_hint":"Pulsa Interactuar otra vez para salir.","splash_subtitle":"El expediente negro","loading":"Preparando la escena...","game_title":"DETECTIVE | El expediente negro","case_status_complete":"Estado del caso: completado","case_status_progress":"Estado del caso: investigación en curso","case_evidence":"Prueba: un papel con un símbolo azul y un número incompleto.","case_statement":"Declaración: un vehículo salió cerca de la tienda con una marca azul.","case_extra":"Detalle adicional: el número del papel empieza por 27."}
 }
 return str(messages.get(current_language,messages["ar"]).get(key,key))

func _show_witness_choices() -> void:
 if is_instance_valid(choice_root): choice_root.queue_free()
 choice_root=Control.new()
 choice_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 hud_root.add_child(choice_root)
 var panel=_panel(choice_root,Vector2(0.5,0.82),Vector2(0.58,0.25))
 var prompt=_label(panel,tr_text("witness_prompt"),17,Color.WHITE)
 prompt.position=Vector2(12,8); prompt.size=Vector2(650,34)
 _add_button(panel,tr_text("ask_car"),Vector2(22,55),Vector2(205,48),_ask_about_car)
 _add_button(panel,tr_text("ask_time"),Vector2(242,55),Vector2(205,48),_ask_about_time)
 _add_button(panel,tr_text("show_evidence"),Vector2(462,55),Vector2(190,48),_show_evidence_to_witness)

func _close_choices() -> void:
 if is_instance_valid(choice_root): choice_root.queue_free()
 choice_root=null

func _ask_about_car() -> void:
 witness_questioned=true
 witness_car_info=true
 dialogue_label.text=tr_text("car_answer")
 _close_choices()
 _save_settings()
 _refresh_objective()

func _ask_about_time() -> void:
 witness_questioned=true
 witness_time_info=true
 dialogue_label.text=tr_text("time_answer")
 _close_choices()
 _save_settings()
 _refresh_objective()

func _show_evidence_to_witness() -> void:
 _close_choices()
 if not evidence_collected:
  dialogue_label.text=tr_text("no_evidence")
 elif witness_car_info or witness_time_info:
  second_clue_found=true
  waypoint=Vector3(-7.5,0,-2.0)
  dialogue_label.text=tr_text("evidence_answer")
  _save_settings()
  _refresh_objective()
 else:
  dialogue_label.text=tr_text("ask_first")


func _objective_text() -> String:
 if chapter_one_complete:
  return tr_text("objective_final")
 if second_clue_found:
  return tr_text("objective_door")
 if evidence_collected:
  return tr_text("objective_witness")
 return tr_text("objective_crate")

func _refresh_objective() -> void:
 if is_instance_valid(objective_label):
  objective_label.text=_objective_text()

func _show_case_file() -> void:
 if not is_instance_valid(dialogue_label):
  return
 if not evidence_collected and not witness_questioned:
  dialogue_label.text=tr_text("empty_case")
  return
 var missing_person: Dictionary = case_database.get("missing_person",{})
 var case_title := str(case_database.get("title","اختفاء ياسين المريني"))
 var case_id := str(case_database.get("case_id","UMX-001"))
 var lines := [case_title+" • "+case_id]
 if not missing_person.is_empty():
  lines.append("المفقود: "+str(missing_person.get("name","ياسين المريني"))+" — "+str(missing_person.get("occupation","رجل أعمال")))
 lines.append(tr_text("case_status_complete") if second_clue_found else tr_text("case_status_progress"))
 if evidence_collected:
  lines.append(tr_text("case_evidence"))
 if witness_questioned:
  lines.append(tr_text("case_statement"))
 if second_clue_found:
  lines.append(tr_text("case_extra"))
 dialogue_label.text="\\n".join(lines)

func _panel(parent: Control,anchor: Vector2,size_factor: Vector2) -> Control:
 var panel := Panel.new()
 panel.anchor_left=anchor.x-size_factor.x/2.0; panel.anchor_right=anchor.x+size_factor.x/2.0
 panel.anchor_top=anchor.y-size_factor.y/2.0; panel.anchor_bottom=anchor.y+size_factor.y/2.0
 panel.offset_left=0; panel.offset_right=0; panel.offset_top=0; panel.offset_bottom=0
 var style := StyleBoxFlat.new()
 style.bg_color=Color(0.035,0.045,0.06,0.84); style.border_color=Color(0.72,0.55,0.28,0.88)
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
 _style_game_button(button,false)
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
 _style_game_button(button,true)
 button.focus_mode = Control.FOCUS_NONE
 button.button_down.connect(_set_touch_action.bind(action,true))
 button.button_up.connect(_set_touch_action.bind(action,false))
 parent.add_child(button)

func _set_touch_action(action: String, pressed: bool) -> void:
 if is_instance_valid(player) and player.has_method("set_touch_action"):
  player.set_touch_action(action,pressed)

func _style_game_button(button: Button, translucent: bool) -> void:
 var normal:=StyleBoxFlat.new()
 normal.bg_color=Color(0.035,0.07,0.10,0.48 if translucent else 0.94)
 normal.border_color=Color(0.78,0.64,0.38,0.85)
 normal.set_border_width_all(2)
 normal.set_corner_radius_all(12)
 var hover:=normal.duplicate() as StyleBoxFlat
 hover.bg_color=Color(0.10,0.17,0.20,0.66 if translucent else 1.0)
 var pressed:=normal.duplicate() as StyleBoxFlat
 pressed.bg_color=Color(0.45,0.32,0.14,0.72 if translucent else 1.0)
 button.add_theme_stylebox_override("normal",normal)
 button.add_theme_stylebox_override("hover",hover)
 button.add_theme_stylebox_override("pressed",pressed)
 button.add_theme_stylebox_override("focus",normal)
 button.add_theme_color_override("font_color",Color(0.98,0.96,0.90))
 button.add_theme_color_override("font_hover_color",Color(1.0,0.86,0.55))
 button.add_theme_color_override("font_pressed_color",Color.WHITE)

func tr_text(key: String) -> String:
 return str(TEXTS.get(current_language,TEXTS["ar"]).get(key,EXTRA_TEXTS.get(current_language,EXTRA_TEXTS["ar"]).get(key,TEXTS["ar"].get(key,key))))
