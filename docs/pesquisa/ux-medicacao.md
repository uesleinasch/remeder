# Pesquisa de referência: UX de app de medicação

Pesquisa feita em 2026-12-17. Fontes são estudos e páginas oficiais; resultados de loja de apps são só lista de recursos, não análise de tela.

## Achados

- Gerir remédio é uma das tarefas mais afetadas por declínio cognitivo; ~49% das pessoas com comprometimento cognitivo leve relatam dificuldade de lembrar de tomar a medicação ([PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC10936698)).
- Apps para esse público priorizam simplicidade, padrões familiares e personalização para reduzir carga cognitiva ([Univ. Arizona](https://experts.arizona.edu/en/publications/developing-a-mobile-health-medication-self-management-system-for-/)).
- Estudo de usabilidade de app minimalista para idosos: estilo parcialmente plano, cores restritas de alto contraste, tipografia consistente, muito espaço em branco; ícones decorativos e funções aninhadas atrapalham a atenção ([HRMARS](https://hrmars.com/papers_submitted/28842/a-mixed-methods-usability-validation-of-an-elderly-centric-medication-reminder-app.pdf)).
- Há pouca diretriz empírica validada para esse público: tratar como hipótese e validar com o próprio usuário.
- Material 3: alvo de toque mínimo 48x48dp, com 8dp ou mais entre alvos, mesmo em layout denso ([M3 Foundations](https://m3.material.io/foundations/designing/structure), [Toolbars](https://m3.material.io/components/toolbars/guidelines)). Barra de navegação e barra de ferramentas inferior não aparecem juntas.

## Padrões de apps do mercado (só recursos, via lojas)

- Medisafe: lembrete de recompra, contagem de estoque no cadastro, imagem do comprimido (forma e cor) ao lado do nome.
- MyTherapy: aviso antes de acabar o remédio; usuários pedem imagem do comprimido para identificar.
- Pill Reminder Kit: aviso de dose repetida cedo demais.

## Consequências para o Remeder

1. Tela inicial única: "o que tomar agora" e "o que está atrasado".
2. Um botão grande por dose: Tomei.
3. Cor nunca é o único sinal: sempre ícone e texto.
4. Identificar remédio por foto/forma/cor, não só nome.
5. Uma tarefa por tela, sem menus aninhados.
6. Confirmação clara e desfazer, em vez de diálogos de "tem certeza?".
