extends Node3D

@onready var anin_day_night: AnimationPlayer = $AninDayNight

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if(anin_day_night):
		anin_day_night.play("dayNightCycle")
	else:
		return

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
