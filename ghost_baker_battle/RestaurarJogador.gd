extends Node

func _ready() -> void:
    call_deferred("_restaurar")

func _restaurar() -> void:
    var mapa := get_tree().current_scene
    if mapa == null:
        return
    var jogador := mapa.get_node_or_null("character") as CharacterBody2D
    if jogador == null:
        push_warning("Ghost Baker: personagem 'character' não encontrado")
        return
    jogador.add_to_group("jogador")
    if DadosJogo.retornando:
        jogador.global_position = DadosJogo.posicao_retorno
        jogador.velocity = Vector2.ZERO
        DadosJogo.retornando = false
        var camera := jogador.get_node_or_null("Camera2D") as Camera2D
        if camera and DadosJogo.limites_camera_retorno.size != Vector2.ZERO:
            var r: Rect2 = DadosJogo.limites_camera_retorno
            camera.limit_left = int(r.position.x)
            camera.limit_top = int(r.position.y)
            camera.limit_right = int(r.end.x)
            camera.limit_bottom = int(r.end.y)
            camera.reset_smoothing()
            camera.force_update_scroll()
