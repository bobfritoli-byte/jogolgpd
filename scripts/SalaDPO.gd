extends Cena
## Caso 3 · sala da encarregada de dados (Juliana): o plano de resposta ao
## incidente e a comunicação à ANPD e aos pacientes.

const LARGURA := 680.0
const CHAO := 300.0
const X_ESTANTE := 130.0
const X_QUADRO := 400.0
const X_JULIANA := 520.0


var juliana: Npc


func _ready() -> void:
	Jogo.ambiente(-16.0)
	add_child(Desenho.new(func(ci): Interior.chuva_de_dia(ci, Rect2(272, 146, 48, 114), 5), 0.0, true))
	Interior.sala(self, "juliana")
	Interior.movel(self, "juliana/estante", 78, CHAO + 1)
	Interior.movel(self, "juliana/estante", 132, CHAO + 1)
	Interior.movel(self, "juliana/cofre", 200, CHAO + 1)
	Interior.movel(self, "juliana/quadro", X_QUADRO - 66, 104, 1, true)
	Interior.movel(self, "juliana/diploma", 554, 140, 1, true)
	Interior.movel(self, "juliana/cachorro", 612, 132, 1, true)
	Interior.movel(self, "juliana/fragmentadora", 476, CHAO + 1)
	Interior.movel(self, "clinica/planta", 640, CHAO + 1)
	var textos := Desenho.new(_desenhar_textos)
	textos.z_index = 1
	add_child(textos)
	var clima := Atmosfera.new().montar_interior(Color(0.8, 0.78, 0.8))
	add_child(clima)
	clima.luz(Vector2(340, 90), Color(1.0, 0.95, 0.85), 260.0, 0.4, 0.0, 0.0)
	clima.luz(Vector2(296, 205), Color(0.8, 0.9, 1.0), 100.0, 0.4, 0.0, 0.0)
	clima.luz(Vector2(590, 225), Color(1.0, 0.85, 0.6), 110.0, 0.35, 0.0, 0.0)
	juliana = Npc.new().configurar("juliana", "west")
	juliana.position = Vector2(X_JULIANA, CHAO)
	juliana.z_index = 4
	juliana.alerta = true
	add_child(juliana)
	Interior.movel(self, "juliana/mesa", 544, CHAO + 2, 3)
	var tela := Desenho.new(func(ci): Interior.tela_ligada(ci, Rect2(577, CHAO - 58, 20, 11), 3))
	tela.z_index = 3
	tela.material = Atmosfera.sem_sombra()
	add_child(tela)

	preparar(LARGURA, 60.0, CHAO)
	adicionar(X_ESTANTE, 44.0, "Ver a estante", _ver_estante)
	adicionar(X_QUADRO, 50.0, "Ler o quadro branco", _ler_quadro)
	adicionar(X_JULIANA, 52.0, "Falar com Juliana", _falar_juliana, func(): return juliana.alerta)
	hud.objetivo("Fale com Juliana, a encarregada de dados")


func _ver_estante() -> void:
	detetive.olhar_para(X_ESTANTE)
	await Jogo.dialogo.falar([
		["Narrador", "Pastas na estante: \"LGPD\", \"Registro de incidentes\", \"Relatório de impacto (RIPD)\", \"Contratos com fornecedores\"."],
		["Detetive", "Organizada. Quem documenta bem responde rápido quando algo dá errado."],
	])


func _ler_quadro() -> void:
	await examinar_em(X_QUADRO)
	await Jogo.dialogo.falar([
		["Narrador", "No quadro branco, com a letra da Juliana: \"INCIDENTE: conter, investigar, registrar, avaliar o risco, comunicar, aprender.\""],
		["Narrador", "Num canto, circulado em vermelho: \"ANPD: 3 dias úteis!\""],
	])


func _falar_juliana() -> void:
	detetive.olhar_para(X_JULIANA)
	juliana.alerta = false
	await Jogo.dialogo.falar([
		["Juliana", "Detetive, obrigada por vir. A Íris já me passou tudo: acesso remoto, senha e código do plantonista, agenda de uns 300 pacientes aberta."],
		["Juliana", "Isso é um incidente de segurança com dados pessoais, e com dados de saúde. Vamos montar o plano de resposta juntos, na ordem certa."],
	])
	var plano := PlanoResposta.new()
	add_child(plano)
	await plano.concluido
	await Jogo.dialogo.falar([
		["Juliana", "Como a agenda tinha tipos de exame, há risco relevante para os pacientes: golpes, constrangimento, discriminação."],
		["Juliana", "Então a clínica comunica a ANPD e os pacientes afetados. Pelo regulamento da ANPD, o prazo é de 3 dias úteis."],
		["Juliana", "A carta aos pacientes diz o que aconteceu, quais dados foram afetados, os riscos, o que já fizemos e como falar comigo."],
		["Detetive", "E diz também que a clínica nunca liga pedindo senha, código ou pagamento. Os golpistas vão tentar usar essa agenda."],
		["Juliana", "Exatamente. E ninguém aqui vai ser punido por ter caído no golpe. Quem avisa rápido ajuda a clínica a se proteger."],
	])
	Jogo.anotar("culpa", "Errou? Avise rápido",
		"Qualquer pessoa pode cair num golpe bem feito. O que faz diferença é avisar logo a TI e a encarregada de dados. Esconder o erro dá tempo ao golpista.")
	await Jogo.dialogo.falar([
		["Detetive", "Caso encerrado. Hora de escrever o relatório."],
	])
	Jogo.som("vitoria")
	Jogo.ir("res://cenas/Relatorio.tscn")


# ---------------------------------------------------------------- desenho

## O que está escrito no quadro branco e no certificado.
func _desenhar_textos(ci: CanvasItem) -> void:
	var f := ThemeDB.fallback_font
	var o := Vector2(X_QUADRO - 66, 104)
	ci.draw_string(f, o + Vector2(10, 18), "INCIDENTE:", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.15, 0.25, 0.6))
	var linhas := ["1 conter", "2 investigar", "3 registrar", "4 avaliar risco", "5 comunicar"]
	for i in linhas.size():
		ci.draw_string(f, o + Vector2(12, 30 + i * 11), linhas[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.2, 0.2, 0.25))
	ci.draw_string(f, o + Vector2(78, 60), "ANPD 3d", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.8, 0.1, 0.15))
	ci.draw_arc(o + Vector2(98, 57), 23, 0, TAU, 24, Color(0.8, 0.1, 0.15), 1.0)
	ci.draw_string(f, Vector2(554, 157), "LGPD", HORIZONTAL_ALIGNMENT_CENTER, 43, 8, Color(0.4, 0.3, 0.1))
	ci.draw_circle(Vector2(576, 164), 2.5, Color(0.85, 0.65, 0.2))
