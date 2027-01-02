# Modo História: fases, arquivos e testes

Seis fases em 3ª pessoa, cada uma num `scripts/FaseN.gd`. Para criar outra, faça um arquivo com os mesmos campos (a base é `scripts/Fase.gd`) e registre em `scripts/Historia.gd`.

## Fase 1 ("A ligação que sabia tudo")

3ª pessoa numa quadra em 3D, com dois interiores (casa da Dona Lourdes e agência da Previdência), 12 pistas e caderno.

- `scripts/Historia.gd`: andar, câmera, toque, entrar nos lugares, salvar o progresso.
- `scripts/Fase1.gd`: enredo, papéis, falas e o quadro "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Quadra3D.gd`: a quadra e as salas (aproveita `Rua3D.gd`).
- `scripts/Boneco3D.gd`: as pessoas em 3D. Escolhe a animação, casa a velocidade com o chão e mexe cabeça, boca e cachecol.
- `assets/gente/`: malhas, texturas e animações da **Microsoft Rocketbox** (licença MIT, grátis; mantenha o `LICENCA.txt`), já modificadas.
- `tools/preparar_gente.py`: refaz `assets/gente/` a partir do clone de `microsoft/Microsoft-Rocketbox` (precisa de `pip install bpy numpy pillow`).
- `scripts/Jogo.gd`: ganhou `passo(piso)`, com sons para madeira, piso, calçada, asfalto e poça.
- `scripts/Documento.gd`: o papel em que se toca na linha suspeita.
- `tools/preparar_historia.py`: gera as imagens de `assets/historia/`.
- Testar só esta fase: `SO=historia1 godot --headless --path . res://tests/teste.tscn`
- `scripts/Quadra3D.gd` (`tenda`), `Mente.gd` e `Computador.gd`: a tenda da Zaíra. `Mente.gd` é o grafo das provas (nós, ligações e textos ficam nas constantes do começo). A barra "Clareza" cai com erros, paga uma ajuda nos papéis e volta inteira ao pensar na tenda.
- **Para ligar o jogo da Zaíra:** preencha `JOGO_DA_ZAIRA` no começo de `scripts/Computador.gd` com um endereço `https://` ou uma cena `res://`.
- Música "A Última Ficha" (`assets/musica/ultima_ficha.mp3`) toca na rua e abaixa nos interiores. Botão "Música" na tela inicial e no jogo, ou tecla M.
- Na tenda toca `assets/musica/zaira.mp3` (o mantra da Zaíra), no radinho dela. Cada lugar escolhe a sua em `Historia.gd`, com `Jogo.trilha(nome)`.
- A rua ganhou vida: Bar Noir com mesas de ferro e quatro fregueses, garçom, mais pedestres, dois cachorros, dois gatos e o ligeirinho Inter 2 parado na estação-tubo. Tudo em `Quadra3D.gd` (`_mesas_do_bar`, `_ligeirinho`) e `Historia.gd` (`_povoar`, `_mover_bichos`). Depois do carinho, o caramelo segue o detetive.
- `assets/bichos/`: animais do Quaternius (CC0, domínio público), refeitos por `tools/preparar_bichos.py` a partir de `ShibaInu.gltf` e `Husky.gltf` do pacote Ultimate Animated Animals.
- O criador do jogo está na rua: Rodgers, ao lado do sedã prata, dá uma dica conforme a etapa do caso. As falas ficam em `Fase1.gd` (`_rodgers`, `dica` e `dica_extra`), o carro em `Carro3D.gd` (material com reflexo da rua) e `tools/modelar_carro.py` (forma e pintura, desenho próprio sem marca e com placa inventada; refaz `assets/carro/`) e o lugar dos dois nas constantes `CARRO` e `CRIADOR` de `Quadra3D.gd`. Retrato: `assets/historia/rodgers_rosto.png`.

## Fase 2 ("O dinheiro tem pressa")

Na manhã seguinte, com neblina, o detetive segue o dinheiro: banco, pensão, a sala 12 do Edifício Aurora e o largo. São 12 pistas, três interiores e a primeira briga (desviar três vezes do capanga "Conta Corrente"). Abre no fim da Fase 1 ou na tela inicial do Modo História.

- `scripts/Fase.gd`: a base de toda fase.
- `scripts/Fase2.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Calcadao3D.gd`: o calçadão, o largo (fonte, igreja, casarões, bondinho, estufa) e as salas. Desenhos próprios, inspirados em Curitiba.
- `scripts/Historia.gd`: serve a todas as fases e cuida da briga (`duelo`, com teclas ou toque).
- `assets/gente/`: sete pessoas novas, também da Microsoft Rocketbox (MIT), incluindo os dois ajudantes do Rodgers, que são bonecos genéricos e sem nome.
- `assets/bichos/capivara.glb`: desenho próprio, refeito por `tools/modelar_capivara.py`.
- `assets/carro/seda_capo.glb`: o sedã com o capô aberto, de `tools/modelar_carro.py`.
- Testar só esta fase: `SO=historia2 godot --headless --path . res://tests/teste.tscn`

## Fase 3 ("Temos vagas")

O detetive arruma emprego de programador COBOL na "NA Conecta", uma central de golpes que diz ter mais de 60 funcionários. Ele passa na entrevista, conversa com cada atendente, atrapalha os robôs, ganha a confiança do dono desconfiado, toma café com a equipe e faz a denúncia por e-mail. No dia seguinte, ouve o resultado no rádio. Abre no fim da Fase 2 ou na tela inicial do Modo História.

- `scripts/Fase3.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Centro3D.gd`: a rua velha, o Edifício Imperial, a central e o escritório do detetive.
- `scripts/Nuvem.gd`: o balãozinho de pensamento. Em qualquer fase, a fala `["Pensamento", "texto"]` vai para o balão, e `h.pensa("texto")` mostra um pensamento solto enquanto ele anda.
- `scripts/Programa.gd`: o terminal em que se montam as instruções dos robôs. `scripts/Email.gd`: a denúncia com anexos.
- `assets/gente/`: sete pessoas novas, também da Microsoft Rocketbox (MIT). A barriga e os lábios são ajustes de `tools/preparar_gente.py`.
- `tools/preparar_fase3.py`: refaz os objetos desta fase em `assets/historia/`.
- Testar só esta fase: `SO=historia3 godot --headless --path . res://tests/teste.tscn`

## Fase 4 ("A festa de sábado")

O disco com as vozes roubadas na Fase 3 vai a leilão num baile beneficente, num teatro de arame no meio do lago. As provas da Fase 3 (o livro de visitas da Suélen, os discos e o "sim" colado) já vêm no caderno e servem no confronto final. O barulho do baile gasta a clareza, e só a tenda da Zaíra devolve: ali o detetive liga as provas antes de subir ao palco. Abre no fim da Fase 3 ou na tela inicial do Modo História.

- `scripts/Fase4.gd`: enredo, papéis, falas, quadro de provas, as quatro mentiras e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Parque3D.gd`: o parque à noite, a tenda, a passarela, o teatro, os pedalinhos, o salão e os bastidores. Desenhos próprios, inspirados em Curitiba.
- `scripts/Confronto.gd`: a disputa de mentira contra prova. Serve para qualquer fase.
- `scripts/Boneco3D.gd`: `danca = "conduz"` ou `"segue"` põe os braços de quem dança junto.
- `assets/gente/`: cinco pessoas novas, também da Microsoft Rocketbox (MIT).
- `tools/preparar_fase4.py`: refaz os objetos desta fase em `assets/historia/`.
- No navegador, o modo leve agora começa ligado também no computador: a rua completa da Fase 1 apareceu vazia num navegador de teste.
- Testar só esta fase: `SO=historia4 godot --headless --path . res://tests/teste.tscn`

## Fase 5 ("A faixa 1")

A voz da Zaíra no disco saiu de uma exposição num museu em forma de olho. O detetive compara ondas de som, recusa uma senha emprestada, acha três papéis no acervo e alcança o ônibus das cinco, de moto, para falar com o rapaz de capuz. São 10 pistas.

- `scripts/Fase5.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Museu3D.gd`: a praça, a estação-tubo, o biarticulado, a rampa e o museu. Desenhos próprios, inspirados em Curitiba.
- `scripts/Ondas.gd`: a comparação de ondas de som.
- `tools/preparar_fase5.py`: refaz os objetos das Fases 5 e 6 em `assets/historia/`.
- Testar só esta fase: `SO=historia5 godot --headless --path . res://tests/teste.tscn`

## Fase 6 ("A última ficha"), o final

O jardim com a estufa, a tenda reencontrada, a torre panorâmica, a fuga da vilã, o desligamento seguro, o aviso às vítimas e a última ligação no orelhão. São 14 pistas, 7 delas trazidas dos casos anteriores.

- `scripts/Fase6.gd`: enredo, papéis, falas, as três mentiras, o aviso e "O que é real", com as fontes.
- `scripts/Jardim3D.gd`: o jardim, o labirinto, o orelhão, a estufa e o alto da torre.
- `assets/gente/`: quatro pessoas novas nas Fases 5 e 6, também da Microsoft Rocketbox (MIT).
- Testar só esta fase: `SO=historia6 godot --headless --path . res://tests/teste.tscn`

## A moto no Modo História

A porta "Perseguição" da tela inicial virou "Passeio de moto". As perseguições agora são parte das Fases 5 e 6, e em toda fase a moto fica estacionada perto do começo: dá para subir, rodar pela cidade e descer em qualquer lugar da história.

- `scripts/Pilotagem.gd`: a pilotagem (acelerar, frear, derrapar, empinar, saltar), câmera, trânsito, mapa, velocímetro e as missões `livre`, `seguir` e `placa`. A velocidade máxima fica nas constantes do começo; força e aderência, na função `passo`.
- `scripts/Cidade3D.gd`: a cidade aberta, com 16 quarteirões, rampas e os seis lugares da história.
- `scripts/Moto3D.gd`: a moto e o piloto. `scripts/Passeio.gd`: o passeio aberto pela tela inicial.
- `scripts/Historia.gd`: `h.pilotar({...})` abre uma missão de moto em qualquer fase.
- PC: W acelera, S freia e dá ré, A e D viram, Espaço derrapa, Shift empina. Celular: polegar esquerdo vira, botões à direita.
- A perseguição antiga (`Perseguicao.gd` e `Perseguicao3D.gd`) continua nos arquivos, e a 2D segue como caso extra da Academia.
- Testar só a moto: `SO=historiam godot --headless --path . res://tests/teste.tscn`

## Som na web

- `scripts/Musica.gd` toca as músicas. No computador usa o motor; no navegador, a música vem aos poucos pelo próprio navegador. Pelo motor, cada troca de música ocupava uns 120 MB e o celular podia derrubar a página.
- O trecho em JavaScript mora em `Musica.gd`, e `deploy/exportar.sh` o copia para `build/web/musica.js`.

## O que falta testar com gente de verdade

- Celular real: fluidez e som, principalmente no iPhone.
- Ritmo das conversas e dificuldade das brigas e das perseguições.
- Com o modo leve desligado, a rua da Fase 1 apareceu vazia num navegador de teste. A causa não foi encontrada.
- Joystick ainda não funciona.
