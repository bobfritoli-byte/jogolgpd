class_name Fase
extends RefCounted
## O que toda fase do Modo História tem. Cada fase (Fase1.gd, Fase2.gd) diz quais
## são os lugares, os papéis, as falas e a ordem das coisas; quem move o mundo é
## Historia.gd.

var h: Historia
var etapa := 0
var pistas: Array = []
var conhece_rodgers := false
var caramelo := false             # já fez carinho: agora ele segue o detetive

# ---- o que cada fase preenche no _init
var numero := 1
var titulo := ""
var convite := ""
var papeis := {}
var total := 0
var fim := 0
var quadro := {}                  # o grafo da fase: centros, ligacoes, volta, caminho, conclusao
var salas: Array = []             # nomes dos interiores, iguais às funções da rua que os montam
var portas := {}                  # interior -> nome da porta na rua
var entradas := {}                # interior -> onde ele aparece ao entrar
var inicio: Array = []            # [posição, direção] na rua
var meias := {}                   # interior -> metade da largura em que se anda
var meias_camera := {}            # interior -> até onde a câmera desliza
var pisos := {}                   # interior -> som do passo
var chove := true
var ceu := [Color(0.045, 0.045, 0.11), Color(0.075, 0.075, 0.16), 0.013]  # fundo, névoa, densidade
var luz_geral := [Color(0.55, 0.56, 0.85), 0.72]
var luz_da_rua := "rua"           # ambiente das pessoas na rua (Boneco3D.AMBIENTES)
var som_da_rua := -16.0           # volume da chuva
var moto_em: Array = []           # [onde, para onde aponta] a moto estacionada
var frase_da_moto := "Minha moto. Velha e teimosa. Somos dois."
var longe := 190.0                # até onde a câmera enxerga
var pensar_em := {}               # onde ele se senta para pensar


func criar_rua() -> Quadra3D:
	return Quadra3D.new()


## Gente, bichos e objetos soltos da rua.
func enfeitar() -> void:
	pass


## A cada quadro, na rua: quem se mexe sozinho.
func mover(_dt: float, _quem: String) -> void:
	pass


## O mesmo, dentro de um interior: luzes que piscam, bichos, telas.
func mover_dentro(_dt: float, _casa: Quadra3D) -> void:
	pass


## Desenho por cima da tela: medidores da fase.
func desenhar(_ci: CanvasItem) -> void:
	pass


func ambiente_de(lugar: String) -> String:
	return luz_da_rua if lugar == "rua" else lugar


func trilha_de(_lugar: String) -> String:
	return "ultima_ficha"


func objetivo() -> String:
	return ""


func alvo(_lugar: String) -> Vector3:
	return Vector3.INF


func pontos(_lugar: String) -> Array:
	return []


func abertura() -> void:
	pass


func entrou(_lugar: String) -> void:
	pass


## O que vai para o arquivo além da etapa e das pistas.
func guardar() -> Dictionary:
	return {"caramelo": caramelo, "rodgers": conhece_rodgers}


func recuperar(ler: Callable) -> void:
	caramelo = ler.call("caramelo", false)
	conhece_rodgers = ler.call("rodgers", false)


# ---------------------------------------------------------------- ajudas para escrever a fase

## O caramelo segue o detetive desde a fase em que os dois se conheceram.
func _trazer_caramelo(quantas: int) -> void:
	var cf := ConfigFile.new()
	if cf.load(Historia.ARQ) == OK:
		for f in quantas:
			caramelo = caramelo or cf.get_value("fase%d" % (f + 1), "caramelo", false)


## lista: [[bicho, onde, para onde olha]]
func _soltar_bichos(lista: Array) -> void:
	for b in lista:
		var no := Node3D.new()
		no.position = b[1]
		h.rua.add_child(no)
		h.rua.sombra(no, 0.5)
		var f := Bicho3D.criar(b[0])
		no.add_child(f)
		f.ambiente(luz_da_rua)
		f.encarar(b[2])
		h._bichos[b[0]] = {"no": no, "fig": f, "v": 0.0, "casa": b[1], "medo": 0.0}


## lista: [[boneco, x, onde começa, de, até, sentido]], em metros ao longo da rua
func _soltar_passeio(lista: Array) -> void:
	for p in lista:
		var no := Node3D.new()
		h.rua.add_child(no)
		h.rua.sombra(no, 0.9)
		var fig := h._boneco(no, p[0])
		fig.ambiente(luz_da_rua)
		h._passeio.append({"no": no, "fig": fig, "x": p[1], "s": p[2], "de": p[3], "ate": p[4], "dir": p[5]})


func _mover_bichos_soltos(dt: float) -> void:
	h._mover_caramelo(dt)
	for b in h._bichos:
		if b != "caramelo":
			var g: Dictionary = h._bichos[b]
			g["fig"].mover(dt, 0.0, Vector3.ZERO, g["no"].position.distance_to(h.pos))
	h._ver_bichos()


func _papel(id: String, pos: Vector3, texto: String) -> Dictionary:
	return {"id": id, "img": id, "pos": pos, "texto": texto, "item": true, "acao": _examinar.bind(id)}


func _olhar(pos: Vector3, texto: String, falas: Array) -> Dictionary:
	return {"id": texto, "pos": pos, "texto": texto, "acao": func(): await _falar(falas.map(func(f): return ["Detetive", f]))}


func _falar(linhas: Array) -> void:
	await Jogo.dialogo.falar(linhas)


func _avancar(e: int) -> void:
	etapa = e
	h.hud.objetivo(objetivo())


func _examinar(id: String) -> void:
	await h.examinar(id)


func _pergunta(quem: String, p: String, opcoes: Array, certa: int, erro: Array) -> void:
	while true:
		var r: int = await Jogo.dialogo.escolher(quem, p, opcoes)
		if r == certa:
			Jogo.som("acerto")
			return
		Jogo.som("erro")
		await _falar([["Detetive", erro[r]]])


func _fazer_carinho() -> void:
	Jogo.som("latido", -4.0)
	await _falar([
		["Detetive", "Um caramelo. Toda rua do Brasil tem um."],
		["Detetive", "Sem coleira, sem cadastro, sem CPF. O único desta cidade que ninguém consegue vazar."],
		["Narrador", "Ele abanou o rabo. Pelo visto, você acaba de ganhar um parceiro."],
	])
	caramelo = true
