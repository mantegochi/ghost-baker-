extends Parallax2D

@export var velocidade: float = 9.0

func _process(delta: float) -> void:
	scroll_offset.x -= velocidade * delta
