extends Area2D
func _ready() -> void:
    if DadosJogo.cookie_guarda_coletado:
        queue_free()
        return
    var atlas := AtlasTexture.new()
    atlas.atlas = load("res://novidades/docinho.png")
    atlas.region = Rect2(0, 0, 32, 32)
    var sprite := Sprite2D.new()
    sprite.texture = atlas
    add_child(sprite)
    var col := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 16
    col.shape = shape
    add_child(col)
    body_entered.connect(func(b):
        if b.is_in_group("jogador"):
            DadosJogo.adicionar_item("cookie_guarda")
            DadosJogo.cookie_guarda_coletado = true
            queue_free())
