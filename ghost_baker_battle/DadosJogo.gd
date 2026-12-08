extends Node

const MAPA := "res://terreno/cenas/cozinha01.tscn"
const BATALHA := "res://ghost_baker_battle/Batalha.tscn"
var limites_camera_retorno: Rect2 = Rect2()
var posicao_retorno: Vector2 = Vector2(25, 99)
var retornando := false
var dados_inimigo: Dictionary = {}
var inimigos_derrotados: Dictionary = {}
var resultado := ""
var final_etapa := 0
var nivel := 1
var experiencia := 0
var hp_maximo := 40
var hp_atual := 40
var itens: Dictionary = {}
var missao_jardineiro := 0 # 0: não falou, 1: procurar cookie, 2: purificado, 3: coletado, 4: entregue
var batalha_em_andamento := false
var rosquinhas_coletadas: Dictionary = {}
var rosquinhas_total := 0
var rosquinha_pendente := ""
var bibliotecaria_entregue := false
var guarda_liberado := false
var cookie_guarda_coletado := false


func possui(item: String) -> bool:
	return int(itens.get(item, 0)) > 0

func adicionar_item(item: String, quantidade: int = 1) -> void:
	itens[item] = int(itens.get(item, 0)) + quantidade
	AudioJogo.tocar("coleta")

func remover_item(item: String, quantidade: int = 1) -> bool:
	if int(itens.get(item, 0)) < quantidade:
		return false
	itens[item] -= quantidade
	if itens[item] <= 0:
		itens.erase(item)
	return true

func xp_para_proximo_nivel() -> int:
	return nivel * 5 + 5

func receber_xp(valor: int) -> void:
	experiencia += valor
	while experiencia >= xp_para_proximo_nivel():
		experiencia -= xp_para_proximo_nivel()
		nivel += 1
		hp_maximo += 5
		hp_atual = min(hp_maximo, hp_atual + 5)

func iniciar_batalha(posicao: Vector2, info: Dictionary) -> void:
	if batalha_em_andamento:
		return
	batalha_em_andamento = true
	posicao_retorno = posicao
	var jogador := get_tree().get_first_node_in_group("jogador")
	if jogador:
		var camera := jogador.get_node_or_null("Camera2D") as Camera2D
		if camera:
			limites_camera_retorno = Rect2(camera.limit_left, camera.limit_top, camera.limit_right - camera.limit_left, camera.limit_bottom - camera.limit_top)
	dados_inimigo = info.duplicate(true)
	resultado = ""
	if not ResourceLoader.exists(BATALHA):
		push_error("Cena de batalha ausente: " + BATALHA)
		batalha_em_andamento = false
		return
	TransicaoBatalha.trocar_cena(BATALHA)

func encerrar_batalha(venceu: bool) -> void:
	resultado = "vitoria" if venceu else "derrota"
	if venceu:
		var id := str(dados_inimigo.get("id", ""))
		if id != "":
			inimigos_derrotados[id] = true
		receber_xp(int(dados_inimigo.get("xp", 0)))
		if id == "donut_5" or id == "donut_10":
			if rosquinha_pendente != "":
				rosquinhas_coletadas[rosquinha_pendente] = true
				rosquinhas_total = rosquinhas_coletadas.size()
				AudioJogo.tocar("coleta")
				rosquinha_pendente = ""
		if id == "cookie_mesa":
			missao_jardineiro = max(missao_jardineiro, 2)
	else:
		rosquinha_pendente = ""
		hp_atual = hp_maximo
	retornando = true
	batalha_em_andamento = false
	TransicaoBatalha.trocar_cena(MAPA)

func despertar_final() -> void:
	while nivel < 3:
		receber_xp(xp_para_proximo_nivel() - experiencia)
	hp_atual = hp_maximo

func reiniciar() -> void:
	final_etapa = 0
	limites_camera_retorno = Rect2()
	posicao_retorno = Vector2(25, 99)
	retornando = false
	dados_inimigo.clear()
	inimigos_derrotados.clear()
	resultado = ""
	nivel = 1
	experiencia = 0
	hp_maximo = 40
	hp_atual = 40
	itens.clear()
	missao_jardineiro = 0
	batalha_em_andamento = false
	rosquinhas_coletadas.clear()
	rosquinhas_total = 0
	rosquinha_pendente = ""
	bibliotecaria_entregue = false
	guarda_liberado = false
	cookie_guarda_coletado = false
