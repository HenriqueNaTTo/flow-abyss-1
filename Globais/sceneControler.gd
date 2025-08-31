extends Node

var player = null
var current_scene = null

func _ready() -> void:
	var root = get_tree().root
	current_scene = root.get_child(root.get_child_count() - 1)
	
	# Carrega a interface de loading



func change_scene(new_scene_path: String, player_spawn_point: Vector3 = Vector3.ZERO):
	# Mostra a interface de loading
	
	# Aguarda um frame para garantir que a interface seja exibida
	await get_tree().process_frame
	
	# Guarda a referência ao player apenas se ainda não tiver
	if player == null:
		player = Globais.playerSelf
		
		# Só remove o player do parent se ele tiver um parent
		if player.get_parent():
			player.get_parent().remove_child(player)
	else:
		# Se já temos uma referência ao player, apenas remove ele da cena atual
		if player.get_parent():
			player.get_parent().remove_child(player)
	
	# Inicia o carregamento da nova cena usando ResourceLoader
	ResourceLoader.load_threaded_request(new_scene_path)
	
	# Aguarda o carregamento completo
	var next_scene_resource = await _wait_for_scene_load(new_scene_path)
	
	# Instancia a nova cena
	var next_scene = next_scene_resource.instantiate()
	
	# Remove a cena atual
	current_scene.queue_free()
	
	# Adiciona a nova cena
	get_tree().root.add_child(next_scene)
	current_scene = next_scene
	
	# Encontra o ponto de spawn
	var spawn_point = current_scene.get_node_or_null("PlayerSpawnPoint")
	if spawn_point:
		player_spawn_point = spawn_point.global_transform.origin
	
	# Adiciona o player à nova cena
	current_scene.add_child(player)
	player.global_transform.origin = player_spawn_point
	
	# Aguarda um frame para garantir que tudo esteja carregado
	await get_tree().process_frame
	
	# Esconde a interface de loading
