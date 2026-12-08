extends CanvasLayer
var aberto := false
var painel: PanelContainer
var lista: Label

func _ready() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    painel = PanelContainer.new()
    painel.visible = false
    painel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    painel.position = Vector2(34, 24)
    painel.custom_minimum_size = Vector2(252, 132)
    add_child(painel)
    var estilo := StyleBoxFlat.new()
    estilo.bg_color = Color("30273b")
    estilo.border_color = Color("d4ae78")
    estilo.set_border_width_all(3)
    estilo.set_corner_radius_all(5)
    painel.add_theme_stylebox_override("panel", estilo)
    var coluna := VBoxContainer.new()
    painel.add_child(coluna)
    var titulo := Label.new()
    titulo.text = "MOCHILA DO PADEIRO  [I para fechar]"
    titulo.add_theme_font_size_override("font_size", 12)
    coluna.add_child(titulo)
    lista = Label.new()
    lista.add_theme_font_size_override("font_size", 11)
    lista.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    coluna.add_child(lista)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
        aberto = not aberto
        painel.visible = aberto
        if aberto:
            var linhas := PackedStringArray()
            for item in DadosJogo.itens:
                linhas.append("• %s  x%d" % [str(item).replace("_", " ").capitalize(), int(DadosJogo.itens[item])])
            lista.text = "\n".join(linhas) if not linhas.is_empty() else "Sua mochila está vazia."
        get_tree().paused = aberto
        get_viewport().set_input_as_handled()
