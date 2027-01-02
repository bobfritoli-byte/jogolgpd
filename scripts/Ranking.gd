extends Node2D
## Ranking dos detetives: percentual de acertos de primeira, casos resolvidos e pontos.
## Quem não aceitou aparecer pelo nome é mostrado como "Detetive anônimo".

var _lista: VBoxContainer
var _estado: Label
var _voce: Label


func _ready() -> void:
	add_child(Desenho.new(func(ci): Cenarios.ceu(ci, 640.0)))
	add_child(Desenho.new(func(ci): Cenarios.silhuetas(ci, 23, -20, 660, 300, 60, 170, Color(0.1, 0.1, 0.18), Color(0.95, 0.75, 0.5, 0.6), 0.22)))
	add_child(Chuva.new())
	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var painel := PanelContainer.new()
	painel.position = Vector2(40, 8)
	painel.custom_minimum_size = Vector2(560, 344)
	ui.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	painel.add_child(v)
	var t := Label.new()
	t.text = "RANKING DOS DETETIVES"
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 15)
	v.add_child(t)
	var sub := Label.new()
	sub.text = "Ordem: total de acertos de primeira (1ª tentativa de cada caso), depois % de acertos e casos resolvidos."
	sub.add_theme_font_size_override("font_size", 9)
	sub.add_theme_color_override("font_color", Color(0.6, 0.65, 0.7))
	v.add_child(sub)
	v.add_child(_linha(["#", "Detetive", "De onde", "Acertos", "%", "Casos"], Color(0.6, 0.9, 0.88), 10))
	var rol := ScrollContainer.new()
	rol.custom_minimum_size = Vector2(544, 222 if Jogo.participante.has("id") else 190)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(rol)
	_lista = VBoxContainer.new()
	_lista.add_theme_constant_override("separation", 2)
	rol.add_child(_lista)
	_estado = Label.new()
	_estado.text = "Carregando..."
	_estado.add_theme_font_size_override("font_size", 11)
	_lista.add_child(_estado)
	_voce = Label.new()
	_voce.add_theme_font_size_override("font_size", 11)
	_voce.add_theme_color_override("font_color", Color(1, 0.85, 0.35))
	v.add_child(_voce)
	if not Jogo.participante.has("id"):
		_voce.text = "Para aparecer aqui, faça sua ficha. Vale a partir do próximo caso que você resolver."
		var ficha := Button.new()
		ficha.text = "Quero participar do ranking"
		ficha.pressed.connect(func():
			Jogo.som("blip")
			Jogo.ir("res://cenas/Cadastro.tscn"))
		v.add_child(ficha)
	var voltar := Button.new()
	voltar.text = "Voltar ao menu"
	voltar.pressed.connect(_voltar)
	v.add_child(voltar)
	voltar.call_deferred("grab_focus")
	_carregar()


func _linha(cols: Array, cor: Color, tam := 11) -> HBoxContainer:
	var h := HBoxContainer.new()
	var larguras := [30, 160, 160, 70, 60, 50]
	for i in cols.size():
		var l := Label.new()
		l.text = str(cols[i])
		l.custom_minimum_size = Vector2(larguras[i], 0)
		l.clip_text = true
		l.add_theme_font_size_override("font_size", tam)
		l.add_theme_color_override("font_color", cor)
		h.add_child(l)
	return h


func _carregar() -> void:
	var rota := "/api/ranking"
	if Jogo.participante.has("id"):
		rota += "?id=" + str(Jogo.participante["id"]).uri_encode()
	var r: Dictionary = await Jogo.api(HTTPClient.METHOD_GET, rota)
	if not is_instance_valid(_estado):
		return
	if int(r["codigo"]) != 200:
		_estado.text = "Não foi possível carregar o ranking (sem conexão com o servidor)."
		return
	_estado.queue_free()
	var lista: Array = r["dados"].get("ranking", [])
	if lista.is_empty():
		var l := Label.new()
		l.text = "Ninguém resolveu um caso ainda. Seja o primeiro!"
		_lista.add_child(l)
	for p in lista:
		var cor := Color(0.88, 0.93, 0.95)
		if p.get("voce", false):
			cor = Color(1, 0.85, 0.35)
		_lista.add_child(_linha([p["pos"], p["nome"], p["origem"], int(p["acertos"]), "%d%%" % int(p["pct"]), p["casos"]], cor))
	var eu: Dictionary = r["dados"].get("voce", {})
	if not eu.is_empty():
		_voce.text = "Sua posição: %dº de %d · %d acertos de primeira (%d%%) · %d caso(s)" % [int(eu["pos"]), int(r["dados"].get("total", 0)), int(eu["acertos"]), int(eu["pct"]), int(eu["casos"])]


func _voltar() -> void:
	Jogo.som("blip")
	Jogo.ir("res://cenas/Titulo.tscn")
