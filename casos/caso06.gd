extends RefCounted
## Caso 6 · A Segunda Via com Desconto (foco: beneficiário). Boleto falso do reajuste.


static func dados() -> Dictionary:
	return {
		"id": 6,
		"titulo": "Caso 6 · O Boleto do Reajuste",
		"foco": "Beneficiário do plano",
		"cenario": "casa",
		"cenario_opcoes": {"sofa_x": 560, "tv_x": 380},
		"largura": 760,
		"inicio_x": 120,
		"npcs": [{"nome": "Bia", "pasta": "recepcionista", "x": 520, "dir": "west"}],
		"intro": [
			["Narrador", "Dezembro. Época do reajuste dos planos de saúde, e da enxurrada de e-mails de cobrança."],
			["Detetive", "Bia achou um desconto \"imperdível\" na mensalidade da Horizonte Saúde. Pediu que eu desse uma olhada antes de pagar."],
		],
		"etapas": [
			{
				"x": 520, "rotulo": "Ver o e-mail com Bia", "objetivo": "Veja o e-mail da Bia", "npc": "Bia",
				"acoes": [
					["falar", [
						["Bia", "Olha que maravilha: 30% de desconto se eu quitar hoje. O e-mail tem até o meu número de contrato!"],
						["Detetive", "Desconto bom demais é o primeiro alarme. Vamos inspecionar o documento, linha por linha."],
					]],
					["examinar"],
					["lupa", {
						"cat": "lupa", "nome": "Inspeção do e-mail e do boleto", "tema": "pagamentos",
						"titulo": "INSPEÇÃO DE DOCUMENTO",
						"instrucao": "Confira remetente, valores, prazo, beneficiário e links. Clique no que denuncia o golpe.",
						"dica_inicial": "Quem mandou? Quem RECEBE o dinheiro? O endereço é o oficial? Por que tanta pressa?",
						"cabecalho": [["data", "Hoje, 08:12 · Caixa de entrada"], ["remetente", "financeiro@horizontesaude-boletos.com"], ["assunto", "Assunto: Reajuste 2027 · quite hoje com 30% OFF"]],
						"linhas": [
							["", "logo", "[ HORIZONTE SAÚDE ]"],
							["", "saudacao", "Olá, Beatriz Souza (contrato 448.120-3)."],
							["", "desconto", "Quitando a anuidade hoje, você ganha 30% de desconto exclusivo!"],
							["", "prazo", "Oferta válida somente até hoje, 18h."],
							["", "valor", "Valor da mensalidade: R$ 612,40."],
							["Boleto:", "beneficiario", "Beneficiário: PGF SOLUÇÕES DIGITAIS LTDA, CNPJ 47.***.***/0001-12"],
							["Pix:", "pix", "chave pagamentos.pgf@emailrapido.com"],
							["", "link", "2ª via: horizonte-saude.segunda-via.net/boleto"],
						],
						"pistas": {
							"remetente": ["Domínio que imita o oficial", "\"horizontesaude-boletos.com\" não é o domínio da operadora. Golpistas registram endereços parecidos."],
							"desconto": ["Desconto bom demais", "Desconto alto e \"exclusivo\" serve de isca. Operadora não faz campanha de quitação por e-mail avulso."],
							"prazo": ["Pressa para não conferir", "\"Só até hoje\" quer evitar que você compare com o app oficial."],
							"beneficiario": ["Beneficiário diferente", "O dinheiro iria para outra empresa. No boleto e no Pix, o beneficiário tem que ser a própria operadora, com o CNPJ do app oficial."],
							"pix": ["Chave Pix estranha", "Chave de e-mail genérico, sem relação com a operadora. Antes de confirmar um Pix, leia o nome de quem recebe."],
							"link": ["Link para site falso", "\"segunda-via.net\" não é o site oficial. Segunda via, só pelo app ou pelo site digitado por você."],
						},
						"neutros": {
							"data": "A data e a hora do e-mail não dizem nada sobre ele ser falso.",
							"logo": "Copiar um logotipo é fácil. Sozinho, ele não prova nada.",
							"saudacao": "Nome e contrato certos parecem confiáveis, mas podem ter vazado. Isso não prova nada: olhe o que o e-mail pede.",
							"assunto": "Reajuste em dezembro é comum; o assunto sozinho não é pista.",
							"valor": "O valor da mensalidade está igual ao do app. Golpistas copiam valores reais.",
						},
					}],
					["falar", [["Detetive", "Agora, a prova dos nove: abra o aplicativo oficial da Horizonte e compare."]]],
				],
			},
			{
				"x": 520, "rotulo": "Comparar com o app oficial", "objetivo": "Compare com o aplicativo oficial", "npc": "Bia",
				"acoes": [
					["falar", [
						["Narrador", "No app oficial: \"Beneficiário: HORIZONTE SAÚDE COOPERATIVA. Vencimento 10/01. Valor R$ 612,40. Nenhuma campanha de desconto ativa.\""],
						["Bia", "O beneficiário é outro! E não tem desconto nenhum..."],
					]],
					["quiz", {
						"quem": "Detetive", "cat": "quiz", "nome": "Perguntas sobre boletos e Pix", "tema": "pagamentos",
						"perguntas": [
							{
								"p": "Antes de pagar qualquer boleto ou Pix, o que conferir?",
								"o": ["Se o logotipo está bonito", "O nome e o CNPJ de quem recebe, comparando com o app ou site oficial", "Se o e-mail chegou na caixa de entrada e não no spam"],
								"c": 1,
								"e": "Quem recebe o dinheiro é a informação que o golpista não consegue disfarçar. Compare com o canal oficial.",
							},
							{
								"p": "A vizinha da Bia pagou um boleto assim ontem. O que ela faz?",
								"o": ["Nada: dinheiro pago não volta", "Avisar o banco na hora, registrar boletim de ocorrência e avisar a operadora pelo canal oficial", "Responder o e-mail pedindo o dinheiro de volta"],
								"c": 1,
								"e": "Quanto antes o banco souber, maior a chance de bloquear o valor. No Pix, o banco pode acionar o Mecanismo Especial de Devolução (MED).",
							},
							{
								"p": "Como o golpista sabia o número do contrato da Bia?",
								"o": ["É público, qualquer um consulta", "Provavelmente por um vazamento, e a operadora deve proteger esses dados e comunicar incidentes", "A própria Bia publicou"],
								"c": 1,
								"e": "Dados de contrato e de saúde devem ser protegidos pela operadora (LGPD, art. 46). Se vazaram, ela deve avaliar o risco e comunicar.",
								"t": "dados_pessoais",
							},
						],
					}],
					["anotar", "boleto", "Confira quem recebe o dinheiro", "Boleto e Pix: leia o nome e o CNPJ do beneficiário e compare com o app ou site oficial. Segunda via, só pelos canais oficiais. Desconto \"imperdível\" com prazo curto é isca."],
					["falar", [["Bia", "Vou pagar pelo app, como sempre. E avisar a operadora sobre esse e-mail."], ["Detetive", "Caso encerrado."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "A Horizonte Saúde derrubou o site falso com ajuda do registro de domínios e publicou no app: \"Não enviamos boletos com desconto por e-mail. Confira sempre o beneficiário\".",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons), nas orientações do Banco Central sobre o MED do Pix e na LGPD (art. 46). Empresas, pessoas e números são fictícios.",
	}
