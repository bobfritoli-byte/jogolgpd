# Detetive LGPD

Jogo educativo feito em Godot 4.3 sobre vazamento de dados, golpes digitais e LGPD.
Um detetive velho de Curitiba, uma tenda vazia e uma quadrilha que vende dados e vozes.

![Cenas das Fases 5 e 6 e da moto](docs/imagens/fases5e6.jpg)

## Os três modos

- **Modo História:** seis fases em 3D, da ligação que enganou a Dona Lourdes até a última ficha.
  Tem investigação, conversa, confronto com provas e perseguição de moto. Detalhes em
  [docs/MODO_HISTORIA.md](docs/MODO_HISTORIA.md).
- **Academia:** os casos 2 a 11 em pixel art, com nota, ranking e painel. Serve para treinamento.
- **Passeio de moto:** a cidade aberta, com rampas. Descer num círculo de luz abre aquela fase.

## Abrir no computador

1. Baixe o [Godot 4.3](https://godotengine.org/download/archive/4.3-stable/) (versão padrão, sem .NET).
2. Baixe o projeto: `git clone -b jogo-completo https://github.com/bobfritoli-byte/jogolgpd.git`
   ou, no GitHub, escolha o ramo `jogo-completo` e use **Code > Download ZIP**.
3. No Godot, clique em **Importar**, escolha o arquivo `project.godot` e aguarde a primeira leitura.
4. Aperte **F5** para jogar.

| | A pé | Na moto |
|---|---|---|
| WASD ou setas | Andar | W acelera, S freia e dá ré, A e D viram |
| Shift | Correr | Empinar |
| Espaço | Investigar | Derrapar |
| E | Investigar | Descer, parado no círculo de luz |
| Mouse | Arrastar para olhar | Arrastar para olhar |
| Tab / M | Caderno / música | Música (M) |

No celular, os botões aparecem na tela.

## Academia: os casos

Quem joga pode se cadastrar (nome, de onde é, e-mail, aceite do aviso de privacidade), e as
notas vão para um painel de administração. O cadastro é **opcional**. Para exigir, como num
treinamento de empresa, mude para `cadastro_obrigatorio=true` na seção `[detetive]` do
`project.godot` e exporte de novo.

- **Caso 2 · O Comunicado Suspeito:** SMS falso depois de um vazamento.
- **Caso 3 · A Ligação do Suporte:** falso suporte de TI por telefone, acesso remoto,
  código de verificação e a resposta ao incidente com a encarregada de dados, Juliana.
- **Caso 4 · O Laudo Urgente:** exame com "alteração grave" e Pix para pessoa física.
- **Caso 5 · O Falso Médico da UTI:** ligação de madrugada com barra de pânico; confirmar no posto.
- **Caso 6 · O Boleto do Reajuste:** inspeção de e-mail e boleto (remetente, beneficiário, CNPJ).
- **Caso 7 · O Mutirão Grátis:** site clonado por QR code pedindo senha, documento e selfie.
- **Caso 8 · Plantão Sob Pressão:** anexo `.exe`, falsa TI pedindo senha, pendrive e ransomware.
- **Caso 9 · O Reembolso com Taxa:** pagar para receber é contradição; portal do beneficiário.
- **Caso 10 · A Voz Clonada (IA):** voz da filha clonada por IA; palavra-segura da família.
- **Caso 11 · O Diretor Deepfake (IA):** videochamada falsa pedindo planilha de pacientes.

Cada decisão vira uma questão certa/errada com tema; o jogo mostra o **percentual de acertos
de primeira**, há um **ranking** (nome só com opt-in) e o painel `/admin` mostra a maturidade
por tema, caso e unidade, com exportação CSV/JSON. Veja `deploy/PONTUACAO.md` e
`deploy/DADOS_DASHBOARD.md`.

### Caso 2
O jogador é um detetive numa cidade chuvosa: lê a notícia do vazamento, recusa o
"vendedor" de dados vazados, examina com a lupa um SMS falso, responde às perguntas
da analista de segurança e ajuda a vítima a agir rápido. No fim recebe um relatório
com nota e um caderno de revisão.

Feito para treinamento de colaboradores da área da saúde e para o público em geral
(dados de saúde são dados sensíveis pela LGPD).

## Publicar
- **Online:** publique `build/web` (veja [deploy/DEPLOY_OCI.md](deploy/DEPLOY_OCI.md) ou, para o Claude Code fazer por você, [deploy/GUIA_CLAUDE_OCI.md](deploy/GUIA_CLAUDE_OCI.md)).
- **Num servidor pequeno:** serve. Ele só entrega arquivos; quem desenha o jogo é o aparelho de
  quem joga. O instalador já deixa o motor comprimido.
- **Para testar com cadastro e painel:** `python deploy/servidor_local.py` e abra
  http://localhost:8060 (painel em http://localhost:8060/admin, usuário e senha `admin`).

## O que o jogo ensina
| Etapa | Lição | Fonte |
|---|---|---|
| Telão de notícias | Confirmar avisos de vazamento pelos canais oficiais | Fascículo, p. 4 |
| Sujeito de capuz | Não comprar dados vazados nem usar sites de "consulta" | p. 11 |
| Cartaz da clínica | Dado de saúde é dado pessoal sensível (LGPD art. 5º, II e art. 11) | LGPD |
| Lupa no SMS | Remetente, urgência, pedido de senha, link falso, Pix, nome vazado | p. 8 |
| Íris (analista) | IA em golpes; entender o vazamento; avisar o encarregado (DPO) | p. 4 |
| Atue rapidamente | Trocar senhas, 2 etapas, banco, extratos, DPO, contatos | p. 5, 6 e 8 |
| Epílogo | Sem resposta do controlador? Denúncia à ANPD | p. 10 |

### Caso 3
| Etapa | Lição |
|---|---|
| Recado da Juliana | Quem é o encarregado de dados (DPO), LGPD art. 5º VIII e art. 41 |
| Mural de ramais | Ter os canais oficiais à mão para ligar de volta |
| Ligação ao vivo | Não confirmar nada, não instalar acesso remoto, não passar código, não guardar segredo |
| Escuta da gravação | Sinais do falso suporte: número externo, nome da chefia, medo, acesso remoto, código, segredo |
| Íris (TI) | Suporte legítimo, verificação em duas etapas, isolar o computador sem apagar provas |
| Plano da Juliana | Conter, trocar senhas, registrar, avaliar risco, comunicar ANPD e titulares (art. 48; Res. CD/ANPD 15/2024: 3 dias úteis), orientar a equipe |

## Estrutura
- `cenas/` cenas do Godot
- `casos/` casos 4 a 11, um arquivo de dados por caso, rodados por `scripts/Investigacao.gd`
- `scripts/` toda a lógica (GDScript); `Jogo.gd` é o autoload com estado, sons e tema
- `assets/` imagens, modelos 3D e músicas (origem e licenças em [docs/CREDITOS.md](docs/CREDITOS.md))
- `tools/` scripts que refazem as imagens e os modelos
- `docs/` Modo História, créditos e imagens
- `tests/teste.tscn` joga todos os casos e as seis fases sozinho e confere tudo
- `build/web/` versão Web já exportada
- `deploy/` API de cadastro (`api.py`), aviso de privacidade, servidor local, exportação, nginx, instalação na OCI

## Desenvolvimento
```bash
# teste de ponta a ponta (sem janela)
godot --headless --path . res://tests/teste.tscn
# só uma parte: historia1 a historia6, ou historiam para a moto
SO=historia5 godot --headless --path . res://tests/teste.tscn
# exportar para a Web (precisa dos export templates 4.3)
GODOT=/caminho/do/godot deploy/exportar.sh
```
**Atenção:** os testes **apagam o progresso salvo** do jogo neste computador. Rode um por vez, porque
todos usam o mesmo arquivo.

O tema visual fica em `tema.tres`, gerado por `tools/salvar_tema.gd` a partir de `Jogo._criar_tema()`.

## Créditos e avisos
- Conteúdo baseado no fascículo **"Vazamento de Dados"** da Cartilha de Segurança para
  Internet (CERT.br/NIC.br, 2024), https://cartilha.cert.br, licença Creative Commons.
  Este jogo **não** é material oficial do CERT.br, do NIC.br nem da ANPD.
- A Horizonte Saúde, a Clínica Horizonte, Nova Aurora e todas as pessoas são fictícias.
- Personagens gerados com [PixelLab](https://www.pixellab.ai). Cenários, sons e música
  são gerados por código.
- Motor: [Godot Engine](https://godotengine.org) 4.3 (licença MIT).
