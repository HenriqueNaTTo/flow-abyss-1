extends TextureRect

@onready var item_espada: TextureRect = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _on_mouse_entered() -> void:
	item_espada.scale = Vector2(1.2, 1.2)

func _on_mouse_exited() -> void:
	item_espada.scale = Vector2(1.0, 1.0)
