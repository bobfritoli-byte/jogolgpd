extends RefCounted
## Caso 4 · O Laudo Urgente (foco: paciente). Golpe do exame com "alteração grave".


static func dados() -> Dictionary:
	return {
		"id": 4,
		"titulo": "Caso 4 · O Laudo Urgente",
		"foco": "Paciente",
		"cenario": "casa",
		"largura": 760,
		"inicio_x": 120,
		"npcs": [{"nome": "Bia", "pasta": "recepcionista", "x": 600, "dir": "west"}],
		"intro": [
			["Narrador", "Nova Aurora, 21h10. Bia, agora como paciente, fez exames de rotina hoje de manhã no Laboratório Vitalis."],
			["Detetive", "Ela me mandou uma mensagem: \"Detetive, vem rápido, é sobre o meu exame.\""],
		],
		"extras": [
			{"x": 262, "rotulo": "Ver o porta-retrato", "falas": [["Narrador", "Bia e a filha, Lara, na formatura. Sorrisos de orelha a orelha."]]},
			{"x": 400, "rotulo": "Olhar a TV", "falas": [["Narrador", "No jornal: \"Golpes com dados de exames crescem. Laboratórios dizem que não cobram por Pix.\""]]},
		],
		"etapas": [
			{
				"x": 600, "rotulo": "Falar com Bia", "objetivo": "Fale com Bia", "npc": "Bia",
				"acoes": [
					["falar", [
						["Bia", "Detetive, olha esse WhatsApp! Dizem que meu exame de hoje deu uma alteração grave."],
						["Bia", "Sabem o nome do laboratório, a data, tudo. Querem R$ 280 por Pix para um exame complementar de urgência."],
						["Detetive", "Calma. Antes de qualquer coisa, deixa eu examinar essa mensagem."],
					]],
					["examinar"],
					["lupa", {
						"cat": "lupa", "nome": "Lupa: sinais de golpe no WhatsApp", "tema": "phishing",
						"titulo": "LUPA NO WHATSAPP",
						"instrucao": "Clique nos trechos que denunciam o golpe. Clicar no que é normal conta como erro.",
						"dica_inicial": "Quem mandou? O que a mensagem pede? Para quem vai o dinheiro? Que sentimento ela provoca?",
						"cabecalho": [["status", "WhatsApp · online"], ["contato", "Vitalis Resultados"], ["numero", "+55 11 97730-5521 · não está nos seus contatos"]],
						"linhas": [
							["", "saudacao", "Boa noite, Sra. Beatriz Souza."],
							["", "dados", "Seu exame de sangue de hoje (09/12, unidade Centro) apresentou ALTERAÇÃO GRAVE."],
							["", "medo", "O médico pediu um exame complementar de URGÊNCIA ainda hoje."],
							["", "prazo", "A vaga fica reservada só por 1 hora."],
							["", "pix", "Para liberar, faça o Pix de R$ 280 para Marcos R. Lima, chave 11 97730-5521."],
							["", "laudo", "Depois envie o comprovante e receba o laudo por aqui."],
							["", "assinatura", "Equipe Vitalis · Cuidando de você"],
						],
						"pistas": {
							"numero": ["Número fora dos canais oficiais", "Um celular qualquer, fora dos seus contatos. Resultado de exame chega pelo site, app ou telefone oficial do laboratório."],
							"dados": ["Dados reais não provam nada", "Nome do laboratório, data e unidade podem ter vazado ou ser descobertos. Saber seus dados não torna a mensagem verdadeira."],
							"medo": ["Medo para você não pensar", "\"Alteração grave\" e \"urgência\" mexem com a saúde. É pressão psicológica para pagar antes de conferir."],
							"prazo": ["Prazo apertado", "\"Só por 1 hora\" é para você agir sem tempo de confirmar."],
							"pix": ["Pix para pessoa física", "Laboratório não cobra exame por Pix para o CPF de uma pessoa. Confira sempre quem recebe o dinheiro."],
							"laudo": ["Laudo pelo WhatsApp de um desconhecido", "Laudo é dado de saúde, sensível. Ele sai pelos canais oficiais do laboratório, nunca em troca de comprovante de Pix."],
						},
						"neutros": {
							"status": "\"Online\" só mostra que o aparelho está conectado.",
							"contato": "Qualquer um pode dar esse nome ao próprio perfil. O nome sozinho não prova nada, nem para o bem nem para o mal.",
							"saudacao": "Uma saudação educada não é sinal de golpe nem de honestidade.",
							"assinatura": "Uma assinatura qualquer não prova nada.",
						},
					}],
					["falar", [["Detetive", "Seis sinais de golpe. Mas pode existir uma alteração de verdade, então não dá para simplesmente esquecer."]]],
				],
			},
			{
				"x": 600, "rotulo": "Decidir com Bia", "objetivo": "Ajude Bia a decidir", "npc": "Bia",
				"acoes": [
					["quiz", {
						"quem": "Detetive", "cat": "decisao", "nome": "Decisão: pagar, ignorar ou confirmar", "tema": "canais_oficiais",
						"perguntas": [{
							"p": "O que a Bia deve fazer agora?",
							"o": ["Pagar logo: é a saúde dela em jogo", "Apagar a mensagem e esquecer o assunto", "Ligar no telefone oficial do laboratório (do site ou do pedido médico)"],
							"c": 2,
							"e": "Ligar no canal oficial resolve as duas coisas: descobre se é golpe e, se houver alteração real, o laboratório orienta o próximo passo de graça.",
							"fb": ["Pagar manda o dinheiro direto para o golpista, e ainda confirma que você cai em pressão.", "Não pagar é ótimo, mas se houver um resultado importante de verdade você ficaria sem saber. Confirme pelo canal oficial.", ""],
						}],
					}],
					["falar", [
						["Narrador", "Bia liga no telefone do site do Vitalis."],
						["Narrador", "Atendente: \"Seu exame está normal e o laudo já está no nosso site. Nós não cobramos nada por Pix e não enviamos laudo pelo WhatsApp.\""],
						["Bia", "Ufa! Mas como eles sabiam do meu exame?"],
					]],
					["anotar", "laudo_oficial", "Exame urgente? Confirme no laboratório", "Mensagem sobre resultado alterado pedindo pagamento é golpe comum. Ligue no telefone oficial do laboratório ou veja o laudo no site/app. Laboratório não cobra por Pix para pessoa física."],
				],
			},
			{
				"x": 600, "rotulo": "Explicar à Bia", "objetivo": "Explique à Bia o que aconteceu com os dados dela", "npc": "Bia",
				"acoes": [
					["quiz", {
						"quem": "Detetive", "cat": "quiz", "nome": "Perguntas sobre os dados da Bia", "tema": "dados_pessoais",
						"perguntas": [
							{
								"p": "Como o golpista pode ter descoberto o exame da Bia?",
								"o": ["Adivinhou por sorte", "Por um vazamento ou acesso indevido aos dados do laboratório ou de algum parceiro", "O laboratório vende os dados legalmente"],
								"c": 1,
								"e": "Data, unidade e tipo de exame são dados que só o laboratório e parceiros deveriam ter. Se o golpista sabe, algo vazou.",
								"t": "dados_pessoais",
							},
							{
								"p": "Pela LGPD, o que a Bia pode fazer?",
								"o": ["Nada: dado vazado não tem volta", "Pedir ao laboratório informações sobre o uso e o compartilhamento dos dados dela e, sem resposta, procurar a ANPD", "Expor o laboratório nas redes antes de perguntar"],
								"c": 1,
								"e": "O titular pode pedir ao controlador confirmação, acesso e informação sobre com quem os dados foram compartilhados (art. 18). Sem resposta, pode reclamar à ANPD.",
								"t": "dados_pessoais",
							},
						],
					}],
					["anotar", "direitos", "Seus direitos como titular", "Você pode pedir à empresa que trata seus dados: confirmação de que trata, acesso, correção, informação sobre compartilhamento e mais (LGPD, art. 18). Se não houver resposta, reclame à ANPD."],
					["falar", [["Bia", "Vou mandar um e-mail para o encarregado de dados do laboratório amanhã cedo."], ["Detetive", "E registre um boletim de ocorrência com os prints. Caso encerrado."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "O Laboratório Vitalis confirmou um acesso indevido ao sistema de agendamento, comunicou a ANPD e os pacientes e publicou um alerta: \"Não cobramos exames por Pix e não enviamos laudos por WhatsApp\".",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons) e na LGPD (arts. 5º, 18 e 48). Laboratório, pessoas e números são fictícios.",
	}
