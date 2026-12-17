# Medidas do mockup (fonte: CSS dos quadros em `docs/mockup/`, 360 px de largura = 360 dp)

O CSS do quadro manda; este arquivo é o resumo dele. Divergência entre os dois: corrija este arquivo.

Os tamanhos de fonte do mockup já incluem a "fonte grande": o app usa esses valores no tema e **não** aplica escala extra (só respeita a escala do sistema, de 1,0x a 2,0x). Fonte Roboto, altura de linha normal (sem `height` no tema).

## Cores (tokens)
primary 0B6E4F, onPrimary FFFFFF, primaryContainer B2F0CF, onPrimaryContainer 00210F, secondaryContainer D0E8D8, tertiaryContainer FFDDB3 (faixa de recompra), surface F6FBF5, onSurface 171D19, onSurfaceVariant 404943, surfaceContainer EAF0EA, outline 6F7971, error B3261E, onError FFFFFF, errorContainer F9DEDC, inverseSurface 2D322E, onInverseSurface FFFFFF, inversePrimary 9BD5B4.

## Texto (sp)
- Título da tela (abas): 30, peso 500 — `headlineMedium`
- Subtítulo da tela: 17 — cor `onSurfaceVariant`
- Título no AppBar: 24, peso 500 — `titleLarge`, recuo de 12 depois do botão de 48
- Nome do remédio / valor em destaque na linha: 19, peso 500 — `titleMedium`
- Corpo: 19 — `bodyLarge`; detalhe secundário: 16, cor `onSurfaceVariant` — `bodyMedium`
- Chip/selo: 15, peso 500 — `labelMedium`
- Botão: 21 (preenchido e de texto) e 19 (contorno), peso 500 — `labelLarge`
- Rótulo da barra de navegação: 14, peso 500 — `labelSmall`
- Destaques internos: nome em T2 26/500; estoque em T4 34/500; horário em T6 30/500; valor do stepper em T6 26/500 — estilos do tema (`headlineSmall`/`displaySmall`), nunca `fontSize` solto.
- Snackbar: 17, ação em `inversePrimary`.

## Layout (dp)
- AppBar: 64, padding 0 4, botão de voltar/menu 48x48. Barra de navegação: 80, pílula 64x32 raio 16, item com 4 entre ícone e rótulo.
- Margem lateral das telas: 16. Topo da lista, abaixo do título: 8. Espaço entre cards: 12.
- Título da aba: padding 16 16 4, alinhado à esquerda (com ou sem subtítulo); subtítulo com padding 0 16 8.
- Card: raio 16, padding 16, espaço interno 12, sem sombra, sem margem própria, cor `surfaceContainer`. Linha dentro do card: ícone/foto + texto com espaço 12, centro vertical.
- Ícone: 28 em toda a UI (inclusive dentro de botões e FAB); 18 nos selos.
- Miniatura do remédio: 64x64, raio 12, cor `secondaryContainer`, ícone 28. Foto em T2: 96x96, ícone 48.
- Selo: raio 8, padding 12x6, ícone 18, espaço 4, alinhado ao início.
- Botão preenchido: altura 64, forma pílula, largura total, espaço 8 entre ícone e texto. Botão contorno: 56, borda 2 `outline`, pílula. Botão de texto: 56. Botão dentro de card (T1 "Comprar", T13): 48. "Ler código da caixa" (T5): contorno de 64.
- FAB estendido: altura 64, raio 20, padding horizontal 24, espaço 12, cor `primaryContainer`, alinhado à direita.
- Campo de texto: borda 2 `outline`, raio 8, padding 14x12, texto 19, rótulo 14 `onSurfaceVariant`.
- Área dos botões no rodapé: padding 16, espaço 12, botões com largura total.
- Snackbar: fundo `inverseSurface`, raio 8, padding 14x16.
