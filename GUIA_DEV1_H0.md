# Dev 1 · Guía para el hito H0 (Live API viva)

Meta de esta noche: desde el celular, **la IA te ve, te escucha, te responde por voz y llama una tool**. Nada más.

## Archivos de este paquete

Cópialos tal cual dentro de `argos-application` (en tu rama `feature/live`):

```
lib/services/live/audio_input.dart       micrófono → PCM 16 kHz
lib/services/live/audio_output.dart      voz del modelo (flutter_soloud) + "¡PARA!" pregrabado
lib/services/live/video_input.dart       cámara trasera → 1 JPEG por segundo
lib/services/live/argos_live_config.dart modelo, instrucción del sistema y las 4 tools
lib/services/live/live_service.dart      el corazón: sesión Live, tools, alertas
lib/services/live/live_api_client.dart   llamadas al backend (dio)
lib/services/live/vigia_service.dart     vigía: cuadros → /v1/vigia/frame
lib/dev/live_debug_main.dart             pantalla de prueba (no toca lib/main.dart)
assets/audio/                            aquí va para.mp3 (lo grabas tú)
```

## 1. Firebase (en el navegador, ~10 min)

1. Entra a https://console.firebase.google.com → **Crear proyecto** → nombre `argos-castor` → Analytics desactivado.
2. En el menú: **AI Logic** → **Comenzar** → elige **Gemini Developer API** → **Habilitar API**. No pide tarjeta.

## 2. Herramientas en tu laptop (una sola vez)

```bash
npm install -g firebase-tools        # necesita Node.js
firebase login
dart pub global activate flutterfire_cli
```

## 3. Conectar la app con Firebase

Dentro de la carpeta `argos-application`:

```bash
flutterfire configure --project=argos-castor
```

- Marca **android** (e iOS si quieren), y confirma el paquete `com.castor.argos_application`.
- Crea `lib/firebase_options.dart` y `android/app/google-services.json`.
- Si el repo es **público**, no subas esos archivos: cualquiera podría gastar su cuota.

## 4. pubspec.yaml

En `dependencies` (dio y provider ya están):

```yaml
  firebase_core: ^5.1.0
  firebase_ai: ^5.2.0
  camera: ^0.12.0+1
  record: ^6.2.0
  flutter_soloud: ^4.0.4
```

En `flutter:`:

```yaml
  assets:
    - assets/audio/
```

Luego `flutter pub get`. Si se queja de la versión de Flutter o Dart: `flutter upgrade`.

## 5. Android

`android/app/src/main/AndroidManifest.xml`, antes de `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS"/>
```

`android/app/build.gradle.kts` (o `build.gradle`), en `defaultConfig`:

```kotlin
minSdk = 24
```

## 6. El "¡PARA!"

Graba tu voz diciendo "¡Para! ¡Detente!" con el celular, conviértelo a mp3 y guárdalo como `assets/audio/para.mp3`. Si falta, la app sigue funcionando (pantalla roja + vibración), solo que sin ese sonido.

## 7. Probar (H0)

Celular Android conectado por USB con depuración activada:

```bash
flutter run -t lib/dev/live_debug_main.dart
```

Checklist:
- [ ] Acepta permisos de cámara y micrófono; se ve la vista previa.
- [ ] Toca **Iniciar Modo en Vivo** → estado `enVivo` y en el log "Conectado a …".
- [ ] Di: "Hola Argos, ¿qué ves?" → responde por voz describiendo lo que enfoca la cámara.
- [ ] Di: "¿Qué dice la norma sobre los tomacorrientes?" → en el log aparece `TOOL consultar_norma` y la IA dice que es una prueba.
- [ ] Acerca la mano a un cable o tomacorriente (desconectado) y di "voy a tocar el cable" → idealmente `TOOL lanzar_alerta` y pantalla roja.
- [ ] Usa audífonos o baja el volumen si la IA se interrumpe sola (eco).

**Si el modelo da error al conectar**, prueba el otro modelo:

```bash
flutter run -t lib/dev/live_debug_main.dart --dart-define=GEMINI_LIVE_MODEL=gemini-2.5-flash-native-audio-preview-12-2025
```

## 8. Cuando el backend esté en ngrok (mañana)

```bash
flutter run -t lib/dev/live_debug_main.dart \
  --dart-define=API_BASE_URL=https://xxxx.ngrok-free.app \
  --dart-define=ARGOS_API_KEY=la-clave-del-equipo
```

Con eso las tools van al backend real y el vigía se enciende solo.

## Para Dev 4

Solo necesita esto de `LiveService`:
- `estado` (`desconectado`, `conectando`, `enVivo`, `error`) y `error`
- `camara` → `CameraPreview(live.camara!)`
- `transcripcionArgos` (panel de instrucción) y `transcripcionUsuario`
- `alertas` (stream) → muestra la capa roja "¡PARA!"
- `iniciar()`, `detener()`
- Es un `ChangeNotifier`: se puede usar con `provider`.
