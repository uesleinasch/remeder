# Design system do Remeder

Regra mestra: **widgets Material 3 do Flutter, com a aparência do mockup**. Nada de componente custom quando existe widget M3 equivalente. Quando o mockup e o padrão M3 divergem, vale o mockup.

Ordem das fontes da verdade: CSS do quadro (`docs/mockup/T<n>-*.dc.html`) > `docs/medidas-mockup.md` > este documento.

## Fundamentos

- Cor: tokens fixos do mockup em `lib/core/tema.dart` (lista em `docs/medidas-mockup.md`). **Nunca** `ColorScheme.fromSeed`. Só tema claro por enquanto. Sem cores fora do esquema.
- Tipografia: Roboto, tamanhos do mockup no tema (`docs/medidas-mockup.md`), altura de linha normal; respeita a escala do sistema de 1,0x a 2,0x.
- Forma: raios do mockup (card 16, FAB 20, campo 8, miniatura 12, selo 8, botões em pílula). Sem sombra.
- Espaçamento: grade de 4dp; margens de tela 16dp; 8dp ou mais entre alvos de toque.
- Alvo de toque: mínimo 48dp; ações principais 64dp.
- Ícones: Material Symbols/`Icons.*` em 28dp (18 nos selos), sempre com rótulo de texto.

## Componentes

| Uso | Componente M3 |
|---|---|
| Cabeçalho | `AppBar` (top app bar M3) com fundo `primaryContainer` e texto `onPrimaryContainer`: abas mostram "Remeder" e o ícone de mala à direita (→ T19, Viagens); telas internas mostram seta de voltar + título da tela |
| Navegação principal | `NavigationBar` (4 destinos: Hoje, Remédios, Compras, Ajustes) |
| Ação principal por dose | `FilledButton` 64dp ("Tomei") |
| Ação secundária | `OutlinedButton` / `TextButton` ("Adiar", "Pular") |
| Criar novo | `FloatingActionButton.extended` com texto |
| Lista de doses e remédios | `Card` + `ListTile` |
| Entrada de texto | `TextField` com rótulo fixo e `helperText` |
| Escolha curta | `SegmentedButton` / `ChoiceChip` |
| Horário | `showTimePicker` padrão |
| Aviso e erro | `SnackBar` com ação Desfazer; diálogo padrão (`dialogoPadrao`, ver medidas) para apagar, aviso de dose extra, restaurar e ajustar estoque; nada de `AlertDialog` montado à mão na tela |
| Estado vazio | ícone + frase curta + um botão |

## Acessibilidade

1. Contraste: texto pelo menos 4,5:1 (AA); indicador da aba ativa não depende só da cor (destaque em volta de ícone e rótulo, ícone cheio e rótulo em negrito).
2. Texto grande no próprio tema (medidas do mockup).
3. Botões principais de 64dp.
4. Rótulos de texto sempre visíveis na barra de abas.

## Linguagem

- pt-BR, frases curtas, verbo no infinitivo nos botões: "Tomei", "Adicionar remédio", "Comprar".
- Estado de dose: **Tomada** (ícone check), **Pendente** (relógio), **Atrasada** (alerta, cor de erro do esquema + texto).

## Regras de tela

1. Uma tarefa por tela. Máximo de 1 ação primária visível, com uma exceção: na lista de doses (T1), cada dose pendente ou atrasada tem o próprio "Tomei" preenchido.
2. Sem menus aninhados e sem gestos escondidos.
3. Toda ação destrutiva é desfazível ou pede confirmação com o nome do item.
4. Nunca cor como único sinal.
5. Telas só existem se estiverem no `docs/fluxo-telas.md`.
6. Espaçamento pelo sistema de 4/8/12/16/24/32 do `docs/medidas-mockup.md`; nada de valor solto na tela.
7. 16 entre a barra do topo e o primeiro elemento em toda tela (título, subtítulo, card, botão ou rótulo do campo).
8. Todo modal usa o diálogo padrão (`dialogoPadrao`) ou a folha padrão, com a mesma ordem e alinhamento, e tem exatamente um botão primário (a ação mais importante) e um secundário (Cancelar).
