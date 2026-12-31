extends RefCounted
## Caso 10 · A Voz da Filha (IA: voz clonada).


static func dados() -> Dictionary:
	return {
		"id": 10,
		"titulo": "Caso 10 · A Voz Clonada (IA)",
		"foco": "Golpes com IA: voz clonada",
		"cenario": "casa",
		"largura": 760,
		"inicio_x": 120,
		"npcs": [
			{"nome": "Bia", "pasta": "recepcionista", "x": 520, "dir": "west"},
			{"nome": "Íris", "pasta": "informante", "x": 680, "dir": "west"},
		],
		"intro": [
			["Narrador", "Domingo à tarde. Íris veio almoçar na casa da Bia, e o detetive foi convidado."],
			["Detetive", "Lara, a filha da Bia, viajou com amigos. Posta vídeos o dia inteiro nas redes."],
		],
		"extras": [
			{"x": 262, "rotulo": "Ver o porta-retrato", "falas": [["Narrador", "Lara na formatura. Embaixo, o celular dela anotado num papel: (11) 99102-4478."]]},
		],
		"etapas": [
			{
				"x": 520, "rotulo": "Conversar com Bia", "objetivo": "Converse com Bia", "npc": "Bia",
				"acoes": [
					["falar", [
						["Narrador", "O celular da Bia toca. Número desconhecido."],
						["Bia", "Alô? ... LARA?! Filha, o que houve? Detetive, é a voz dela, chorando!"],
					]],
					["ligacao", {
						"cat": "ligacao", "nome": "Ligação com a voz clonada", "tema": "ia_deepfake",
						"titulo": "A VOZ DA FILHA", "estado": "Chamada recebida", "contato": "\"Lara\"?",
						"numero": "(11) 98845-2210", "alerta": "Número desconhecido", "falante": "Voz da Lara", "quem": "Bia",
						"panico": true,
						"instrucao": "A voz é idêntica à da Lara. O pânico sobe com o tempo. Ajude a Bia a responder.",
						"regra": "Regra de ouro: voz pode ser imitada por IA com poucos segundos de áudio. Use a palavra-segura da família e ligue de volta no número de sempre antes de qualquer transferência.",
						"fim_bom": "Bia desligou e ligou no número de sempre da Lara.",
						"fim_ruim": "O pânico quase venceu. Por sorte, nada foi transferido.",
						"rodadas": [
							{"voz": "Mãe, sou eu! Meu celular quebrou, estou ligando do celular de uma amiga.", "opcoes": [
								["Filha! Que susto! O que aconteceu?", false, "\"Celular quebrou, número novo\" é o começo clássico: impede que você ligue para o número de sempre."],
								["Vou desligar e ligar no seu número de sempre agora.", true, "Isso! Se for ela, atende. Se não atender, tente alguém que esteja com ela."],
								["Me manda um áudio para eu ouvir melhor.", false, "Mais áudio não ajuda: a voz clonada vai soar igual."],
							]},
							{"voz": "Bati o carro de um homem. Ele quer R$ 3.000 agora ou chama a polícia!", "opcoes": [
								["Qual é a nossa palavra-segura da família?", true, "Perfeito. Uma palavra combinada só entre vocês é algo que a IA não sabe."],
								["Calma, filha, a mãe resolve, quanto é mesmo?", false, "Ao discutir o valor, Bia já está aceitando pagar."],
								["Passa o telefone para o homem!", false, "O \"homem\" é cúmplice do golpe e vai pressionar ainda mais."],
							]},
							{"voz": "Mãe, não dá tempo, e não conta para o pai, ele vai me matar!", "opcoes": [
								["Tá bom, fica entre nós.", false, "Pedir segredo isola a vítima de quem poderia ajudar a desmascarar o golpe."],
								["Vou falar com o seu pai e ligar de volta para você.", true, "Isso. Envolver a família quebra o isolamento que o golpista precisa."],
								["Então me passa a chave Pix logo.", false, "Com medo, a pressa vence. Confirme antes."],
							]},
							{"voz": "É a minha voz, mãe! Você não confia em mim?", "opcoes": [
								["Confio, filha, desculpa...", false, "Apelar para a culpa é manipulação. Confiar é diferente de não confirmar."],
								["Confio em você, mas voz pode ser imitada por IA. Vou confirmar.", true, "Exato. Confirmar não é desconfiar da filha: é proteger a família."],
								["Prova que é você: fala o nome do seu cachorro.", false, "Nomes de pets e parentes costumam estar nas redes sociais. Use uma palavra combinada, não uma informação pública."],
							]},
							{"voz": "Manda para a chave Pix da moça que está me ajudando: 3.000, rápido!", "opcoes": [
								["Não transfiro nada sem falar com você no seu número de sempre.", true, "Regra firme: nada de dinheiro sem confirmar pelo número conhecido."],
								["Mando só mil, para começar.", false, "Qualquer valor vai para o golpista."],
								["Ok, qual é a chave?", false, "O dinheiro iria direto para a conta do criminoso."],
							]},
						],
					}],
					["falar", [
						["Narrador", "Bia liga para o número de sempre. Lara atende, tranquila, na praia."],
						["Bia", "Ela está bem! Mas era a voz dela, Íris. Como pode?"],
					]],
				],
			},
			{
				"x": 680, "rotulo": "Falar com Íris", "objetivo": "Pergunte à Íris como isso é possível »", "npc": "Íris",
				"acoes": [
					["falar", [
						["Íris", "Ferramentas de inteligência artificial clonam uma voz com poucos segundos de áudio. Os vídeos da Lara nas redes bastam."],
						["Íris", "E os golpistas sabem o nome dela, que viajou, quem é a mãe... tudo público ou vazado."],
					]],
					["quiz", {
						"quem": "Íris", "cat": "quiz", "nome": "Perguntas sobre voz clonada", "tema": "ia_deepfake",
						"perguntas": [
							{
								"p": "Qual é a melhor defesa da família contra voz clonada?",
								"o": ["Nunca mais atender número desconhecido", "Combinar uma palavra-segura e sempre ligar de volta no número conhecido", "Pedir para a pessoa repetir a frase"],
								"c": 1,
								"e": "A palavra-segura e o retorno pelo número conhecido funcionam mesmo quando a voz é perfeita.",
							},
							{
								"p": "Para a LGPD, a voz de uma pessoa é...",
								"o": ["Dado pessoal: identifica a pessoa. Usada em biometria, é dado sensível", "Não é dado pessoal", "Só é dado pessoal se tiver o CPF junto"],
								"c": 0,
								"e": "Voz identifica alguém, então é dado pessoal. Quando usada para identificação biométrica, é dado pessoal sensível (art. 5º, II).",
								"t": "dados_pessoais",
							},
							{
								"p": "O que ajuda a reduzir o material disponível para clonagem?",
								"o": ["Deixar perfis públicos para mostrar que é real", "Revisar quem vê seus vídeos e áudios nas redes e evitar expor rotina e viagens em tempo real", "Gravar vídeos com voz diferente"],
								"c": 1,
								"e": "Menos exposição pública significa menos matéria-prima para golpistas e menos informações para tornar a história convincente.",
							},
						],
					}],
					["anotar", "palavra_segura", "Combine uma palavra-segura", "Golpistas clonam vozes com IA a partir de vídeos e áudios. Combine com a família uma palavra-segura e, diante de pedido urgente de dinheiro, desligue e ligue de volta no número conhecido."],
					["falar", [["Bia", "Hoje à noite a família inteira combina a palavra-segura."], ["Detetive", "Caso encerrado. E a Lara vai ganhar um sermão sobre perfil público."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "A família combinou a palavra-segura no mesmo dia. Bia registrou o número no boletim de ocorrência e, uma semana depois, recebeu outra ligação \"da Lara\": desligou sorrindo.",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons) e na LGPD (art. 5º, I e II). Pessoas e números são fictícios.",
	}
