extends CanvasLayer
@onready var animation_player: AnimationPlayer = $AnimationPlayer
var ocupado := false
func trocar_posicao(jogador: Character, destino: Vector2, limites: Rect2) -> void:
    if ocupado:
        return
    ocupado = true
    AudioJogo.tocar("passagem")
    animation_player.play("fechar")
    await get_tree().create_timer(0.4).timeout
    if is_instance_valid(jogador):
        jogador.global_position = destino
        jogador.velocity = Vector2.ZERO
        var camera := jogador.get_node_or_null("Camera2D") as Camera2D
        if camera:
            if limites.size != Vector2.ZERO:
                camera.limit_left = int(limites.position.x)
                camera.limit_top = int(limites.position.y)
                camera.limit_right = int(limites.end.x)
                camera.limit_bottom = int(limites.end.y)
            camera.reset_smoothing()
            camera.force_update_scroll()
    await animation_player.animation_finished
    ocupado = false
