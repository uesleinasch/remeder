# Fluxo de telas

Fonte da verdade da UI. Tela fora desta lista não se implementa.

## Telas

| # | Tela | Aba | Épico | Conteúdo |
|---|---|---|---|---|
| T1 | Hoje | Hoje | 3 | Doses do dia agrupadas: Atrasadas, Agora, Depois. Botão "Tomei" por dose pendente ou atrasada; dose tomada fica na seção com selo "Tomada", sem botão. Faixa de aviso de recompra. Card de aviso quando falta permissão (→ T15). |
| T2 | Detalhe da dose | Hoje | 3 | Remédio, foto, horário, Tomei / Adiar / Pular. |
| T3 | Lista de remédios | Remédios | 2 | Card por remédio com estoque e dias restantes. FAB "Adicionar remédio". |
| T4 | Detalhe do remédio | Remédios | 2,4 | Foto, estoque, previsão de fim, horários ("Mudar horários" → T6), histórico (Tomada / Pulada / Esquecida); Editar, Comprar. |
| T5 | Novo/editar remédio | Remédios | 2,7 | Nome, dosagem, forma, foto; botão "Ler código da caixa". Na edição: "Apagar remédio" com confirmação pelo nome. |
| T6 | Horários da dose | Remédios | 3,4 | Um card por horário: hora (toque muda), lixeira (confirma), unidades por dose com contador, dias da semana em chips; recalcula previsão ao salvar. |
| T7 | Registrar compra | Compras | 2 | Remédio, quantidade, valor, data. Aberta de uma compra do T8, vira "Editar compra" (T7b) com "Apagar compra" (confirma: "Apagar a compra de dd/mm?", "O estoque e o gasto do mês diminuem."). |
| T8 | Compras | Compras | 2 | Histórico e gasto do mês; toque numa compra abre T7b. |
| T9 | Ler código da caixa | Remédios | 7 | Câmera, leitura de código de barras, preenche o cadastro. |
| T10 | Ajustes | Ajustes | 5,6,8 | Notificações, alerta sobre outros apps, permissões (→ T15), modo viagem, backup (→ T16). |
| T11 | Dose atrasada (overlay) | fora do app | 6 | Semáforo flutuante; toque abre T2 da dose atrasada. |
| T12 | Planejar viagem | Hoje | 9 | Destino opcional, ida, volta; mostra dias e margem de 2 dias. |
| T13 | Lista da mala | Hoje | 9 | Um item por remédio com quantidade a levar; "Na mala" ou "Falta comprar" (abre T7). |
| T14 | Conferência antes de sair | Hoje | 9 | Checklist "Peguei tudo"; lembrete repete até confirmar. |
| T15 | Permissões | Ajustes | 5 | Notificações, alarme no horário exato, sem limite de bateria, mostrar sobre outros apps: status (ícone + texto) e "Ativar". Também no primeiro uso. |
| T16 | Backup | Ajustes | 8 | Data do último backup, "Fazer backup agora", "Restaurar backup" com confirmação. |
| N1 | Notificação da dose | fora do app | 5 | Notificação do Android: remédio, dose, horário; ações "Tomei" e "Adiar 15 min"; toque abre T2. |

## Fluxos

1. **Tomar dose:** notificação (N1) ou T1 → Tomei → snackbar com Desfazer. Toque na notificação abre T2.
2. **Cadastrar remédio:** T3 → FAB → T5 (manual ou T9) → T6 → T3.
3. **Comprar:** T4 ou aba Compras → T7 → estoque e previsão atualizam. Compra errada: T8 → toque na compra → T7b → Salvar ou Apagar.
4. **Mudar dosagem:** T4 (card Horários, "Mudar horários") → T6 → salvar → previsão de recompra recalculada.
5. **Viagem:** card "Viajando?" em T1 (ou Ajustes, T10) → T12 → T13 → T14; item sem estoque → T7.
6. **Dose atrasada:** overlay T11 → T2.
7. **Apagar remédio:** T4 → Editar (T5) → "Apagar remédio" → confirmação com o nome ("Apagar Losartana?").
8. **Permissões:** T10 → T15 (ou card de aviso em T1 → T15) → "Ativar" abre o ajuste do sistema.
9. **Backup:** T10 → T16 → fazer backup, ou restaurar com confirmação.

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
```

## Mockup

Artefato Claude "Remeder — Mockup": https://claude.ai/artifact/JXz5xka8ejKDdWjuw9YwVv, com cópia local em `docs/mockup/` (um quadro por tela, mais quadros de estado com sufixo de letra: `T1b` snackbar Desfazer, `T1c` vazio, `T1d` aviso de permissão, `T3b` estoque zerado, `T5b` editar, `T5c` confirmação de apagar, `T7b` editar compra, `T8b` vazio, `T9b` código não encontrado, `T9c` câmera negada, `T16b` confirmação de restaurar). Conferência por tela: skill `.claude/skills/conferir-mockup`.

Não se implementa nem se altera tela sem quadro.
