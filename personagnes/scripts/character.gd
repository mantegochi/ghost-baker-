extends CharacterBody2D

class_name Character 

var _state_machine
var _last_direction: Vector2 = Vector2(0, 1)

@export_category("Variable")
@export var _move_speed: float = 200.0
@export var _friction: float = 0.2
@export var _acceleration: float = 0.2

@export_category("Objects")
@export var _animation_tree: AnimationTree = null


func _ready() -> void:
	if _animation_tree == null:
		push_error("AnimationTree nao foi atribuido no Inspector!")
		return

	_animation_tree.active = true
	_state_machine = _animation_tree["parameters/playback"]


func _physics_process(_delta: float) -> void:
	if get_meta("cutscene", false) or get_meta("teleportando", false) or TransicaoBatalha.ocupado:
		velocity = Vector2.ZERO
		return
	if _animation_tree == null:
		return

	_move()
	_animate()
	move_and_slide()


func _move() -> void:
	var _direction := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	).normalized()

	if _direction != Vector2.ZERO:
		_last_direction = _direction

		velocity = velocity.lerp(
			_direction * _move_speed,
			_acceleration
		)
	else:
		velocity = velocity.lerp(
			Vector2.ZERO,
			_friction
		)

	var _animation_direction := Vector2(
		-_last_direction.x,
		_last_direction.y
	)

	_animation_tree.set(
		"parameters/idle/blend_position",
		_animation_direction
	)

	_animation_tree.set(
		"parameters/walk/blend_position",
		_animation_direction
	)


func _animate() -> void:
	if _state_machine == null:
		return

	if velocity.length() > 2.0:
		_state_machine.travel("walk")
	else:
		_state_machine.travel("idle")
