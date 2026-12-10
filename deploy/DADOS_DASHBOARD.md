# Dados para o dashboard

Tudo fica no SQLite do servidor (`/var/lib/detetive-lgpd/dados.db`) e pode ser baixado
pelo painel `/admin` (usuário `admin`). Os CSV usam `;` e têm BOM (abrem direto no Excel
e no Power BI com acentos certos).

| Arquivo | Uma linha por | Uso |
|---|---|---|
| `/admin/respostas.csv` | questão respondida | **base do dashboard de maturidade** |
| `/admin/resultados.csv` | tentativa de caso | notas, evolução, tentativas |
| `/admin/participantes.csv` | pessoa | lista de quem jogou, com totais |
| `/admin/dados.json` | tudo acima + agregados | integrações (Power BI, scripts) |

Para automatizar (ex.: atualizar o Power BI todo dia):

```bash
curl -u admin:SENHA https://SEU_DOMINIO/admin/respostas.csv -o respostas.csv
```

## respostas.csv

| Coluna | Exemplo | Significado |
|---|---|---|
| participante_id | `foWc2Gjg...` | id anônimo da pessoa (junta com as outras planilhas) |
| origem | `Unidade Centro` | de onde a pessoa é (o que ela digitou no cadastro) |
| caso | `10` | número do caso |
| tentativa | `1` | 1 = primeira vez que jogou esse caso |
| questao | `c10.ligacao.2` | id da questão (caso, minijogo, item) |
| tema | `ia_deepfake` | tema da questão (lista em PONTUACAO.md) |
| tema_nome | `Golpes com IA (voz e vídeo)` | nome legível do tema |
| acertou | `1` / `0` | acertou de primeira? |
| data_hora | `2026-12-09 23:24:36` | horário do servidor |

Não tem nome nem e-mail: para cruzar com a pessoa, use `participante_id`.

**Medida principal:** `% de acertos = SOMA(acertou) / CONTAGEM(linhas)` filtrando
`tentativa = 1`. Corte por `tema`, `caso`, `origem` ou `questao` (as questões com menor
percentual mostram onde treinar).

## resultados.csv

`participante_id, nome, origem, email, caso, titulo, tentativa, nota, pontos, maximo,
questoes, acertos, pct_acertos, data_hora`. `pct_acertos` = acertos ÷ questões daquela
tentativa. Resultados gravados antes desta versão têm `questoes = 0`.

## participantes.csv

`id, nome, origem, email, cadastro, ranking_publico, casos_resolvidos,
questoes_1a_tentativa, acertos_1a_tentativa, pct_acertos, soma_melhores_notas`, e duas
colunas por caso: `casoN_melhor_nota`, `casoN_tentativas`.

## dados.json

```json
{
  "gerado_em": "...", "casos": {"4": "Caso 4 · ..."}, "temas": {"phishing": "..."},
  "participantes": [...], "resultados": [...], "respostas": [...],
  "por_tema": [{"chave": "ia_deepfake", "respostas": 120, "acertos": 90, "pessoas": 40}],
  "por_caso": [...], "por_origem": [...]
}
```

## Ideias de painéis

- Maturidade geral: % de acertos de primeira (cartão grande) e evolução por semana.
- Por tema: barras com % de acertos (onde a organização é mais fraca).
- Por unidade (`origem`): mapa de calor tema × unidade.
- Top 10 questões com mais erros: viram pauta de comunicação interna.
- Adesão: pessoas cadastradas, que jogaram pelo menos um caso e que terminaram todos.

## LGPD

- Os dados servem ao treinamento (finalidade do aviso de privacidade). Em relatórios para
  a gestão, prefira dados agregados por tema e unidade, sem nomes.
- Cuidado com unidades muito pequenas: com 2 ou 3 pessoas o agregado identifica alguém.
- "Apagar" no `/admin` remove a pessoa, os resultados e as respostas (art. 18).
- Planilhas baixadas com nome e e-mail são dados pessoais: guarde em local restrito e apague
  quando o programa acabar.
