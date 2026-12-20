# Fluxo git

Mesmo fluxo do Pamis (crafytask).

## Branches fixas

| Branch | Papel |
| --- | --- |
| `production` | branch **padrão**. Todo trabalho sai dela e volta para ela por PR (squash). |
| `main` | **espelho estável**: só recebe PR `production` → `main` (merge commit) depois de uma versão. Quem faz esse merge é o usuário. |

Nunca se commita direto em nenhuma das duas (o hook `pre-commit` recusa e as regras do GitHub exigem PR).

## Branches de trabalho

[Conventional Branch](https://conventionalbranch.org): `feature/`, `bugfix/`, `hotfix/`, `chore/` +
descrição em minúsculas, números e hífens (ex.: `feature/t6-horarios`); `release/vX.Y.Z` para
preparar uma versão. Aliases `feat/` e `fix/` também valem.

## Commits

[Conventional Commits 1.0.0](https://www.conventionalcommits.org/pt-br/v1.0.0/):
`<tipo>(escopo)!: descrição` no imperativo, minúscula, sem ponto final. Tipos: `feat`, `fix`,
`perf`, `refactor`, `docs`, `test`, `build`, `ci`, `style`, `chore`, `revert`.

Sem trailer de coautoria de IA (`Co-Authored-By: Claude…`) nem "Generated with Claude Code" em
commit ou descrição de PR: o squash copia a descrição para o commit.

## Fluxo de uma task

```sh
git switch production && git pull --ff-only
git switch -c feature/<descricao>
# commits granulares
git push -u origin feature/<descricao>
gh pr create --base production --title "feat(escopo): descrição" --body "..."
gh pr checks --watch
gh pr merge --squash --delete-branch
```

O título do PR vira o commit em `production`.

## Checagens

| Onde | O quê |
| --- | --- |
| `.githooks/pre-commit` | não deixa commitar em `production`/`main`; valida o nome da branch |
| `.githooks/commit-msg` | Conventional Commits; recusa coautoria e assinatura de IA |
| `.githooks/pre-push` | nome da branch e coautoria de IA nos commits enviados |
| `ci.yml` (`test`) | `flutter analyze` e `flutter test` (goldens incluídos) |
| `pr-checks.yml` | origem × destino, título do PR, coautoria de IA |

Num clone novo, ative os hooks: `git config core.hooksPath .githooks`.

## Versão

```sh
git switch production && git pull --ff-only
git tag -a vX.Y.Z -m "vX.Y.Z" && git push origin vX.Y.Z
gh pr create --base main --head production --title "chore(release): leva vX.Y.Z para main" --body "..."
# parar aqui: o usuário aprova e faz o merge para main
```

O push da tag `vX.Y.Z` dispara `release.yml`: confere que a tag bate com `version:` do
`pubspec.yaml`, compila e assina o APK com a chave dos Secrets (`REMEDER_KEYSTORE_B64` e
`REMEDER_KEY_PASSWORD`, cópia de `~/.android`), confere o certificado e cria a Release no GitHub com
`remeder-vX.Y.Z.apk`.

O APK de release é assinado com a chave `~/.android/remeder-release.jks`, cujas senhas ficam em
`~/.android/remeder-key.properties`, as duas fora do repo e com cópia guardada pelo usuário. Sem
elas o `flutter build apk --release` sai sem assinatura e não instala; com outra chave, o Android
recusa instalar por cima. Cada versão sobe o número depois do `+` em `version:` do `pubspec.yaml`
(versionCode).
