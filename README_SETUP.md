# EstufaMonitor — guia de configuração

Este diretório contém o **código-fonte Dart completo** (`lib/`) e o
`pubspec.yaml` do app, escritos manualmente porque o Flutter SDK não está
instalado nesta máquina (não foi possível rodar `flutter create`,
`flutter pub get` ou `flutter analyze` para gerar/validar o projeto aqui).
Os passos abaixo completam a configuração na sua máquina, onde o Flutter
estiver instalado.

## 1. Instalar o Flutter (se ainda não tiver)

https://docs.flutter.dev/get-started/install — depois confirme com:

```
flutter doctor
```

## 2. Gerar o esqueleto nativo do projeto

Dentro desta pasta (`estufa_monitor/`), rode (apenas Android, conforme
decidido):

```
flutter create --platforms=android --org com.tcc --project-name estufa_monitor .
```

Isso cria `android/`, `.gitignore`, `analysis_options.yaml` etc. **sem**
sobrescrever `lib/` nem `pubspec.yaml`, pois eles já existem — o comando
detecta os arquivos existentes e só preenche o que falta. Se ele pedir
confirmação para sobrescrever `pubspec.yaml`, **responda não** (ou rode em
uma pasta vazia e copie `lib/` e `pubspec.yaml` por cima depois).

## 3. Adicionar as permissões de BLE no Android

Abra `android/app/src/main/AndroidManifest.xml` e cole o conteúdo de
[`ANDROID_MANIFEST_SNIPPET.xml`](ANDROID_MANIFEST_SNIPPET.xml) dentro da tag
`<manifest>`, antes de `<application>` — incluindo o namespace `xmlns:tools`
indicado no topo do snippet.

## 4. Ajustar o `minSdkVersion`

Em `android/app/build.gradle` (ou `build.gradle.kts`), garanta:

```
minSdkVersion 21   // ou minSdk = 21, no formato Kotlin DSL
```

(`flutter_blue_plus` requer no mínimo API 21.)

## 5. Instalar as dependências

```
flutter pub get
```

## 6. Rodar

Com um celular Android em modo desenvolvedor conectado (ou emulador — BLE
real só funciona em dispositivo físico, mas o **modo simulado** funciona
normalmente no emulador):

```
flutter run
```

## 7. Sobre o arquivo de teste padrão

O `flutter create` gera `test/widget_test.dart` referenciando um app de
contador que não existe mais neste projeto. Apague esse arquivo ou
substitua-o por um teste próprio — não escrevi testes automatizados aqui
porque testar a camada BLE/SQLite exige mocks de plugin nativo, fora do
escopo pedido.

---

## O que já está implementado em `lib/`

- **Modo simulado** (`services/mock_sensor_data_source.dart`): gera leituras
  falsas a cada 10 s (mesmo intervalo padrão do firmware descrito no TCC),
  incluindo picos ocasionais fora da faixa para demonstrar os alertas. É o
  modo padrão ao abrir o app pela primeira vez.
- **Modo BLE real** (`services/ble_sensor_data_source.dart`): cliente GATT
  via `flutter_blue_plus`, usando os UUIDs padrão do **Environmental Sensing
  Service** do Bluetooth SIG (0x181A / 0x2A6E / 0x2A6F / 0x2A6D) — os
  mesmos mencionados na seção 2.5.1 do TCC. **Se o seu firmware ESP32 usar
  UUIDs customizados**, ajuste as constantes em `core/ble/ble_uuids.dart`.
- **Telas**: Escaneamento (com indicador de RSSI), Monitoramento em tempo
  real (cards com destaque de alerta), Histórico (gráfico por variável +
  lista, persistido em SQLite) e Configurações (troca de modo + limiares de
  alerta editáveis).
- **Notificações locais** sonoras/visuais quando um limiar é ultrapassado
  (com cooldown de 5 min para não repetir a cada ciclo).

## Trocando os UUIDs para o firmware real

Depois de flashar o ESP32 com o firmware descrito no TCC (seção 3.5),
confirme os UUIDs de serviço/característica usados e atualize
`lib/core/ble/ble_uuids.dart` caso não sejam os UUIDs padrão do Environmental
Sensing Service. O formato binário esperado por característica também está
documentado nesse arquivo (`EssCodec`), e deve bater com o que o firmware
escreve nos atributos GATT.
