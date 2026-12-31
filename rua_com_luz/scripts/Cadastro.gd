extends Node2D
## Autocadastro: quem abre o link do jogo informa nome, de onde é e e-mail,
## aceita o aviso de privacidade e já pode jogar. Os dados vão para a API
## (deploy/api.py) e o id fica guardado no aparelho para as próximas vezes.

const AVISO_PADRAO := "Para participar, pedimos seu nome, de onde você é e seu e-mail. Eles servem só para registrar sua participação e suas notas neste treinamento. Não são vendidos nem usados para propaganda. Você pode pedir para ver, corrigir ou apagar seus dados à equipe responsável pelo treinamento."

var nome: LineEdit
var origem: LineEdit
var email: LineEdit
var aceite: CheckBox
var ranking: CheckBox
var entrar: Button
var estado: Label
var _janela: PanelContainer
var _aviso_texto: Label


func _ready() -> void:
	Jogo.ambiente(-8.0)
	var fundo := Abertura.new()
	add_child(fundo)

	var ui := CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	var painel := PanelContainer.new()
	painel.position = Vector2(300, 10)
	painel.visible = false
	painel.custom_minimum_size = Vector2(330, 0)
	ui.add_child(painel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	painel.add_child(v)

	var titulo := Label.new()
	titulo.text = "Ficha do investigador"
	titulo.add_theme_font_size_override("font_size", 16)
	titulo.add_theme_color_override("font_color", Color(0.75, 1.0, 0.97))
	v.add_child(titulo)
	var sub := Label.new()
	sub.text = "Preencha uma vez só para começar a investigar"
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color", Color(1, 0.5, 0.55))
	v.add_child(sub)

	nome = _campo(v, "Seu nome", "Como você quer aparecer no relatório", 80)
	origem = _campo(v, "De onde você é", "Empresa, unidade ou cidade", 80)
	email = _campo(v, "Seu e-mail", "nome@exemplo.com", 160)
	email.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS

	var linha := HBoxContainer.new()
	v.add_child(linha)
	aceite = CheckBox.new()
	aceite.text = "Li e concordo com o aviso de privacidade"
	aceite.add_theme_font_size_override("font_size", 10)
	Abertura.vestir_caixinha(aceite)
	linha.add_child(aceite)
	var ler := Button.new()
	ler.text = "Ler aviso"
	ler.add_theme_font_size_override("font_size", 10)
	ler.pressed.connect(_mostrar_aviso)
	linha.add_child(ler)
	ranking = CheckBox.new()
	ranking.text = "Quero aparecer com meu nome no ranking (opcional)"
	ranking.add_theme_font_size_override("font_size", 10)
	Abertura.vestir_caixinha(ranking)
	v.add_child(ranking)

	entrar = Button.new()
	entrar.text = "Entrar e jogar"
	entrar.add_theme_font_size_override("font_size", 14)
	Abertura.destacar(entrar)
	entrar.pressed.connect(_enviar)
	v.add_child(entrar)
	estado = Label.new()
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	estado.custom_minimum_size = Vector2(314, 0)
	estado.add_theme_font_size_override("font_size", 10)
	estado.add_theme_color_override("font_color", Color(1, 0.7, 0.55))
	v.add_child(estado)

	# quem só quer experimentar joga a perseguição sem informar nada
	var livre := Button.new()
	livre.text = "Só quero jogar a perseguição\n(sem cadastro)"
	livre.position = Vector2(56, 206)
	livre.visible = false
	livre.add_theme_font_size_override("font_size", 12)
	Abertura.destacar(livre)
	livre.pressed.connect(func():
		Jogo.som("blip")
		Perseguicao3D.veio_daqui = false
		Jogo.ir("res://cenas/Perseguicao.tscn"))
	ui.add_child(livre)
	fundo.pronto.connect(func(): livre.visible = true)
	if not DisplayServer.is_touchscreen_available():
		var livre_3d := Button.new()
		livre_3d.text = "Perseguição 3D (protótipo)"
		livre_3d.position = Vector2(56, 256)
		livre_3d.visible = false
		livre_3d.add_theme_font_size_override("font_size", 12)
		livre_3d.pressed.connect(func():
			Jogo.som("blip")
			Jogo.ir("res://cenas/Perseguicao3D.tscn"))
		ui.add_child(livre_3d)
		fundo.pronto.connect(func(): livre_3d.visible = true)

	for c in [nome, origem, email]:
		c.text_submitted.connect(func(_t): _proximo(c))

	_janela = PanelContainer.new()
	_janela.position = Vector2(80, 30)
	_janela.custom_minimum_size = Vector2(480, 0)
	_janela.visible = false
	ui.add_child(_janela)
	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 6)
	_janela.add_child(jv)
	var jt := Label.new()
	jt.text = "Aviso de privacidade"
	jt.add_theme_font_size_override("font_size", 14)
	jt.add_theme_color_override("font_color", Color(0.95, 0.45, 0.5))
	jv.add_child(jt)
	var rol := ScrollContainer.new()
	rol.custom_minimum_size = Vector2(464, 230)
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	jv.add_child(rol)
	_aviso_texto = Label.new()
	_aviso_texto.text = AVISO_PADRAO
	_aviso_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso_texto.custom_minimum_size = Vector2(450, 0)
	_aviso_texto.add_theme_font_size_override("font_size", 10)
	rol.add_child(_aviso_texto)
	var fechar := Button.new()
	fechar.text = "Entendi"
	fechar.pressed.connect(_fechar_aviso)
	jv.add_child(fechar)

	fundo.pronto.connect(func():
		Abertura.deslizar(painel)
		nome.grab_focus())
	_carregar_aviso()


func _campo(pai: Control, rotulo: String, dica: String, limite: int) -> LineEdit:
	var l := Label.new()
	l.text = rotulo
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", Color(0.6, 0.9, 0.88))
	pai.add_child(l)
	var e := LineEdit.new()
	e.placeholder_text = dica
	e.max_length = limite
	e.custom_minimum_size = Vector2(314, 24)
	e.add_theme_font_size_override("font_size", 12)
	Abertura.vestir_campo(e)
	pai.add_child(e)
	return e


func _proximo(c: LineEdit) -> void:
	if c == nome:
		origem.grab_focus()
	elif c == origem:
		email.grab_focus()
	else:
		_enviar()


func _carregar_aviso() -> void:
	var r: Dictionary = await Jogo.api(HTTPClient.METHOD_GET, "/api/aviso")
	var texto := str(r["dados"].get("texto", "")).strip_edges()
	if texto != "" and is_instance_valid(_aviso_texto):
		_aviso_texto.text = texto


func _mostrar_aviso() -> void:
	Jogo.som("blip")
	_janela.visible = true


func _fechar_aviso() -> void:
	Jogo.som("blip")
	_janela.visible = false
	aceite.grab_focus()


## Confere os campos; devolve a mensagem de erro ou "" se está tudo certo.
func validar() -> String:
	if nome.text.strip_edges().length() < 2:
		return "Digite seu nome."
	if origem.text.strip_edges().length() < 2:
		return "Diga de onde você é (empresa, unidade ou cidade)."
	var re := RegEx.create_from_string("^[^@\\s]+@[^@\\s]+\\.[^@\\s]{2,}$")
	if re.search(email.text.strip_edges()) == null:
		return "Confira o e-mail: ele precisa ter o formato nome@exemplo.com."
	if not aceite.button_pressed:
		return "Para jogar, leia e aceite o aviso de privacidade."
	return ""


func _enviar() -> void:
	var erro := validar()
	if erro != "":
		Jogo.som("erro")
		estado.text = erro
		return
	entrar.disabled = true
	estado.add_theme_color_override("font_color", Color(0.7, 0.9, 0.9))
	estado.text = "Enviando..."
	var dados := {
		"nome": nome.text.strip_edges(),
		"origem": origem.text.strip_edges(),
		"email": email.text.strip_edges().to_lower(),
		"aceite": true,
		"ranking": ranking.button_pressed,
	}
	var r: Dictionary = await Jogo.api(HTTPClient.METHOD_POST, "/api/cadastro", dados)
	entrar.disabled = false
	estado.add_theme_color_override("font_color", Color(1, 0.7, 0.55))
	if int(r["codigo"]) == 200 and str(r["dados"].get("id", "")) != "":
		dados.erase("aceite")
		dados["id"] = str(r["dados"]["id"])
		Jogo.participante = dados
		Jogo.melhores = {}
		Jogo.salvar_participante()
		Jogo.som("acerto")
		Jogo.ir("res://cenas/Titulo.tscn")
	elif int(r["codigo"]) == 0:
		Jogo.som("erro")
		estado.text = "Sem conexão com o servidor. Confira a internet e tente de novo."
	else:
		Jogo.som("erro")
		estado.text = str(r["dados"].get("erro", "Não foi possível cadastrar. Tente de novo."))
