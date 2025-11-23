extends Node3D

@onready var animation_player: AnimationPlayer = $ferreiroV2/AnimationPlayer
@onready var interface_ferreiro: Control = $interfaceAlquimista
@onready var audio_stream_player_3d: AudioStreamPlayer3D = $ferreiroV2/AudioStreamPlayer3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	animation_player.play("forjando")
	interface_ferreiro.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func play_hit():
	audio_stream_player_3d.play()
