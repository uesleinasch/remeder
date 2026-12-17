# Medidas do mockup (fonte: CSS dos quadros, 360 px de largura = 360 dp)

Os tamanhos de fonte do mockup já incluem a "fonte grande": o app usa esses valores no tema e **não** aplica escala extra (só respeita a escala do sistema, de 1,0x a 2,0x).

## Texto (sp)
- Título da tela (abas): 30, peso 500 — `headlineMedium`
- Subtítulo da tela: 17 — cor `onSurfaceVariant`
- Título no AppBar: 24, peso 500 — `titleLarge`
- Nome do remédio / valor em destaque na linha: 19, peso 500 — `titleMedium`
- Corpo: 19 — `bodyLarge`; detalhe secundário: 16 — `bodyMedium`
- Chip/selo: 15, peso 500 — `labelMedium`
- Botão: 21 (preenchido) e 19 (contorno), peso 500 — `labelLarge`
- Rótulo da barra de navegação: 14, peso 500 — `labelSmall`

## Layout (dp)
- AppBar: 64. Barra de navegação: 80.
- Margem lateral das telas: 16. Topo da lista, abaixo do título: 8. Espaço entre cards: 12.
- Título da tela: padding 16 16 4 (sem subtítulo); com subtítulo, 16 16 0 e subtítulo com 0 16 8.
- Card: raio 16, padding 16, espaço interno 12, sem sombra, sem margem própria, cor `surfaceContainer`.
- Miniatura do remédio: 64x64, raio 12, cor `secondaryContainer`, ícone 28.
- Selo: raio 8, padding 12x6, ícone 18, espaço 4.
- Botão preenchido: altura 64, forma pílula, largura total. Botão contorno: 56, borda 2 `outline`. Texto: 56.
- FAB estendido: altura 64, raio 20, padding horizontal 24, cor `primaryContainer`.
- Área dos botões no rodapé: padding 16, espaço 12.
