# Fluxo de telas

Fonte da verdade da UI. Tela fora desta lista não se implementa.

## Telas

| # | Tela | Aba | Épico | Conteúdo |
|---|---|---|---|---|
| T1 | Hoje | Hoje | 3 | Doses do dia agrupadas: Atrasadas, Agora, Depois. Botão "Tomei" por dose. Faixa de aviso de recompra. |
| T2 | Detalhe da dose | Hoje | 3 | Remédio, foto, horário, Tomei / Adiar / Pular. |
| T3 | Lista de remédios | Remédios | 2 | Card por remédio com estoque e dias restantes. FAB "Adicionar remédio". |
| T4 | Detalhe do remédio | Remédios | 2,4 | Estoque, previsão de fim, horários, histórico; Editar, Comprar. |
| T5 | Novo/editar remédio | Remédios | 2,7 | Nome, dosagem, forma, foto; botão "Ler código da caixa". |
| T6 | Horários da dose | Remédios | 3,4 | Horários, unidades por dose, dias; recalcula previsão ao salvar. |
| T7 | Registrar compra | Compras | 2 | Remédio, quantidade, valor, data. |
| T8 | Compras | Compras | 2 | Histórico e gasto total. |
| T9 | Ler código da caixa | Remédios | 7 | Câmera, leitura de código de barras, preenche o cadastro. |
| T10 | Ajustes | Ajustes | 5,6,8 | Notificações, alerta sobre outros apps, backup. |
| T11 | Dose atrasada (overlay) | fora do app | 6 | Semáforo flutuante; toque abre T2 da dose atrasada. |
| T12 | Planejar viagem | Hoje | 9 | Destino opcional, ida, volta; mostra dias e margem de 2 dias. |
| T13 | Lista da mala | Hoje | 9 | Um item por remédio com quantidade a levar; "Na mala" ou "Falta comprar" (abre T7). |
| T14 | Conferência antes de sair | Hoje | 9 | Checklist "Peguei tudo"; lembrete repete até confirmar. |

## Fluxos

1. **Tomar dose:** notificação ou T1 → Tomei → snackbar com Desfazer.
2. **Cadastrar remédio:** T3 → FAB → T5 (manual ou T9) → T6 → T3.
3. **Comprar:** T4 ou aba Compras → T7 → estoque e previsão atualizam.
4. **Mudar dosagem:** T4 → T6 → salvar → previsão de recompra recalculada.
5. **Viagem:** card "Viajando?" em T1 (ou Ajustes, T10) → T12 → T13 → T14; item sem estoque → T7.
6. **Dose atrasada:** overlay T11 → T2.

```mermaid
flowchart LR
  N[Notificação] --> T2
  O[Overlay T11] --> T2
  T1 --> T2
  T3 --> T4 --> T6
  T3 --> T5 --> T9
  T5 --> T6
  T4 --> T7
  T8 --> T7
```

## Mockup

Artefato Claude "Remeder — Mockup": https://claude.ai/artifact/JXz5xka8ejKDdWjuw9YwVv, com cópia local em `docs/mockup/` (um quadro por tela). Conferência por tela: skill `.claude/skills/conferir-mockup`.

Telas sem quadro ainda: T8 (Compras) e T9 (Ler código da caixa). Não se implementa nem se altera tela sem quadro.
