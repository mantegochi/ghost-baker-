extends Control

const PADEIRO := preload("res://ghost_baker_battle/sprites/padeiro.png")
const SPRITE_PADRAO := "res://ghost_baker_battle/sprites/biscoito.png"
const CREME := Color("f8e8c9")
const MARROM := Color("382b41")
var inimigo: Dictionary = {}
var hp_inimigo := 30
var hp_max_inimigo := 30
var turno_ocupado := false
var finalizada := false
var defesa_ativa := false
var turno_final := 0
var caramelo_usado := false
var texto: Label
var info_inimigo: Label
var info_padeiro: Label
var barra_inimigo: ProgressBar
var barra_padeiro: ProgressBar
var barra_xp: ProgressBar
var botoes: Dictionary = {}
var voltar: Button
var animacoes: Array[AnimatedSprite2D] = []

func _ready() -> void:
	inimigo = DadosJogo.dados_inimigo.duplicate(true)
	if inimigo.is_empty():
		inimigo = {"id":"teste", "nome":"Biscoito Possuído", "hp":30, "dano":4, "tipo":"chefe", "xp":0, "nivel":1}
	hp_max_inimigo = maxi(5, int(inimigo.get("hp", 30)))
	hp_inimigo = hp_max_inimigo
	_montar_interface()
	_atualizar()
	_mensagem("Um %s apareceu!" % str(inimigo.get("nome", "Inimigo")))

# Interface montada em 320x180, resolução lógica original do projeto.
# O Godot amplia automaticamente para a janela 1280x720.
func _painel(cor: Color, dourado: bool = true) -> PanelContainer:
	var p := PanelContainer.new()
	var e := StyleBoxFlat.new()
	e.bg_color = cor
	e.border_color = Color("e6b47d") if dourado else Color("7e597b")
	e.set_border_width_all(2 if dourado else 1)
	e.set_corner_radius_all(5)
	e.content_margin_left = 7
	e.content_margin_right = 7
	e.content_margin_top = 5
	e.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", e)
	return p

func _texto(conteudo: String, tamanho: int = 9) -> Label:
	var l := Label.new()
	l.text = conteudo
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", CREME)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _barra(cor: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size.y = 7
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("251b30")
	bg.set_corner_radius_all(3)
	b.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = cor
	fill.set_corner_radius_all(3)
	b.add_theme_stylebox_override("fill", fill)
	return b

func _sprite(textura: Texture2D, regiao: Rect2) -> TextureRect:
	var atlas := AtlasTexture.new()
	atlas.atlas = textura
	atlas.region = regiao
	var t := TextureRect.new()
	t.texture = atlas
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return t

func _pos(c: Control, x: float, y: float, w: float, h: float) -> void:
	c.set_anchors_preset(Control.PRESET_TOP_LEFT)
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)

func _montar_interface() -> void:
	# Fundo artístico sem textos ou botões funcionais embutidos.
	var fundo := TextureRect.new()
	fundo.texture = preload("res://ghost_baker_battle/arena_magica.png")
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fundo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fundo.stretch_mode = TextureRect.STRETCH_SCALE
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)

	# Sobreposição discreta para destacar os sprites.
	var sombra := ColorRect.new()
	sombra.color = Color(0.11, 0.055, 0.16, 0.12)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sombra)

	# Inimigo: painel no canto superior esquerdo.
	var pi := _painel(Color("35233feF"))
	add_child(pi)
	_pos(pi, 9, 8, 145, 41)
	var vi := VBoxContainer.new()
	vi.add_theme_constant_override("separation", 3)
	pi.add_child(vi)
	info_inimigo = _texto("", 9)
	vi.add_child(info_inimigo)
	barra_inimigo = _barra(Color("69cf70"))
	vi.add_child(barra_inimigo)

	# Sombras e personagens originais, separados dos elementos de interface.
	# AnimatedSprite2D para spritesheet; mantém o personagem animado entre turnos.
	_criar_animacao(PADEIRO, 32, 32, 4, Vector2(77, 93), Vector2(2.4, 2.4), 1)
	var caminho := str(inimigo.get("sprite", SPRITE_PADRAO))
	var textura_inimigo := load(caminho) as Texture2D
	if textura_inimigo == null:
		textura_inimigo = load(SPRITE_PADRAO) as Texture2D
	if textura_inimigo == null:
		push_error("Sprite de batalha ausente: " + caminho)
		return
	var quadros := maxi(1, int(textura_inimigo.get_width() / 32))
	_criar_animacao(textura_inimigo, 32, 32, mini(4, quadros), Vector2(247, 55), Vector2(2.4, 2.4), 0)

	# Painel do Padeiro.
	var pp := _painel(Color("35233fef"))
	add_child(pp)
	_pos(pp, 167, 85, 145, 42)
	var vp := VBoxContainer.new()
	vp.add_theme_constant_override("separation", 2)
	pp.add_child(vp)
	info_padeiro = _texto("", 9)
	vp.add_child(info_padeiro)
	barra_padeiro = _barra(Color("69cf70"))
	vp.add_child(barra_padeiro)
	barra_xp = _barra(Color("dfb46d"))
	barra_xp.custom_minimum_size.y = 4
	vp.add_child(barra_xp)

	# Rodapé dividido entre narrativa e comandos.
	var painel_texto := _painel(Color("35233ff5"))
	add_child(painel_texto)
	_pos(painel_texto, 5, 131, 136, 44)
	texto = _texto("", 10)
	painel_texto.add_child(texto)

	var painel_acoes := _painel(Color("35233ff5"))
	add_child(painel_acoes)
	_pos(painel_acoes, 145, 131, 170, 44)
	var grade := GridContainer.new()
	grade.columns = 2
	grade.add_theme_constant_override("h_separation", 4)
	grade.add_theme_constant_override("v_separation", 3)
	painel_acoes.add_child(grade)
	for nome in ["Colherada", "Purificar", "Caramelo", "Sobrecarga"]:
		var botao := Button.new()
		botao.text = nome
		botao.custom_minimum_size = Vector2(75, 15)
		botao.add_theme_font_size_override("font_size", 8)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color("503653")
		normal.border_color = Color("a87980")
		normal.set_border_width_all(1)
		normal.set_corner_radius_all(3)
		botao.add_theme_stylebox_override("normal", normal)
		var hover := normal.duplicate()
		hover.bg_color = Color("96617b")
		botao.add_theme_stylebox_override("hover", hover)
		var foco := normal.duplicate()
		foco.bg_color = Color("e8b983")
		botao.add_theme_stylebox_override("focus", foco)
		grade.add_child(botao)
		botoes[nome] = botao
	botoes["Colherada"].pressed.connect(func(): _ataque(5, "Colherada"))
	botoes["Purificar"].pressed.connect(_purificar)
	botoes["Caramelo"].pressed.connect(_caramelo)
	botoes["Sobrecarga"].pressed.connect(func(): _ataque(7, "Sobrecarga de Açúcar"))
	voltar = Button.new()
	voltar.text = "VOLTAR AO MAPA"
	voltar.add_theme_font_size_override("font_size", 9)
	voltar.visible = false
	painel_acoes.add_child(voltar)
	voltar.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voltar.pressed.connect(_voltar)


func _criar_animacao(textura: Texture2D, largura: int, altura: int, quantidade: int, centro: Vector2, escala: Vector2, linha: int) -> void:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.set_animation_speed("idle", 5.0)
	var max_linhas := maxi(1, int(textura.get_height() / altura))
	linha = mini(linha, max_linhas - 1)
	for i in range(mini(quantidade, maxi(1, int(textura.get_width() / largura)))):
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(i * largura, linha * altura, largura, altura)
		frames.add_frame("idle", atlas)
	var personagem := AnimatedSprite2D.new()
	personagem.sprite_frames = frames
	personagem.position = centro
	personagem.scale = escala
	personagem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(personagem)
	personagem.play("idle")
	animacoes.append(personagem)

func _mensagem(m: String) -> void:
	texto.text = m

func _atualizar() -> void:
	info_inimigo.text = "%s  NV %d  |  %d/%d HP" % [str(inimigo.get("nome", "Inimigo")), int(inimigo.get("nivel", 1)), hp_inimigo, hp_max_inimigo]
	info_padeiro.text = "PADEIRO  NV %d  |  %d/%d HP%s" % [DadosJogo.nivel, DadosJogo.hp_atual, DadosJogo.hp_maximo, "  DEFESA!" if defesa_ativa else ""]
	barra_inimigo.max_value = hp_max_inimigo
	barra_inimigo.value = hp_inimigo
	barra_padeiro.max_value = DadosJogo.hp_maximo
	barra_padeiro.value = DadosJogo.hp_atual
	barra_xp.max_value = DadosJogo.xp_para_proximo_nivel()
	barra_xp.value = DadosJogo.experiencia
	botoes["Colherada"].disabled = turno_ocupado or finalizada
	botoes["Purificar"].disabled = turno_ocupado or finalizada or hp_inimigo != 5
	botoes["Caramelo"].disabled = turno_ocupado or finalizada or DadosJogo.nivel < 2 or caramelo_usado
	botoes["Sobrecarga"].disabled = turno_ocupado or finalizada or DadosJogo.nivel < 3
	voltar.visible = finalizada
	for nome in botoes:
		botoes[nome].visible = not finalizada

func _ataque(dano: int, nome: String) -> void:
	if turno_ocupado or finalizada:
		return
	turno_ocupado = true
	hp_inimigo = maxi(5, hp_inimigo - dano)
	_mensagem("Padeiro usou %s! %s tem %d HP." % [nome, str(inimigo.get("nome", "Inimigo")), hp_inimigo])
	_atualizar()
	await get_tree().create_timer(0.8).timeout
	await _turno_inimigo()

func _caramelo() -> void:
	if turno_ocupado or finalizada or caramelo_usado or DadosJogo.nivel < 2:
		return
	turno_ocupado = true
	caramelo_usado = true
	defesa_ativa = true
	_mensagem("Padeiro ativou Caramelo Endurecido!")
	_atualizar()
	await get_tree().create_timer(0.8).timeout
	await _turno_inimigo()

func _turno_inimigo() -> void:
	var dano := maxi(0, int(inimigo.get("dano", 4)))
	var ataque_final := ""
	if inimigo.get("id") == "bolo_final":
		turno_final += 1
		ataque_final = "Chuva de cerejas" if turno_final % 2 == 1 else "Chamas fantasmagóricas"
		dano = 5 if turno_final % 2 == 1 else 6
	if defesa_ativa:
		defesa_ativa = false
		_mensagem("O Caramelo Endurecido bloqueou o ataque!")
	else:
		DadosJogo.hp_atual = maxi(0, DadosJogo.hp_atual - dano)
		_mensagem("%s! Padeiro perdeu %d HP." % [ataque_final if ataque_final != "" else str(inimigo.get("nome", "Inimigo")) + " atacou", dano])
	_atualizar()
	await get_tree().create_timer(0.8).timeout
	if DadosJogo.hp_atual <= 0:
		finalizada = true
		_mensagem("O Padeiro foi derrotado. Volte ao mapa para tentar novamente.")
	else:
		_mensagem("Sua vez! Escolha uma habilidade.")
	turno_ocupado = false
	_atualizar()

func _purificar() -> void:
	if turno_ocupado or finalizada or hp_inimigo != 5:
		return
	finalizada = true
	_mensagem("%s foi purificado! Vitória!" % str(inimigo.get("nome", "Inimigo")))
	_atualizar()

func _voltar() -> void:
	if finalizada:
		DadosJogo.encerrar_batalha(DadosJogo.hp_atual > 0)
