extends Control

const MAPA = "res://terreno/cenas/cozinha01.tscn"
var etapa: int = -1
var tela_creditos: ColorRect
var escrita: Tween
var fundo: TextureRect
var texto: Label
var painel: Panel
var avancar: Button
var creditos: Button
var iniciar: Button
var voltar: Button
var falas: Array[String] = [
	"O bolo de aniversário do Rei estava pronto. Enquanto o Padeiro estava longe, um fantasma apareceu na cozinha...",
	"O fantasma lançou uma estranha magia sobre o bolo de aniversário.",
	"A magia tomou conta do doce, que começou a ganhar vida.",
	"O bolo estava completamente possuído!",
	"Ao voltar, o Padeiro viu sua criação fugir. Precisava recuperá-la antes da festa!"
]

func _ready() -> void:
	var base := ColorRect.new()
	base.color = Color("21142f")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	fundo = TextureRect.new()
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fundo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(fundo)
	painel = Panel.new()
	painel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	painel.offset_top = -53
	painel.offset_left = 8
	painel.offset_right = -8
	painel.offset_bottom = -5
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("251733")
	estilo.border_color = Color("e8bc75")
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(4)
	painel.add_theme_stylebox_override("panel", estilo)
	add_child(painel)
	texto = Label.new()
	texto.position = Vector2(6, 4)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto.offset_left = 6
	texto.offset_right = -6
	texto.offset_top = 4
	texto.offset_bottom = -15
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_size_override("font_size", 8)
	painel.add_child(texto)
	avancar = Button.new()
	avancar.text = "Continuar >"
	avancar.add_theme_font_size_override("font_size", 8)
	avancar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	avancar.offset_left = -65
	avancar.offset_top = -15
	avancar.offset_right = -4
	avancar.offset_bottom = -2
	painel.add_child(avancar)
	avancar.pressed.connect(proxima)
	iniciar = botao("Iniciar", 0.60, 0.72)
	creditos = botao("Desenvolvedores", 0.75, 0.87)
	iniciar.pressed.connect(proxima)
	creditos.pressed.connect(mostrar_creditos)
	voltar = Button.new()
	voltar.text = "Voltar"
	voltar.add_theme_font_size_override("font_size", 10)
	voltar.position = Vector2(10, 10)
	add_child(voltar)
	voltar.pressed.connect(menu)
	menu()

func botao(nome: String, topo: float, baixo: float) -> Button:
	var b := Button.new()
	b.text = nome
	b.flat = true
	b.modulate.a = 0.0
	b.focus_mode = Control.FOCUS_NONE
	b.anchor_left = 0.345
	b.anchor_right = 0.655
	b.anchor_top = topo
	b.anchor_bottom = baixo
	add_child(b)
	return b

func menu() -> void:
	etapa = -1
	if is_instance_valid(tela_creditos):
		tela_creditos.queue_free()
	fundo.stretch_mode = TextureRect.STRETCH_SCALE
	fundo.texture = load("res://abertura/menu.png")
	painel.hide()
	voltar.hide()
	iniciar.show()
	creditos.show()

func mostrar_creditos() -> void:
	etapa = -2
	iniciar.hide()
	creditos.hide()
	painel.hide()
	tela_creditos = ColorRect.new()
	tela_creditos.color = Color("21142f")
	add_child(tela_creditos)
	tela_creditos.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var lista := Label.new()
	tela_creditos.add_child(lista)
	lista.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lista.offset_top = 4
	lista.offset_bottom = -4
	lista.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lista.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lista.add_theme_font_size_override("font_size", 7)
	lista.add_theme_constant_override("line_spacing", 0)
	lista.text = "GHOST BAKER\nDireção e programação principal\nJoão Pedro Silva da Cruz\nArte e design de personagens\nRebeca Meireles Barreto\nHistória e roteiro\nDaniele Barbosa Muniz\nMapas e cenários\nPedro Henrique dos Santos Silva\nInterface e testes\nMaria Luizza Nunes de Oliveira\nCiência da Computação — UNIESP\nGodot Engine 4 e Aseprite | 2026"
	move_child(voltar, get_child_count() - 1)
	voltar.show()

func proxima() -> void:
	if etapa >= 0 and texto.visible_ratio < 1.0:
		if escrita and escrita.is_valid():
			escrita.kill()
		texto.visible_ratio = 1.0
		return
	if etapa == -1:
		DadosJogo.reiniciar()
	if etapa == -2:
		return
	AudioJogo.tocar("fala")
	etapa += 1
	if etapa >= falas.size():
		get_tree().change_scene_to_file(MAPA)
		return
	iniciar.hide()
	creditos.hide()
	voltar.hide()
	painel.show()
	avancar.show()
	fundo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fundo.texture = load("res://abertura/cena%d.jpg" % etapa)
	texto.text = falas[etapa]
	texto.visible_characters = 0
	escrita = create_tween()
	escrita.tween_property(texto, "visible_characters", texto.text.length(), texto.text.length() * 0.04)

func _unhandled_input(event: InputEvent) -> void:
	if etapa >= 0 and not event.is_echo() and (event.is_action_pressed("ui_accept") or event.is_action_pressed("interagir")):
		get_viewport().set_input_as_handled()
		proxima()
