extends Node3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_btn_iniciar_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/ilhaPrincipal.tscn")

func _on_btn_config_pressed() -> void:
	pass # Replace with function body.


func _on_btn_sair_pressed() -> void:
	pass # Replace with function body.
