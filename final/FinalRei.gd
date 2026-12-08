extends Node2D

const CHEFE = Vector2(784, 708)
const SALA = Rect2(624, 611, 320, 397)
var jogador: Character
var bolo: AnimatedSprite2D
var fantasma: AnimatedSprite2D
var rei: AnimatedSprite2D
var painel: Panel
var texto: Label
var falas: Array[String] = []
var indice := 0
var escrita: Tween
var fase := 0
var ativo := false

func _ready() -> void:
	jogador = get_parent().get_node("character") as Character
	bolo = sprite("res://final/bolo_possuido.png", CHEFE, 4)
	var camada := CanvasLayer.new()
	camada.layer = 20
	add_child(camada)
	painel = Panel.new()
	camada.add_child(painel)
	painel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	painel.offset_top = -48
	painel.offset_bottom = -3
	painel.offset_left = 5
	painel.offset_right = -5
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color("251733")
	estilo.border_color = Color("e8bc75")
	estilo.set_border_width_all(1)
	painel.add_theme_stylebox_override("panel", estilo)
	texto = Label.new()
	painel.add_child(texto)
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto.offset_left = 6
	texto.offset_right = -6
	texto.offset_top = 4
	texto.add_theme_font_size_override("font_size", 9)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	painel.hide()

func sprite(caminho: String, pos: Vector2, quantidade: int) -> AnimatedSprite2D:
	var anim := AnimatedSprite2D.new()
	var frames := SpriteFrames.new()
	var tex := load(caminho) as Texture2D
	frames.set_animation_speed("default", 5)
	for i in range(quantidade):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * 32, 0, 32, 32)
		frames.add_frame("default", atlas)
	anim.sprite_frames = frames
	anim.position = pos
	anim.z_index = 5
	add_child(anim)
	anim.play("default")
	return anim

func _process(_delta: float) -> void:
	if not is_instance_valid(jogador) or ativo or TransicaoBatalha.ocupado:
		return
	if not SALA.has_point(jogador.global_position) or jogador.get_meta("teleportando", false) or not DadosJogo.possui("chave_sala_rei"):
		return
	ativo = true
	if DadosJogo.inimigos_derrotados.has("bolo_final"):
		pos_batalha()
	else:
		antes_batalha()

func antes_batalha() -> void:
	jogador.set_meta("cutscene", true)
	jogador.velocity = Vector2.ZERO
	var andar := create_tween()
	andar.tween_property(jogador, "global_position", Vector2(784, 744), 2.0)
	await andar.finished
	fase = 1
	conversa(["Padeiro: Finalmente encontrei o bolo do Rei!", "Bolo: Demorou, pequeno Padeiro. Eu fui o conselheiro deste reino.", "Bolo: Planejei envenenar o Rei para tomar seu lugar. Meu plano falhou e perdi a vida.", "Bolo: Voltei para me vingar! Este será o último aniversário do Rei!", "Padeiro: Não vou deixar você destruir a festa!", "A colher mágica começa a brilhar... Todas as habilidades foram despertadas!"])

func conversa(linhas: Array[String]) -> void:
	falas = linhas
	indice = 0
	painel.show()
	mostrar()

func mostrar() -> void:
	if escrita and escrita.is_valid():
		escrita.kill()
	texto.text = falas[indice]
	texto.visible_characters = 0
	AudioJogo.tocar("fala")
	escrita = create_tween()
	escrita.tween_property(texto, "visible_characters", texto.text.length(), texto.text.length() * 0.035)

func _unhandled_input(event: InputEvent) -> void:
	if not ativo or not (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")) or event.is_echo():
		return
	if fase == 1 or fase == 2:
		get_viewport().set_input_as_handled()
		if texto.visible_ratio < 1.0:
			escrita.kill()
			texto.visible_ratio = 1.0
			return
		indice += 1
		if fase == 2 and indice == 2:
			rei.show()
		if indice < falas.size():
			mostrar()
		else:
			painel.hide()
			if fase == 1:
				fase = 0
				DadosJogo.despertar_final()
				DadosJogo.iniciar_batalha(jogador.global_position, {"id":"bolo_final", "nome":"Bolo Possuído", "hp":45, "dano":5, "tipo":"final", "xp":0, "nivel":3, "sprite":"res://final/bolo_possuido.png"})
			else:
				fase = 0
				terminar_dialogo()
	elif fase == 3 and jogador.global_position.distance_to(CHEFE) < 36:
		get_viewport().set_input_as_handled()
		DadosJogo.adicionar_item("bolo_do_rei")
		bolo.hide()
		fase = 4
		aviso("Entregue o bolo ao Rei. [E]")
	elif fase == 4 and is_instance_valid(rei) and jogador.global_position.distance_to(rei.global_position) < 40:
		get_viewport().set_input_as_handled()
		DadosJogo.remover_item("bolo_do_rei")
		fase = 0
		jogador.set_meta("cutscene", true)
		AudioJogo.tocar("coleta")
		aviso("Rei: Obrigado, Padeiro! Vamos celebrar!")
		await get_tree().create_timer(1.5).timeout
		TransicaoBatalha.trocar_cena("res://final/Creditos.tscn")

func pos_batalha() -> void:
	jogador.set_meta("cutscene", true)
	bolo.queue_free()
	bolo = sprite("res://final/bolo_normal.png", CHEFE, 1)
	fantasma = sprite("res://novidades/fantasma.png", CHEFE + Vector2(38, 0), 6)
	rei = sprite("res://personagnes/sprites/rei.png", Vector2(754, 704), 6)
	rei.hide()
	fase = 2
	conversa(["Fantasma: Não! Como pude ser derrotado por um simples Padeiro?", "Padeiro: Acabou! Você não vai estragar o aniversário do Rei!", "Rei: Essa voz... Meu antigo conselheiro?", "Fantasma: Então ainda se lembra de mim...", "Rei: Sua ambição causou sua própria ruína. É hora de deixar o passado.", "Fantasma: Isso não termina aqui...", "Rei: Meu caro Padeiro, você salvou muito mais que meu aniversário!", "Padeiro: Ainda temos um bolo para servir!"])

func terminar_dialogo() -> void:
	var sumir := create_tween()
	sumir.tween_property(fantasma, "modulate:a", 0.0, 0.7)
	await sumir.finished
	fantasma.queue_free()
	jogador.set_meta("cutscene", false)
	fase = 3
	aviso("Aproxime-se do bolo e pressione E para coletar.")

func aviso(mensagem: String) -> void:
	painel.show()
	texto.text = mensagem
	texto.visible_ratio = 1.0
