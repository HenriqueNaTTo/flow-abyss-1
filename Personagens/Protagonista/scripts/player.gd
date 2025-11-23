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
@export var dinheiro: int = 1600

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

# Coleta e itens
@onready var area_de_coleta: Area3D = $area_coleta
@onready var espadas: VBoxContainer = $playerInterface/interfaceInventario/HBoxContainer/VBoxContainer/ScrollContainer/espadas
@onready var armaduras: VBoxContainer = $playerInterface/interfaceInventario/HBoxContainer/VBoxContainer2/ScrollContainer/armaduras
@onready var consumiveis: VBoxContainer = $playerInterface/interfaceInventario/HBoxContainer/VBoxContainer3/ScrollContainer/consumiveis

@onready var weapon: Node3D = $mesh/protagonistaMesh/root/Skeleton3D/rightHandBone/weapon
@onready var area_attack: Area3D = $mesh/protagonistaMesh/root/Skeleton3D/rightHandBone/weapon/AreaCollision
var current_weapon_data: ItemData

@export var knockback_force: float = 8.0 # Força do empurrão
@export var knockback_lift: float = 2.0 # Um leve empurrão para cima ajuda a descolar do chão

@onready var armor: Node3D = $mesh/protagonistaMesh/root/Skeleton3D/armor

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
@onready var proximo_nivel: Control = $playerInterface/proximoNivel
var proximoNivelPath: String

@onready var moedas_player: Label = $playerInterface/interfaceInventario/HBoxContainer2/moedasPlayer
@onready var texture_moeda: TextureRect = $playerInterface/interfaceInventario/HBoxContainer2/textureMoeda
@onready var selecionar_level: Control = $playerInterface/selecionarLevel

#interação
@onready var interaction_interface: Control = $playerInterface/interactionInterface
@onready var texto_interacao: Label = $playerInterface/interactionInterface/interface/textoInteracao

@export_category("AudioPlayer")
@onready var foot_steps: AudioStreamPlayer3D = $footSteps

@export_category("Sons dos passos")
@export var step_sounds: Dictionary = {
	0: preload("res://Sons/passos/Footsteps_Rock_Walk_05.wav"),
	1: preload("res://Sons/passos/Footsteps_Walk_Grass_Mono_23.wav"),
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

@export_category("Sons de Combate")
# Mapeia: Index do Combo -> Som
@export var attack_sounds: Dictionary = {
	0: preload("res://Sons/musicas/sword-slice-393847.mp3"), # Primeiro golpe (mais rápido)
	1: preload("res://Sons/musicas/sword-unsheathing-393851.mp3"), # Segundo golpe
	2: preload("res://Sons/musicas/sword-slice-2-393845.mp3")  # Golpe final (mais pesado)
}

@onready var combat_sfx: AudioStreamPlayer3D = $CombatVFX

@export_category("Camera e outros")
@export var headbob_frequency: float = 2.0
@export var headbob_amplitude: float = 0.05
var headbob_time: float = 0.0
var original_camera_position: Vector3

@export var weapon_sway_amount: float = 0.02
@export var weapon_sway_speed: float = 5.0

signal _update_health_bar(health, max_health)
signal _update_ki_bar(ki, max_ki)

@onready var particulas: Node3D = $Particulas
@onready var cura: GPUParticles3D = $Particulas/cura
var quantCura: int = 30

@export var frascos_vida: int = 5
@export var frascos_fogo: int = 5

@onready var frascos_vida_text: Label = $playerInterface/itemIconQ/quantHabilidade
@onready var frascos_fogo_text: Label = $playerInterface/itemIconE/quantHabilidade

var particula_sangue = preload("res://Scenes/vfx/particula_sangue.tscn")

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
		
	if Input.is_action_just_pressed("cura"):
		curaVida(quantCura)

# ==========================================================
# READY
# ==========================================================
func _ready() -> void:
	if Globais.playerInst != null:
		queue_free()
	else:
		Globais.playerInst = self
	
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	area_attack.monitoring = true
	
	if camera:
		original_camera_position = camera.position
		
	frascos_vida_text.text = str(frascos_vida)
	frascos_fogo_text.text = str(frascos_fogo)
	
	moedas_player.text = str(dinheiro)
	
	selecionar_level.visible = false

# ==========================================================
# PHYSICS
# ==========================================================
func _physics_process(delta: float) -> void:
	#if Globais.armaAtual != null:
		#print(Globais.armaAtual)
		#print(Globais.armaAtual.dano)
		#pass
	#else:
		#print("Nenhuma arma equipada no momento.")
	
	# Idle check
	idle = velocity == Vector3.ZERO

	# AnimationTree - movimento
	if animation_tree:
		animation_tree["parameters/BasicMove/conditions/idle"] = idle
		animation_tree["parameters/BasicMove/conditions/walk"] = !idle and not Input.is_action_pressed("run")
		animation_tree["parameters/BasicMove/conditions/run"] = !idle and Input.is_action_pressed("run")
		animation_tree["parameters/conditions/basicMove"] = !isAttacking

	# A condição agora permite um novo clique se o combo já estiver em andamento.
	if Input.is_action_just_pressed("basicAttack"):
		# A trava de "isAttacking" foi movida para dentro da função de ataque
		# para permitir a continuação do combo.
		handle_attack()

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

	# Ajuste de velocidade (anda mais devagar ao atacar)
	current_speed = 4.0 if isAttacking else (RUN_SPEED if Input.is_action_pressed("run") else SPEED)
	
	# Headbob
	apply_headbob(delta)
			
	move_and_slide()

func _enter_tree():
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	equipItem(Globais.armaAtual)
# ==========================================================
# ITENS / OUTROS
# ==========================================================

func curaVida(quant: int):
	if(frascos_vida > 0):
		if(current_health < MAX_HEALTH):
			cura.emitting = true
			current_health += quant
			current_health = min(current_health, MAX_HEALTH)
			update_health(current_health, MAX_HEALTH)

			frascos_vida = frascos_vida - 1
			frascos_vida_text.text = str(frascos_vida)
	else:
		print("não tem frascos ou deu errado")

func equipItem(item_data: ItemData):
	if not is_instance_valid(item_data):
		print("item nulo.")
		return

	# Usa o enum para decidir o que fazer
	match item_data.tipo_item:
		ItemData.ItemType.arma:
			# Remove a arma antiga
			if is_instance_valid(currentWeapon):
				currentWeapon.queue_free()
				currentWeapon = null

			# equipa a nova arma
			if item_data.cena_3d:
				var nova_arma = item_data.cena_3d.instantiate()
				currentWeapon = nova_arma
				current_weapon_data = item_data
				Globais.armaAtual = current_weapon_data
				weapon.add_child(nova_arma)
				print("Equipou a arma: " + item_data.nome)
		
		ItemData.ItemType.armadura:
			if is_instance_valid(currentArmor):
				pass # Lógica para desequipar
			currentArmor = item_data
			defence += item_data.defesa
			print("Equipou a armadura: " + item_data.nome)
			
			if item_data.cena_3d:
				var nova_armadura = item_data.cena_3d.instantiate()
				currentArmor = nova_armadura
				current_weapon_data = item_data
				armor.add_child(nova_armadura)
				print("Equipou a armadura: " + item_data.nome)

		ItemData.ItemType.consumivel:
			print("Usou o item: " + item_data.nome)
			current_health = min(MAX_HEALTH, current_health + 25)

func interaction(acao: String, interface_path: String = "", interface_node: Control = null, scene_path: String = "", spawn_point: Vector3 = Vector3(0, 0, 0)):
	var interface_inst
	if(interface_path == ""):
		pass
	else:
		pass
		#interface_inst = load("res://Scenes/interface/selecionar_level.tscn").instantiate()
		#Globais.playerInst.player_interface.add_child(interface_inst)
		#fundo_morte.visible = false
	
	match acao:
		#"mostra_interface_niveis":
			#interface_inst = load("res://Scenes/interface/selecionar_level.tscn").instantiate()
			#Globais.playerInst.player_interface.add_child(interface_inst)
			#interface_inst.visible = true
			#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		#"mostra_interface":
			#interface_inst = load(interface_path).instantiate()
			#Globais.playerInst.player_interface.add_child(interface_inst)
			#interface_inst.visible = true
			#Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		"dropa_item":
			update_money(200)
		"pega_item":
			coletar_item_proximo()
		"troca_scene":
			SceneControler.change_scene(scene_path, spawn_point)
			
func update_money(coletado: int) -> String:
	dinheiro += coletado
	moedas_player.text = str(dinheiro)
	return str(dinheiro)
	
func update_health(health: int, max_health: int):
	if current_health <= 0:
		die_player()
	_update_health_bar.emit(health, max_health)
	
func die_player():
	var fundo_morte = load("res://Scenes/interface/fundo_morte.tscn").instantiate()
	Globais.playerInst.player_interface.add_child(fundo_morte)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	
func _on_btn_voltar_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/mainMenu.tscn")
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

func update_ki(ki: int, max_ki: int):
	_update_ki_bar.emit(current_ki, max_ki)

func coletar_item_proximo():
	var areas = area_de_coleta.get_overlapping_areas()
	if not areas.is_empty():
		for area in areas:
			if area is WorldItem:
				area.coletar()
				break

# ==========================================================
# ATAQUE / COMBO
# ==========================================================

func ativar_hitbox():
	area_attack.monitoring = true

func desativar_hitbox():
	area_attack.monitoring = false
	
func _on_area_collision_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		if current_weapon_data == null:
			return
		if body.has_method("in_self_damage"):
			body.in_self_damage(current_weapon_data.dano)
			Globais.armaAtual = current_weapon_data
			var particle_instance = particula_sangue.instantiate()
			body.get_parent().add_child(particle_instance)
			particle_instance.global_position = body.global_position
			print("Acertei o inimigo %s com %d de dano!" % [body.name, current_weapon_data.dano])
			
		if body.has_method("apply_knockback"):
			var direction = (body.global_position - global_position).normalized()
			direction.y = 0.0
			
			body.apply_knockback(direction, knockback_force)

# Função centralizada que gerencia a lógica do combo.
func handle_attack():
	if isAttacking and attackTimer.is_stopped():
		return

	# Se a janela de combo anterior expirou (timer parado), reinicia a contagem.
	if attackTimer.is_stopped():
		combo_count = 0
	else:
		# Se o timer está rodando, estamos na janela para continuar o combo.
		combo_count += 1
	
	if combo_count >= max_sword_combo:
		return
	# ===================================================

	# Trava o estado de ataque.
	isAttacking = true
	
	play_attack_sound(combo_count)
	
	# Para o timer anterior para que ele não resete o combo no meio do próximo golpe.
	attackTimer.stop()
	
	# Ativa o estado de ataque na AnimationTree.
	animation_tree["parameters/conditions/isAttack"] = true
	animation_tree["parameters/conditions/basicMove"] = false
	
	# Executa a animação correspondente ao passo atual do combo.
	match combo_count:
		0:
			animation_tree["parameters/swordCombo/conditions/attack1"] = true
			animation_tree["parameters/swordCombo/conditions/attack2"] = false
			animation_tree["parameters/swordCombo/conditions/attack3"] = false
			play_timer(1.0) # Define a janela de tempo para o 2º golpe.
		1:
			animation_tree["parameters/swordCombo/conditions/attack1"] = false
			animation_tree["parameters/swordCombo/conditions/attack2"] = true
			animation_tree["parameters/swordCombo/conditions/attack3"] = false
			play_timer(1.0) # Define a janela de tempo para o 3º golpe.
		2:
			animation_tree["parameters/swordCombo/conditions/attack1"] = false
			animation_tree["parameters/swordCombo/conditions/attack2"] = false
			animation_tree["parameters/swordCombo/conditions/attack3"] = true
			play_timer(1.0) # Define o tempo para resetar após o último golpe.

# Ela reseta o estado do personagem para o normal.
func _on_attack_timer_timeout() -> void:
	isAttacking = false
	combo_count = 0
	
	# Reseta os parâmetros da AnimationTree para voltar ao estado de movimento.
	animation_tree["parameters/conditions/isAttack"] = false
	animation_tree["parameters/conditions/basicMove"] = true
	
	animation_tree["parameters/swordCombo/conditions/attack1"] = false
	animation_tree["parameters/swordCombo/conditions/attack2"] = false
	animation_tree["parameters/swordCombo/conditions/attack3"] = false

# Função auxiliar para iniciar o timer do combo.
func play_timer(time: float):
	attackTimer.wait_time = time
	attackTimer.one_shot = true
	attackTimer.start()

# ==========================================================
# FUNÇÕES RESTANTES
# ==========================================================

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

func play_attack_sound(combo_index: int):
	if attack_sounds.has(combo_index):
		combat_sfx.stream = attack_sounds[combo_index]
		combat_sfx.pitch_scale = randf_range(0.95, 1.05) 
		combat_sfx.play()
	else:
		if attack_sounds.has(0):
			combat_sfx.stream = attack_sounds[0]
			combat_sfx.play()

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
		sin(headbob_time) * headbob_amplitude, 0
	)
	camera.position = original_camera_position + headbob_offset
