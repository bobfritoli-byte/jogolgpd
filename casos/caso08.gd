extends RefCounted
## Caso 8 · Plantão Sob Pressão (foco: funcionário do hospital). Senha, anexo .exe e ransomware.


static func dados() -> Dictionary:
	return {
		"id": 8,
		"titulo": "Caso 8 · Plantão Sob Pressão",
		"foco": "Funcionário do hospital",
		"cenario": "hospital",
		"cenario_opcoes": {"balcao_x": 470, "cadeiras_x": 300, "quartos": [[150, "01"], [700, "02"]]},
		"largura": 900,
		"inicio_x": 60,
		"chuva_db": -18.0,
		"npcs": [
			{"nome": "Bia", "pasta": "recepcionista", "x": 560, "dir": "west"},
			{"nome": "Íris", "pasta": "informante", "x": 120, "dir": "east"},
			{"nome": "Juliana", "pasta": "juliana", "x": 840, "dir": "west"},
		],
		"intro": [
			["Narrador", "Recepção do Hospital Horizonte, sexta à noite. Fila de pacientes, telefone tocando, e-mails chegando."],
			["Detetive", "Bia está cobrindo o plantão da recepção. Dia perfeito para um golpista tentar a sorte."],
		],
		"etapas": [
			{
				"x": 560, "rotulo": "Ajudar Bia na recepção", "objetivo": "Ajude Bia no plantão", "npc": "Bia",
				"acoes": [
					["falar", [["Bia", "Detetive, não dou conta! Me ajuda a decidir o que fazer com cada coisa que chega?"]]],
					["ligacao", {
						"cat": "plantao", "nome": "Plantão sob pressão: decisões de segurança", "tema": "seguranca_no_trabalho",
						"titulo": "PLANTÃO SOB PRESSÃO", "estado": "Caixa de entrada · 23 não lidas", "contato": "Recepção", "numero": "PC-RECEPCAO-01",
						"alerta": "Fila: 14 pacientes", "falante": "Chegou", "quem": "Bia",
						"instrucao": "E-mails, ligações e pedidos chegam sem parar. Escolha o que a Bia faz em cada um antes que o tempo acabe.",
						"regra": "No trabalho: não abra anexos inesperados, não passe senha para ninguém, não use pendrive achado e reporte tudo o que for suspeito à segurança da informação.",
						"fim_bom": "Plantão seguro. Nenhum clique perigoso.",
						"fim_ruim": "Foi por pouco: alguns cliques poderiam ter parado o hospital.",
						"rodadas": [
							{"voz": "E-mail da \"Diretoria\" (diretoria@horizonte-saude.co): \"Escala nova! Abra hoje o anexo Escala_Plantao_Atualizada.exe\".", "opcoes": [
								["Abrir o anexo para ver a escala", false, "Arquivo .exe é um programa. Escala é planilha ou PDF. Abrir pode instalar um ransomware, que sequestra os arquivos do hospital."],
								["Não abrir e reportar à segurança da informação pelo botão de phishing", true, "Isso! Reportar ajuda a TI a bloquear o e-mail para todos os colegas."],
								["Encaminhar para a equipe, para todos verem a escala", false, "Encaminhar espalha o perigo para mais gente."],
							]},
							{"voz": "Ligação: \"Aqui é o Paulo, da TI. Preciso da sua senha do prontuário eletrônico para uma atualização remota.\"", "opcoes": [
								["Passar a senha, já que é da TI", false, "A TI de verdade tem acesso administrativo e nunca precisa da sua senha."],
								["Recusar e ligar de volta no ramal oficial da TI", true, "Perfeito. Senha é pessoal e intransferível. Confirme sempre pelo ramal oficial."],
								["Passar só metade da senha", false, "Metade da senha facilita adivinhar o resto. Não passe nada."],
							]},
							{"voz": "Janela piscando na tela: \"Seu computador está INFECTADO! Ligue já para 0800 ou clique em LIMPAR AGORA\".", "opcoes": [
								["Clicar em \"Limpar agora\"", false, "Esse botão costuma instalar justamente o programa malicioso."],
								["Ligar para o 0800 da tela", false, "O 0800 é dos golpistas, que vão pedir acesso remoto ao computador."],
								["Fechar sem clicar em nada e avisar a TI", true, "Isso. Aviso falso de vírus é golpe comum. A TI verifica com segurança."],
							]},
							{"voz": "Um pendrive achado no estacionamento, com a etiqueta \"RH · Salários 2027\".", "opcoes": [
								["Conectar no computador para achar o dono", false, "Pendrive \"perdido\" é isca clássica: ao conectar, pode instalar um programa malicioso."],
								["Entregar à TI sem conectar em lugar nenhum", true, "Certo. A TI analisa em ambiente seguro, longe da rede do hospital."],
								["Levar para casa e ver no computador pessoal", false, "Leva o risco para casa e ainda pode expor dados do hospital."],
							]},
							{"voz": "Um colega apressado: \"Me empresta seu login rapidinho? O meu bloqueou e o paciente está esperando\".", "opcoes": [
								["Emprestar, é uma emergência", false, "Tudo o que ele fizer ficará registrado no seu nome. E o acesso a prontuários tem que ser individual."],
								["Recusar com gentileza e chamar a TI para desbloquear o acesso dele", true, "Isso. Cada um usa o próprio login: é o que permite saber quem acessou cada prontuário."],
								["Anotar a senha num papel para ele", false, "Senha em papel na recepção fica à vista de qualquer um."],
							]},
						],
					}],
					["anotar", "anexo", "Anexo inesperado? Não abra, reporte", "Desconfie de anexos inesperados, ainda mais .exe, .js, .zip ou documentos que pedem para \"habilitar conteúdo\". Não abra: reporte à segurança da informação pelo canal da empresa."],
					["anotar", "login", "Senha e login são pessoais", "Não passe sua senha nem empreste seu login, nem para a TI, nem para colegas. O acesso individual registra quem viu cada prontuário."],
					["falar", [["Bia", "Ufa. Mas e se alguém em outro setor tiver aberto aquele .exe?"], ["Detetive", "A Íris está chegando pela porta da TI. Vamos perguntar."]]],
				],
			},
			{
				"x": 120, "rotulo": "Falar com Íris", "objetivo": "Fale com Íris (à esquerda) «", "npc": "Íris",
				"acoes": [
					["falar", [["Íris", "Péssima notícia: o faturamento abriu o anexo. Os arquivos estão sendo criptografados. É ransomware."], ["Íris", "Me ajuda a organizar a resposta, na ordem certa."]]],
					["ordem", {
						"cat": "plano", "nome": "Resposta ao ransomware", "tema": "resposta_incidente",
						"titulo": "RESPOSTA AO RANSOMWARE", "mesa": "Cartas na mesa da Íris",
						"instrucao": "Monte a resposta na ordem certa. Cuidado com as armadilhas!",
						"passos": [
							["Desconectar o computador da rede (cabo e Wi-Fi)", "Primeiro, impedir que o ransomware se espalhe para outros computadores e servidores."],
							["Avisar a segurança da informação imediatamente", "Quanto antes a equipe souber, menor o estrago."],
							["Não formatar nem apagar nada até a TI examinar", "As provas mostram por onde entrou e quais dados foram afetados."],
							["Registrar o incidente e avaliar os dados de pacientes afetados", "Prontuário é dado de saúde, sensível. A avaliação decide se é preciso comunicar a ANPD e os pacientes."],
							["Restaurar os sistemas a partir de backup limpo", "Backup testado e guardado fora da rede é o que salva o hospital sem negociar com criminosos."],
						],
						"armadilhas": [
							["Pagar o resgate para recuperar tudo rápido", "Pagar financia o crime e não garante nada: os dados podem ser vazados do mesmo jeito."],
							["Tentar resolver sozinho com um antivírus da internet", "Mexer no computador sem a TI pode apagar provas e espalhar o problema."],
							["Esconder o clique para não ser punido", "Esconder dá tempo ao ataque. Quem avisa rápido ajuda a salvar o hospital."],
						],
					}],
					["anotar", "ransomware", "Ransomware: isole e avise", "Se um computador for infectado: tire da rede, avise a segurança da informação, não formate nada e não pague resgate. A recuperação vem de backups limpos."],
				],
			},
			{
				"x": 840, "rotulo": "Falar com Juliana", "objetivo": "Fale com Juliana, a encarregada de dados »", "npc": "Juliana",
				"acoes": [
					["falar", [["Juliana", "A Íris me contou. Vamos avaliar se os prontuários foram acessados ou copiados."]]],
					["quiz", {
						"quem": "Juliana", "cat": "quiz", "nome": "Perguntas da encarregada de dados", "tema": "dados_pessoais",
						"perguntas": [
							{
								"p": "Os criminosos ameaçam publicar prontuários. Por que isso é tão grave?",
								"o": ["Não é grave, prontuário é público", "Prontuário tem dados de saúde, sensíveis: exposição pode causar discriminação e golpes", "Só é grave se tiver número de cartão"],
								"c": 1,
								"e": "Dado de saúde é sensível (LGPD, art. 5º, II e art. 11). Exposição pode gerar discriminação, constrangimento e golpes muito convincentes.",
							},
							{
								"p": "Se houver risco relevante aos pacientes, o que o hospital deve fazer?",
								"o": ["Comunicar a ANPD e os pacientes afetados", "Esperar os criminosos publicarem para ver", "Comunicar só se a imprensa descobrir"],
								"c": 0,
								"e": "Incidente com risco ou dano relevante deve ser comunicado à ANPD e aos titulares (LGPD, art. 48), em até 3 dias úteis pela Resolução CD/ANPD nº 15/2024.",
								"t": "resposta_incidente",
							},
						],
					}],
					["falar", [["Juliana", "Bia, você fez tudo certo na recepção. É esse comportamento que vamos mostrar no treinamento."], ["Detetive", "Caso encerrado."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "O ransomware ficou restrito a um computador do faturamento. Os sistemas voltaram do backup em 6 horas e não houve exposição de prontuários. O botão \"Reportar phishing\" virou o mais usado do hospital.",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons), na LGPD (arts. 5º, 11, 46 e 48) e na Resolução CD/ANPD nº 15/2024. Hospital, pessoas e endereços são fictícios.",
	}
