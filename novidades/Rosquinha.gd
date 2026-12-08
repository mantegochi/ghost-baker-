extends Area2D
@export var id_rosquinha := "rosquinha_01"
var perto := false
var sprite: Sprite2D
func _ready() -> void:
    if DadosJogo.rosquinhas_coletadas.has(id_rosquinha):
        queue_free()
        return
    var tex := load("res://novidades/docinho.png") as Texture2D
    var atlas := AtlasTexture.new()
    atlas.atlas = tex
    atlas.region = Rect2(32, 0, 32, 32)
    sprite = Sprite2D.new()
    sprite.texture = atlas
    add_child(sprite)
    var col := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 15
    col.shape = shape
    add_child(col)
    body_entered.connect(func(b):
        if b.is_in_group("jogador"): perto = true)
    body_exited.connect(func(b):
        if b.is_in_group("jogador"): perto = false)
func _process(_delta: float) -> void:
    if not perto or not Input.is_action_just_pressed("interagir") or DadosJogo.batalha_em_andamento:
        return
    var numero := DadosJogo.rosquinhas_total + 1
    if numero == 5 or numero == 10:
        DadosJogo.rosquinha_pendente = id_rosquinha
        var chefe := numero == 10
        DadosJogo.iniciar_batalha(get_tree().get_first_node_in_group("jogador").global_position, {
            "id": "donut_10" if chefe else "donut_5",
            "nome": "Boss Donut" if chefe else "Donut Possuído",
            "hp": 30 if chefe else 15,
            "dano": 6 if chefe else 3,
            "nivel": 5 if chefe else 2,
            "xp": 20 if chefe else 10,
            "sprite": "res://novidades/rosquinha_chefe.png"
        })
    else:
        DadosJogo.rosquinhas_coletadas[id_rosquinha] = true
        DadosJogo.rosquinhas_total = DadosJogo.rosquinhas_coletadas.size()
        AudioJogo.tocar("coleta")
        queue_free()
