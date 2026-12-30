# Rua com luz (proposta para testar)

Caminhada com aceleração, luz 2D de verdade, reflexo no asfalto molhado,
névoa e relâmpago suave na rua do Caso 2. Compare em `rua_antes_e_depois.mp4`.

Esta pasta não altera o jogo atual: o `.gdignore` faz o Godot ignorá-la.

## Como testar
1. Copie `scripts/` e `build/` daqui para a raiz do repositório, aceitando substituir.
2. Abra o projeto no Godot 4.3 e aperte F5.
3. Para desfazer (descarta mudanças não salvas em commit nestes arquivos):
   `git checkout -- scripts build` e apague `scripts/Atmosfera.gd`.

## O que muda
- `scripts/Atmosfera.gd` (novo): luzes, reflexo, névoa, bordas escuras e relâmpago
- `scripts/Detetive.gd`: aceleração, passo pela distância, sombra e respingos
- `scripts/Cena.gd`: a câmera se adianta para o lado em que ele anda
- `scripts/Jogo.gd`: sons de passo
- `scripts/Rua.gd`: liga tudo isso na rua
- `build/web/`: versão Web já exportada com as mudanças

## Falta testar
Desempenho em celular e volume dos passos.
