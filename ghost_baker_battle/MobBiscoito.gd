extends CharacterBody2D
# Mob do mapa: busca o jogador por distância, sem depender de sinais de visão.
@export var identificador := "biscoito_01"
@export var nome_inimigo := "Biscoito Possuído"
@export var hp_maximo := 15
@export var dano := 4
@export_enum("comum", "chefe", "final") var tipo := "comum"
@export var experiencia := 10
@export var nivel_inimigo := 1
@export var velocidade := 65.0
@export var distancia_visao := 115.0
@export var distancia_batalha := 20.0
@export var caminho_sprite_batalha := "res://ghost_baker_battle/sprites/biscoito.png"
var iniciando := false
@onready var animacao: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
    if DadosJogo.inimigos_derrotados.has(identificador):
        queue_free()
        return
    if animacao.sprite_frames != null and animacao.sprite_frames.has_animation("frente"):
        animacao.play("frente")

func _physics_process(_delta: float) -> void:
    if iniciando or DadosJogo.batalha_em_andamento or TransicaoBatalha.ocupado:
        velocity = Vector2.ZERO
        return
    var jogador := get_tree().get_first_node_in_group("jogador") as CharacterBody2D
    if jogador == null:
        velocity = Vector2.ZERO
        return
    var diferenca := jogador.global_position - global_position
    var distancia := diferenca.length()
    if distancia > distancia_visao:
        velocity = Vector2.ZERO
        return
    if distancia <= distancia_batalha:
        _comecar_batalha(jogador)
        return
    velocity = diferenca.normalized() * velocidade
    var direcao := ""
    if absf(diferenca.x) > absf(diferenca.y):
        direcao = "direita" if diferenca.x > 0 else "esquerda"
    else:
        direcao = "frente" if diferenca.y > 0 else "costas"
    if animacao.sprite_frames != null and animacao.sprite_frames.has_animation(direcao):
        if animacao.animation != direcao:
            animacao.play(direcao)
    move_and_slide()
    # Também inicia se o corpo encostou fisicamente no jogador.
    for indice in get_slide_collision_count():
        var colisao := get_slide_collision(indice)
        if colisao.get_collider() == jogador:
            _comecar_batalha(jogador)
            break

func _comecar_batalha(jogador: CharacterBody2D) -> void:
    if iniciando:
        return
    iniciando = true
    velocity = Vector2.ZERO
    DadosJogo.iniciar_batalha(jogador.global_position, {
        "id": identificador, "nome": nome_inimigo, "hp": hp_maximo,
        "dano": dano, "tipo": tipo, "xp": experiencia if tipo == "comum" else 0,
        "nivel": nivel_inimigo, "sprite": caminho_sprite_batalha
    })
