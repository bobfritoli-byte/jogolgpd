# Pontuação e percentual de acertos

O jogo mede duas coisas diferentes:

1. **Nota do caso (0 a 100):** o desempenho no caso inteiro, com descontos por erros e dicas.
   Serve para o jogador e para o "melhor resultado" de cada caso.
2. **Acertos de primeira (%):** cada decisão do jogo vira uma **questão** registrada como
   certa ou errada **na primeira tentativa**. É este número que mede a maturidade em LGPD
   e segurança da informação.

## O que vira questão

| Minijogo | Uma questão por... | Certa quando... | Pontos na nota |
|---|---|---|---|
| Quiz (diálogo) | pergunta | acerta a primeira opção escolhida | +10 por acerto de primeira |
| Lupa (mensagem, site, e-mail, videochamada) | pista de golpe | encontra a pista sem pedir dica | +10 por pista, −3 por clique em trecho normal, −5 por dica |
| Lupa: clique em trecho normal | clique | sempre errada (confundiu algo normal com golpe) | (já descontado acima) |
| Ligação / plantão | rodada | escolhe a resposta segura | +10 por rodada certa |
| Ordem (plano de resposta) | passo | coloca o passo sem errar antes | +10 por passo, −3 por ordem errada, −8 por armadilha |
| Ordem: armadilha | clique | sempre errada | (já descontado acima) |
| Caso 2 · "Atue rapidamente" | ação certa / ação errada | marcou a certa; não marcou a errada | como antes |

A nota = pontos obtidos ÷ pontos máximos do caso × 100.

## Como o percentual é calculado

- Só vale a **1ª tentativa de cada caso**. Jogar de novo melhora a nota (e a "melhor nota"),
  mas não muda o percentual: ele mostra o que a pessoa já sabia, não o que decorou.
- Percentual = questões certas ÷ questões respondidas (na 1ª tentativa).
- Cada questão tem um **tema**, para medir a maturidade por assunto:

| Tema (código) | Nome no painel |
|---|---|
| `phishing` | Mensagens e sites falsos (phishing) |
| `engenharia_social` | Engenharia social e ligações |
| `canais_oficiais` | Confirmar por canais oficiais |
| `pagamentos` | Boletos, Pix e pagamentos |
| `dados_pessoais` | Dados pessoais e direitos (LGPD) |
| `resposta_incidente` | Resposta a incidentes |
| `seguranca_no_trabalho` | Segurança no trabalho |
| `ia_deepfake` | Golpes com IA (voz e vídeo) |
| `incidentes` | Incidentes de segurança |
| `dados_vazados` | Dados vazados |

## Ranking

Ordem: **total de acertos de primeira** (soma de todos os casos), depois percentual,
depois casos resolvidos. Assim quem joga mais casos e acerta mais sobe, mas acertar
de primeira vale mais que repetir.

Privacidade: aparece com nome ("Maria S.") e de onde é só quem marcou a opção no
cadastro. Os outros aparecem como "Detetive anônimo". O e-mail nunca aparece.

## Casos e temas

| Caso | Foco | Temas principais |
|---|---|---|
| 2 · O Comunicado Suspeito | paciente e funcionário | phishing, incidentes, resposta |
| 3 · A Ligação do Suporte | funcionário | engenharia social, resposta a incidentes |
| 4 · O Laudo Urgente | paciente | phishing, canais oficiais, dados pessoais |
| 5 · O Falso Médico da UTI | familiar de internado | engenharia social, resposta |
| 6 · O Boleto do Reajuste | beneficiário | pagamentos, dados pessoais |
| 7 · O Mutirão Grátis | coleta de dados | phishing, dados pessoais (biometria) |
| 8 · Plantão Sob Pressão | funcionário do hospital | segurança no trabalho, ransomware |
| 9 · O Reembolso com Taxa | pós-atendimento | pagamentos, canais oficiais |
| 10 · A Voz Clonada (IA) | família | golpes com IA, dados pessoais |
| 11 · O Diretor Deepfake (IA) | gestão / DPO | golpes com IA, minimização de dados |

Os casos 4 a 11 ficam em `casos/casoNN.gd` (um arquivo por caso, só dados). Para
criar um caso novo, copie um deles, troque o `id` e os textos: o jogo o encontra sozinho
se ele estiver na lista `ROTEIROS` de `scripts/Jogo.gd`.
