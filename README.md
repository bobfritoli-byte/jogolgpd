# Detetive LGPD · Caso 2: O Comunicado Suspeito

Jogo educativo em pixel art (Godot 4.3) sobre vazamento de dados, golpes digitais e LGPD.
O jogador é um detetive numa cidade chuvosa: lê a notícia do vazamento, recusa o
"vendedor" de dados vazados, examina com a lupa um SMS falso, responde às perguntas
da analista de segurança e ajuda a vítima a agir rápido. No fim recebe um relatório
com nota e um caderno de revisão.

Feito para treinamento de colaboradores da área da saúde e para o público em geral
(dados de saúde são dados sensíveis pela LGPD).

## Jogar
- **Online:** publique `build/web` (veja [deploy/DEPLOY_OCI.md](deploy/DEPLOY_OCI.md) ou, para o Claude Code fazer por você, [deploy/GUIA_CLAUDE_OCI.md](deploy/GUIA_CLAUDE_OCI.md)).
- **Música:** coloque `assets/musica/fundo.ogg` ou `fundo.mp3` e exporte de novo; sem arquivo, toca a trilha sintetizada.
- **No computador:** `python deploy/servidor_local.py` e abra http://localhost:8060.
- **No editor:** abra a pasta no Godot 4.3 e aperte F5.

Controles: A/D ou setas para andar, E/Espaço/clique para investigar, Tab para o caderno.
No celular aparecem botões na tela.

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

## Estrutura
- `cenas/` cenas do Godot (Título, Rua, Clínica, Relatório)
- `scripts/` toda a lógica (GDScript); `Jogo.gd` é o autoload com estado, sons e tema
- `assets/personagens/` sprites do PixelLab (ver `FONTE.txt`)
- `tests/teste.tscn` joga o caso inteiro sozinho e confere o resultado
- `build/web/` versão Web já exportada
- `deploy/` servidor local, script de exportação, nginx, instalação na OCI

## Desenvolvimento
```bash
# teste de ponta a ponta (sem janela)
godot --headless --path . res://tests/teste.tscn
# exportar para a Web (precisa dos export templates 4.3)
GODOT=/caminho/do/godot deploy/exportar.sh
```
O tema visual fica em `tema.tres`, gerado por `tools/salvar_tema.gd` a partir de `Jogo._criar_tema()`.

## Créditos e avisos
- Conteúdo baseado no fascículo **"Vazamento de Dados"** da Cartilha de Segurança para
  Internet (CERT.br/NIC.br, 2024), https://cartilha.cert.br, licença Creative Commons.
  Este jogo **não** é material oficial do CERT.br, do NIC.br nem da ANPD.
- A Horizonte Saúde, a Clínica Horizonte, Nova Aurora e todas as pessoas são fictícias.
- Personagens gerados com [PixelLab](https://www.pixellab.ai). Cenários, sons e música
  são gerados por código.
- Motor: [Godot Engine](https://godotengine.org) 4.3 (licença MIT).
