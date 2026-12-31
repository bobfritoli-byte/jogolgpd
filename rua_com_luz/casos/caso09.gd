extends RefCounted
## Caso 9 · O Reembolso com Taxa (foco: pós-atendimento).


static func dados() -> Dictionary:
	return {
		"id": 9,
		"titulo": "Caso 9 · O Reembolso com Taxa",
		"foco": "Pós-atendimento",
		"cenario": "casa",
		"cenario_opcoes": {"sofa_x": 600, "tv_x": 420, "luminaria_x": 330},
		"largura": 760,
		"inicio_x": 120,
		"npcs": [{"nome": "Bia", "pasta": "recepcionista", "x": 560, "dir": "west"}],
		"intro": [
			["Narrador", "Bia pediu à operadora o reembolso de uma consulta com um especialista. Faz três semanas que espera."],
			["Detetive", "Hoje ela me chamou para um café. E, claro, o telefone tocou no meio da conversa."],
		],
		"etapas": [
			{
				"x": 560, "rotulo": "Tomar café com Bia", "objetivo": "Converse com Bia", "npc": "Bia",
				"acoes": [
					["falar", [["Bia", "Finalmente! É a central de reembolsos. Vou pôr no viva-voz."]]],
					["ligacao", {
						"cat": "ligacao", "nome": "Ligação do falso reembolso", "tema": "pagamentos",
						"titulo": "LIGAÇÃO DO REEMBOLSO", "estado": "Chamada em andamento", "contato": "Central de Reembolsos?",
						"numero": "(21) 3500-8812", "alerta": "Não é o número do cartão", "falante": "Atendente", "quem": "Bia",
						"instrucao": "Escolha o que a Bia responde. Procure a contradição na conversa.",
						"regra": "Regra de ouro: ninguém paga para receber. Reembolso de verdade é consultado no app ou portal do beneficiário, e eventuais descontos saem do próprio valor, nunca de um Pix seu.",
						"fim_bom": "Bia desligou e foi direto ao app oficial.",
						"fim_ruim": "Foi por pouco: o atendente quase levou a \"taxa\".",
						"rodadas": [
							{"voz": "Boa tarde, Sra. Beatriz! Seu reembolso de R$ 1.870 foi aprovado. Pode confirmar seu CPF e data de nascimento?", "opcoes": [
								["Claro! O CPF é...", false, "Quem ligou é que deveria provar quem é. Não confirme dados para quem ligou para você."],
								["Não confirmo dados por telefone. Vou consultar no app da operadora.", true, "Isso! O status do reembolso está no app ou portal do beneficiário."],
								["Que ótimo! Quando cai?", false, "A empolgação é o que o golpista espera. Primeiro, confirme pelo canal oficial."],
							]},
							{"voz": "Para liberar o depósito, falta só a taxa administrativa de imposto retido: R$ 189 via Pix.", "opcoes": [
								["Ué, por que eu pagaria para receber? Se houver desconto, sai do próprio reembolso.", true, "Exatamente! Pagar para receber é a contradição que denuncia o golpe."],
								["Tudo bem, é pouco perto de R$ 1.870.", false, "É assim que funciona: a \"taxa\" parece pequena perto do prêmio. O reembolso prometido nunca vem."],
								["Posso pagar no cartão de crédito?", false, "Pelo cartão ou pelo Pix, o dinheiro vai para o golpista."],
							]},
							{"voz": "Se não pagar hoje, o reembolso é cancelado e a senhora perde o direito.", "opcoes": [
								["Então vou pagar agora para não perder.", false, "Prazo curto e ameaça de perda são pressão. Reembolso de verdade não some em horas."],
								["Se for verdade, vou ver no app. Pode cancelar se quiser.", true, "Calma e canal oficial: a combinação que derruba qualquer golpista."],
								["Me dá até amanhã que eu arrumo o dinheiro.", false, "Adiar o pagamento ainda é aceitar o golpe."],
							]},
							{"voz": "Para facilitar, eu te mando agora o link do portal com o boleto da taxa.", "opcoes": [
								["Pode mandar o link.", false, "O link do golpista leva a um portal falso, feito para capturar seus dados e dinheiro."],
								["Não, obrigado. Eu entro no portal pelo app ou digitando o endereço.", true, "Perfeito. Portal oficial, só por caminho que você mesmo abre."],
								["Manda pelo WhatsApp que é mais fácil.", false, "Por qualquer canal, o link vem do golpista."],
							]},
						],
					}],
					["falar", [["Narrador", "No app oficial: \"Reembolso em análise. Previsão: 5 dias úteis. Nenhuma taxa a pagar.\""], ["Bia", "Em análise! E nada de taxa. Que gente cara de pau."]]],
				],
			},
			{
				"x": 560, "rotulo": "Conversar sobre o golpe", "objetivo": "Converse com Bia sobre o golpe", "npc": "Bia",
				"acoes": [
					["quiz", {
						"quem": "Detetive", "cat": "quiz", "nome": "Perguntas sobre reembolso e dados", "tema": "pagamentos",
						"perguntas": [
							{
								"p": "Qual é a contradição que denuncia esse golpe?",
								"o": ["O valor do reembolso", "Ter que pagar uma taxa para receber um dinheiro que é seu", "A ligação ter sido à tarde"],
								"c": 1,
								"e": "Pagar para receber não faz sentido. Taxas ou impostos, se existirem, são descontados do valor, nunca cobrados por Pix.",
							},
							{
								"p": "Como confirmar o status de um reembolso?",
								"o": ["Ligando de volta no número que ligou", "No app ou portal do beneficiário, ou no telefone impresso no cartão do plano", "Pelo link que o atendente mandar"],
								"c": 1,
								"e": "Status real só no canal oficial: app, portal digitado por você ou telefone do cartão.",
								"t": "canais_oficiais",
							},
							{
								"p": "O golpista sabia do pedido de reembolso e do valor. O que isso indica?",
								"o": ["Coincidência", "Que dados do pedido podem ter vazado: vale avisar a operadora pelo canal oficial", "Que o golpista é funcionário com certeza"],
								"c": 1,
								"e": "Avisar a operadora ajuda a investigar um possível incidente e a proteger outros beneficiários.",
								"t": "dados_pessoais",
							},
						],
					}],
					["anotar", "reembolso", "Ninguém paga para receber", "Reembolso, prêmio, restituição: se pedem taxa para liberar, é golpe. Consulte o status no app ou portal oficial e avise a operadora sobre o contato suspeito."],
					["falar", [["Bia", "Vou avisar a operadora pelo app. Se meus dados vazaram, eles precisam saber."], ["Detetive", "Caso encerrado. E o café esfriou."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "O reembolso da Bia caiu na conta cinco dias depois, sem taxa nenhuma. A operadora encontrou um parceiro de atendimento com acesso indevido e reforçou os controles.",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons) e na LGPD (arts. 46 e 48). Empresas, pessoas e números são fictícios.",
	}
