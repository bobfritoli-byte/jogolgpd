class_name Lupa
extends CanvasLayer
## Minigame da lupa: clicar nas partes que denunciam o golpe. Modelo "sms"
## (Caso 2, SMS falso) ou "escuta" (Caso 3, gravação de uma ligação).

signal concluido

const PISTAS := {
	"remetente": ["Remetente desconhecido",
		"É um número de celular comum. Avisos oficiais chegam pelos canais oficiais da empresa. Na dúvida, confirme por um canal que VOCÊ procurou."],
	"nome": ["Saber seu nome não prova nada",
		"Parece confiável porque usa seu nome completo. Mas, depois de um vazamento, o golpista TEM seu nome, CPF e telefone."],
	"urgencia": ["Pressa e ameaça",
		"\"Cancelado em 2 horas\" serve para você agir sem pensar. Depois de um vazamento, golpes assim aumentam."],
	"dados": ["Pedido de senha e cartão",
		"Empresa séria não pede senha nem dados do cartão por mensagem. Nunca informe isso por SMS, e-mail ou link."],
	"link": ["Link falso",
		"O endereço termina em \"atualiza-cadastro.xyz\": não é o site oficial. Não clique em links recebidos por mensagem, mesmo que pareçam convincentes."],
	"pix": ["Pagamento para desconhecido",
		"Antes de pagar, confirme quem recebe. Uma \"taxa\" por Pix para chave aleatória é típica de golpista se passando pela empresa."],
}
const NEUTROS := {
	"hora": "O horário da mensagem não diz nada sobre ela ser falsa ou verdadeira.",
	"marca": "Citar o nome da empresa é fácil para qualquer um, então isso sozinho não prova nada. Procure o que a mensagem PEDE a você.",
	"assinatura": "Uma assinatura qualquer não é prova de nada, nem para o bem nem para o mal.",
	"operadora": "Isso é só a barra de status do celular.",
}

## Pistas da gravação da ligação do falso suporte (Caso 3).
const PISTAS_ESCUTA := {
	"numero": ["Número externo e desconhecido",
		"A TI da clínica liga do ramal interno. Uma ligação de número externo dizendo ser \"do suporte\" já merece desconfiança: desligue e ligue você no ramal oficial."],
	"chefe": ["Usa o nome da chefia",
		"Citar o nome da coordenadora faz parecer autorizado. Nomes de chefes estão em redes sociais e vazamentos: isso não prova nada."],
	"urgencia": ["Medo e pressa",
		"\"Seu computador está sob ataque\" e \"o sistema vai cair\" servem para você agir sem pensar. Suporte de verdade segue o processo, mesmo com pressa."],
	"remoto": ["Pede para instalar acesso remoto",
		"Programa de acesso remoto dá ao outro lado o controle do computador. Nunca instale a pedido de quem ligou para você."],
	"codigo": ["Pede o código de verificação",
		"O código que chega por SMS é a segunda etapa da SUA conta. Quem tem o código entra como você. Nunca passe para ninguém, nem para \"o suporte\"."],
	"segredo": ["Pede segredo e pula o processo",
		"\"Não precisa abrir chamado nem avisar ninguém\" é para ninguém perceber. Todo atendimento de TI de verdade tem registro (chamado)."],
}
const NEUTROS_ESCUTA := {
	"duracao": "A data e a duração da ligação não dizem nada sobre ela ser golpe.",
	"marca": "Dizer o nome da empresa é fácil para qualquer um. Isso sozinho não prova nada: veja o que a pessoa PEDE.",
	"cordial": "Ser educado não é sinal de golpe nem de honestidade. Golpistas costumam ser muito simpáticos.",
	"central": "Isso é só o cabeçalho da gravação da central telefônica.",
}

var modelo := "sms"
var pistas: Dictionary = PISTAS
var neutros: Dictionary = NEUTROS
var categoria := "lupa"
var tema := "phishing"
## Configuração livre (casos por roteiro): titulo, instrucao, dica_inicial,
## cabecalho (lista de [id, texto]) e linhas (lista de [rotulo, id, texto]).
var config := {}
var achadas := {}
var erros := 0
var dicas := 0
var _hover := ""
var _com_dica := {}
var _dica := ""
var _cabecalho: RichTextLabel
var _mensagem: RichTextLabel
var _info_titulo: Label
var _info_texto: Label
var _contagem: Label
var _bt_fim: Button
var _bt_dica: Button


## Configura a lupa para a gravação da ligação (Caso 3).
func para_escuta() -> Lupa:
	modelo = "escuta"
	pistas = PISTAS_ESCUTA
	neutros = NEUTROS_ESCUTA
	categoria = "escuta"
	tema = "engenharia_social"
	return self


## Configura a lupa a partir de um roteiro (casos 4 em diante).
func para(cfg: Dictionary) -> Lupa:
	modelo = "custom"
	config = cfg
	pistas = cfg["pistas"]
	neutros = cfg["neutros"]
	categoria = cfg["cat"]
	tema = cfg.get("tema", "phishing")
	return self


func _ready() -> void:
	layer = 15
	var escuta := modelo != "sms"
	Jogo.bloquear()
	Jogo.esconder_aviso()
	_cursor_lupa()
	var fundo := ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.78)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	# celular
	var cel := Panel.new()
	cel.position = Vector2(12 if escuta else 40, 12)
	cel.size = Vector2(266 if escuta else 230, 336)
	var sc := Jogo.caixa(Color(0.06, 0.07, 0.09), Color(0.35, 0.37, 0.42), 3)
	sc.set_corner_radius_all(16)
	cel.add_theme_stylebox_override("panel", sc)
	add_child(cel)
	var tela := ColorRect.new()
	tela.color = Color(0.92, 0.93, 0.95)
	tela.position = Vector2(8, 16)
	tela.size = Vector2(cel.size.x - 16, 304)
	cel.add_child(tela)

	_cabecalho = _rich(Vector2(14, 18), Vector2(cel.size.x - 28, 58))
	cel.add_child(_cabecalho)
	var balao := Panel.new()
	var sb := Jogo.caixa(Color(0.82, 0.86, 0.9), Color(0.82, 0.86, 0.9))
	sb.set_corner_radius_all(10)
	balao.add_theme_stylebox_override("panel", sb)
	balao.position = Vector2(16, 82)
	balao.size = Vector2(cel.size.x - 34, 228)
	cel.add_child(balao)
	_mensagem = _rich(Vector2(24, 88), Vector2(cel.size.x - 48, 218))
	if escuta:
		_mensagem.add_theme_constant_override("paragraph_separation", 2)
		_mensagem.add_theme_font_size_override("normal_font_size", 9)
		_mensagem.add_theme_font_size_override("bold_font_size", 9)
	cel.add_child(_mensagem)

	# painel do detetive
	var painel := PanelContainer.new()
	painel.position = Vector2(286, 12)
	painel.custom_minimum_size = Vector2(342, 336)
	if escuta:
		painel.position.x = 290
		painel.custom_minimum_size.x = 338
	add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	painel.add_child(v)
	var t := Label.new()
	t.text = "LUPA DO DETETIVE"
	t.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	t.add_theme_font_size_override("font_size", 14)
	v.add_child(t)
	var instr := Label.new()
	instr.text = "Clique nas partes do SMS que denunciam o golpe. Cuidado: clicar no que é normal conta como erro."
	if escuta:
		t.text = "ESCUTA DO DETETIVE"
		instr.text = "Gravação da ligação de ontem para a recepção. Clique nas falas que denunciam o golpe. Clicar no que é normal conta como erro."
	if modelo == "custom":
		t.text = str(config.get("titulo", "LUPA DO DETETIVE"))
		instr.text = str(config.get("instrucao", "Clique nos trechos que denunciam o golpe. Clicar no que é normal conta como erro."))
	instr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instr.custom_minimum_size = Vector2(326, 0)
	instr.add_theme_font_size_override("font_size", 11)
	v.add_child(instr)
	_contagem = Label.new()
	_contagem.add_theme_color_override("font_color", Color(1, 0.85, 0.35))
	v.add_child(_contagem)
	var info := PanelContainer.new()
	info.add_theme_stylebox_override("panel", Jogo.caixa(Color(0.07, 0.09, 0.12), Color(0.25, 0.3, 0.35)))
	info.custom_minimum_size = Vector2(326, 150)
	v.add_child(info)
	var iv := VBoxContainer.new()
	info.add_child(iv)
	_info_titulo = Label.new()
	_info_titulo.text = "Dica"
	iv.add_child(_info_titulo)
	_info_texto = Label.new()
	_info_texto.text = "Leia a mensagem com calma. O que ela pede? Quem mandou? Para onde o link leva?"
	if escuta:
		_info_texto.text = "Quem ligou? De onde? O que a pessoa pediu? Que sentimento ela tentou provocar?"
	if modelo == "custom":
		_info_texto.text = str(config.get("dica_inicial", "Quem mandou? O que pede? Para onde leva? Que sentimento tenta provocar?"))
	_info_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_texto.custom_minimum_size = Vector2(310, 0)
	_info_texto.add_theme_font_size_override("font_size", 11)
	iv.add_child(_info_texto)
	var botoes := HBoxContainer.new()
	botoes.add_theme_constant_override("separation", 8)
	v.add_child(botoes)
	_bt_dica = Button.new()
	_bt_dica.text = "Pedir dica (-5)"
	_bt_dica.pressed.connect(_pedir_dica)
	botoes.add_child(_bt_dica)
	_bt_fim = Button.new()
	_bt_fim.text = "Concluir análise"
	_bt_fim.disabled = true
	_bt_fim.pressed.connect(_concluir)
	botoes.add_child(_bt_fim)
	_atualizar()


func _rich(pos: Vector2, tam: Vector2) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.meta_underlined = false
	r.scroll_active = false
	r.add_theme_constant_override("paragraph_separation", 6)
	r.position = pos
	r.size = tam
	r.add_theme_color_override("default_color", Color(0.1, 0.12, 0.15))
	r.add_theme_font_size_override("normal_font_size", 10)
	r.add_theme_font_size_override("bold_font_size", 11)
	r.meta_clicked.connect(_clicou)
	r.meta_hover_started.connect(func(m): _passou(str(m)))
	r.meta_hover_ended.connect(func(_m): _passou(""))
	return r


func _trecho(id: String, texto: String) -> String:
	var s := texto
	if achadas.has(id):
		s = "[bgcolor=#f2b8bd][color=#7a0f1c]%s[/color][/bgcolor]" % texto
	elif id == _dica:
		s = "[bgcolor=#f3e39a]%s[/bgcolor]" % texto
	elif id == _hover:
		s = "[bgcolor=#b9dfe6]%s[/bgcolor]" % texto
	return "[url=%s]%s[/url]" % [id, s]


func _atualizar() -> void:
	_contagem.text = "Pistas encontradas: %d/%d    Erros: %d" % [achadas.size(), pistas.size(), erros]
	if modelo == "custom":
		var cab: Array = config.get("cabecalho", [])
		var partes: Array = []
		for k in cab.size():
			var trecho := _trecho(cab[k][0], cab[k][1])
			partes.append(("[b]%s[/b]" % trecho) if k == 1 else ("[font_size=9]%s[/font_size]" % trecho))
		_cabecalho.text = "[center]" + "\n".join(partes) + "[/center]"
		var linhas: Array = []
		for l in config["linhas"]:
			var rot := str(l[0])
			linhas.append(("[b]%s[/b] " % rot if rot != "" else "") + _trecho(l[1], l[2]))
		_mensagem.text = "\n".join(linhas)
		return
	if modelo == "escuta":
		_cabecalho.text = "[font_size=9]%s[/font_size]\n[center][b]%s[/b]\n[font_size=9]%s[/font_size][/center]" % [
			_trecho("central", "CENTRAL · gravação · ramal 2101 (recepção)"),
			_trecho("numero", "(11) 3090-4417 · externo"),
			_trecho("duracao", "ontem, 22:41 · 6 min"),
		]
		_mensagem.text = "[b]Voz:[/b] %s\n[b]Voz:[/b] %s\n[b]Voz:[/b] %s\n[b]Voz:[/b] %s\n[b]Voz:[/b] %s\n[b]Voz:[/b] %s\n[b]Recepção:[/b] %s" % [
			_trecho("marca", "Boa noite, é o Rafael, do suporte de TI da Horizonte."),
			_trecho("chefe", "A Dra. Helena, sua coordenadora, mandou resolver hoje."),
			_trecho("urgencia", "Seu computador está sob ataque. Se não corrigir agora, o sistema cai."),
			_trecho("remoto", "Instala o programa do site acessofacil-suporte.com e me passa o número."),
			_trecho("codigo", "Chegou um código no seu celular? Me fala para validar seu usuário."),
			_trecho("segredo", "Não precisa abrir chamado nem avisar ninguém."),
			_trecho("cordial", "Tá bom. Obrigada, boa noite."),
		]
		return
	_cabecalho.text = "[font_size=9]%s[/font_size]\n[center][b]%s[/b]\n[font_size=9]SMS · %s[/font_size][/center]" % [
		_trecho("operadora", "Nova Tel 4G          23:47    62%"),
		_trecho("remetente", "+55 11 98472-3310"),
		_trecho("hora", "hoje, 23:47"),
	]
	_mensagem.text = "%s, %s.\n%s devido ao vazamento de dados.\n%s %s\n%s\n%s" % [
		_trecho("nome", "Olá, BEATRIZ SOUZA"),
		_trecho("marca", "aqui é a Horizonte Saúde"),
		_trecho("urgencia", "URGENTE: seu plano será CANCELADO em 2 horas"),
		_trecho("dados", "Para manter o atendimento, confirme seu CPF, a senha do aplicativo e os dados do cartão em:"),
		_trecho("link", "horizonte-saude.atualiza-cadastro.xyz/v"),
		_trecho("pix", "Depois, pague a taxa de reativação de R$ 89,90 via Pix para a chave 7f3a-91c2-e04b."),
		_trecho("assinatura", "Equipe Horizonte"),
	]


func _passou(id: String) -> void:
	if id != _hover:
		_hover = id
		_atualizar()


func _clicou(meta) -> void:
	var id := str(meta)
	if pistas.has(id):
		var p: Array = pistas[id]
		if not achadas.has(id):
			achadas[id] = true
			Jogo.som("acerto")
			Jogo.anotar(id, p[0], p[1], true)
			if _dica == id:
				_dica = ""
		_info(p[0], p[1], Color(0.5, 0.95, 0.6))
		if achadas.size() == pistas.size():
			_bt_fim.disabled = false
			_bt_dica.disabled = true
			_bt_fim.grab_focus()
			_info_texto.text += "\n\nVocê achou todos os sinais de golpe!"
			Jogo.som("vitoria")
	elif neutros.has(id):
		Jogo.responder("%s.neutro.%s" % [categoria, id], tema, false)
		erros += 1
		Jogo.som("erro")
		_info("Isso não é pista", neutros[id], Color(1, 0.6, 0.4))
	_atualizar()


func _info(titulo: String, texto: String, cor: Color) -> void:
	_info_titulo.text = titulo
	_info_titulo.add_theme_color_override("font_color", cor)
	_info_texto.text = texto


func _pedir_dica() -> void:
	for id in pistas:
		if not achadas.has(id):
			_dica = id
			_com_dica[id] = true
			dicas += 1
			Jogo.som("blip")
			_info("Dica", "Olhe o trecho destacado em amarelo. Por que ele é suspeito? Clique nele.", Color(1, 0.85, 0.35))
			_atualizar()
			return


func _concluir() -> void:
	Jogo.registrar(categoria, 10 * achadas.size() - 3 * erros - 5 * dicas)
	for id in pistas:
		Jogo.responder("%s.%s" % [categoria, id], tema, achadas.has(id) and not _com_dica.has(id))
	Input.set_custom_mouse_cursor(null)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)
	Jogo.som("blip")
	Jogo.liberar()
	concluido.emit()
	queue_free()


func _cursor_lupa() -> void:
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	var centro := Vector2(12, 12)
	for y in 32:
		for x in 32:
			var d := Vector2(x, y).distance_to(centro)
			if d >= 7.5 and d <= 10.5:
				img.set_pixel(x, y, Color(0.1, 0.1, 0.12) if d > 9.5 else Color(0.85, 0.95, 0.95))
			elif d < 7.5:
				img.set_pixel(x, y, Color(0.6, 0.85, 1.0, 0.18))
			var k := (x + y) / 2.0
			if x > 18 and y > 18 and absf(x - y) <= 2.5 and k < 30:
				img.set_pixel(x, y, Color(0.55, 0.15, 0.18))
	var tex := ImageTexture.create_from_image(img)
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_ARROW, centro)
	Input.set_custom_mouse_cursor(tex, Input.CURSOR_POINTING_HAND, centro)
