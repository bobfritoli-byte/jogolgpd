extends RefCounted
## Caso 11 · O Diretor na Videochamada (IA: deepfake de vídeo).


static func dados() -> Dictionary:
	return {
		"id": 11,
		"titulo": "Caso 11 · O Diretor Deepfake (IA)",
		"foco": "Golpes com IA: deepfake em vídeo",
		"cenario": "diretoria",
		"cenario_opcoes": {"mesa_x": 500},
		"largura": 760,
		"inicio_x": 90,
		"chuva_db": -14.0,
		"npcs": [
			{"nome": "Juliana", "pasta": "juliana", "x": 470, "dir": "east"},
			{"nome": "Íris", "pasta": "informante", "x": 700, "dir": "west"},
		],
		"intro": [
			["Narrador", "Sede da Horizonte Saúde, 17h20 de uma sexta-feira."],
			["Detetive", "A Juliana me chamou com urgência: \"Preciso de uma segunda opinião. Agora.\""],
		],
		"extras": [
			{"x": 300, "rotulo": "Olhar pela janela", "falas": [["Narrador", "A chuva lava a cidade. Lá embaixo, o trânsito de sexta parado."]]},
		],
		"etapas": [
			{
				"x": 470, "rotulo": "Falar com Juliana", "objetivo": "Fale com Juliana", "npc": "Juliana",
				"acoes": [
					["falar", [
						["Juliana", "O diretor-geral, Dr. Augusto, me chamou numa videochamada. É ele, a cara dele, a voz dele."],
						["Juliana", "Mas o pedido é estranho. Gravei a conversa e anotei o que vi. Me ajuda a analisar?"],
					]],
					["examinar"],
					["lupa", {
						"cat": "lupa", "nome": "Lupa: sinais de deepfake na videochamada", "tema": "ia_deepfake",
						"titulo": "LUPA NA VIDEOCHAMADA",
						"instrucao": "Analise a imagem e as falas. Clique no que denuncia o golpe. Clicar no que é normal conta como erro.",
						"dica_inicial": "Repare na imagem (boca, olhos, rosto) e no pedido: o canal, o destino dos dados, o sigilo e a pressa.",
						"cabecalho": [["app", "Videochamada · aplicativo pessoal"], ["contato", "Dr. Augusto Prado (diretor-geral)"], ["conta", "conta criada hoje · não está na agenda"]],
						"linhas": [
							["Augusto:", "saudacao", "Boa tarde, Juliana, tudo bem por aí?"],
							["Imagem:", "gravata", "terno e gravata azul, como nas fotos do site."],
							["Imagem:", "labios", "a boca não acompanha a voz em algumas palavras."],
							["Imagem:", "rosto", "ele quase não pisca, e o contorno do rosto \"derrete\" quando vira de lado."],
							["Augusto:", "dados", "Preciso da planilha completa de pacientes do convênio, com diagnósticos."],
							["Augusto:", "email", "Mande para o auditor: auditoria.horizonte@gmail.com."],
							["Augusto:", "urgencia", "A ANPD exige até as 18h, senão seremos multados."],
							["Augusto:", "sigilo", "É confidencial: não comente nem com o jurídico."],
						],
						"pistas": {
							"conta": ["Canal fora do padrão", "Conta nova em aplicativo pessoal, fora da agenda. A diretoria usa os canais corporativos. Contato por canal novo merece confirmação."],
							"labios": ["Boca fora de sincronia", "Lábios que não acompanham a fala são um sinal comum de vídeo gerado ou alterado por IA. Mas deepfakes melhoram rápido: não dependa só disso."],
							"rosto": ["Rosto artificial", "Piscar pouco, bordas do rosto borradas ou \"derretendo\" ao virar são falhas típicas de deepfake."],
							"dados": ["Pedido de dados em excesso", "Planilha completa com diagnósticos é muito mais do que qualquer auditoria precisa. A LGPD manda usar o mínimo necessário."],
							"email": ["Destino externo", "Dados de pacientes para um e-mail gratuito, fora da empresa? Nunca. Auditoria real usa canal oficial e seguro."],
							"urgencia": ["Autoridade e pressa", "Usar a ANPD e um prazo de minutos é pressão. A ANPD não pede planilha de pacientes por e-mail de diretor."],
							"sigilo": ["Pedido de segredo", "\"Não comente com o jurídico\" afasta justamente quem descobriria o golpe."],
						},
						"neutros": {
							"app": "O nome do aplicativo sozinho não diz nada. O problema é a conta nova, fora do padrão.",
							"contato": "Qualquer um pode colocar esse nome no perfil. O nome não prova nada.",
							"saudacao": "Uma saudação simpática não é sinal de golpe nem de verdade.",
							"gravata": "Roupa igual à das fotos públicas não prova nada: o deepfake é feito justamente com essas fotos.",
						},
					}],
					["falar", [["Juliana", "Sete sinais. Mas e se fosse ele mesmo? Como eu confirmo sem parecer desrespeitosa?"]]],
				],
			},
			{
				"x": 470, "rotulo": "Decidir com Juliana", "objetivo": "Monte com Juliana a verificação", "npc": "Juliana",
				"acoes": [
					["ordem", {
						"cat": "plano", "nome": "Verificar antes de agir", "tema": "ia_deepfake",
						"titulo": "VERIFICAR ANTES DE AGIR", "mesa": "Cartas na mesa da Juliana",
						"instrucao": "Monte o protocolo de verificação na ordem certa. Cuidado com as armadilhas!",
						"passos": [
							["Encerrar a chamada sem enviar nada", "Nada sai antes da confirmação. Diretor de verdade entende."],
							["Ligar para o diretor no número que já está na agenda", "Retorno por canal conhecido derruba qualquer deepfake."],
							["Confirmar o pedido por canal oficial, com registro", "Pedido incomum de dados exige protocolo: e-mail corporativo, chamado ou ofício."],
							["Registrar a tentativa como incidente de segurança", "Mesmo sem vazamento, a tentativa mostra que a empresa é alvo e ajuda a prevenir a próxima."],
							["Alertar a diretoria e as equipes sobre o deepfake", "Se tentaram com a Juliana, vão tentar com o financeiro e o RH."],
						],
						"armadilhas": [
							["Mandar só parte da planilha para ganhar tempo", "Qualquer parte já é vazamento de dados de saúde."],
							["Perguntar na própria chamada se é ele mesmo", "O golpista vai dizer que sim. A confirmação precisa vir de outro canal."],
							["Mandar a planilha num arquivo com senha", "Senha no arquivo não muda o fato de entregar dados a um desconhecido."],
						],
					}],
					["falar", [
						["Narrador", "Juliana liga para o celular do Dr. Augusto que está na agenda. Ele atende de um congresso em outro estado."],
						["Narrador", "Dr. Augusto: \"Videochamada? Eu passei a tarde em palestras. Não pedi planilha nenhuma!\""],
					]],
					["anotar", "deepfake", "Vídeo e voz podem ser falsos", "Com IA, golpistas imitam rosto e voz em videochamadas. Pedido incomum de dados ou dinheiro, mesmo de um chefe: encerre, ligue de volta pelo contato conhecido e confirme por canal oficial."],
				],
			},
			{
				"x": 700, "rotulo": "Falar com Íris", "objetivo": "Converse com Íris sobre o que aconteceu »", "npc": "Íris",
				"acoes": [
					["falar", [["Íris", "Já bloqueei o e-mail do \"auditor\". Agora, vamos garantir que todos aprendam com isso."]]],
					["quiz", {
						"quem": "Íris", "cat": "quiz", "nome": "Perguntas sobre deepfake e dados", "tema": "ia_deepfake",
						"perguntas": [
							{
								"p": "Qual regra protege a empresa contra pedidos falsos de chefes?",
								"o": ["Obedecer rápido a quem tem cargo alto", "Dupla verificação: pedido incomum de dados ou dinheiro é confirmado por outro canal conhecido", "Só desconfiar se a imagem estiver ruim"],
								"c": 1,
								"e": "O processo vale para todos, até para o presidente. Imagem perfeita não é prova: deepfakes estão cada vez melhores.",
							},
							{
								"p": "Mesmo numa auditoria verdadeira, que dados de pacientes devem ser enviados?",
								"o": ["Tudo, para não faltar nada", "Somente o mínimo necessário para a finalidade, por canal seguro", "Só os nomes, sem segurança"],
								"c": 1,
								"e": "Princípio da necessidade (LGPD, art. 6º, III): usar só os dados indispensáveis para a finalidade.",
								"t": "dados_pessoais",
							},
						],
					}],
					["anotar", "minimo", "Só o mínimo necessário", "Pela LGPD (art. 6º, III), use e compartilhe só os dados indispensáveis para a finalidade. Planilha \"completa\" com diagnósticos quase nunca é necessária."],
					["falar", [["Juliana", "Segunda-feira vamos treinar a empresa toda com esse caso."], ["Detetive", "Caso encerrado. Desta vez, o rosto era falso, mas a lição é bem real."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "Nenhum dado saiu da Horizonte. A empresa criou a regra da dupla verificação para pedidos incomuns e descobriu que o mesmo deepfake tinha tentado o financeiro, que também desconfiou.",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons) e na LGPD (arts. 5º, 6º e 46). Empresas, pessoas e endereços são fictícios.",
	}
