class_name Mente
extends CanvasLayer
## O grafo das provas, montado na cabeça do detetive. Cada pista é um nó que sai
## da mente dele; a pessoa diz a quem ela se liga e a relação ganha nome. Com as
## pistas certas ligadas, o caminho do dado aparece sozinho.

signal fechou

## Os nós grandes: [nome, x, y, cor]
const CENTROS := {
	"agencia": ["Previdência", 92, 196, Color(0.45, 0.7, 1.0)],
	"acesso": ["conveniado07", 128, 94, Color(1.0, 0.82, 0.4)],
	"lista": ["A lista", 246, 72, Color(1.0, 0.6, 0.35)],
	"golpista": ["Voz no telefone", 394, 72, Color(1.0, 0.42, 0.75)],
	"lourdes": ["Dona Lourdes", 512, 94, Color(1.0, 0.68, 0.74)],
	"na": ["NA Cobranças", 548, 196, Color(0.95, 0.4, 0.4)],
}
## pista: [nome curto, centro certo, relação, o que se conclui]
const LIGACOES := {
	"bloco": ["Bilhete", "golpista", "já sabia tudo", "Ele tinha CPF, benefício e banco antes de ela abrir a boca."],
	"boleto": ["Boleto", "na", "pago à", "O dinheiro do remédio caiu na conta da NA Cobranças."],
	"extrato": ["Extrato", "lourdes", "descontado de", "Um empréstimo que ela nunca pediu sai do benefício dela todo mês."],
	"foto": ["Foto", "lourdes", "minha mãe", "Não é prova. É o motivo."],
	"remedio": ["Remédio", "lourdes", "faltou para", "O golpe tem preço, e quem paga é o coração dela."],
	"folheto": ["Folheto", "golpista", "isca do", "\"Não vá à agência\": ele precisa da vítima longe do canal oficial."],
	"cartaz": ["Vaga", "lista", "trabalha com", "Contratam gente para ligar. E entregam a lista pronta."],
	"tiao": ["Tião", "lista", "a tia está na", "Outra senhora, outro bairro, a mesma ligação. É uma lista."],
	"mural": ["Mural", "agencia", "aviso da", "A própria Previdência diz: não ligamos cobrando."],
	"rascunho": ["Rascunho", "agencia", "calado pela", "Sabiam do vazamento há quatro meses e não avisaram ninguém."],
	"postit": ["Senha", "acesso", "abre o", "Uma senha para todos: ninguém sabe quem entrou."],
	"cracha": ["Crachá", "acesso", "usa o", "Quem recebeu o boleto entra no sistema com esse mesmo acesso."],
}
## Onde cada prova fica, em volta do seu centro e sempre para fora.
const VOLTA := {
	"mural": Vector2(-54, -24), "rascunho": Vector2(-54, 28), "postit": Vector2(-58, 0), "cracha": Vector2(-26, -50),
	"cartaz": Vector2(-36, -42), "tiao": Vector2(36, -42), "bloco": Vector2(-36, -42), "folheto": Vector2(36, -42),
	"extrato": Vector2(-10, -52), "foto": Vector2(40, -42), "remedio": Vector2(68, 2), "boleto": Vector2(56, -8),
}
## O caminho do dado: [de, para, relação, pistas que provam]
const CAMINHO := [
	["agencia", "acesso", "liberou", ["postit"]],
	["acesso", "lista", "virou", ["cracha", "rascunho"]],
	["lista", "golpista", "chegou ao", ["bloco"]],
	["golpista", "lourdes", "enganou", ["bloco", "extrato"]],
	["lourdes", "na", "pagou a", ["boleto"]],
]

## Tudo o que muda de uma fase para outra, num pacote só.
const FASE1 := {"centros": CENTROS, "ligacoes": LIGACOES, "volta": VOLTA, "caminho": CAMINHO,
	"rotulos": {0: Vector2(34, 4), 4: Vector2(-34, 4)},
	"conclusao": "O dado saiu da Previdência por uma senha emprestada, virou lista, virou voz no telefone e terminou no bolso da NA Cobranças."}

var centros: Dictionary = CENTROS
var ligacoes: Dictionary = LIGACOES
var volta: Dictionary = VOLTA
var caminho: Array = CAMINHO
var rotulos := {}
var conclusao := ""
var feitas: Array = []            # pistas já ligadas
var pendentes: Array = []
var atual := ""
var completo := false
var _t := 0.0
var _idade := {}
var _legenda := ""
var _erro := 0.0
var _conclui := -1.0
var _saindo := false
var _pontos: Array = []
var _foco := 0
var _tela: Desenho
var _botao: Button
var _icones := {}


func abrir(pistas: Array, ja: Array, icone: Callable, quadro: Dictionary = FASE1) -> void:
	centros = quadro["centros"]
	ligacoes = quadro["ligacoes"]
	volta = quadro["volta"]
	caminho = quadro["caminho"]
	rotulos = quadro["rotulos"]
	conclusao = quadro["conclusao"]
	layer = 15
	Jogo.bloquear()
	feitas = ja.duplicate()
	for p in ligacoes:
		if pistas.has(p):
			_icones[p] = icone.call("porta_retrato" if p == "foto" else p) if not p in ["tiao", "cida"] else null
			if not feitas.has(p):
				pendentes.append(p)
	for p in feitas:
		_idade[p] = -9.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 46:
		_pontos.append([Vector2(rng.randf_range(0, 640), rng.randf_range(0, 290)), rng.randf_range(0.0, TAU), rng.randf_range(3.0, 9.0)])
	_tela = Desenho.new(_desenhar, 0.0, true)
	add_child(_tela)
	_botao = Button.new()
	_botao.focus_mode = Control.FOCUS_NONE
	_botao.add_theme_font_size_override("font_size", 12)
	_botao.size = Vector2(150, 28)
	_botao.position = Vector2(482, 324)
	_botao.text = "Abrir os olhos"
	_botao.pressed.connect(sair)
	add_child(_botao)
	_legenda = "Feche os olhos, velho. Uma prova de cada vez." if not pendentes.is_empty() else "Está tudo aqui. Toque numa prova para relembrar."
	await get_tree().create_timer(1.6).timeout
	if is_inside_tree():
		_proxima()


func _proxima() -> void:
	if pendentes.is_empty():
		atual = ""
		_fechar_conta()
		return
	atual = pendentes.pop_front()
	_idade[atual] = _t
	_legenda = "%s. A quem esta prova se liga?" % ligacoes[atual][0]
	Jogo.som("blip", -4.0)


func _lugar(c: String) -> Vector2:
	return Vector2(centros[c][1], centros[c][2]) + Vector2(sin(_t * 0.7 + centros[c][1]), cos(_t * 0.6 + centros[c][2])) * 2.0


func cabeca() -> Vector2:
	return Vector2(320, 196)


func _satelite(p: String) -> Vector2:
	return _lugar(ligacoes[p][1]) + volta[p]


func ligar(c: String) -> void:
	if atual == "" or _saindo:
		return
	if ligacoes[atual][1] != c:
		_erro = 0.5
		_legenda = ["Não. Essa ponta não fecha.", "Forçando a barra, velho. Olhe de novo.", "A Zaíra riria dessa."][randi() % 3]
		Jogo.som("erro", -6.0)
		return
	feitas.append(atual)
	_idade[atual] = _t
	_legenda = ligacoes[atual][3]
	atual = ""
	Jogo.som("acerto", -3.0)
	await get_tree().create_timer(1.9).timeout
	if is_inside_tree() and not _saindo and atual == "":
		_proxima()


func provado(passo: Array) -> bool:
	return passo[3].all(func(p): return feitas.has(p))


func _fechar_conta() -> void:
	completo = caminho.all(provado)
	if completo and _conclui < 0.0:
		_conclui = _t
		_legenda = conclusao
		Jogo.som("vitoria", -3.0)
	elif not completo:
		var faltam := ligacoes.size() - feitas.size()
		_legenda = "É o que eu tenho até agora. Ainda faltam provas lá fora (%d)." % faltam


func sair() -> void:
	if _saindo:
		return
	_saindo = true
	Jogo.som("blip")
	await create_tween().tween_property(_tela, "modulate:a", 0.0, 0.4).finished
	Jogo.liberar()
	fechou.emit()
	queue_free()


func _process(dt: float) -> void:
	_t += dt
	_erro = maxf(0.0, _erro - dt)
	if _tela:
		_tela.position.x = sin(_t * 70.0) * _erro * 8.0


func _input(ev: InputEvent) -> void:
	if _saindo or _tela == null:
		return
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = ev.position
		if _botao.get_rect().grow(4).has_point(p):
			return
		get_viewport().set_input_as_handled()
		var melhor := ""
		var perto := 46.0
		for c in centros:
			var d := _lugar(c).distance_to(p)
			if d < perto:
				perto = d
				melhor = c
		if atual != "" and melhor != "":
			ligar(melhor)
		elif atual == "":
			for f in feitas:
				if _satelite(f).distance_to(p) < 22.0:
					_legenda = ligacoes[f][3]
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.physical_keycode - KEY_1
		if k >= 0 and k < centros.size():
			get_viewport().set_input_as_handled()
			ligar(centros.keys()[k])
		elif ev.physical_keycode == KEY_ESCAPE:
			sair()


# ---------------------------------------------------------------- desenho

func _escrever(ci: CanvasItem, p: Vector2, txt: String, tam: int, c: Color, meio := true) -> void:
	var f := ThemeDB.fallback_font
	var w := f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var o := p - Vector2(w / 2.0 if meio else 0.0, 0)
	o.x = clampf(o.x, 4.0, 636.0 - w)
	ci.draw_string_outline(f, o, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 4, Color(0.03, 0.01, 0.07, 0.95 * c.a))
	ci.draw_string(f, o, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, c)


## Fio com um pulso de luz correndo por dentro, como num neurônio.
func _fio(ci: CanvasItem, a: Vector2, b: Vector2, c: Color, larg: float, quanto := 1.0, pulso := true) -> void:
	var m := (a + b) / 2.0 + (b - a).orthogonal() * 0.07
	var pts := PackedVector2Array()
	for i in 15:
		var k := quanto * i / 14.0
		pts.append(a.lerp(m, k).lerp(m.lerp(b, k), k))
	ci.draw_polyline(pts, Color(c, c.a * 0.25), larg + 4.0)
	ci.draw_polyline(pts, c, larg)
	if pulso and quanto >= 1.0:
		var k := fposmod(_t * 0.55 + a.x * 0.013, 1.0)
		var p := a.lerp(m, k).lerp(m.lerp(b, k), k)
		ci.draw_circle(p, larg + 2.5, Color(c, 0.35))
		ci.draw_circle(p, larg + 0.6, Color.WHITE)


func _bolha(ci: CanvasItem, p: Vector2, r: float, c: Color, aceso := 1.0) -> void:
	for i in 3:
		ci.draw_circle(p, r + 9.0 - i * 3.0, Color(c, 0.07 * aceso))
	ci.draw_circle(p, r, Color(c.darkened(0.72), 0.94))
	ci.draw_arc(p, r, 0, TAU, 30, Color(c, 0.95 * aceso), 1.6)


func _desenhar(ci: CanvasItem) -> void:
	var entra := smoothstep(0.0, 1.3, _t)
	ci.draw_rect(Rect2(-20, 0, 680, 360), Color(0.03, 0.01, 0.08, 0.66 * entra))
	# pensamentos soltos ao fundo
	var ps := []
	for q in _pontos:
		ps.append(q[0] + Vector2(cos(_t * 0.25 + q[1]), sin(_t * 0.3 + q[1])) * q[2])
	for i in ps.size():
		for j in range(i + 1, ps.size()):
			var d: float = ps[i].distance_to(ps[j])
			if d < 74.0:
				ci.draw_line(ps[i], ps[j], Color(0.55, 0.5, 1.0, (1.0 - d / 74.0) * 0.16 * entra), 1.0)
		ci.draw_circle(ps[i], 1.2, Color(0.7, 0.7, 1.0, 0.4 * entra))
	var cab := cabeca()
	# os centros nascem da cabeça
	var nomes := centros.keys()
	var pos := {}
	for i in nomes.size():
		var k := smoothstep(0.3 + i * 0.14, 1.2 + i * 0.14, _t)
		pos[nomes[i]] = cab.lerp(_lugar(nomes[i]), 1.0 - pow(1.0 - k, 3.0))
		ci.draw_line(cab, pos[nomes[i]], Color(0.7, 0.6, 1.0, 0.13 * k), 1.0)
	# caminho do dado
	var f := ThemeDB.fallback_font
	for i in caminho.size():
		var e: Array = caminho[i]
		if not provado(e):
			continue
		var quanto := 1.0
		if _conclui >= 0.0:
			quanto = clampf((_t - _conclui - i * 0.55) / 0.55, 0.0, 1.0)
		if quanto > 0.0:
			var c := Color(1.0, 0.84, 0.35, 1.0 if _conclui >= 0.0 else 0.45)
			_fio(ci, pos[e[0]], pos[e[1]], c, 2.6 if _conclui >= 0.0 else 1.2, quanto)
			if quanto >= 1.0:
				_escrever(ci, (pos[e[0]] + pos[e[1]]) / 2.0 + rotulos.get(i, Vector2(0, -12)), e[2], 10, Color(1.0, 0.9, 0.55))
	# provas ligadas
	for p in feitas:
		var c: String = ligacoes[p][1]
		var idade := _t - float(_idade.get(p, -9.0))
		var k := smoothstep(0.0, 0.6, idade)
		var onde: Vector2 = Vector2(320, 262).lerp(_satelite(p), 1.0 - pow(1.0 - k, 3.0))
		_fio(ci, onde, pos[c], Color(centros[c][3], 0.8), 1.2, k, false)
		_prova(ci, p, onde, 12.0, centros[c][3], idade < 2.0)
	for i in nomes.size():
		var c: Array = centros[nomes[i]]
		var chama := atual != "" and _t > 1.6
		_bolha(ci, pos[nomes[i]], 17.0 + (1.5 * sin(_t * 4.0) if chama else 0.0), c[3], 1.0 if chama else 0.8)
		ci.draw_string(f, pos[nomes[i]] + Vector2(-20, 5), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 13, c[3])
		_escrever(ci, pos[nomes[i]] + Vector2(0, 30), c[0], 11, Color.WHITE)
	# a prova da vez, saindo da testa dele
	if atual != "":
		var k := smoothstep(0.0, 0.7, _t - float(_idade[atual]))
		var onde := cab.lerp(Vector2(320, 118), 1.0 - pow(1.0 - k, 3.0)) + Vector2(0, sin(_t * 2.2) * 3.0)
		_fio(ci, cab, onde, Color(0.8, 0.7, 1.0, 0.8), 1.4, 1.0)
		_prova(ci, atual, onde, 22.0 * k, Color(0.9, 0.85, 1.0), true)
	# legenda
	ci.draw_rect(Rect2(0, 292, 640, 68), Color(0.03, 0.02, 0.07, 0.86 * entra))
	ci.draw_rect(Rect2(0, 292, 640, 1), Color(0.75, 0.55, 1.0, 0.7 * entra))
	ci.draw_multiline_string(f, Vector2(14, 311), _legenda, HORIZONTAL_ALIGNMENT_LEFT, 612 if _legenda.length() < 90 else 456, 13, 3, Color(0.93, 0.9, 1.0, entra))
	_escrever(ci, Vector2(14, 350), "Provas ligadas: %d de %d" % [feitas.size(), ligacoes.size()], 10, Color(1.0, 0.85, 0.5, entra), false)


func _prova(ci: CanvasItem, p: String, onde: Vector2, r: float, c: Color, destaque: bool) -> void:
	_bolha(ci, onde, r, c, 1.0 if destaque else 0.6)
	var im: Texture2D = _icones.get(p)
	if im:
		var t := im.get_size() * minf(1.0, r * 1.25 / maxf(im.get_width(), im.get_height())) * (1.0 if r < 15.0 else 1.05)
		ci.draw_texture_rect(im, Rect2(onde - t / 2.0, t), false)
	else:
		ci.draw_circle(onde + Vector2(0, -r * 0.2), r * 0.27, c)
		ci.draw_arc(onde + Vector2(0, r * 0.55), r * 0.45, PI, TAU, 14, c, 2.0)
	if destaque or r < 15.0:
		_escrever(ci, onde + Vector2(0, r + 9.0), ligacoes[p][0], 11 if r > 15.0 else 9, Color(1, 1, 1, 0.95 if destaque else 0.75))
