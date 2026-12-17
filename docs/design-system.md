# Design system do Remeder

Regra mestra: **Material Design 3 puro**. Nada de componente custom quando existe widget M3 equivalente no Flutter. Só se muda o que está listado em "Ajustes permitidos".

## Fundamentos (M3 padrão)

- Cor: `ColorScheme.fromSeed(seedColor: 0xFF0B6E4F)`, claro e escuro, contraste alto (`contrastLevel: 1.0`). Sem cores fora do esquema.
- Tipografia: escala M3 padrão. Tamanhos já grandes no tema (ver `docs/medidas-mockup.md`); respeita a escala do sistema de 1,0x a 2,0x.
- Forma e elevação: padrão M3, sem raios ou sombras próprios.
- Espaçamento: grade de 4dp; margens de tela 16dp; 8dp ou mais entre alvos de toque.
- Alvo de toque: mínimo 48dp; ações principais 64dp.
- Ícones: Material Symbols/`Icons.*`, sempre com rótulo de texto.

## Componentes

| Uso | Componente M3 |
|---|---|
| Cabeçalho | `AppBar` (top app bar M3) com fundo `primaryContainer` e texto `onPrimaryContainer`: abas mostram "Remeder" + menu; telas internas mostram seta de voltar + título da tela |
| Navegação principal | `NavigationBar` (4 destinos: Hoje, Remédios, Compras, Ajustes) |
| Ação principal por dose | `FilledButton` 64dp ("Tomei") |
| Ação secundária | `OutlinedButton` / `TextButton` ("Adiar", "Pular") |
| Criar novo | `FloatingActionButton.extended` com texto |
| Lista de doses e remédios | `Card` + `ListTile` |
| Entrada de texto | `TextField` com rótulo fixo e `helperText` |
| Escolha curta | `SegmentedButton` / `ChoiceChip` |
| Horário | `showTimePicker` padrão |
| Aviso e erro | `SnackBar` com ação Desfazer; `AlertDialog` só para apagar |
| Estado vazio | ícone + frase curta + um botão |

## Ajustes permitidos (acessibilidade)

1. Contraste alto.
2. Texto grande no próprio tema (medidas do mockup).
3. Botões principais de 64dp.
4. Rótulos de texto sempre visíveis na `NavigationBar` (`alwaysShow`).

## Linguagem

- pt-BR, frases curtas, verbo no infinitivo nos botões: "Tomei", "Adicionar remédio", "Comprar".
- Estado de dose: **Tomada** (ícone check), **Pendente** (relógio), **Atrasada** (alerta, cor de erro do esquema + texto).

## Regras de tela

1. Uma tarefa por tela. Máximo de 1 ação primária visível.
2. Sem menus aninhados e sem gestos escondidos.
3. Toda ação destrutiva é desfazível ou pede confirmação com o nome do item.
4. Nunca cor como único sinal.
5. Telas só existem se estiverem no `docs/fluxo-telas.md`.
