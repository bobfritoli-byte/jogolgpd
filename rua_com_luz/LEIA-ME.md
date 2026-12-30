# Rua com luz (proposta para testar)

Caminhada com aceleração, luz 2D de verdade, reflexo no asfalto molhado,
névoa e relâmpago suave na rua do Caso 2. As oito fachadas em pixel art
substituem os prédios desenhados por código. O detetive chega de moto e há dois
carros parados. A recepção da clínica também foi
refeita. A abertura virou uma cena, com cadastro
e menu redesenhados. O Caso 3 (escritório,
administrativo e sala da Juliana) também está pronto. Veja
`caso_3_cenarios.mp4`, `abertura.mp4`, `dentro_da_clinica.mp4` (recepção), `chegada_de_moto.mp4`
(chegada, com som),
`rua_com_fachadas.mp4` (a rua inteira) e `rua_antes_e_depois.mp4` (só a luz e a caminhada).

Esta pasta não altera o jogo atual: o `.gdignore` faz o Godot ignorá-la.

## Como testar
1. Copie `assets/`, `scripts/`, `tests/`, `tools/` e `build/` daqui para a raiz do repositório, aceitando substituir.
2. Abra o projeto no Godot 4.3 e aperte F5.
3. Para desfazer (descarta mudanças não salvas em commit nestes arquivos):
   `git checkout -- scripts tests build` e apague `scripts/Atmosfera.gd`, `scripts/Abertura.gd`, `scripts/Interior.gd`,
   `assets/cenario/`, `tools/preparar_predios.py`,
   `tools/preparar_clinica.py`, `tools/preparar_caso3.py` e `tools/desenhar_veiculos.py`.

## O que muda
- `scripts/Atmosfera.gd` (novo): luzes, reflexo, névoa, bordas escuras e relâmpago
- `scripts/Detetive.gd`: aceleração, passo pela distância, sombra e respingos
- `scripts/Cena.gd`: a câmera se adianta para o lado em que ele anda
- `scripts/Jogo.gd`: sons de passo e da moto
- `scripts/Rua.gd`: liga tudo isso na rua, que ficou mais comprida (1800 para 2355 px)
- `assets/cenario/rua/`: fachadas e, em `*_luz.png`, só as janelas acesas
- `tools/preparar_predios.py`: converte as imagens originais para o tamanho do jogo
- `tools/desenhar_veiculos.py`: desenha a moto e os carros (`carro_*.png`, `moto*.png`)
- `scripts/Abertura.gd` (novo), `scripts/Cadastro.gd` e `scripts/Titulo.gd`: abertura
- `scripts/Interior.gd` (novo), `Agencia.gd`, `Administrativo.gd` e `SalaDPO.gd`: Caso 3
- `scripts/Clinica.gd`, `scripts/Npc.gd` e `assets/cenario/clinica/`: recepção nova, com a salinha de TI e pacientes na espera
- `tools/preparar_clinica.py`: monta a recepção a partir das imagens originais
- `tests/teste.gd`: usa as novas posições da rua
- `build/web/`: versão Web já exportada com as mudanças

## Falta testar
Desempenho em celular e volume dos passos.
