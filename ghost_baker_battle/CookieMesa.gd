extends Area2D
var perto := false
var rotulo: Label
var aviso_inicial := false

func _ready() -> void:
    body_entered.connect(func(b):
        if b.is_in_group("jogador"):
            perto = true
    )
    body_exited.connect(func(b):
        if b.is_in_group("jogador"):
            perto = false
    )
    rotulo = $Label
    _atualizar()

func _atualizar() -> void:
    if DadosJogo.missao_jardineiro >= 3:
        queue_free()
    elif DadosJogo.missao_jardineiro == 2:
        rotulo.text = "COOKIE!"
    else:
        rotulo.text = "?"

func _process(_delta: float) -> void:
    if not perto or not Input.is_action_just_pressed("interagir"):
        return
    if DadosJogo.missao_jardineiro == 2:
        DadosJogo.adicionar_item("cookie_purificado")
        DadosJogo.missao_jardineiro = 3
        queue_free()
    elif DadosJogo.missao_jardineiro == 1:
        if not aviso_inicial:
            aviso_inicial = true
            rotulo.visible = true
            AudioJogo.tocar("fala")
            rotulo.text = "PADEIRO: O cookie está se mexendo?!\nCOOKIE: NINGUÉM VAI ME COMER!\n[Aperte E para lutar]"
            return
        var player := get_tree().get_first_node_in_group("jogador") as CharacterBody2D
        if player:
            DadosJogo.iniciar_batalha(player.global_position, {"id":"cookie_mesa", "nome":"Biscoito Possuído", "hp":30, "dano":4, "tipo":"chefe", "xp":20, "nivel":2, "sprite":"res://novidades/cookie_chefe.png"})
