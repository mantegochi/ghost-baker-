extends Area2D

var jogador_perto: bool = false

func _process(_delta: float) -> void:
	if jogador_perto and Input.is_action_just_pressed("interagir"):
		if inventario.tem_chave_jardim:
			return

		inventario.tem_chave_jardim = true
		print("Você encontrou a chave do jardim!")
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Character:
		jogador_perto = true


func _on_body_exited(body: Node2D) -> void:
	if body is Character:
		jogador_perto = false
