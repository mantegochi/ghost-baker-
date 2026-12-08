
extends Node2D

var padeiro_perto = false
var dialogo_ativo = false
var conversa_concluida = false
var fala_atual = 0

var digitando = false
var velocidade_texto = 0.035
var tempo_digitacao = 0.0

var falas = [
	"Padeiro: Olá! Estou procurando uma chave. Você sabe onde posso encontrar uma?",
	"Jardineiro: Ora, ora! Acho que posso ajudar.",
	"Jardineiro: Mas, antes, gostaria que você me trouxesse um cookie!",
	"Padeiro: Um cookie? Onde posso encontrar um?",
	"Jardineiro: Há um sobre a mesa de chá. Traga-o para mim e a chave será sua!"
]

@onready var area = $Area2D
@onready var painel = $CanvasLayer/Panel
@onready var texto = $CanvasLayer/Panel/Label


func _ready():
	painel.hide()

	texto.add_theme_font_size_override("font_size", 16)

	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)


func _on_body_entered(body):
	if body is CharacterBody2D:
		padeiro_perto = true
		print("PADEIRO ENTROU NA ÁREA")


func _on_body_exited(body):
	if body is CharacterBody2D:
		padeiro_perto = false
		print("PADEIRO SAIU DA ÁREA")


func _process(delta):

	if not dialogo_ativo:

		if padeiro_perto and not conversa_concluida:
			if Input.is_action_just_pressed("interagir"):
				iniciar_dialogo()

		return

	if digitando:
		tempo_digitacao += delta

		if tempo_digitacao >= velocidade_texto:
			tempo_digitacao = 0.0
			texto.visible_characters += 1

			if texto.visible_characters >= texto.text.length():
				digitando = false

	if Input.is_action_just_pressed("interagir"):

		if digitando:
			texto.visible_characters = -1
			digitando = false

		else:
			proxima_fala()


func iniciar_dialogo():
	dialogo_ativo = true
	fala_atual = 0

	painel.show()
	mostrar_fala()


func mostrar_fala():
	texto.text = falas[fala_atual]
	texto.visible_characters = 0

	digitando = true
	tempo_digitacao = 0.0


func proxima_fala():
	fala_atual += 1

	if fala_atual < falas.size():
		mostrar_fala()

	else:
		painel.hide()
		dialogo_ativo = false
		conversa_concluida = true

		print("CONVERSA CONCLUÍDA")
