# Fluxo de telas

Fonte da verdade da UI. Tela fora desta lista não se implementa.

## Telas

| # | Tela | Aba | Épico | Conteúdo |
|---|---|---|---|---|
| T1 | Hoje | Hoje | 3 | Doses do dia agrupadas: Atrasadas, Agora, Depois. Botão "Tomei" por dose pendente ou atrasada; dose tomada fica na seção com selo "Tomada", sem botão. Card da viagem quando há uma nos próximos 7 dias ou em andamento (→ T20). Faixa de aviso de recompra. Card de aviso quando falta permissão (→ T15), antes do card da viagem. |
| T2 | Detalhe da dose | Hoje | 3 | Remédio, foto, horário, Tomei / Adiar / Pular. Dose já registrada (T2b): selo do estado e só "Desfazer registro". Dose que saiu da lista (T2c): estado vazio. |
| T3 | Lista de remédios | Remédios | 2 | Card por remédio com estoque e dias restantes. FAB "Adicionar remédio". Sem remédio (T3c): estado vazio com "Adicionar remédio". |
| T4 | Detalhe do remédio | Remédios | 2,4 | Foto, estoque com fração, previsão (acaba em N dias, uso por dia, quanto uma embalagem cobre), "Ajustar estoque" (T18), horários ("Mudar horários" → T6), histórico (Tomada / Pulada / Esquecida / Extra); Editar, Comprar. Sem horário (T4c): card Horários com "Nenhum horário marcado" e "Adicionar horários" (→ T6). Remédio de uso quando precisa (T4b): card "Quando preciso" antes do card Horários, que aparece sempre; rodapé "Tomar dose extra" (T17), "Comprar" e "Editar remédio" (texto). |
| T5 | Novo/editar remédio | Remédios | 2,7 | Nome; tipo em lista (comprimido, cápsula, sachê, líquido ml, gotas), que fixa a unidade de compra, dose e estoque; dosagem número + unidade filtrada pelo tipo; "Pode partir?" (comprimido); "Gotas por ml" (gotas, T5d); "Tenho agora" (só no cadastro novo; contador no passo do tipo, grava um ajuste de estoque, não uma compra); "Também uso quando preciso" com dose, intervalo mínimo e máximo por dia; foto (toque abre a câmera; com foto, T5e, a imagem ocupa a miniatura e o toque tira outra); "Ler código da caixa". Na edição (T5b) o tipo trava se já há compra ou dose; "Apagar remédio" com confirmação. |
| T6 | Horários da dose | Remédios | 3,4 | Um card por horário: hora (toque muda), lixeira (confirma), dose (rótulo "Dose") com contador no passo do tipo (¼ em comprimido que parte, 0,5 ml, inteiro no resto) e chips rápidos, dias da semana em chips; recalcula previsão ao salvar. Apagar horário confirma (T6b). |
| T7 | Registrar compra | Compras | 2 | Remédio, embalagem filtrada pelo tipo (caixa, cartela, frasco, avulso), quantidade (contador só com o número; a embalagem já está escolhida acima), quanto vem por embalagem, total que entra no estoque e quantos dias cobre, valor, data. Frasco de gotas (T7c): ml por frasco × gotas por ml. Aberta de uma compra do T8, vira "Editar compra" (T7b) com "Apagar compra" (confirma: "Apagar a compra de dd/mm?", "O estoque e o gasto do mês diminuem."). |
| T8 | Compras | Compras | 2 | Histórico e gasto do mês; toque numa compra abre T7b. |
| T9 | Ler código da caixa | Remédios | 7 | Câmera, leitura de código de barras, preenche o cadastro. |
| T10 | Ajustes | Ajustes | 4,5,6,8 | Notificações, aviso de recompra (T10b: "Avisar com quantos dias?", contador de 1 a 30, padrão 7), alerta sobre outros apps, permissões (→ T15), modo viagem (→ T19), backup (→ T16). |
| T11 | Dose atrasada (overlay) | fora do app | 6 | Botão flutuante (70) com rato e rótulo embaixo: rato verde feliz "Em dia", amarelo neutro "Hora da dose", vermelho triste "Dose atrasada"; círculo branco com borda na cor do rato; toque abre T2 da dose. |
| T12 | Planejar viagem | Viagens | 9,10 | Destino opcional, ida, volta; mostra dias e margem de 2 dias; anotações; "Salvar viagem" (→ T20). Editar (T12b) com "Apagar viagem" e confirmação (T12c). |
| T13 | Lista da mala | Viagens | 9 | Um item por remédio com quantidade a levar; "Na mala" ou "Falta comprar" (abre T7). |
| T14 | Conferência antes de sair | Viagens | 9 | Checklist "Peguei tudo"; lembrete repete até confirmar. |
| T15 | Permissões | Ajustes | 5 | Notificações, alarme no horário exato, sem limite de bateria, mostrar sobre outros apps: status (ícone + texto) e "Ativar". Também no primeiro uso. |
| T16 | Backup | Ajustes | 8 | Data do último backup ("Nenhum ainda" sem backup, T16c); "Fazer backup agora" abre o salvar do Android (Downloads, Drive) e atualiza a data; "Restaurar backup" abre o seletor do Android, confirma com a data do arquivo (T16b) e avisa "Backup de dd/mm restaurado." (T16e). Arquivo que não é backup: aviso (T16d). As fotos não entram no backup. |
| T17 | Dose extra (folha) | Remédios / Hoje | 3 | Com mais de um remédio de uso quando precisa (aberta pelo T1), começa pelo campo "Remédio" e o título é "Dose extra" (T17c). Quantidade no passo do tipo, hora (agora, editável), motivo opcional; mostra "Hoje: X de N · última às hh:mm". Fora do intervalo ou acima do máximo: aviso T17b com "Cancelar" e "Registrar". |
| T18 | Ajustar estoque (diálogo) | Remédios | 4 | "Quantos … você tem?" com contador; mostra quanto o app calculava; grava a diferença. |
| T19 | Viagens | ícone de mala no topo das abas | 10 | Próximas e Passadas, um card por viagem (destino, datas, dias); FAB "Nova viagem" (→ T12); vazio (T19b) com "Planejar viagem". |
| T20 | Detalhe da viagem | Viagens | 10 | Destino e datas; clima (previsão até 16 dias antes; antes disso, as mesmas datas do ano passado, T20b; sem internet, T20c); "Lista da mala" (→ T13), "Conferência antes de sair" (→ T14), "Ver no mapa" (Google Maps), anotações; "Editar viagem" (→ T12b). |
| W1 | Semáforo das doses (widget) | tela inicial | 6 | Widget 2×2, sem fundo, com o rato e o rótulo do T11 (borda branca 2) ("Em dia", "Hora da dose", "Dose atrasada"); muda sozinho no horário; toque abre T2 da dose ou o app. |
| W2 | Estoque de um remédio (widget) | tela inicial | 4 | Widget 2×2: nome, quantidade (número + unidade curta), medidor de 30 dias e "N dias restantes" (ícone de aviso e vermelho quando acaba, "Acabou" com estoque 0; "Só quando precisa" ou "Sem horário" sem uso diário). Ao pôr o widget, escolhe o remédio (W2b: "Qual remédio?", lista e "Cancelar"); o lápis no canto troca o remédio. Toque no resto abre T4. |
| W3 | Estoque geral (widget) | tela inicial | 4 | Widget 4×2: "Estoque" e quantos remédios; quantas linhas couberem (até 6) com nome, medidor e dias, os que acabam antes primeiro. Toque abre o app. Os três diminuem até 1×1 (W3 até 2×1) e mudam de layout com o tamanho (W1b). |
| N1 | Notificação da dose | fora do app | 5 | Notificação do Android: remédio, dose, horário; ações "Tomei" e "Adiar 15 min"; toque abre T2. |

## Fluxos

1. **Tomar dose:** notificação (N1) ou T1 → Tomei → snackbar com Desfazer. Toque na notificação abre T2.
2. **Cadastrar remédio:** T3 → FAB → T5 (manual ou T9) → T6 → T3.
3. **Comprar:** T4 ou aba Compras → T7 → estoque e previsão atualizam. Compra errada: T8 → toque na compra → T7b → Salvar ou Apagar.
4. **Mudar dosagem:** T4 (card Horários, "Mudar horários") → T6 → salvar → previsão de recompra recalculada.
5. **Viagem:** ícone de mala no topo das abas (ou Ajustes, T10) → T19 → "Nova viagem" → T12 → Salvar → T20 → T13 → T14; item sem estoque → T7. Viagem salva: T19 → T20 → Editar (T12b) ou Apagar (T12c).
6. **Dose atrasada:** overlay T11 → T2.
6b. **Dose extra:** T4b ou T1 ("Tomar dose extra") → T17 → registrar (T17b se fora do intervalo ou acima do máximo) → aparece em T1 com selo "Extra" (T1e) e no histórico do T4.
6c. **Ajustar estoque:** T4 → "Ajustar estoque" → T18 → salvar.
6d. **Recompra:** consumo por dia = horários × dias da semana ÷ 7 + média das doses extras dos últimos 30 dias; dias que faltam = estoque ÷ consumo (para baixo; 0 = "acaba hoje"). Com N dias ou menos (Ajustes, T10b; padrão 7), ou estoque 0: selo de erro em T3/T4 e card de recompra no topo de T1.
7. **Apagar remédio:** T4 → Editar (T5) → "Apagar remédio" → confirmação com o nome ("Apagar Losartana?").
8. **Permissões:** T10 → T15 (ou card de aviso em T1 → T15) → "Ativar" abre o ajuste do sistema.
9. **Backup:** T10 ("Backup dos dados") → T16 → fazer backup (salvar do Android), ou restaurar (seletor do Android → T16b → T16e).
10. **Widgets:** tela inicial do Android → W1 (→ T2), W2 (W2b na hora de pôr; toque → T4), W3 (→ app). Os widgets leem o que o app grava a cada mudança e se atualizam pelo menos a cada 30 minutos.

```mermaid
flowchart LR
  N1[Notificação N1] --> T2
  O[Overlay T11] --> T2
  T1 --> T2
  T3 --> T4 -->|card Horários| T6
  T4 --> T5
  T3 --> T5 --> T9
  T5 --> T6
  T4 --> T7
  T8 --> T7
  T1 --> T15
  T10 --> T15
  T10 --> T16
  T19 --> T12 --> T20
  T19 --> T20 --> T13 --> T14
```

## Mockup

Artefato Claude "Remeder — Mockup": https://claude.ai/artifact/JXz5xka8ejKDdWjuw9YwVv, com cópia local em `docs/mockup/` (um quadro por tela, mais quadros de estado com sufixo de letra: `T1b` snackbar Desfazer, `T1c` vazio, `T1d` aviso de permissão, `T1f` vazio com remédio de uso quando precisa ("Tomar dose extra"), `T3b` estoque zerado, `T5b` editar, `T5c` confirmação de apagar, `T7b` editar compra, `T7c` compra em frasco, `T5d` remédio em gotas e de uso quando precisa, `T4b` detalhe de remédio de uso quando precisa, `T4c` detalhe sem horário, `W1` os três widgets na tela inicial, `W1b` widgets pequenos, `W2b` escolha do remédio do widget, `T17b` aviso de intervalo (por cima da folha, que guarda o que foi preenchido), `T17c` dose extra com escolha do remédio (mais de um de uso quando precisa, aberta pelo T1), `T1e` Hoje com dose extra, `T8b` vazio, `T9b` código não encontrado, `T9c` câmera negada, `T16b` confirmação de restaurar, `T16c` sem backup, `T16d` arquivo que não é backup, `T16e` backup restaurado, `T2b` dose registrada, `T2c` dose fora da lista, `T3c` sem remédio, `T5e` cadastro com foto, `T6b` apagar horário, `T10b` dias do aviso de recompra, `T12b` editar viagem, `T12c` apagar viagem, `T19b` sem viagem, `T20b` clima típico, `T20c` sem internet). Conferência por tela: skill `.claude/skills/conferir-mockup`.

Não se implementa nem se altera tela sem quadro.
