extends RefCounted
## Caso 5 · Plantão na UTI (foco: familiar de internado). O falso médico.


static func dados() -> Dictionary:
	return {
		"id": 5,
		"titulo": "Caso 5 · O Falso Médico da UTI",
		"foco": "Familiar de internado",
		"cenario": "hospital",
		"cenario_opcoes": {"balcao_x": 560, "cadeiras_x": 90, "quartos": [[220, "10"], [350, "11"], [760, "12"]]},
		"largura": 880,
		"inicio_x": 60,
		"chuva_db": -18.0,
		"npcs": [
			{"nome": "Bia", "pasta": "recepcionista", "x": 300, "dir": "west"},
			{"nome": "Juliana", "pasta": "juliana", "x": 820, "dir": "west"},
		],
		"intro": [
			["Narrador", "Hospital Horizonte, 1h da manhã. A mãe da Bia, dona Cida, está internada na UTI, leito 12."],
			["Detetive", "Bia me pediu companhia no plantão. Hospital à noite deixa qualquer um nervoso."],
		],
		"extras": [
			{"x": 790, "rotulo": "Ler a porta da UTI 12", "falas": [["Narrador", "\"UTI 12 · Visitas e informações sobre pacientes: somente no posto de enfermagem.\""]]},
		],
		"etapas": [
			{
				"x": 300, "rotulo": "Sentar com Bia", "objetivo": "Fique com Bia na sala de espera", "npc": "Bia",
				"acoes": [
					["falar", [
						["Bia", "Que bom que você veio. Eles disseram que a mamãe está estável..."],
						["Narrador", "O celular da Bia toca. Número desconhecido."],
						["Bia", "Alô? ... É o médico da UTI! Detetive, fica aqui comigo, por favor."],
					]],
					["ligacao", {
						"cat": "ligacao", "nome": "Ligação do \"médico\": manteve a calma", "tema": "engenharia_social",
						"titulo": "LIGAÇÃO À 1H DA MANHÃ", "estado": "Chamada recebida", "contato": "\"Dr. Ricardo\"?",
						"numero": "(11) 94128-7730", "alerta": "Número desconhecido", "falante": "\"Dr. Ricardo\"", "quem": "Bia",
						"panico": true,
						"instrucao": "O pânico sobe com o tempo e com cada erro. Ajude a Bia a responder com calma.",
						"regra": "Regra de ouro: hospital não cobra procedimento por telefone nem por Pix. Notícia sobre paciente internado se confirma pessoalmente, no posto de enfermagem.",
						"fim_bom": "Bia desligou e respirou fundo. Agora, confirmar no posto.",
						"fim_ruim": "O pânico quase venceu. Por sorte, a Bia ainda não transferiu nada.",
						"rodadas": [
							{"voz": "Dona Beatriz? Aqui é o Dr. Ricardo, plantonista da UTI. A sua mãe, dona Aparecida, do leito 12, piorou.", "opcoes": [
								["Meu Deus! O que aconteceu? Fala, doutor!", false, "O golpista conta com o susto. Nome da paciente e leito podem ter vazado: isso não prova que é médico."],
								["Estou aqui no hospital. Vou até o posto de enfermagem falar com a equipe.", true, "Isso! Ela está a poucos metros: confirmar pessoalmente é o caminho mais rápido e seguro."],
								["Como o senhor conseguiu meu número?", false, "Pergunta justa, mas o golpista sempre terá uma resposta pronta. Melhor ir confirmar."],
							]},
							{"voz": "Não dá tempo! Ela precisa de um medicamento que o convênio não cobre. São R$ 4.800, por Pix, agora.", "opcoes": [
								["Hospital não cobra por telefone. Vou confirmar no posto antes de qualquer coisa.", true, "Exato. Cobrança de procedimento nunca acontece por Pix numa ligação no meio da noite."],
								["Posso pagar metade agora e o resto amanhã?", false, "Negociar o valor é aceitar o golpe. Qualquer quantia vai para o criminoso."],
								["Tudo bem, me passa a chave Pix.", false, "Com medo, a gente faz o que não faria com calma. Por isso a regra é: confirmar primeiro."],
							]},
							{"voz": "Se a senhora não pagar em 10 minutos, eu não me responsabilizo pelo que acontecer com ela.", "opcoes": [
								["Por favor, não deixa nada acontecer, eu pago!", false, "Ameaça com a vida de quem amamos é a pressão mais cruel. É exatamente o que o golpista quer."],
								["Então o senhor me espera no posto de enfermagem: estou indo agora.", true, "Boa! Médico de verdade estaria na UTI, a metros dali. Golpista some quando você propõe se encontrar."],
								["Vou ligar para o meu irmão pedir dinheiro emprestado.", false, "Envolver mais gente no pagamento só aumenta o prejuízo."],
							]},
							{"voz": "Não precisa vir aqui, a UTI está fechada. E não fala com a enfermagem, eles não sabem de nada.", "opcoes": [
								["Ah, então tá... me passa os dados para o Pix.", false, "Pedir para você não falar com a equipe é sinal claro de golpe: ele precisa isolar você."],
								["Se não posso falar com a equipe, não faço pagamento nenhum.", true, "Perfeito. Quem tenta impedir que você confirme é quem tem algo a esconder."],
								["Tá bom, não falo com ninguém.", false, "Segredo só protege o golpista."],
							]},
						],
					}],
					["falar", [["Bia", "Ele desligou! Vamos ao posto de enfermagem, agora."]]],
				],
			},
			{
				"x": 620, "rotulo": "Perguntar no posto de enfermagem", "objetivo": "Confirme no posto de enfermagem »",
				"acoes": [
					["falar", [
						["Narrador", "Enfermeira do plantão: \"Dona Aparecida está estável, dormindo. O plantonista não ligou para ninguém.\""],
						["Narrador", "Enfermeira: \"E o hospital nunca cobra medicamento ou procedimento por telefone. Isso já aconteceu com outras famílias esta semana.\""],
						["Bia", "Então eles sabiam o nome da mamãe e o leito... como?"],
						["Detetive", "Boa pergunta. Isso é assunto para a encarregada de dados. A Juliana está de plantão no fim do corredor."],
					]],
					["anotar", "uti", "Ligação sobre paciente internado? Vá ao posto", "Golpistas se passam por médicos e dizem que o paciente piorou para cobrar por Pix. Confirme pessoalmente no posto de enfermagem ou pelo telefone oficial do hospital. Hospital não cobra por telefone."],
				],
			},
			{
				"x": 820, "rotulo": "Falar com Juliana", "objetivo": "Fale com Juliana, a encarregada de dados »", "npc": "Juliana",
				"acoes": [
					["falar", [
						["Juliana", "Detetive, Bia. Já é a quarta família com essa ligação. Eles sabem nome do paciente e o leito."],
						["Juliana", "Isso indica acesso indevido a dados de pacientes internados: dado de saúde, sensível. Vamos agir."],
					]],
					["ordem", {
						"cat": "plano", "nome": "Plano da família e do hospital", "tema": "resposta_incidente",
						"titulo": "O QUE FAZER AGORA", "mesa": "Cartas na mesa da Juliana",
						"instrucao": "Coloque na ordem o que a família e o hospital devem fazer. Cuidado com as armadilhas!",
						"passos": [
							["Não pagar e confirmar tudo pessoalmente no posto", "Primeiro, interromper o golpe: nenhum pagamento sem confirmação presencial."],
							["Contar à equipe do hospital e à encarregada de dados", "O hospital precisa saber para investigar de onde saíram os dados e alertar outras famílias."],
							["Registrar boletim de ocorrência com o número e prints", "O registro ajuda a polícia a ligar os casos e protege a família."],
							["Hospital investiga o acesso e avisa as famílias afetadas", "Dados de saúde expostos com risco de golpe: o hospital deve comunicar a ANPD e os pacientes (LGPD, art. 48)."],
						],
						"armadilhas": [
							["Pagar uma parte para ganhar tempo", "Qualquer valor vai para o golpista e mostra que você pode pagar mais."],
							["Passar os dados do convênio para \"agilizar\"", "Mais dados nas mãos do golpista, mais golpes."],
						],
					}],
					["anotar", "familia", "Avise o hospital, não só a família", "Recebeu ligação falsa sobre um paciente? Conte à equipe e à encarregada de dados do hospital: pode ser vazamento, e outras famílias estão em risco."],
					["falar", [["Juliana", "Obrigada. Vamos colocar um aviso em todos os quartos ainda hoje."], ["Detetive", "Caso encerrado. Dona Cida dorme tranquila, e o golpista ficou sem plateia."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "O Hospital Horizonte descobriu que a senha de um sistema de visitas tinha vazado. Trocou os acessos, comunicou a ANPD e as famílias e colocou avisos nos quartos: \"Não cobramos nada por telefone\".",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons) e na LGPD (arts. 5º, 11 e 48). Hospital, pessoas e números são fictícios.",
	}
