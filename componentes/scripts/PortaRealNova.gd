extends Area2D

@export var destino: Vector2 = Vector2(786, 983)
@export var limites_camera: Rect2 = Rect2(624, 611, 320, 397)
var bloqueada := false

func _ready() -> void:
	body_entered.connect(_entrar)

func _entrar(corpo: Node2D) -> void:
	if bloqueada or not corpo is Character:
		return
	if corpo.get_meta("teleportando", false):
		return
	if not DadosJogo.possui("chave_sala_rei"):
		print("Porta real trancada! Fale com a Bibliotecária.")
		AudioJogo.tocar("trancada")
		return
	var transicao = get_tree().current_scene.find_child("Transicao", true, false)
	if transicao == null or transicao.ocupado:
		return
	bloqueada = true
	corpo.set_meta("teleportando", true)
	call_deferred("_teleportar", corpo, transicao)

func _teleportar(corpo: Character, transicao: CanvasLayer) -> void:
	await transicao.trocar_posicao(corpo, destino, limites_camera)
	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(corpo):
		corpo.set_meta("teleportando", false)
	bloqueada = false
