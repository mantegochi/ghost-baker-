extends Node2D
var perto := false
var falas: Array[String] = []
var indice := 0
var dialogando := false
var digitando := false
var tempo := 0.0
@onready var area: Area2D = $Area2D
@onready var painel: Panel = $CanvasLayer/Panel
@onready var texto: Label = $CanvasLayer/Panel/Label

func _ready() -> void:
    painel.hide()
    painel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    painel.offset_top = -80
    painel.offset_bottom = -4
    painel.offset_left = 7
    painel.offset_right = -7
    texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    texto.offset_left = 8
    texto.offset_top = 5
    texto.offset_right = -8
    texto.offset_bottom = -5
    texto.add_theme_font_size_override("font_size", 11)
    texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    area.body_entered.connect(func(b):
        if b.is_in_group("jogador") or b is Character:
            perto = true
    )
    area.body_exited.connect(func(b):
        if b.is_in_group("jogador") or b is Character:
            perto = false
    )

func _process(delta: float) -> void:
    if dialogando and digitando:
        tempo += delta
        if tempo >= 0.025:
            tempo = 0.0
            texto.visible_characters += 1
            if texto.visible_characters >= texto.text.length():
                digitando = false
    if perto and Input.is_action_just_pressed("interagir"):
        if not dialogando:
            _iniciar()
        elif digitando:
            texto.visible_characters = -1
            digitando = false
        else:
            _avancar()

func _iniciar() -> void:
    var etapa := DadosJogo.missao_jardineiro
    if etapa == 0:
        falas = [
            "PADEIRO: Olá! Estou procurando a chave do corredor da biblioteca.",
            "JARDINEIRO: Ah, a velha biblioteca... Eu tenho a chave!",
            "JARDINEIRO: Mas preciso de um favor. Meu chá está sem acompanhamento.",
            "JARDINEIRO: Há um cookie na mesa de chá do jardim. Pode trazê-lo?",
            "PADEIRO: Um cookie por uma chave? Combinado!"
        ]
        DadosJogo.missao_jardineiro = 1
    elif etapa == 1:
        falas = ["JARDINEIRO: O cookie está na mesa de chá. Mas tome cuidado, parece estranho!", "PADEIRO: Vou investigar e já volto."]
    elif etapa == 2:
        falas = ["JARDINEIRO: Conseguiu acalmar o cookie?", "JARDINEIRO: Volte à mesa e recolha-o. Não o deixe lá sozinho!"]
    elif etapa == 3 or DadosJogo.possui("cookie_purificado"):
        falas = ["PADEIRO: Aqui está seu cookie, purificado e fresquinho!", "JARDINEIRO: Maravilha! Você cumpriu sua palavra.", "JARDINEIRO: Aqui está a chave do corredor da biblioteca. Boa sorte!", "PADEIRO: Obrigado! Vou continuar minha missão."]
        DadosJogo.remover_item("cookie_purificado")
        DadosJogo.adicionar_item("chave_biblioteca")
        DadosJogo.missao_jardineiro = 4
    else:
        falas = ["JARDINEIRO: Espero que encontre o que procura na biblioteca!", "JARDINEIRO: E obrigado pelo cookie!"]
    indice = 0
    dialogando = true
    painel.show()
    _mostrar()

func _mostrar() -> void:
    texto.text = falas[indice]
    AudioJogo.tocar("fala")
    texto.visible_characters = 0
    digitando = true
    tempo = 0.0

func _avancar() -> void:
    indice += 1
    if indice >= falas.size():
        dialogando = false
        painel.hide()
    else:
        _mostrar()
