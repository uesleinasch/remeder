# Decisão: de onde vem a informação do remédio (épico 7)

Pesquisa feita em 2026-12-19. Regra do épico: só recurso gratuito; o que for pago vira passo manual.

## Fontes avaliadas

| Fonte | O que tem | Serve? |
| --- | --- | --- |
| ANVISA/CMED, `TA_PRECO_MEDICAMENTO.csv` ([dados abertos](https://dados.anvisa.gov.br/dados/), [dicionário](https://dados.anvisa.gov.br/dados/TA_PRECO_MEDICAMENTO%20-%20Dicionario%20de%20Dados.pdf)) | Lista de preços da CMED: `EAN 1`, `EAN 2`, `EAN 3`, `PRODUTO`, `APRESENTAÇÃO`, `SUBSTÂNCIA`, laboratório. 26,6 mil linhas, 27,7 mil EAN distintos (arquivo de 2026-10-09). | **Sim.** É a única fonte gratuita que liga o código de barras da caixa ao remédio no Brasil. |
| ANVISA, `DADOS_ABERTOS_MEDICAMENTOS.csv` | Registros válidos (nome, princípio ativo, empresa). Sem EAN. | Não: não acha pelo código da caixa. |
| Bulário eletrônico da ANVISA | Bula em PDF, consultada pelo site. Não há API pública documentada; os endpoints do site mudam sem aviso. | Não. |
| openFDA (`/drug/ndc`) | Código NDC dos EUA. Caixa brasileira não tem NDC. | Não. |
| Cosmos (Bluesoft) e afins | Busca por EAN com token e limite diário; plano útil é pago. | Não (pago). |

## Decisão

1. **Tabela CMED dentro do app, sem rede.** `tool/cmed.py` reduz o CSV a `EAN;PRODUTO;APRESENTAÇÃO` (cerca de 2 MB de texto, 320 KB comprimido no APK) em `assets/cmed.txt`. O app procura o código lido nessa tabela; não há chamada de rede nem cache a manter. Atualizar = rodar o script de novo e gerar uma versão.
2. **O que a leitura preenche no T5:** nome (`PRODUTO`), tipo e dosagem tirados da `APRESENTAÇÃO` (ex.: `50 MG COM REV CT BL AL X 30` → comprimido, 50 mg). O que não der para deduzir fica em branco para a pessoa completar.
3. **Código fora da tabela** (remédio novo, importado, manipulado): T9b, "Tentar de novo" ou "Digitar à mão". É o modo manual.
4. **Leitura do código:** ML Kit no aparelho, pelo pacote `mobile_scanner` (câmera e ML Kit, grátis, sem rede). O leitor do Google Play services (`play-services-code-scanner`) dispensaria permissão de câmera, mas abre a própria tela e não segue o quadro T9.
5. **Sem tela de bula ou informação do remédio.** Não há quadro no fluxo (T4 não tem essa seção) nem fonte gratuita de bula com API; a subtarefa de busca por nome ficou só com a busca por código do item 1.

## Descartado: reconhecer o remédio pela foto

Reconhecer a caixa ou o comprimido pela foto exige API paga (visão computacional na nuvem) ou um modelo treinado que não existe para remédios brasileiros. Fica descartado: a foto do T5 serve só para a pessoa reconhecer o remédio, e o cadastro é pelo código da caixa ou à mão.
