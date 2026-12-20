# Remeder

App Android (Flutter) de lembrete de remédios, estoque e recompra, pensado para idosos.

## Documentos

- `docs/fluxo-telas.md`: telas T1 a T16, notificação N1 e fluxos. Tela fora da lista não existe.
- `docs/fluxo-git.md`: branches, commits e PR. Nada vai direto para `production` ou `main`.
- `docs/instalacao.md`: checklist para gerar, assinar e instalar o APK sem perder dados.
- `docs/mockup/`: quadros do mockup, um por tela. É a fonte da verdade da aparência.
- `docs/medidas-mockup.md`: tokens e medidas tirados do CSS dos quadros.
- `docs/design-system.md`: que widget M3 usar e regras de tela.
- `tool/quadro.py`: mostra um quadro como especificação (CSS e elementos na ordem), base da revisão 1:1.
- `docs/pesquisa/ux-medicacao.md`: pesquisa de UX.
- `docs/pesquisa/info-medicamento.md`: de onde vem a informação do remédio (tabela CMED no app) e o que foi descartado.

O plano de trabalho fica na Pamis, no projeto "Remeder" (épicos 1 a 9).

## Rodar

```sh
git config core.hooksPath .githooks
flutter pub get
flutter analyze
flutter test
flutter run
```
