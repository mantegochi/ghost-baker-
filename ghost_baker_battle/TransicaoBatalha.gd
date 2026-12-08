extends CanvasLayer
# Transição global: permanece ativa quando a cena muda.
# Não interfere na transição existente das portas.

var ocupado: bool = false
var cortina_superior: ColorRect
var cortina_inferior: ColorRect
var flash: ColorRect

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	cortina_superior = _criar_retangulo(Color.BLACK)
	cortina_inferior = _criar_retangulo(Color.BLACK)
	flash = _criar_retangulo(Color.WHITE)
	flash.modulate.a = 0.0
	_posicionar_abertas()
	get_viewport().size_changed.connect(_ao_redimensionar)

func _criar_retangulo(cor: Color) -> ColorRect:
	var ret := ColorRect.new()
	ret.color = cor
	ret.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ret)
	return ret

func _tamanho() -> Vector2:
	return get_viewport().get_visible_rect().size

func _posicionar_abertas() -> void:
	var s := _tamanho()
	cortina_superior.position = Vector2(0, -s.y * 0.5)
	cortina_superior.size = Vector2(s.x, s.y * 0.5 + 1)
	cortina_inferior.position = Vector2(0, s.y)
	cortina_inferior.size = Vector2(s.x, s.y * 0.5 + 1)
	flash.position = Vector2.ZERO
	flash.size = s

func _ao_redimensionar() -> void:
	if not ocupado:
		_posicionar_abertas()

func trocar_cena(caminho: String) -> void:
	if ocupado:
		return
	ocupado = true
	var s := _tamanho()
	_posicionar_abertas()

	# Flash rápido no momento do encontro.
	flash.modulate.a = 0.75
	var brilho := create_tween()
	brilho.tween_property(flash, "modulate:a", 0.0, 0.15)
	await brilho.finished

	# Cortinas fecham de cima e de baixo ao mesmo tempo.
	var fechar := create_tween().set_parallel(true)
	fechar.tween_property(cortina_superior, "position:y", 0.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	fechar.tween_property(cortina_inferior, "position:y", s.y * 0.5, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await fechar.finished

	var erro := get_tree().change_scene_to_file(caminho)
	if erro != OK:
		push_error("Não foi possível abrir a cena: " + caminho)
		_posicionar_abertas()
		ocupado = false
		return

	# A nova cena precisa de um frame para entrar na árvore.
	await get_tree().process_frame
	s = _tamanho()
	cortina_superior.size = Vector2(s.x, s.y * 0.5 + 1)
	cortina_inferior.size = Vector2(s.x, s.y * 0.5 + 1)
	cortina_superior.position = Vector2.ZERO
	cortina_inferior.position = Vector2(0, s.y * 0.5)
	flash.size = s

	# Abre revelando a cena nova.
	var abrir := create_tween().set_parallel(true)
	abrir.tween_property(cortina_superior, "position:y", -s.y * 0.5, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	abrir.tween_property(cortina_inferior, "position:y", s.y, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await abrir.finished
	_posicionar_abertas()
	ocupado = false
