extends Node2D
@export_enum("bibliotecaria", "guarda") var papel := "bibliotecaria"
@export var sprite: Texture2D
var perto := false
var falas: Array[String] = []
var indice := 0
var painel: Panel
var texto: Label
var anim: AnimatedSprite2D
var ocupado := false
func _ready() -> void:
    var area := Area2D.new()
    var colisao := CollisionShape2D.new()
    var forma := CircleShape2D.new()
    forma.radius = 58
    colisao.shape = forma
    area.add_child(colisao)
    add_child(area)
    area.body_entered.connect(func(b):
        if b.is_in_group("jogador"): perto = true)
    area.body_exited.connect(func(b):
        if b.is_in_group("jogador"): perto = false)
    if sprite != null and get_node_or_null("AnimatedSprite2D") == null:
        var sf := SpriteFrames.new()
        sf.add_animation("idle")
        sf.set_animation_speed("idle", 5)
        sf.set_animation_loop("idle", true)
        for i in range(mini(6, sprite.get_width() / 32)):
            var atlas := AtlasTexture.new()
            atlas.atlas = sprite
            atlas.region = Rect2(i * 32, 0, 32, 32)
            sf.add_frame("idle", atlas)
        anim = AnimatedSprite2D.new()
        anim.sprite_frames = sf
        add_child(anim)
        anim.play("idle")
    var layer := CanvasLayer.new()
    add_child(layer)
    painel = Panel.new()
    painel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    painel.offset_top = -72
    painel.offset_bottom = -4
    painel.offset_left = 6
    painel.offset_right = -6
    layer.add_child(painel)
    texto = Label.new()
    texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    texto.offset_left = 8
    texto.offset_right = -8
    texto.offset_top = 5
    texto.offset_bottom = -5
    texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    texto.add_theme_font_size_override("font_size", 10)
    painel.add_child(texto)
    painel.hide()
    if papel == "guarda":
        var bloqueio := StaticBody2D.new()
        bloqueio.name = "BloqueioGuarda"
        var forma_bloqueio := CollisionShape2D.new()
        var retangulo := RectangleShape2D.new()
        retangulo.size = Vector2(76, 64)
        # Bloqueia o corredor ate a porta, sem interferir no teleporte.
        forma_bloqueio.position = Vector2(27, 0)
        forma_bloqueio.shape = retangulo
        bloqueio.add_child(forma_bloqueio)
        add_child(bloqueio)
        if DadosJogo.guarda_liberado:
            queue_free()
func _process(_delta: float) -> void:
    if not perto or not Input.is_action_just_pressed("interagir"):
        return
    if not ocupado:
        _iniciar()
    else:
        indice += 1
        if indice >= falas.size():
            ocupado = false
            painel.hide()
            if papel == "guarda" and DadosJogo.guarda_liberado:
                visible = false
                queue_free()
        else:
            texto.text = falas[indice]
            AudioJogo.tocar("fala")
func _iniciar() -> void:
    if papel == "guarda":
        if DadosJogo.possui("cookie_guarda"):
            falas = ["PADEIRO: Encontrei um cookie na cozinha!", "GUARDA: Excelente! Pode passar. Não conte a ninguém!"]
            DadosJogo.remover_item("cookie_guarda")
            DadosJogo.guarda_liberado = true
            var bloqueio := get_node_or_null("BloqueioGuarda")
            if bloqueio:
                bloqueio.set_collision_layer_value(1, false)
                bloqueio.set_collision_mask_value(1, false)
                var colisao_guarda := bloqueio.get_node_or_null("CollisionShape2D")
                if colisao_guarda:
                    colisao_guarda.set_deferred("disabled", true)
        else:
            falas = ["GUARDA: Alto! A passagem está fechada!", "PADEIRO: Estou procurando o bolo de aniversário do Rei!", "GUARDA: Talvez um cookie da cozinha me faça mudar de ideia..."]
    elif DadosJogo.bibliotecaria_entregue:
        falas = ["BIBLIOTECÁRIA: Obrigada! Boa sorte na sala do rei!"]
    elif DadosJogo.rosquinhas_total >= 10:
        falas = ["PADEIRO: Recuperei todas as dez rosquinhas!", "BIBLIOTECÁRIA: Maravilha! Como prometido, aqui está a chave da sala do rei!"]
        DadosJogo.adicionar_item("chave_sala_rei")
        DadosJogo.bibliotecaria_entregue = true
    elif DadosJogo.rosquinhas_total == 0:
        falas = ["BIBLIOTECÁRIA: Oh, céus! Um fantasma espalhou dez rosquinhas pela biblioteca!", "PADEIRO: Vou recuperar todas!", "BIBLIOTECÁRIA: Tenha cuidado! Se conseguir, entregarei a chave da sala do rei."]
    else:
        falas = ["BIBLIOTECÁRIA: Você encontrou %d de 10 rosquinhas!" % DadosJogo.rosquinhas_total, "BIBLIOTECÁRIA: Tenha cuidado com os doces possuídos!"]
    indice = 0
    ocupado = true
    painel.show()
    texto.text = falas[0]
    AudioJogo.tocar("fala")
