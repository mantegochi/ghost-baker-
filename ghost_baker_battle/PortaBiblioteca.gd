extends Area2D

@export var destino: Vector2 = Vector2(1013, 464)
@export var limites_camera: Rect2 = Rect2(512, 0, 992, 560)

var bloqueada := false

func _ready() -> void:
	if not body_entered.is_connected(_entrar):
		body_entered.connect(_entrar)

func _entrar(corpo: Node2D) -> void:
	if bloqueada or not corpo is Character:
		return

	if not DadosJogo.possui("chave_biblioteca"):
		print("Porta trancada! Fale com o Jardineiro.")
		return

	bloqueada = true

	AudioJogo.tocar("passagem")

	corpo.global_position = destino

	var camera = corpo.get_node_or_null("Camera2D")

	if camera:
		camera.limit_left = int(limites_camera.position.x)
		camera.limit_top = int(limites_camera.position.y)
		camera.limit_right = int(limites_camera.end.x)
		camera.limit_bottom = int(limites_camera.end.y)
		camera.reset_smoothing()

	await get_tree().create_timer(1.0).timeout
	bloqueada = false
