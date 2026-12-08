extends Node
var musica: AudioStreamPlayer
var efeitos: AudioStreamPlayer
var modo := ""
func _ready() -> void:
    musica = AudioStreamPlayer.new()
    musica.volume_db = -15
    add_child(musica)
    musica.finished.connect(func(): musica.play())
    efeitos = AudioStreamPlayer.new()
    efeitos.volume_db = -8
    efeitos.max_polyphony = 4
    add_child(efeitos)
func _process(_delta: float) -> void:
    var cena := get_tree().current_scene
    if cena == null:
        return
    var novo := "batalha" if cena.scene_file_path == "res://ghost_baker_battle/Batalha.tscn" else "calma"
    if novo != modo:
        modo = novo
        musica.stream = load("res://audio/" + modo + ".wav")
        musica.play()
func tocar(nome: String) -> void:
    efeitos.stream = load("res://audio/" + nome + ".wav")
    efeitos.play()
