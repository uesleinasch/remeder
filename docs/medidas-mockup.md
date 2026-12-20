# Medidas do mockup (fonte: CSS dos quadros em `docs/mockup/`, 360 px de largura = 360 dp)

O CSS do quadro manda; este arquivo é o resumo dele. Divergência entre os dois: corrija este arquivo.

Os tamanhos de fonte do mockup já incluem a "fonte grande": o app usa esses valores no tema e **não** aplica escala extra (só respeita a escala do sistema, de 1,0x a 2,0x). Fonte Roboto, altura de linha normal (sem `height` no tema).

## Cores (tokens)
primary 0B6E4F, onPrimary FFFFFF, primaryContainer B2F0CF, onPrimaryContainer 00210F, secondaryContainer D0E8D8, tertiaryContainer FFDDB3 (faixa de recompra), surface F6FBF5, onSurface 171D19, onSurfaceVariant 404943, surfaceContainer EAF0EA, outline 6F7971, outlineVariant C0C9C1 (campo travado), error B3261E, onError FFFFFF, errorContainer F9DEDC, inverseSurface 2D322E, onInverseSurface FFFFFF, inversePrimary 9BD5B4.

## Texto (sp)
- Título da tela (abas): 30, peso 500 — `headlineMedium`
- Subtítulo da tela: 17 — cor `onSurfaceVariant`
- Título no AppBar: 24, peso 500 — `titleLarge`, recuo de 12 depois do botão de 48
- Nome do remédio / valor em destaque na linha: 19, peso 500 — `titleMedium`
- Corpo: 19 — `bodyLarge`; detalhe secundário: 16, cor `onSurfaceVariant` — `bodyMedium`
- Chip/selo: 15, peso 500 — `labelMedium`
- Botão: 21 (preenchido e de texto) e 19 (contorno), peso 500 — `labelLarge`
- Rótulo da barra de navegação: 14, peso 500 nas inativas e 700 na aba ativa — `labelSmall`
- Rótulo de seção (T1 "Atrasadas", "Agora", "Depois"): 19, peso 500, cor `onSurfaceVariant` — `titleMedium`
- Título do diálogo: 24, peso 500 — `headlineSmall`; texto do diálogo: 17, cor `onSurfaceVariant` — `titleSmall`
- Destaques internos: nome em T2 26/500; estoque em T4 34/500; horário em T6 30/500; valor do stepper em T6 26/500 — estilos do tema (`headlineSmall`/`displaySmall`), nunca `fontSize` solto.
- Snackbar: 17, ação em `inversePrimary`.

## Layout (dp)
- AppBar: 64, padding 0 4, botão de voltar 48x48. Nas abas, o título "Remeder" e, à direita, o ícone de mala 48x48 (→ T19). Barra de navegação: 80; item 80 de largura com 4 entre ícone e rótulo. Aba ativa: um destaque `primaryContainer` de raio 16 envolve ícone e rótulo (padding 6 em cima, 8 embaixo), com ícone preenchido (Material Symbols `FILL` 1), rótulo 700 e cor `onPrimaryContainer`; inativas com ícone vazado e rótulo 500, sem fundo. Não usa o `NavigationBar` padrão, cujo indicador só cobre o ícone.
- Margem lateral das telas: 16. Topo da lista, abaixo do título: 8. Espaço entre cards e blocos do corpo: 24.
- **Sistema de espaçamento** (grade de 8; o que é ligado fica mais perto do que o que é separado; espaço de dentro nunca maior que o de fora; mais folga entre controles para idosos):
  - 4: ícone e texto num selo ou chip.
  - 8: coisas ligadas (rótulo e controle, nome e detalhe, título de seção e o primeiro card).
  - 12: entre chips e entre ícone e texto numa linha.
  - 16: padding do card, entre grupos dentro do card, entre campos de formulário (24 com a margem de 8 do campo), margem da tela.
  - 24: entre cards e blocos do corpo.
  - 32: antes de um título de seção (Atrasadas, Agora, Depois).
- **Regra da barra do topo (todas as telas):** 16 entre a AppBar e o primeiro elemento: título da aba, subtítulo, card, botão ou o rótulo do primeiro campo. Exceção: câmera do T9, que ocupa a tela toda.
- Título da aba: padding 16 16 4, alinhado à esquerda (com ou sem subtítulo); subtítulo com padding 0 16 8. Subtítulo logo abaixo da AppBar de tela interna (T6, T13, T15): padding 16 16 8.
- Card: raio 16, padding 16, espaço interno 16, sem sombra, sem margem própria, cor `surfaceContainer`. Linha dentro do card: ícone/foto + texto com espaço 12, centro vertical.
- Ícone: 28 em toda a UI (inclusive dentro de botões e FAB); 18 nos selos.
- Miniatura do remédio: 64x64, raio 12, cor `secondaryContainer`, ícone 28. Foto em T2: 96x96, ícone 48.
- Selo: raio 8, padding 12x6, ícone 18, espaço 4, alinhado ao início.
- Botão preenchido: altura 64, forma pílula, largura total, espaço 8 entre ícone e texto. Botão contorno: 56, borda 2 da mesma cor do texto (`primary`), pílula. A borda fica dentro da altura: botão com e sem borda da mesma classe têm a mesma altura. Botões lado a lado têm sempre a mesma altura e dividem a largura em partes iguais.
- Contador (− valor +): mostra só o número quando o tipo ou a embalagem já aparece na tela (campo Tipo, Embalagem, subtítulo ou título). No valor mínimo o "−" fica desabilitado: `onSurface` a 38%. Só mostra a unidade embaixo do número quando a tela não diz qual é (ex.: folha de dose extra, T17). Botão de texto: 56 (texto 21); ação destrutiva ("Apagar remédio") em cor `error`. Botão dentro de card (T1 "Comprar", T1d "Ativar permissões", T4 "Mudar horários", T13, T15 "Ativar"): contorno de 48. "Ler código da caixa" (T5): contorno de 56, como os outros.
- FAB estendido: altura 64, raio 20, padding horizontal 24, espaço 12, cor `primaryContainer`, alinhado à direita.
- Campo de texto (`CampoRotulado`): borda 2 `outline`, raio 8, padding 14x12, texto 19, rótulo 14 `onSurfaceVariant` com o fundo da superfície atrás (tela `surface`, folha `surfaceContainer`), margem de cima 11: o campo conta a partir do topo dessa margem. O rótulo é absoluto por dentro da borda: fica 9 acima da borda de fora e o texto dele a 14 da esquerda; o texto digitado fica a 16 do topo e 14 da esquerda da borda de fora; altura 54,25. Com o gap 16 do corpo de formulário, ficam 16 entre o que está acima e a margem; primeiro campo com a margem a 80, rótulo a 82 e borda a 91 do topo da tela. Seta do dropdown: 28, a 14 do topo e 10 da direita.
- Área dos botões no rodapé: padding 16, espaço 12, botões com largura total.
- Snackbar: fundo `inverseSurface`, raio 8, padding 14x16, margem 0 16 12, acima da barra de navegação.
- Alvo de ícone tocável (stepper e lixeira de T6): caixa 48x48 em volta do ícone de 28.
- Chip de dia (T6): altura 40 (alvo 48), padding 0 12, raio 8, texto 17. Desmarcado: borda 2 `outline`, peso 500, `onSurfaceVariant`. Marcado: fundo `primaryContainer`, sem borda, peso 700, `onPrimaryContainer`. Sem ícone de check: a diferença é fundo + peso + borda. Chips com 12 entre eles, nos dois sentidos, quebrando linha; largura mínima 48 com a borda dentro.
- Switch (T10): trilho 52x32 raio 16; ligado: trilho `primary`, polegar 24 `onPrimary`, a 4 da borda; desligado: trilho `surface` com borda 2 `outline`, polegar 16 `outline`. Linha inteira é o alvo.
- Caixa de seleção (T13, T14): ícone 28 `check_box` preenchido em `primary` (marcada) ou `check_box_outline_blank` em `onSurfaceVariant` (desmarcada); linha inteira é o alvo, altura mínima 48.
- Status com ícone (T15): ícone 18 + texto 16 `onSurfaceVariant`, espaço 4; "Ativada" com `check_circle` `primary`, "Desativada" com `warning` `error`.
- Histórico (T4): linha com ícone 28 + texto 19 + data/hora 16 `onSurfaceVariant`; Tomada `check_circle` `primary`, Pulada `skip_next` `onSurfaceVariant`, Esquecida `cancel` `error`.
- **Diálogo padrão** (um só componente para todos os modais: apagar, aviso, restaurar, ajustar estoque): fundo `surfaceContainer`, raio 28, padding 24, 16 entre os blocos, margem lateral 24 (largura 312); véu preto 32%. Ordem fixa: título 24/500 à esquerda → texto 17 à esquerda → conteúdo opcional centralizado (contador: − 48, valor 26/500 com a unidade 16 embaixo, + 48, 16 entre eles) → ações. Ações: sempre 2 botões lado a lado ocupando a largura do conteúdo, 48 de altura, raio 24, texto 19, 8 entre eles, uma palavra cada. À esquerda o secundário (contorno 2 da cor do texto, `primary`, "Cancelar"); à direita o primário, preenchido, com a ação mais importante (`primary`, ou `error` quando apaga ou passa de um limite).
- **Folha de baixo** (T17): mesmo título, texto e contador do diálogo; padding 0 24 24, 16 entre os blocos; rótulo de grupo 16 `onSurfaceVariant` a 8 do controle; mesmas ações do diálogo (secundário "Cancelar" + primário).
- Estado vazio: ícone 72 `primary`, frase 19/500, detalhe 16 `onSurfaceVariant`, espaço 12, centralizado; um botão preenchido de largura total.
- FAB em T8: flutuante, 16 da direita e 16 acima da barra de navegação.
- Câmera (T9): área escura `onSurface`, moldura 280x160 com borda 4 branca e raio 16, texto de ajuda 19 branco, espaço 24.
- Quadros altos (rolagem): T1 1180 e T4 860 de altura mostram a lista inteira; no app a lista rola.
