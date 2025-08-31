extends CharacterBody3D

class_name Player

@export_category("Movement")
@export var SPEED: float = 10.0
@export var RUN_SPEED: float = 18.0
@export var MOUSE_SENSITIVITY: float = 0.005
@export var JUMP_VELOCITY = 12.0
var current_speed = SPEED

@export_category("BasicStats")
@export var HEALTH: int = 100
@export var MAX_HEALTH: int = 100
var current_health = HEALTH
@export var KI: int = 100
@export var MAX_KI: int = 100
var current_ki = KI
@export var isAttacking: bool = false
@export var defence: int = 0
@export var peso: int = 0

@export_category("Outros")
@export var dinheiro: int

# Referências para primeira pessoa
@onready var camera: Camera3D = $CameraController/Camera3D
@onready var camera_controller: Node3D = $CameraController
@onready var weapon_holder: Node3D = $CameraController/WeaponHolder
@onready var lampiao: MeshInstance3D = $CameraController/Lampiao

# AnimationTree
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationPlayer/AnimationTree

# Timer de ataque
@onready var attackTimer: Timer = $attackTimer

# UI
@onready var fundo_morte: Control = $playerInterface/fundoMorte
@onready var btn_ultimo_save: Button = $playerInterface/fundoMorte/botoes/btnIniciar
@onready var btn_voltar_menu: Button = $playerInterface/fundoMorte/botoes/btnSair

var wdsa: bool = false
var idle: bool

var currentArmor = null
var currentWeapon = null

# Combos
var combo_count: int = 0
@export var max_sword_combo: int = 3

var interacao_ativa: bool
var first_movement = true

#interface
@onready var interface_inventario: Control = $interfaceInventario
@onready var player_interface: Control = $playerInterface
@onready var moedas_player: Label = $interfaceInventario/HBoxContainer2/moedasPlayer
@onready var texture_moeda: TextureRect = $interfaceInventario/HBoxContainer2/textMoeda

#interação
@onready var interaction_interface: Control = $playerInterface/interactionInterface
@onready var texto_interacao: Label = $playerInterface/interactionInterface/interface/textoInteracao

@export_category("AudioPlayer")
@onready var foot_steps: AudioStreamPlayer3D = $footSteps

@export_category("Sons dos passos")
@export var step_sounds: Dictionary = {
	0: preload("res://Sons/passos/Footsteps_Walk_Grass_Mono_23.wav"),
	1: preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
	2: preload("res://Sons/passos/Footsteps_DirtyGround_Walk_10.wav"),
	3: preload("res://Sons/passos/Footsteps_Sand_Walk_16.wav"),
	4: preload("res://Sons/passos/Footsteps_Tile_Walk_04.wav"),
	5: preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
}

@export var step_sounds_group: Dictionary = {
	"concreto": preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
	"pedra": preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
	"madeira": preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
	"tecido": preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav")
}

@export_category("Camera e outros")
@export var headbob_frequency: float = 2.0
@export var headbob_amplitude: float = 0.05
var headbob_time: float = 0.0
var original_camera_position: Vector3

@export var weapon_sway_amount: float = 0.02
@export var weapon_sway_speed: float = 5.0

signal _update_health_bar(health, max_health)
signal _update_ki_bar(ki, max_ki)

# ==========================================================
# INPUT
# ==========================================================
func _input(event):
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * MOUSE_SENSITIVITY)
		camera_controller.rotate_x(-event.relative.y * MOUSE_SENSITIVITY)
		camera_controller.rotation.x = clamp(camera_controller.rotation.x, -PI/3, PI/3)
				
	elif Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
		
	if Input.is_action_just_pressed("light"):
		lampiao.visible = not lampiao.visible

# ==========================================================
# READY
# ==========================================================
func _ready() -> void:
	if Globais.playerInst != null:
		queue_free()
	else:
		Globais.playerInst = self
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
	if camera:
		original_camera_position = camera.position

# ==========================================================
# PHYSICS
# ==========================================================
func _physics_process(delta: float) -> void:
	# Idle check
	idle = velocity == Vector3.ZERO

	# Atualizar UI
	emit_signal("_update_ki_bar", current_ki, MAX_KI)
	emit_signal("_update_health_bar", current_health, MAX_HEALTH)

	# AnimationTree - movimento
	if animation_tree:
		animation_tree["parameters/BasicMove/conditions/idle"] = idle
		animation_tree["parameters/BasicMove/conditions/walk"] = !idle and not Input.is_action_pressed("run")
		animation_tree["parameters/BasicMove/conditions/run"] = !idle and Input.is_action_pressed("run")
		animation_tree["parameters/conditions/basicMove"] = !isAttacking

	# Input de ataque
	if Input.is_action_just_pressed("basicAttack"):
		handle_attack_input()

	# Gravidade
	if not is_on_floor():
		velocity += (get_gravity() * 2) * delta

	# Pulo
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		
	# Movimento (FPS-style)
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	if direction:
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)

	# Ajuste de velocidade
	current_speed = 2.0 if isAttacking else (RUN_SPEED if Input.is_action_pressed("run") else SPEED)
	
	# Headbob
	apply_headbob(delta)
			
	move_and_slide()

# ==========================================================
# ATAQUE / COMBO
# ==========================================================
func handle_attack_input() -> void:
	if attackTimer.is_stopped():
		start_attack()
	else:
		# Se já está atacando, enfileira próximo combo
		if combo_count < max_sword_combo:
			combo_count += 1

func start_attack() -> void:
	isAttacking = true
	animation_tree["parameters/conditions/isAttack"] = true
	animation_tree["parameters/conditions/basicMove"] = false

	match combo_count:
		0:
			play_timer(0.56)
			animation_tree["parameters/swordCombo/conditions/attack1"] = true
			animation_tree["parameters/swordCombo/conditions/attack2"] = false
			animation_tree["parameters/swordCombo/conditions/attack3"] = false

		1:
			play_timer(0.36)
			animation_tree["parameters/swordCombo/conditions/attack1"] = false
			animation_tree["parameters/swordCombo/conditions/attack2"] = true
			animation_tree["parameters/swordCombo/conditions/attack3"] = false

		2:
			play_timer(0.56)
			animation_tree["parameters/swordCombo/conditions/attack1"] = false
			animation_tree["parameters/swordCombo/conditions/attack2"] = false
			animation_tree["parameters/swordCombo/conditions/attack3"] = true

	# Consome KI
	current_ki = max(0, current_ki - 10)

func _on_attack_timer_timeout() -> void:
	isAttacking = false

	# Continua combo se houver input enfileirado
	if combo_count > 0 and combo_count < max_sword_combo:
		start_attack()
	else:
		combo_count = 0
		animation_tree["parameters/conditions/isAttack"] = false
		animation_tree["parameters/conditions/basicMove"] = true

func play_timer(time: float):
	attackTimer.wait_time = time
	attackTimer.one_shot = true
	attackTimer.start()

# ==========================================================
# OUTROS (UI / Sons / Headbob etc.)
# ==========================================================
func update_health(health: int, max_health: int):
	if current_health <= 0:
		die_player()
	_update_health_bar.emit(health, max_health)
	
func die_player():
	fundo_morte.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	
func interaction(acao: String, interface_path: String = "", interface_node: Control = null):
	var interface_inst
	if(interface_path == ""):
		pass
	else:
		interface_inst = load(interface_path).instantiate()
		Globais.playerInst.player_interface.add_child(interface_inst)
	
	match acao:
		"mostra_interface":
			if interface_path != "": interface_inst.visible = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func update_money(coletado: int):
	dinheiro += coletado
	
func _on_btn_voltar_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/mainMenu.tscn")
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func update_ki(ki: int, max_ki: int):
	_update_ki_bar.emit(current_ki, max_ki)
	
func show_interact(texto: String, visibilidade: bool):
	var interface_interacao: TextureRect = $PlayerInfo/InterfaceInteracao
	var texto_interacao: Label = $PlayerInfo/InterfaceInteracao/TextoInteracao
	var btn_interacao: Label = $PlayerInfo/InterfaceInteracao/BtnInteracao

	interface_interacao.visible = visibilidade
	interacao_ativa = visibilidade
	
	texto_interacao.text = texto if visibilidade else ""
	
	if btn_interacao.text == "E":
		print("teclado")
	else:
		print("controle")

func get_current_texture():
	var ray_cast_3d = $RayCast3D
	ray_cast_3d.force_raycast_update()
	if ray_cast_3d.is_colliding():
		var terrain = ray_cast_3d.get_collider()
		if terrain is Terrain3D:
			var pos = terrain.to_global(ray_cast_3d.get_collision_point())
			var texture_index = terrain.data.get_texture_id(pos)
			return texture_index.y
	return -1
		
func get_current_surface_group():
	var ray_cast_3d = $RayCast3D
	ray_cast_3d.force_raycast_update()
	if ray_cast_3d.is_colliding():
		var collider = ray_cast_3d.get_collider()
		if collider.is_in_group("madeira"): return "madeira"
		elif collider.is_in_group("concreto"): return "concreto"
		elif collider.is_in_group("pedra"): return "pedra"
		elif collider.is_in_group("tecido"): return "tecido"
	return ""

func play_step_sound():
	var texture_index = get_current_texture()
	var surface_group = get_current_surface_group()
	
	if surface_group != "" and step_sounds_group.has(surface_group):
		foot_steps.stream = step_sounds_group[surface_group]
		foot_steps.play()
		texture_index = null
	
	if texture_index == null or texture_index == -1:
		return
		
	texture_index = int(texture_index)
	if step_sounds.has(texture_index):
		foot_steps.stream = step_sounds[texture_index]
		foot_steps.play()

func apply_headbob(delta: float):
	if not camera or idle:
		return
	headbob_time += delta * velocity.length() * headbob_frequency
	var headbob_offset = Vector3(
		cos(headbob_time) * headbob_amplitude * 0.5,
		sin(headbob_time) * headbob_amplitude,
		0
	)
	camera.position = original_camera_position + headbob_offset
