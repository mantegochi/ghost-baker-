extends Control
var etapa := 0
var imagem: TextureRect
var legenda: Label
func _ready() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color("21142f")
	add_child(fundo)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	imagem = TextureRect.new()
	add_child(imagem)
	imagem.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	imagem.texture = preload("res://final/aniversario.png")
	imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	legenda = Label.new()
	add_child(legenda)
	legenda.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	legenda.offset_top = -35
	legenda.add_theme_font_size_override("font_size", 9)
	legenda.add_theme_color_override("font_shadow_color", Color.BLACK)
	legenda.add_theme_constant_override("shadow_offset_x", 1)
	legenda.add_theme_constant_override("shadow_offset_y", 1)
	legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legenda.text = "O aniversário do Rei foi salvo! Até uma colher de madeira pode mudar o destino de um castelo. [E]"
	await get_tree().create_timer(8.0).timeout
	if etapa == 0:
		etapa = 1
		creditos()
func _unhandled_input(event: InputEvent) -> void:
	if etapa == 0 and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")) and not event.is_echo():
		etapa = 1
		get_viewport().set_input_as_handled()
		creditos()
func creditos() -> void:
	var fade := create_tween()
	fade.tween_property(imagem, "modulate:a", 0.0, 0.8)
	legenda.hide()
	await fade.finished
	var nomes := Label.new()
	add_child(nomes)
	nomes.size = Vector2(size.x, 180)
	nomes.position.y = size.y
	nomes.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nomes.add_theme_font_size_override("font_size", 12)
	nomes.text = "GHOST BAKER\n\nDireção e programação principal\nJoão Pedro Silva da Cruz\n\nArte e design de personagens\nRebeca Meireles Barreto\n\nHistória e roteiro\nDaniele Barbosa Muniz\n\nMapas e cenários\nPedro Henrique dos Santos Silva\n\nInterface e testes\nMaria Luizza Nunes de Oliveira\n\nCiência da Computação — UNIESP\nGodot Engine 4 e Aseprite | 2026\n\nObrigado por jogar!"
	nomes.size.y = nomes.get_minimum_size().y
	var subir := create_tween()
	subir.tween_property(nomes, "position:y", -nomes.size.y, 24.0)
	await subir.finished
	DadosJogo.reiniciar()
	TransicaoBatalha.trocar_cena("res://abertura/Abertura.tscn")
