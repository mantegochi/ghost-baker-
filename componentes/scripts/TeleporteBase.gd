extends Area2D
# Controle compartilhado para portas e escadas; evita conflitos de sinais.
@export var _teleport_position: Vector2 = Vector2.ZERO
@export var limites_camera: Rect2 = Rect2()
@export var _animation: AnimationPlayer
@export var requer_chave_jardim := false
@export var requer_chave_biblioteca := false
@export var requer_chave_rei := false
var _transicao: CanvasLayer

func _ready() -> void:
	_transicao = get_tree().root.find_child("Transicao", true, false) as CanvasLayer
	if _transicao == null:
		push_error("Teleporte %s: nó Transicao ausente." % name)

func _on_body_entered(body: Node2D) -> void:
	if not body is Character:
		return
	if body.get_meta("teleportando", false) or _transicao == null or _transicao.ocupado:
		return
	if requer_chave_jardim and not inventario.tem_chave_jardim:
		print("Precisa da chave do jardim.")
		return
	if requer_chave_biblioteca and not DadosJogo.possui("chave_biblioteca"):
		print("Precisa da chave da biblioteca.")
		return
	if requer_chave_rei and not DadosJogo.possui("chave_sala_rei"):
		print("Precisa da chave da sala do rei.")
		AudioJogo.tocar("trancada")
		return
	if _teleport_position == Vector2.ZERO:
		push_warning("Teleporte %s sem destino configurado; verifique o Inspector." % get_path())
		return
	body.set_meta("teleportando", true)
	if _animation != null and _animation.has_animation("open"):
		_animation.play("open")
	await _transicao.trocar_posicao(body as Character, _teleport_position, limites_camera)
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.35).timeout
	if is_instance_valid(body):
		body.set_meta("teleportando", false)
