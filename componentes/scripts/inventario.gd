extends CanvasLayer

var interface: Control

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	interface = find_child("inventario1", true, false)

	if interface == null:
		print("ERRO: inventario1 não encontrado!")
	else:
		print("Inventário carregado!")

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I and interface != null:
			interface.visible = not interface.visible
			get_tree().paused = interface.visible
