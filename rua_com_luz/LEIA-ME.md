# Rua com luz (proposta para testar)

Caminhada com aceleração, luz 2D de verdade, reflexo no asfalto molhado,
névoa e relâmpago suave na rua do Caso 2. As oito fachadas em pixel art
substituem os prédios desenhados por código. O detetive chega de moto e há dois
carros parados. A recepção da clínica também foi
refeita. A abertura virou uma cena, com cadastro
e menu redesenhados. O Caso 3 (escritório,
administrativo e sala da Juliana) também está pronto, e
o Caso 7 ganhou rua nova, táxi e o interior da farmácia. O Caso 11 ganhou a sala da
diretoria com o diretor falso na TV. Veja `caso_11.mp4`, `caso_7.mp4`,
`caso_3_cenarios.mp4`, `abertura.mp4`, `dentro_da_clinica.mp4` (recepção), `chegada_de_moto.mp4`
(chegada, com som),
`rua_com_fachadas.mp4` (a rua inteira) e `rua_antes_e_depois.mp4` (só a luz e a caminhada).

Esta pasta não altera o jogo atual: o `.gdignore` faz o Godot ignorá-la.

## Como testar
1. Copie `assets/`, `casos/`, `cenas/`, `scripts/`, `tests/`, `tools/` e `build/` daqui para a raiz do repositório, aceitando substituir.
2. Abra o projeto no Godot 4.3 e aperte F5.
3. Para desfazer, se ainda não fez commit depois de copiar (descarta tudo o
   que não estiver em commit nessas pastas): `git checkout -- assets casos scripts tests tools build`
   e depois `git clean -fd assets cenas scripts tools`.

## O que muda
- `scripts/Atmosfera.gd` (novo): luzes, reflexo, névoa, bordas escuras e relâmpago
- `scripts/Detetive.gd`: aceleração, passo pela distância, sombra e respingos
- `scripts/Cena.gd`: a câmera se adianta para o lado em que ele anda
- `scripts/Jogo.gd`: sons de passo e da moto
- `scripts/Rua.gd`: liga tudo isso na rua, que ficou mais comprida (1800 para 2645 px, com um prédio residencial novo)
- `assets/cenario/rua/`: fachadas e, em `*_luz.png`, só as janelas acesas
- `tools/preparar_predios.py`: converte as imagens originais (lojas, residenciais e a moto do vazador) para o tamanho do jogo
- `tools/desenhar_veiculos.py`: desenha a moto e os carros (`carro_*.png`, `moto*.png`)
- `scripts/Abertura.gd` (novo), `scripts/Cadastro.gd` e `scripts/Titulo.gd`: abertura
- `scripts/Quarteirao.gd`, `Farmacia.gd` e `Veiculos.gd` (novos), `Investigacao.gd` e `casos/caso07.gd`: Caso 7
- `cenas/` (nova pasta para copiar também), `scripts/Perseguicao.gd` e `scripts/Boletim.gd` (novos): a perseguição de moto e o boletim de ocorrência. Veja `perseguicao.mp4`
- `scripts/Perseguicao3D.gd`, `Rua3D.gd` e `Veiculos3D.gd` (novos): protótipo 3D da perseguição, com teclado ou toque e um modo leve para celular (`tools/preparar_atlas3d.py`). As motos são desenhos de costas (`tools/preparar_motos3d.py`); carros, fumaça e poças são feitos em código
- `scripts/Titulo.gd` e `scripts/Casos.gd`: tela inicial com três portas e quadro da Academia. O cadastro virou opcional; para exigir de novo, crie `cadastro_obrigatorio=true` na seção `[detetive]` do `project.godot`
- `scripts/Diretoria.gd` (novo) e `casos/caso11.gd`: Caso 11
- `scripts/Interior.gd` (novo), `Agencia.gd`, `Administrativo.gd` e `SalaDPO.gd`: Caso 3
- `scripts/Clinica.gd`, `scripts/Npc.gd` e `assets/cenario/clinica/`: recepção nova, com a salinha de TI e pacientes na espera
- `tools/preparar_clinica.py`: monta a recepção a partir das imagens originais
- `tests/teste.gd`: usa as novas posições da rua
- `build/web/`: versão Web já exportada com as mudanças

## Falta testar
Desempenho em celular, volume dos passos e dificuldade da perseguição com jogadores de verdade.


## Modo História: protótipo da Fase 1 ("A ligação que sabia tudo")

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
- Alterados: `Titulo.gd` (a porta abre a fase) e `Dialogo.gd` (retratos novos).
- Testar só este modo: `SO=historia godot --headless --path . res://tests/teste.tscn`
- Para desfazer: volte `Titulo.gd` e `Dialogo.gd` e apague os arquivos novos acima, `cenas/Historia.tscn` e `assets/historia/`.
- `scripts/Quadra3D.gd` (`tenda`), `Mente.gd` e `Computador.gd`: a tenda da Zaíra. `Mente.gd` é o grafo das provas (nós, ligações e textos ficam nas constantes do começo). A barra "Clareza" cai com erros, paga uma ajuda nos papéis e volta inteira ao pensar na tenda.
- **Para ligar o jogo da Zaíra:** preencha `JOGO_DA_ZAIRA` no começo de `scripts/Computador.gd` com um endereço `https://` ou uma cena `res://`.
- Música "A Última Ficha" (`assets/musica/ultima_ficha.mp3`) toca na rua e abaixa nos interiores. Botão "Música" na tela inicial e no jogo, ou tecla M.
- Na tenda toca `assets/musica/zaira.mp3` (o mantra da Zaíra), no radinho dela. Cada lugar escolhe a sua em `Historia.gd`, com `Jogo.trilha(nome)`.
- A rua ganhou vida: Bar Noir com mesas de ferro e quatro fregueses, garçom, mais pedestres, dois cachorros, dois gatos e o ligeirinho Inter 2 parado na estação-tubo. Tudo em `Quadra3D.gd` (`_mesas_do_bar`, `_ligeirinho`) e `Historia.gd` (`_povoar`, `_mover_bichos`). Depois do carinho, o caramelo segue o detetive.
- `assets/bichos/`: animais do Quaternius (CC0, domínio público), refeitos por `tools/preparar_bichos.py` a partir de `ShibaInu.gltf` e `Husky.gltf` do pacote Ultimate Animated Animals.
- O criador do jogo está na rua: Rodgers, ao lado do sedã prata, dá uma dica conforme a etapa do caso. As falas ficam em `Fase1.gd` (`_rodgers`, `dica` e `dica_extra`), o carro em `Carro3D.gd` (material com reflexo da rua) e `tools/modelar_carro.py` (forma e pintura, desenho próprio sem marca e com placa inventada; refaz `assets/carro/`) e o lugar dos dois nas constantes `CARRO` e `CRIADOR` de `Quadra3D.gd`. Retrato: `assets/historia/rodgers_rosto.png`.

## Modo História: Fase 2 ("O dinheiro tem pressa")

Na manhã seguinte, com neblina, o detetive segue o dinheiro: banco, pensão, a sala 12 do Edifício Aurora e o largo. São 12 pistas, três interiores e a primeira briga (desviar três vezes do capanga "Conta Corrente"). Abre no fim da Fase 1 ou na tela inicial do Modo História.

- `scripts/Fase.gd`: a base de toda fase. Para criar a Fase 3, faça um `Fase3.gd` com os mesmos campos e registre em `Historia.gd`.
- `scripts/Fase2.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Calcadao3D.gd`: o calçadão, o largo (fonte, igreja, casarões, bondinho, estufa) e as salas. Desenhos próprios, inspirados em Curitiba.
- `scripts/Historia.gd`: serve às duas fases e cuida da briga (`duelo`, com teclas ou toque).
- `assets/gente/`: sete pessoas novas, também da Microsoft Rocketbox (MIT), incluindo os dois ajudantes do Rodgers, que são bonecos genéricos e sem nome.
- `assets/bichos/capivara.glb`: desenho próprio, refeito por `tools/modelar_capivara.py`.
- `assets/carro/seda_capo.glb`: o sedã com o capô aberto, de `tools/modelar_carro.py`.
- Testar só esta fase: `SO=historia2 godot --headless --path . res://tests/teste.tscn`
- Falta testar: desempenho em celular de verdade e dificuldade da briga com jogadores.

## Modo História: Fase 3 ("Temos vagas")

O detetive arruma emprego de programador COBOL na "NA Conecta", uma central de golpes que diz ter mais de 60 funcionários. Ele passa na entrevista, conversa com cada atendente, atrapalha os robôs, ganha a confiança do dono desconfiado, toma café com a equipe e faz a denúncia por e-mail. No dia seguinte, ouve o resultado no rádio. Abre no fim da Fase 2 ou na tela inicial do Modo História.

- `scripts/Fase3.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Centro3D.gd`: a rua velha, o Edifício Imperial, a central e o escritório do detetive.
- `scripts/Nuvem.gd`: o balãozinho de pensamento. Em qualquer fase, a fala `["Pensamento", "texto"]` vai para o balão, e `h.pensa("texto")` mostra um pensamento solto enquanto ele anda.
- `scripts/Programa.gd`: o terminal em que se montam as instruções dos robôs. `scripts/Email.gd`: a denúncia com anexos.
- `assets/gente/`: sete pessoas novas, também da Microsoft Rocketbox (MIT). A barriga e os lábios são ajustes de `tools/preparar_gente.py`.
- `tools/preparar_fase3.py`: refaz os objetos desta fase em `assets/historia/`.
- Testar só esta fase: `SO=historia3 godot --headless --path . res://tests/teste.tscn`
- Falta testar: desempenho em celular de verdade e ritmo das conversas com jogadores.

## Modo História: Fase 4 ("A festa de sábado")

O disco com as vozes roubadas na Fase 3 vai a leilão num baile beneficente, num teatro de arame no meio do lago. As provas da Fase 3 (o livro de visitas da Suélen, os discos e o "sim" colado) já vêm no caderno e servem no confronto final. O barulho do baile gasta a clareza, e só a tenda da Zaíra devolve: ali o detetive liga as provas antes de subir ao palco. Abre no fim da Fase 3 ou na tela inicial do Modo História.

- `scripts/Fase4.gd`: enredo, papéis, falas, quadro de provas, as quatro mentiras e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Parque3D.gd`: o parque à noite, a tenda, a passarela, o teatro, os pedalinhos, o salão e os bastidores. Desenhos próprios, inspirados em Curitiba.
- `scripts/Confronto.gd`: a disputa de mentira contra prova. Serve para qualquer fase.
- `scripts/Boneco3D.gd`: `danca = "conduz"` ou `"segue"` põe os braços de quem dança junto.
- `assets/gente/`: cinco pessoas novas, também da Microsoft Rocketbox (MIT).
- `tools/preparar_fase4.py`: refaz os objetos desta fase em `assets/historia/`.
- No navegador, o modo leve agora começa ligado também no computador: a rua completa da Fase 1 apareceu vazia num navegador de teste.
- Testar só esta fase: `SO=historia4 godot --headless --path . res://tests/teste.tscn`
- Falta testar: desempenho em celular de verdade e ritmo das conversas com jogadores.

## Modo História: Fase 5 ("A faixa 1")

A voz da Zaíra no disco saiu de uma exposição num museu em forma de olho. O detetive compara ondas de som, recusa uma senha emprestada, acha três papéis no acervo e alcança o ônibus das cinco, de moto, para falar com o rapaz de capuz. São 10 pistas.

- `scripts/Fase5.gd`: enredo, papéis, falas, quadro de provas e "O que é real", com as fontes. Para mudar textos, é só aqui.
- `scripts/Museu3D.gd`: a praça, a estação-tubo, o biarticulado, a rampa e o museu. Desenhos próprios, inspirados em Curitiba.
- `scripts/Ondas.gd`: a comparação de ondas de som.
- `tools/preparar_fase5.py`: refaz os objetos das Fases 5 e 6 em `assets/historia/`.
- Testar só esta fase: `SO=historia5 godot --headless --path . res://tests/teste.tscn`

## Modo História: Fase 6 ("A última ficha"), o final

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
- Falta testar: celular de verdade, sons e dificuldade com jogadores.

## Correção: a página recarregava ao entrar na tenda, e o som no celular

- Na web, o motor abria cada música inteira na memória (uns 120 MB por troca). Na tenda entrava a terceira, e o celular podia derrubar a página. Agora `scripts/Musica.gd` toca a música aos poucos, pelo navegador: o som usado na tenda caiu de 515 MB para 16 MB.
- As músicas passaram de OGG para MP3, que todo navegador toca.
- O som é acordado a cada toque na tela. No iPhone, o jogo pede para tocar mesmo com a chave de silencioso ligada.
- O progresso é salvo antes de entrar em qualquer lugar.
- `build/web/index.html` leva o tocador antes do motor. Se exportar com `--export-release`, o jogo ainda o cria sozinho, desde que a página permita `eval`.
