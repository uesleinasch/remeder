# Instalação e versão do APK

## Antes de gerar

- [ ] A chave de release está em `~/.android/remeder-release.jks` e `~/.android/remeder-key.properties` (ver `docs/fluxo-git.md`). Sem ela o APK sai sem assinatura.
- [ ] `production` atualizada: `git switch production && git pull --ff-only`.
- [ ] Número da versão subiu: em `pubspec.yaml`, `version: X.Y.Z+N` com `N` maior que o da versão instalada (o Android recusa versionCode menor).
- [ ] `flutter analyze` limpo e `timeout 550 flutter test --timeout 60s` verde.

## Gerar

```sh
flutter build apk --release
$ANDROID_HOME/build-tools/<versão>/apksigner verify --print-certs build/app/outputs/flutter-apk/app-release.apk
```

- [ ] O certificado é `CN=Remeder`, SHA-256 `8c:f5:6e:92:90:a5:e8:3d:6d:c7:62:e6:0c:47:b4:c8:10:95:90:a8:86:8c:19:95:8f:81:aa:f1:96:8a:a1:92`.

## Instalar por cima (celular que já tem o Remeder)

```sh
adb devices
adb -s <serial> install -r build/app/outputs/flutter-apk/app-release.apk
adb -s <serial> shell dumpsys package br.com.remeder.remeder | grep -E 'versionCode|firstInstallTime|lastUpdateTime'
```

- [ ] `Success`, `versionCode` novo, `firstInstallTime` igual ao de antes e `lastUpdateTime` de agora: foi atualização, os dados ficaram.
- [ ] `INSTALL_FAILED_UPDATE_INCOMPATIBLE` (outra chave) ou `INSTALL_FAILED_VERSION_DOWNGRADE`: **não desinstale**. Desinstalar apaga os dados. Corrija a chave ou o número da versão; se for mesmo preciso desinstalar, faça antes o backup no app (Ajustes → Backup dos dados) e confira onde o arquivo foi salvo.

## Primeira instalação (celular novo ou sem o app)

- [ ] Instalar com `adb install` ou abrindo o APK no celular (permitir "instalar apps desconhecidos" para o app usado).
- [ ] Abrir o Remeder e ativar as quatro permissões (T15): notificações, alarme no horário exato, sem limite de bateria, mostrar sobre outros apps.
- [ ] Se havia dados em outro celular: Ajustes → Backup dos dados → Restaurar backup → escolher o arquivo (Downloads ou Drive) → Restaurar. As fotos dos remédios não vêm no backup.

## Conferência no celular

- [ ] Ícone (relógio e cápsula) e nome "Remeder" no launcher.
- [ ] Hoje mostra as doses do dia; Remédios mostra estoque e dias que faltam.
- [ ] Um lembrete de teste: um horário daqui a 2 minutos chega como notificação com "Tomei" e "Adiar 15 min".
- [ ] Com dose atrasada e o alerta ligado em Ajustes, o botão flutuante aparece sobre outros apps.
- [ ] Ajustes → Backup dos dados → Fazer backup agora salva o arquivo e atualiza a data.

## Depois

- [ ] Tag e PR para `main` como em `docs/fluxo-git.md` (Versão). A tag gera a Release no GitHub com o APK assinado (`release.yml`); o APK da Release instala por cima do gerado aqui, pois a chave é a mesma.
