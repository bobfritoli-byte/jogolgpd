extends RefCounted
## Caso 7 · Mutirão de Exames Grátis (foco: coleta de dados / phishing).


static func dados() -> Dictionary:
	return {
		"id": 7,
		"titulo": "Caso 7 · O Mutirão Grátis",
		"foco": "Coleta de dados (phishing)",
		"cenario": "quarteirao",
		"cenario_opcoes": {"ponto_x": 284},
		"largura": 1335,
		"inicio_x": 60,
		"chuva_db": -4.0,
		"npcs": [
			{"nome": "Bia", "pasta": "recepcionista", "x": 430, "dir": "west"},
			{"nome": "Íris", "pasta": "informante", "x": 2400 + 520, "dir": "west"},
		],
		"intro": [
			["Narrador", "Ponto de ônibus, fim de tarde. Um cartaz amarelo grita: \"EXAMES GRÁTIS! QR AQUI\"."],
			["Detetive", "Bia está ali, de celular na mão, preenchendo alguma coisa. Melhor ver o que é."],
		],
		"extras": [
			{"x": 316, "rotulo": "Examinar o cartaz", "examinar": true, "falas": [["Narrador", "Cartaz colado por cima do anúncio oficial. Nenhum endereço, só o QR code."], ["Detetive", "QR code é só um link disfarçado. Dá para colar um falso em qualquer lugar."]]},
		],
		"etapas": [
			{
				"x": 430, "rotulo": "Falar com Bia", "objetivo": "Veja o que Bia está preenchendo", "npc": "Bia",
				"acoes": [
					["falar", [
						["Bia", "Detetive! Mutirão de exames grátis da Horizonte com o SUS. Só preciso terminar o cadastro, as vagas estão acabando!"],
						["Detetive", "Espera. Antes de enviar qualquer coisa, me deixa analisar esse site."],
					]],
					["examinar"],
					["lupa", {
						"cat": "lupa", "nome": "Lupa: endereço e pedidos do site", "tema": "phishing",
						"titulo": "LUPA NO SITE",
						"instrucao": "Analise o endereço e o que o site pede antes de preencher. Clique no que denuncia o golpe.",
						"dica_inicial": "De quem é esse endereço? Para que um mutirão precisaria de cada coisa que ele pede?",
						"cabecalho": [["cadeado", "[cadeado] conexão segura"], ["url", "horizonte-saude.mutirao-gratis.online/cadastro"], ["anuncio", "Patrocinado"]],
						"linhas": [
							["", "titulo", "MUTIRÃO DE EXAMES GRÁTIS · Horizonte Saúde e SUS"],
							["", "fotos", "[fotos de médicos sorrindo]"],
							["", "vagas", "Restam 12 vagas! O cadastro encerra em 09:58."],
							["", "senha", "Informe CPF, número da carteirinha e a senha do app."],
							["", "documento", "Envie foto do seu documento, frente e verso."],
							["", "selfie", "Agora, uma selfie segurando o documento ao lado do rosto."],
							["", "permissoes", "Permitir acesso a: câmera, contatos e localização."],
							["", "rodape", "© 2027 Todos os direitos reservados."],
						],
						"pistas": {
							"url": ["Endereço que não é o oficial", "O nome da operadora aparece no começo, mas o domínio real é \"mutirao-gratis.online\". Leia o endereço até o fim, ou digite você o site oficial."],
							"vagas": ["Contagem regressiva", "Relógio correndo e \"poucas vagas\" são para você preencher sem pensar."],
							"senha": ["Pede a senha do app", "Nenhum cadastro legítimo pede sua senha. Com ela, o golpista entra na sua conta da operadora."],
							"documento": ["Foto de documento sem motivo", "Para marcar um exame não é preciso foto de documento frente e verso. É matéria-prima para fraudes."],
							"selfie": ["Selfie com documento", "É o kit perfeito para abrir contas e pedir empréstimos em seu nome, passando pela biometria facial."],
							"permissoes": ["Permissões exageradas", "Um cadastro não precisa dos seus contatos nem da sua localização. Negue permissões que não fazem sentido."],
						},
						"neutros": {
							"cadeado": "O cadeado só mostra que a conexão é cifrada. Site falso também pode ter cadeado: ele não diz quem é o dono do site.",
							"anuncio": "Anúncio patrocinado pode ser de qualquer um: não é pista sozinho, mas também não é garantia.",
							"titulo": "Usar o nome da operadora e do SUS é fácil para qualquer um. Veja o que o site pede.",
							"fotos": "Fotos bonitas de banco de imagens não dizem nada.",
							"rodape": "Um rodapé com direitos reservados não prova nada.",
						},
					}],
				],
			},
			{
				"x": 430, "rotulo": "Decidir com Bia", "objetivo": "Ajude Bia a decidir o que fazer", "npc": "Bia",
				"acoes": [
					["falar", [["Bia", "Ai... eu já tinha mandado a foto do documento e a selfie antes de você chegar."]]],
					["quiz", {
						"quem": "Detetive", "cat": "quiz", "nome": "Perguntas sobre sites falsos e dados enviados", "tema": "phishing",
						"perguntas": [
							{
								"p": "Antes de preencher um formulário com dados pessoais, o que conferir?",
								"o": ["Se o site tem cadeado", "O endereço: digitar você mesmo o site oficial ou usar o app oficial", "Se há fotos de médicos e o nome da operadora"],
								"c": 1,
								"e": "Cadeado e logotipo qualquer um tem. O endereço oficial, digitado por você, é o que garante com quem você está falando.",
								"fb": ["O cadeado só cifra a conexão. Golpistas também usam.", "", "Logotipos e fotos são copiados com facilidade."],
							},
							{
								"p": "Bia já enviou documento e selfie. O que ela faz agora?",
								"o": ["Nada, só torcer", "Registrar boletim de ocorrência, avisar a operadora pelo canal oficial, trocar a senha do app e acompanhar contas e empréstimos no Registrato do Banco Central", "Mandar outra selfie para \"cancelar\" o cadastro"],
								"c": 1,
								"e": "O boletim registra a fraude, a operadora bloqueia acessos, e o Registrato (gratuito, no site do Banco Central) mostra contas e empréstimos abertos no seu CPF.",
								"t": "resposta_incidente",
							},
							{
								"p": "Por que golpistas querem tanto uma selfie com documento?",
								"o": ["Para fazer um álbum", "Para abrir contas e pedir empréstimos em nome da vítima, passando pela verificação facial", "Para mandar brindes"],
								"c": 1,
								"e": "Com rosto e documento, eles tentam enganar a biometria de bancos e financeiras.",
								"t": "dados_pessoais",
							},
						],
					}],
					["anotar", "url", "Leia o endereço até o fim", "Site que pede CPF, documento, selfie ou senha: confira o endereço completo ou digite você o site oficial. Cadeado não garante que o site é verdadeiro. QR code em cartaz pode levar a site falso."],
					["falar", [
						["Bia", "Vou agora mesmo registrar o boletim de ocorrência. A Íris está ali na farmácia, ela entende disso."],
						["Bia", "Olha, o meu táxi!"],
					]],
					["taxi", "Bia", 590],
					["falar", [
						["Detetive", "..."],
						["Detetive", "Nem deu tchau. A gente salva o dia da pessoa e não ganha nem um tchauzinho."],
						["Detetive", "Tudo bem. Pelo menos foi direto registrar o boletim. Vamos à farmácia."],
					]],
				],
			},
			{
				"x": 965, "raio": 40, "rotulo": "Entrar na farmácia", "objetivo": "Encontre Íris na farmácia »",
				"acoes": [["entrar"]],
			},
			{
				"x": 2400 + 520, "rotulo": "Falar com Íris", "objetivo": "Fale com Íris »", "npc": "Íris",
				"acoes": [
					["falar", [
						["Íris", "Detetive! Bom lugar para a gente se encontrar. Farmácia rende assunto quando o tema é dado pessoal."],
						["Detetive", "Aqui? Eu só vim atrás de você. No máximo, um remédio para dor de cabeça."],
						["Íris", "Em 2025, a ANPD notificou redes de farmácias sobre o uso de dados dos clientes. Em um programa, a identidade era conferida por biometria."],
						["Íris", "A ANPD mandou oferecer outra opção e facilitar a consulta sobre quanto tempo os dados ficam guardados."],
						["Íris", "E abriu um processo para investigar se dados sensíveis viravam perfil de comportamento, para mostrar propaganda."],
						["Detetive", "Faz sentido. O que a pessoa compra na farmácia conta muito sobre a saúde dela."],
						["Íris", "Pois é. Se até empresa conhecida precisa se explicar, imagine um cartaz colado num ponto de ônibus."],
					]],
					["anotar", "farmacia", "Na farmácia, você pode perguntar", "Antes de dar CPF ou digital, pergunte para que serve, por quanto tempo fica guardado e se há outra forma de se identificar. A LGPD garante informação clara sobre o uso dos seus dados (art. 9º). Em fevereiro de 2025, a ANPD determinou que uma rede de farmácias oferecesse alternativa à biometria em um de seus programas."],
					["falar", [
						["Íris", "Vi o cartaz. Já mandei derrubar o site com o provedor e avisei a operadora."],
						["Íris", "E atenção: biometria facial é dado pessoal sensível pela LGPD. Quem coleta precisa de motivo forte e proteção extra."],
						["Íris", "Um mutirão de verdade aparece no app e no site oficial, e não pede senha nem selfie com documento."],
					]],
					["anotar", "biometria", "Biometria é dado sensível", "Dado biométrico, como o reconhecimento facial, é dado pessoal sensível (LGPD, art. 5º, II). Só o forneça a quem você procurou pelo canal oficial e quando fizer sentido para o serviço."],
					["falar", [["Detetive", "Caso encerrado. E o cartaz vai para a perícia."]]],
				],
			},
		],
		"perdidas": "Passos que ficaram fora de ordem",
		"epilogo": "O site falso saiu do ar em poucas horas. Bia registrou o boletim, trocou a senha e passou a conferir o Registrato todo mês. Nenhum empréstimo foi aberto no nome dela.",
		"fonte": "Baseado na Cartilha de Segurança para Internet (CERT.br/NIC.br, cartilha.cert.br, licença Creative Commons), no Registrato do Banco Central, na LGPD (art. 5º, II e art. 9º) e na notícia da ANPD sobre a fiscalização de redes de farmácias (gov.br/anpd, 07/02/2025). Empresas, pessoas e endereços são fictícios.",
	}
