extends Control

@onready var btn_iniciar: Button = $botoes/btnIniciar
@onready var btn_sair: Button = $botoes/btnSair
@onready var fundo_morte: Control = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if(visible):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_btn_iniciar_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	fundo_morte.visible = false
	SceneControler.change_scene("res://Scenes/ilhaPrincipal.tscn", Vector3(-58.0, 51.4, -44.6))


func _on_btn_sair_pressed() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	fundo_morte.visible = false
	SceneControler.change_scene("res://Scenes/mainMenu.tscn", Vector3(0, 0, 0))
