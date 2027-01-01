extends Node
## Autoload: estado do caso, pontuação, caderno de pistas, sons gerados
## por código, tema visual, transição entre cenas e avisos rápidos.

signal caderno_mudou

## Dados de cada caso: cena inicial, pontuação máxima por etapa, fonte e epílogo.
## Casos 2 e 3 têm cenas próprias; os demais vêm dos roteiros em res://casos/.
const CASOS_BASE := {
	2: {
		"titulo": "Caso 2 · O Comunicado Suspeito",
		"inicio": "res://cenas/Rua.tscn",
		"maximos": {"telao": 5, "golpista": 10, "cartaz": 5, "lupa": 60, "quiz": 40, "acao": 75},
		"nomes": {
			"telao": "Leu a notícia do vazamento",
			"golpista": "Recusou a \"consulta\" de dados vazados",
			"cartaz": "Entendeu por que dado de saúde é sensível",
			"lupa": "Lupa: sinais de golpe no SMS",
			"quiz": "Perguntas da analista de segurança",
			"acao": "Atue rapidamente",
		},
		"perdidas": "Ações que faltaram no plano da Bia",
		"epilogo": "A Horizonte Saúde publicou um alerta no aplicativo e no site oficial. Bia trocou as senhas, bloqueou o cartão e avisou os contatos a tempo. Próximo caso: A Ligação do Suporte.",
		"fonte": "Conteúdo baseado no fascículo \"Vazamento de Dados\" da Cartilha de Segurança para Internet (CERT.br/NIC.br, 2024), cartilha.cert.br, licença Creative Commons. Não é material oficial do CERT.br nem da ANPD.",
	},
	3: {
		"titulo": "Caso 3 · A Ligação do Suporte",
		"inicio": "res://cenas/Agencia.tscn",
		"maximos": {"recado": 5, "mural": 5, "ligacao": 50, "escuta": 60, "quiz3": 30, "plano": 60},
		"nomes": {
			"recado": "Ouviu o recado da encarregada de dados",
			"mural": "Achou os ramais oficiais no mural",
			"ligacao": "Ligação ao vivo: orientou a Bia",
			"escuta": "Escuta: sinais de golpe na gravação",
			"quiz3": "Perguntas da analista de segurança",
			"plano": "Plano de resposta ao incidente",
		},
		"perdidas": "Passos que saíram fora de ordem no plano",
		"epilogo": "A Clínica Horizonte isolou o computador, trocou as senhas e comunicou o incidente à ANPD e aos pacientes afetados dentro do prazo. A equipe ganhou um novo aviso no mural: \"Suporte de verdade não pede código\".",
		"fonte": "Conteúdo baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons), na LGPD (Lei 13.709/2018, arts. 46 a 48) e no Regulamento de Comunicação de Incidente de Segurança (Resolução CD/ANPD nº 15/2024). Não é material oficial do CERT.br nem da ANPD.",
	},
}
const ROTEIROS := [
	"res://casos/caso04.gd", "res://casos/caso05.gd", "res://casos/caso06.gd", "res://casos/caso07.gd",
	"res://casos/caso08.gd", "res://casos/caso09.gd", "res://casos/caso10.gd", "res://casos/caso11.gd",
]
const ARQ_PARTICIPANTE := "user://participante.cfg"
const ARQ_AJUSTES := "user://ajustes.cfg"
## Músicas em arquivo e o volume em que cada uma toca.
const TRILHAS := {"fundo": -12.0, "ultima_ficha": -7.0, "zaira": -7.0}

var caso := 2
## Todos os casos: id -> dados (título, início, máximos, nomes, fonte, epílogo...)
var casos := {}
## Respostas do jogo atual: uma por questão (só a primeira tentativa conta).
var respostas: Array = []
## id, nome, origem, email do participante (vazio = ainda não se cadastrou)
var participante := {}
var melhores := {}
var pontos := {}
var caderno: Array = []
var flags := {}
var perdidas: Array = []
var bloqueios := 0
var toque_eixo := 0.0

var tema: Theme
var dialogo: Node
var _livre_a_partir := 0
var _fade: ColorRect
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _sons := {}
var _players: Array = []
var _proximo_player := 0
var _vez_do_passo := 0
var _chuva: AudioStreamPlayer
var _musica: AudioStreamPlayer
var _trilha := "fundo"
var _trilha_tw: Tween
var _trilha_pos := {}               # onde cada música parou, para continuar dali
## Preferência da pessoa, salva no aparelho. Muda com o botão ou com a tecla M.
var musica_ligada := true
var _fundo_calado := false
signal musica_mudou


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_criar_acoes()
	tema = _criar_tema()
	get_tree().root.theme = tema  # o mesmo tema também está salvo em res://tema.tres (gui/theme/custom)

	var camada := CanvasLayer.new()
	camada.layer = 100
	add_child(camada)
	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", caixa(Color(0.1, 0.16, 0.12, 0.95), Color(0.5, 0.95, 0.6)))
	_toast.position = Vector2(400, 30)
	_toast.modulate.a = 0.0
	camada.add_child(_toast)
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_font_size_override("font_size", 10)
	_toast.add_child(_toast_label)

	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(_fade)

	_carregar_casos()
	_carregar_participante()
	dialogo = preload("res://scripts/Dialogo.gd").new()
	add_child(dialogo)
	_criar_sons()


# ---------------------------------------------------------------- estado

func reiniciar() -> void:
	pontos.clear()
	caderno.clear()
	flags.clear()
	perdidas.clear()
	respostas.clear()
	bloqueios = 0
	esconder_aviso()
	caderno_mudou.emit()


func maximos() -> Dictionary:
	return casos[caso]["maximos"]


func dados_caso() -> Dictionary:
	return casos[caso]


func _carregar_casos() -> void:
	for c in CASOS_BASE:
		casos[c] = CASOS_BASE[c]
	for caminho in ROTEIROS:
		if not ResourceLoader.exists(caminho):
			continue
		var d: Dictionary = load(caminho).dados()
		var maximos := {}
		var nomes := {}
		for etapa in d["etapas"]:
			for acao in etapa["acoes"]:
				if acao[0] in ["lupa", "ligacao", "quiz", "ordem"]:
					var cfg: Dictionary = acao[1]
					maximos[cfg["cat"]] = _maximo_acao(acao[0], cfg)
					nomes[cfg["cat"]] = cfg["nome"]
		d["maximos"] = maximos
		d["nomes"] = nomes
		d["inicio"] = "res://cenas/Investigacao.tscn"
		d["roteiro"] = true
		casos[int(d["id"])] = d
	# Na tela os casos vão de 1 em diante. Os ids (e o título enviado ao servidor)
	# continuam os de sempre, para não bagunçar resultados já guardados.
	var ids: Array = casos.keys()
	ids.sort()
	for i in ids.size():
		var d: Dictionary = casos[ids[i]].duplicate()
		d["titulo_servidor"] = d["titulo"]
		d["nome"] = str(d["titulo"]).get_slice(" · ", 1)
		d["titulo"] = "Caso %d · %s" % [i + 1, d["nome"]]
		casos[ids[i]] = d


func _maximo_acao(tipo: String, cfg: Dictionary) -> int:
	match tipo:
		"lupa":
			return 10 * cfg["pistas"].size()
		"ligacao":
			return 10 * cfg["rodadas"].size()
		"quiz":
			return 10 * cfg["perguntas"].size()
		"ordem":
			return 10 * cfg["passos"].size()
	return 0


## Registra a resposta a uma questão. Só a primeira resposta de cada questão
## conta para o percentual de acertos (a base do laboratório de maturidade).
func responder(questao: String, tema: String, acertou: bool) -> void:
	var id := "c%d.%s" % [caso, questao]
	for r in respostas:
		if r["q"] == id:
			return
	respostas.append({"q": id, "tema": tema, "ok": acertou})


## Nomes dos temas usados nas questões (para o relatório e o painel).
const TEMAS := {
	"phishing": "Mensagens e sites falsos (phishing)",
	"engenharia_social": "Engenharia social e ligações",
	"canais_oficiais": "Confirmar por canais oficiais",
	"pagamentos": "Boletos, Pix e pagamentos",
	"dados_pessoais": "Dados pessoais e direitos (LGPD)",
	"resposta_incidente": "Resposta a incidentes",
	"seguranca_no_trabalho": "Segurança no trabalho",
	"ia_deepfake": "Golpes com IA (voz e vídeo)",
	"incidentes": "Incidentes de segurança",
	"dados_vazados": "Dados vazados",
	"geral": "Geral",
}


## Acertos de primeira por tema neste caso: {tema: [acertos, total]}.
func acertos_por_tema() -> Dictionary:
	var r := {}
	for x in respostas:
		var t: String = x["tema"]
		if not r.has(t):
			r[t] = [0, 0]
		r[t][1] += 1
		if x["ok"]:
			r[t][0] += 1
	return r


func percentual() -> int:
	if respostas.is_empty():
		return 0
	var ok := 0
	for r in respostas:
		if r["ok"]:
			ok += 1
	return int(round(100.0 * ok / respostas.size()))


## Perguntas em diálogo. Cada pergunta: p, o (opções), c (certa), e (explicação),
## t (tema, opcional), fb (explicação de cada opção errada, opcional).
## Repete até acertar; pontua 10 por acerto de primeira. Devolve os acertos.
func quiz(quem: String, perguntas: Array, categoria: String, tema := "geral", prefixo := "") -> int:
	var acertos := 0
	var n := 0
	for q in perguntas:
		n += 1
		var primeira := true
		while true:
			var r: int = await dialogo.escolher(quem, q["p"], q["o"])
			var qid := "%s%s%d" % [prefixo if prefixo != "" else categoria, ".", n]
			responder(qid, str(q.get("t", tema)), r == int(q["c"]))
			if r == int(q["c"]):
				som("acerto")
				if primeira:
					acertos += 1
				await dialogo.falar([[quem, ("Isso! " if primeira else "Agora sim. ") + str(q["e"])]])
				break
			som("erro")
			primeira = false
			var fb: Array = q.get("fb", [])
			var dica := str(fb[r]) if r < fb.size() and str(fb[r]) != "" else "Pense de novo: " + str(q["e"]).split(".")[0] + "."
			await dialogo.falar([[quem, "Hmm, não. " + dica]])
	if maximos().has(categoria):
		registrar(categoria, acertos * 10)
	return acertos


func registrar(categoria: String, valor: int) -> void:
	pontos[categoria] = clampi(valor, 0, int(maximos()[categoria]))


func total() -> int:
	var t := 0
	for k in pontos:
		t += int(pontos[k])
	return t


func maximo() -> int:
	var t := 0
	for k in maximos():
		t += int(maximos()[k])
	return t


func nota() -> int:
	return int(round(100.0 * total() / maximo()))


func anotar(id: String, titulo: String, texto: String, silencioso := false) -> void:
	for e in caderno:
		if e["id"] == id:
			return
	caderno.append({"id": id, "titulo": titulo, "texto": texto})
	caderno_mudou.emit()
	if not silencioso:
		som("anotar")
		aviso("Anotado no caderno: " + titulo)


func bloquear() -> void:
	bloqueios += 1


func liberar() -> void:
	bloqueios = maxi(0, bloqueios - 1)
	_livre_a_partir = Engine.get_process_frames() + 2


func pode_agir() -> bool:
	return bloqueios == 0 and Engine.get_process_frames() >= _livre_a_partir


# ---------------------------------------------------------------- participante e servidor

func _carregar_participante() -> void:
	var cf := ConfigFile.new()
	if cf.load(ARQ_PARTICIPANTE) != OK:
		return
	for k in ["id", "nome", "origem", "email"]:
		var v = cf.get_value("participante", k, "")
		if str(v) != "":
			participante[k] = str(v)
	if not participante.has("id"):
		participante.clear()
	melhores = cf.get_value("notas", "melhores", {})


func salvar_participante() -> void:
	var cf := ConfigFile.new()
	for k in participante:
		cf.set_value("participante", k, participante[k])
	cf.set_value("notas", "melhores", melhores)
	cf.save(ARQ_PARTICIPANTE)


func sair_participante() -> void:
	participante.clear()
	melhores.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ARQ_PARTICIPANTE))


## Endereço do servidor: na Web, o mesmo site onde o jogo está; fora dela,
## a configuração detetive/servidor (padrão: o servidor local de teste).
func servidor() -> String:
	if OS.has_feature("web"):
		return str(JavaScriptBridge.eval("window.location.origin", true))
	return str(ProjectSettings.get_setting("detetive/servidor", "http://127.0.0.1:8060"))


## Faz um pedido à API. Devolve {"codigo": int, "dados": Dictionary}; codigo 0 = sem conexão.
func api(metodo: int, rota: String, corpo = null) -> Dictionary:
	var req := HTTPRequest.new()
	req.timeout = 8.0
	add_child(req)
	var cab := PackedStringArray(["Content-Type: application/json"])
	var err := req.request(servidor() + rota, cab, metodo, JSON.stringify(corpo) if corpo != null else "")
	if err != OK:
		req.queue_free()
		return {"codigo": 0, "dados": {}}
	var r: Array = await req.request_completed
	req.queue_free()
	var dados = {}
	if int(r[0]) == HTTPRequest.RESULT_SUCCESS:
		var j = JSON.parse_string((r[3] as PackedByteArray).get_string_from_utf8())
		if j is Dictionary:
			dados = j
		return {"codigo": int(r[1]), "dados": dados}
	return {"codigo": 0, "dados": {}}


## Guarda a melhor nota no aparelho e envia o resultado ao servidor.
func enviar_resultado() -> bool:
	var n := nota()
	melhores[caso] = maxi(int(melhores.get(caso, 0)), n)
	salvar_participante()
	if not participante.has("id"):
		return false
	var r := await api(HTTPClient.METHOD_POST, "/api/resultado", {
		"id": participante["id"], "caso": caso, "nota": n,
		"pontos": total(), "maximo": maximo(), "detalhes": pontos,
		"titulo": dados_caso()["titulo_servidor"], "respostas": respostas,
	})
	return int(r["codigo"]) == 200


# ---------------------------------------------------------------- cenas

func ir(caminho: String) -> void:
	bloquear()
	var t := create_tween()
	t.tween_property(_fade, "color:a", 1.0, 0.45)
	await t.finished
	esconder_aviso()
	get_tree().change_scene_to_file(caminho)
	bloqueios = 0
	await get_tree().process_frame
	await get_tree().process_frame
	var t2 := create_tween()
	t2.tween_property(_fade, "color:a", 0.0, 0.5)


func esconder_aviso() -> void:
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 0.0


func aviso(texto: String, cor := Color(0.5, 0.95, 0.6)) -> void:
	_toast_label.text = texto
	_toast.add_theme_stylebox_override("panel", caixa(Color(0.05, 0.08, 0.1, 0.95), cor))
	_toast.reset_size()
	_toast.position = Vector2(634.0 - _toast.size.x, 30.0)
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.6)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)


# ---------------------------------------------------------------- entrada

func _criar_acoes() -> void:
	var mapa := {
		"esquerda": [KEY_A, KEY_LEFT],
		"direita": [KEY_D, KEY_RIGHT],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"caderno": [KEY_TAB, KEY_C],
	}
	for acao in mapa:
		if not InputMap.has_action(acao):
			InputMap.add_action(acao)
		for k in mapa[acao]:
			var ev := InputEventKey.new()
			ev.physical_keycode = k
			InputMap.action_add_event(acao, ev)


# ---------------------------------------------------------------- visual

func caixa(fundo: Color, borda: Color, largura := 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fundo
	s.border_color = borda
	s.set_border_width_all(largura)
	s.set_corner_radius_all(3)
	s.content_margin_left = 8
	s.content_margin_right = 8
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


func _criar_tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 12
	var borda := Color(0.27, 0.82, 0.78)
	t.set_stylebox("panel", "Panel", caixa(Color(0.04, 0.06, 0.1, 0.95), borda))
	t.set_stylebox("panel", "PanelContainer", caixa(Color(0.04, 0.06, 0.1, 0.95), borda))
	t.set_stylebox("normal", "Button", caixa(Color(0.07, 0.11, 0.15), Color(0.2, 0.48, 0.5)))
	t.set_stylebox("hover", "Button", caixa(Color(0.1, 0.2, 0.25), borda))
	t.set_stylebox("pressed", "Button", caixa(Color(0.05, 0.3, 0.32), borda))
	t.set_stylebox("focus", "Button", caixa(Color(0, 0, 0, 0), Color(0.95, 0.4, 0.45), 1))
	t.set_stylebox("disabled", "Button", caixa(Color(0.05, 0.06, 0.07), Color(0.18, 0.2, 0.22)))
	t.set_color("font_color", "Button", Color(0.86, 0.95, 0.95))
	t.set_color("font_hover_color", "Button", Color(1, 1, 1))
	t.set_color("font_focus_color", "Button", Color(1, 1, 1))
	t.set_color("font_disabled_color", "Button", Color(0.42, 0.47, 0.48))
	t.set_color("font_color", "Label", Color(0.88, 0.93, 0.95))
	t.set_color("default_color", "RichTextLabel", Color(0.88, 0.93, 0.95))
	return t


# ---------------------------------------------------------------- som
# Todos os sons são sintetizados aqui: nenhum arquivo de áudio externo.

func som(nome: String, volume_db := 0.0) -> void:
	if not _sons.has(nome):
		return
	var p: AudioStreamPlayer = _players[_proximo_player]
	_proximo_player = (_proximo_player + 1) % _players.size()
	p.stream = _sons[nome]
	p.volume_db = volume_db
	p.pitch_scale = 1.0
	p.play()


## Troca a música de fundo (nome de um arquivo em assets/musica), com passagem suave.
func trilha(nome: String, menos_db := 0.0) -> void:
	if nome == _trilha or not ResourceLoader.exists("res://assets/musica/%s.ogg" % nome):
		volume_trilha(menos_db)
		return
	_trilha_pos[_trilha] = _musica.get_playback_position()
	_trilha = nome
	var nova: AudioStream = load("res://assets/musica/%s.ogg" % nome)
	nova.loop = true
	if _trilha_tw:
		_trilha_tw.kill()
	_trilha_tw = create_tween()
	if _musica.playing:
		_trilha_tw.tween_property(_musica, "volume_db", -45.0, 0.5)
	_trilha_tw.tween_callback(func():
		_musica.stream = nova
		_musica.volume_db = TRILHAS.get(nome, -12.0) - menos_db
		_musica.play(_trilha_pos.get(nome, 0.0))
		_aplicar_musica())


## Abaixa ou levanta a música sem trocar: dentro de casa, nas conversas.
func volume_trilha(menos_db: float, tempo := 0.8) -> void:
	var nome := _trilha
	if _trilha_tw and _trilha_tw.is_running():
		await _trilha_tw.finished
	if nome != _trilha:  # trocaram a música enquanto esta esperava
		return
	_trilha_tw = create_tween()
	_trilha_tw.tween_property(_musica, "volume_db", TRILHAS.get(_trilha, -12.0) - menos_db, tempo)


func ligar_musica(sim: bool) -> void:
	musica_ligada = sim
	_aplicar_musica()
	var cf := ConfigFile.new()
	cf.load(ARQ_AJUSTES)
	cf.set_value("som", "musica", sim)
	cf.save(ARQ_AJUSTES)
	musica_mudou.emit()


## A perseguição tem música própria e cala a de fundo enquanto corre.
func calar_fundo(sim: bool) -> void:
	_fundo_calado = sim
	_aplicar_musica()


## Pausa em vez de emudecer um canal: na web, emudecer um canal calava tudo.
func _aplicar_musica() -> void:
	_musica.stream_paused = _fundo_calado or not musica_ligada
	for m in get_tree().get_nodes_in_group("musica"):
		m.stream_paused = not musica_ligada


## Botão pronto de ligar e desligar a música, para qualquer tela.
func botao_musica(tam := 10) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", tam)
	var pinta := func(): b.text = "Música: sim" if musica_ligada else "Música: não"
	pinta.call()
	b.pressed.connect(func(): ligar_musica(not musica_ligada))
	musica_mudou.connect(pinta)
	b.tree_exiting.connect(func(): musica_mudou.disconnect(pinta))
	return b


func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_M:
		ligar_musica(not musica_ligada)
		aviso("Música ligada" if musica_ligada else "Música desligada")


## Passo no piso dado: "madeira", "piso", "calcada", "asfalto" ou "poca". Cada um
## tem quatro variações e muda um pouco de tom, para não soar repetido.
func passo(piso: String, volume_db := 0.0) -> void:
	_vez_do_passo = (_vez_do_passo + 1 + randi() % 2) % 4
	som("pe_%s%d" % [piso, _vez_do_passo], volume_db)
	_players[posmod(_proximo_player - 1, _players.size())].pitch_scale = randf_range(0.94, 1.07)


func ambiente(chuva_db: float, musica := true) -> void:
	if not _chuva.playing:
		_chuva.play()
	_chuva.volume_db = chuva_db
	if musica and not _musica.playing:
		_musica.play()
		_aplicar_musica()


func _wav(a: PackedFloat32Array, taxa := 22050, loop := false) -> AudioStreamWAV:
	var b := PackedByteArray()
	b.resize(a.size() * 2)
	for i in a.size():
		b.encode_s16(i * 2, int(clampf(a[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = taxa
	w.stereo = false
	w.data = b
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = a.size()
	return w


func _tom(notas: Array, dur: float, forma := "seno", vol := 0.35) -> AudioStreamWAV:
	var taxa := 22050
	var n := int(dur * taxa)
	var a := PackedFloat32Array()
	for f in notas:
		for i in n:
			var t := float(i) / taxa
			var env := minf(1.0, i / 120.0) * exp(-4.0 * t / dur)
			var fase := fmod(t * float(f), 1.0)
			var v := sin(TAU * fase)
			if forma == "quadrada":
				v = 1.0 if fase < 0.5 else -1.0
				v *= 0.5
			a.append(v * env * vol)
	return _wav(a, taxa)


func _criar_sons() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	var taxa := 22050
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	# Chuva: ruído filtrado com cruzamento no fim para o loop não estalar.
	var n := taxa * 4
	var c := PackedFloat32Array()
	c.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var pingo := 0.0
	for i in n:
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.3
		lp2 += (lp - lp2) * 0.45
		if rng.randf() < 0.0012:
			pingo = rng.randf_range(0.15, 0.4)
		pingo *= 0.985
		c[i] = lp2 * 0.75 + pingo * sin(i * 0.9)
	var cruz := 3000
	for i in cruz:
		var k := float(i) / cruz
		c[i] = c[i] * k + c[n - cruz + i] * (1.0 - k)
	c.resize(n - cruz)
	_chuva = AudioStreamPlayer.new()
	_chuva.stream = _wav(c, taxa, true)
	add_child(_chuva)

	# Trilha: drone noir de 8 s com frequências que fecham ciclos inteiros.
	var m := PackedFloat32Array()
	var dur := 8.0
	m.resize(int(taxa * dur))
	for i in m.size():
		var t := float(i) / taxa
		var lfo1 := 0.6 + 0.4 * sin(TAU * 0.125 * t)
		var lfo2 := 0.5 + 0.5 * sin(TAU * 0.25 * t + 1.0)
		var v := sin(TAU * 55.0 * t) * 0.5 * lfo1
		v += sin(TAU * 82.5 * t) * 0.3 * lfo2
		v += sin(TAU * 131.25 * t) * 0.12 * (1.0 - lfo1 * 0.5)
		v += sin(TAU * 196.875 * t) * 0.05 * lfo2
		m[i] = v * 0.22
	var ajustes := ConfigFile.new()
	musica_ligada = ajustes.load(ARQ_AJUSTES) != OK or bool(ajustes.get_value("som", "musica", true))
	_musica = AudioStreamPlayer.new()
	_musica.stream = _wav(m, taxa, true)
	_musica.volume_db = -6.0
	# Se existir uma trilha em arquivo (ex.: feita no Gemini), ela substitui o drone.
	for caminho in ["res://assets/musica/fundo.ogg", "res://assets/musica/fundo.mp3"]:
		if ResourceLoader.exists(caminho):
			var trilha = load(caminho)
			trilha.loop = true
			_musica.stream = trilha
			_musica.volume_db = -12.0
			break
	add_child(_musica)

	_sons["blip"] = _tom([880], 0.05, "quadrada", 0.18)
	_sons["tecla"] = _tom([1500], 0.012, "quadrada", 0.08)
	_sons["acerto"] = _tom([660, 990], 0.08, "seno", 0.4)
	_sons["erro"] = _tom([220, 150], 0.11, "quadrada", 0.3)
	_sons["anotar"] = _tom([523, 659, 784], 0.07, "seno", 0.35)
	_sons["vitoria"] = _tom([523, 659, 784, 1046], 0.13, "seno", 0.4)
	_sons["gota"] = _tom([1750, 980], 0.03, "seno", 0.35)
	_sons["sino"] = _tom([1318, 1046, 880], 0.5, "seno", 0.28)
	var porta := PackedFloat32Array()
	var f := 0.0
	for i in int(taxa * 0.35):
		f += (rng.randf_range(-1.0, 1.0) - f) * 0.08
		porta.append(f * 2.0 * exp(-6.0 * i / (taxa * 0.35)))
	_sons["porta"] = _wav(porta, taxa)
	# Moto chegando: ronco que baixa de giro até morrer.
	var ronco := PackedFloat32Array()
	var fase := 0.0
	var dur_moto := 3.0
	for i in int(taxa * dur_moto):
		var k := float(i) / (taxa * dur_moto)
		fase += lerpf(62.0, 21.0, minf(1.0, k * 1.25)) / taxa
		var pulso := exp(-7.0 * fmod(fase, 1.0)) + 0.7 * exp(-7.0 * fmod(fase + 0.62, 1.0))
		var corpo := sin(TAU * fase * 2.0) * 0.45 + rng.randf_range(-1.0, 1.0) * 0.3
		ronco.append(corpo * pulso * minf(1.0, k * 6.0) * clampf((0.93 - k) * 9.0, 0.0, 1.0))
	_sons["moto"] = _wav(ronco, taxa)
	# Carro passando ou chegando: motor abafado que cresce e some.
	var motor := PackedFloat32Array()
	var fm := 0.0
	var abafado := 0.0
	for i in int(taxa * 2.6):
		var k := float(i) / (taxa * 2.6)
		fm += lerpf(38.0, 30.0, k) / taxa
		abafado += (rng.randf_range(-1.0, 1.0) - abafado) * 0.09
		motor.append((sin(TAU * fm) * 0.4 + sin(TAU * fm * 2.0) * 0.25 + abafado * 1.4) * sin(PI * k))
	_sons["motor"] = _wav(motor, taxa)
	# Passos: batida grave do sapato; no molhado, um chiado de água por cima.
	for nome in ["passo", "passo_molhado"]:
		var a := PackedFloat32Array()
		var g := 0.0
		for i in int(taxa * 0.13):
			var t := float(i) / taxa
			var r := rng.randf_range(-1.0, 1.0)
			g += (r - g) * 0.12
			var v := (sin(TAU * 95.0 * t) * 0.5 + g * 1.6) * exp(-48.0 * t)
			if nome == "passo_molhado":
				v += (r - g) * 0.3 * minf(1.0, t * 60.0) * exp(-30.0 * t)
			a.append(v)
		_sons[nome] = _wav(a, taxa)
	_criar_passos(taxa, rng)
	# latido (dois) e miado
	var au := PackedFloat32Array()
	var gato := PackedFloat32Array()
	var f1 := 0.0
	var f2 := 0.0
	for i in int(taxa * 0.42):
		var t := fmod(i / float(taxa), 0.21)
		f1 += TAU * (430.0 - 900.0 * t) / taxa
		var env := minf(1.0, t * 160.0) * exp(-22.0 * t)
		au.append((sin(f1) + 0.6 * sin(f1 * 2.0) + 0.4 * sin(f1 * 3.1) + rng.randf_range(-0.5, 0.5)) * 0.42 * env)
	for i in int(taxa * 0.62):
		var t := i / (taxa * 0.62)
		f2 += TAU * (520.0 + 330.0 * sin(PI * pow(t, 0.7)) - 90.0 * t) / taxa
		var boca := sin(PI * minf(1.0, t * 1.15))
		gato.append((sin(f2) * 0.5 + sin(f2 * 2.0) * 0.38 * boca + sin(f2 * 3.0) * 0.26 * boca + sin(f2 * 4.0) * 0.1) * 0.5 * pow(sin(PI * minf(1.0, t)), 0.6))
	_sons["latido"] = _wav(au, taxa)
	_sons["miado"] = _wav(gato, taxa)
	_sons["chute"] = _tom([95, 60], 0.09, "seno", 0.7)
	# Revoada: batidas de asa rápidas que se afastam.
	var asas := PackedFloat32Array()
	for i in int(taxa * 1.1):
		var q := i / float(taxa)
		var bate := pow(absf(sin(PI * 13.0 * q + sin(q * 9.0))), 6.0)
		asas.append(randf_range(-1, 1) * bate * 0.34 * (1.0 - q / 1.1) * minf(1.0, q * 30.0))
	_sons["asas"] = _wav(asas, taxa)
	# Rádio antigo procurando a estação.
	var chiado := PackedFloat32Array()
	var fc := 0.0
	for i in int(taxa * 1.5):
		var q := i / float(taxa)
		fc += (rng.randf_range(-1.0, 1.0) - fc) * (0.25 + 0.2 * sin(q * 7.0))
		chiado.append((fc * 0.8 + 0.16 * sin(TAU * (700.0 + 420.0 * sin(q * 5.0)) * q)) * 0.55 * minf(1.0, q * 12.0) * clampf((1.5 - q) * 3.0, 0.0, 1.0))
	_sons["chiado"] = _wav(chiado, taxa)
	_sons["lata"] = _tom([1870, 2430, 1540, 2110], 0.045, "quadrada", 0.16)
	_sons["telefone"] = _tom([440, 480, 440, 480, 440, 480], 0.09, "quadrada", 0.14)


## Pisada em dois tempos, como sapato de sola: o calcanhar e, logo depois, a ponta.
## [grave do calcanhar, quanto dura, estalo, chiado de água, segundo tempo]
func _criar_passos(taxa: int, rng: RandomNumberGenerator) -> void:
	var pisos := {
		"madeira": [118.0, 26.0, 0.35, 0.0, 0.62], "piso": [205.0, 48.0, 1.0, 0.0, 0.5],
		"calcada": [165.0, 44.0, 0.75, 0.22, 0.5], "asfalto": [130.0, 42.0, 0.5, 0.3, 0.45], "poca": [90.0, 30.0, 0.15, 1.0, 0.7],
	}
	for nome in pisos:
		var p: Array = pisos[nome]
		for v in 4:
			var a := PackedFloat32Array()
			var grave: float = p[0] * rng.randf_range(0.92, 1.1)
			var atraso := rng.randf_range(0.062, 0.085)
			var g := 0.0
			var m := 0.0
			var pico := 0.0
			for i in int(taxa * (0.34 if nome == "poca" else 0.24)):
				var t := float(i) / taxa
				var r := rng.randf_range(-1.0, 1.0)
				g += (r - g) * 0.16
				m += (r - m) * 0.5
				var x := 0.0
				for k in 2:
					var u := t - k * atraso
					if u < 0.0:
						continue
					var f: float = 1.0 if k == 0 else p[4]
					var bate := sin(TAU * grave * (1.0 + 0.25 * k) * u * (1.0 - u * 1.2)) * exp(-p[1] * u)
					var oco := sin(TAU * grave * 2.7 * u) * exp(-p[1] * 1.6 * u) * (0.45 if nome == "madeira" else 0.2)
					var estalo: float = (r - g) * exp(-190.0 * u) * p[2]
					x += (bate * 0.8 + oco + g * 1.1 * exp(-60.0 * u) + estalo) * f
				var agua: float = p[3]
				if agua > 0.0:
					x += (m - g) * agua * minf(1.0, t * 45.0) * exp(-(11.0 if nome == "poca" else 24.0) * t) * (0.7 + 0.3 * sin(t * 190.0 + v))
				pico = maxf(pico, absf(x))
				a.append(x)
			for i in a.size():
				a[i] *= 0.85 / pico * minf(1.0, (a.size() - i) / 200.0)
			_sons["pe_%s%d" % [nome, v]] = _wav(a, taxa)
