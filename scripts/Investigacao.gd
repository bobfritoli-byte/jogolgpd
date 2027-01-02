extends Cena
## Cena genérica dos casos por roteiro (res://casos/casoNN.gd): monta o
## cenário, os personagens e executa as etapas na ordem.
##
## Cada etapa: x, raio, rotulo, objetivo, npc (opcional) e acoes. Ações:
##   ["falar", [[quem, texto], ...]]     ["examinar"]
##   ["lupa", cfg]  ["ligacao", cfg]  ["quiz", cfg]  ["ordem", cfg]
##   ["anotar", id, titulo, texto]       ["olhar", npc, direcao]   ["som", nome]
##   ["taxi", npc, x]: um táxi leva o personagem   ["entrar"]: entra na farmácia
##   ["encerrar_video"]: a TV da diretoria mostra que a chamada acabou
## (táxi e farmácia só no cenário "quarteirao"; lá, o x de dentro da farmácia
## é FARMACIA_X mais a posição na sala)

const CHAO := 300.0

var d: Dictionary
var npcs := {}
var etapa := 0
var largura := 760.0
const FARMACIA_X := 2400.0
var _rua: Quarteirao
var _farmacia: Farmacia
var _diretoria: Diretoria


func _ready() -> void:
	d = Jogo.dados_caso()
	largura = float(d.get("largura", 760))
	Jogo.ambiente(float(d.get("chuva_db", -12.0)))
	_montar_cenario(str(d.get("cenario", "casa")))
	for n in d.get("npcs", []):
		var npc := Npc.new().configurar(n["pasta"], n.get("dir", "west"))
		npc.position = Vector2(float(n["x"]), CHAO)
		npc.z_index = 4
		add_child(npc)
		npcs[n["nome"]] = npc
	preparar(largura, float(d.get("inicio_x", 70)), CHAO)
	detetive.molhado = _rua != null
	for e in d.get("extras", []):
		adicionar(float(e["x"]), float(e.get("raio", 40)), e["rotulo"], _extra.bind(e))
	var etapas: Array = d["etapas"]
	for i in etapas.size():
		var et: Dictionary = etapas[i]
		adicionar(float(et["x"]), float(et.get("raio", 48)), et["rotulo"], _executar.bind(i), _disponivel.bind(i))
	_preparar_etapa()
	if d.has("intro"):
		await get_tree().create_timer(0.6).timeout
		await Jogo.dialogo.falar(d["intro"])


func _disponivel(i: int) -> bool:
	return etapa == i


func _preparar_etapa() -> void:
	var etapas: Array = d["etapas"]
	if etapa >= etapas.size():
		return
	var et: Dictionary = etapas[etapa]
	hud.objetivo(str(et.get("objetivo", et["rotulo"])))
	if et.has("npc") and npcs.has(et["npc"]):
		npcs[et["npc"]].alerta = true


func _extra(e: Dictionary) -> void:
	detetive.olhar_para(float(e["x"]))
	if e.get("examinar", false):
		await examinar_em(float(e["x"]))
	await Jogo.dialogo.falar(e["falas"])


func _executar(i: int) -> void:
	var et: Dictionary = d["etapas"][i]
	if et.has("npc") and npcs.has(et["npc"]):
		npcs[et["npc"]].alerta = false
	detetive.olhar_para(float(et["x"]))
	for a in et["acoes"]:
		await _acao(a, float(et["x"]))
	etapa = i + 1
	if etapa < d["etapas"].size():
		_preparar_etapa()
	else:
		Jogo.som("vitoria")
		Jogo.ir("res://cenas/Relatorio.tscn")


func _acao(a: Array, x: float) -> void:
	match str(a[0]):
		"falar":
			await Jogo.dialogo.falar(a[1])
		"examinar":
			await examinar_em(x)
		"taxi":
			if _rua and npcs.has(a[1]):
				Jogo.bloquear()
				detetive.olhar_para(float(a[2]))
				await _rua.taxi(npcs[a[1]], float(a[2]))
				Jogo.liberar()
		"encerrar_video":
			if _diretoria:
				_diretoria.encerrada = true
				Jogo.som("erro", -8.0)
		"entrar":
			await _entrar_farmacia()
		"som":
			Jogo.som(a[1])
		"olhar":
			if npcs.has(a[1]):
				npcs[a[1]].olhar(a[2])
		"anotar":
			Jogo.anotar(a[1], a[2], a[3])
		"lupa":
			var l := Lupa.new().para(a[1])
			add_child(l)
			await l.concluido
		"ligacao":
			var cfg: Dictionary = a[1]
			if not cfg.has("notas"):
				cfg["notas"] = []
			var lig := Ligacao.new()
			lig.rodadas = cfg["rodadas"]
			lig.categoria = cfg["cat"]
			lig.tema = cfg.get("tema", "engenharia_social")
			lig.config = cfg
			add_child(lig)
			await lig.concluido
		"quiz":
			var q: Dictionary = a[1]
			await Jogo.quiz(q["quem"], q["perguntas"], q["cat"], q.get("tema", "geral"))
		"ordem":
			var cfg: Dictionary = a[1]
			if not cfg.has("notas"):
				cfg["notas"] = []
			var p := PlanoResposta.new()
			p.passos = cfg["passos"]
			p.armadilhas_lista = cfg.get("armadilhas", [])
			p.categoria = cfg["cat"]
			p.tema = cfg.get("tema", "resposta_incidente")
			p.config = cfg
			add_child(p)
			await p.concluido


## Escurece, leva o detetive e a câmera para dentro da farmácia e clareia.
func _entrar_farmacia() -> void:
	Jogo.bloquear()
	Jogo.som("porta")
	var camada := CanvasLayer.new()
	camada.layer = 90
	add_child(camada)
	var preto := ColorRect.new()
	preto.color = Color(0, 0, 0, 0)
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	camada.add_child(preto)
	var tw := create_tween()
	tw.tween_property(preto, "color:a", 1.0, 0.3)
	await tw.finished
	_rua.pausar()
	_rua.clima.relampagos = false
	_rua.clima.definir_base(Farmacia.LUZ)
	_farmacia.acender(_rua.clima)
	Jogo.ambiente(-18.0)
	detetive.molhado = false
	detetive.limite_min = FARMACIA_X + 24.0
	detetive.limite_max = FARMACIA_X + Farmacia.LARGURA - 24.0
	detetive.position.x = FARMACIA_X + Farmacia.X_ENTRADA
	camera.limit_right = int(FARMACIA_X + Farmacia.LARGURA)
	camera.limit_left = int(FARMACIA_X)
	camera.position.x = 0.0
	camera.reset_smoothing()
	tw = create_tween()
	tw.tween_interval(0.15)
	tw.tween_property(preto, "color:a", 0.0, 0.35)
	await tw.finished
	camada.queue_free()
	Jogo.liberar()


# ---------------------------------------------------------------- cenário

func _montar_cenario(nome: String) -> void:
	var opcoes: Dictionary = d.get("cenario_opcoes", {})
	match nome:
		"rua":
			add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0), 1.0))
			add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 31, -20, largura * 0.6 + 400, 250, 70, 190, Color(0.07, 0.07, 0.14), Color(0.95, 0.7, 0.45, 0.45), 0.18), 0.85))
			add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 47, -20, largura * 0.8 + 300, 270, 60, 150, Color(0.1, 0.1, 0.18), Color(0.95, 0.75, 0.5, 0.6), 0.22), 0.6))
			add_child(Desenho.new(func(ci): Ambientes.rua(ci, largura, CHAO, opcoes), 0.0, true))
			var camada := CanvasLayer.new()
			camada.layer = 2
			add_child(camada)
			camada.add_child(Chuva.new())
		"quarteirao":
			_rua = Quarteirao.new().montar(CHAO, float(opcoes.get("ponto_x", 300)))
			add_child(_rua)
			_farmacia = Farmacia.new()
			_farmacia.position.x = FARMACIA_X
			add_child(_farmacia)
		"hospital":
			add_child(Desenho.new(func(ci): Ambientes.hospital(ci, largura, CHAO, opcoes), 0.0, true))
		"diretoria":
			_diretoria = Diretoria.new()
			add_child(_diretoria)
		_:
			add_child(Desenho.new(func(ci): Ambientes.casa(ci, largura, CHAO, opcoes), 0.0, true))
	for n in d.get("letreiros", []):
		var neon := Neon.new(n[0], Color(n[1]), int(n[2]), true, false)
		neon.position = Vector2(float(n[3]), float(n[4]))
		add_child(neon)
