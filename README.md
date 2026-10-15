# Seleste Express móvil

App Flutter (Android e iOS) de la fase 2. Habla con la API `/api/v1` del backend CodeIgniter.

## Qué incluye

- Login y logout. El token queda en el almacenamiento seguro del teléfono. Si el servidor responde 401, la sesión se cierra.
- Inicio con accesos a nueva orden, órdenes iniciadas, clientes y embarques.
- Clientes: búsqueda, ficha, alta y edición. Los últimos elegidos quedan a mano para la orden.
- Orden en tres pasos: origen GT y destino US, ítems (tarifa, peso y peso volumétrico) y resumen. Se guarda como iniciada al salir del primer paso.
- Lista de órdenes, detalle, completar, cancelar y PDF para ver o compartir.
- Embarques: el rol 4 solo ve los abiertos. El rol 1 puede crear, editar y cerrar.
- Catálogos de ciudades y tipos de producto se cargan al entrar.

## Correrla

### 1. Levantar la API

En otra terminal, y siempre con `--host 127.0.0.1`:

```bash
cd "/Users/waltercordova/Documents/Desarrollo Creativo/SelesteExpress/seleste-express"
php spark serve --host 127.0.0.1 --port 8080
```

Sin `--host`, PHP escucha solo en `[::1]` (IPv6) y el emulador de Android responde "No hay conexión con el servidor". Si el puerto está ocupado por un servidor viejo, ciérralo antes:

```bash
lsof -nP -iTCP:8080 -sTCP:LISTEN   # debe decir 127.0.0.1:8080
```

### 2. Encender el dispositivo

- iOS: abre el simulador desde Xcode (**Xcode → Open Developer Tool → Simulator**).
- Android: en Android Studio, **View → Tool Windows → Device Manager** y ▶ en el emulador.

```bash
flutter devices
```

### 3. Correr la app

Pasa siempre el dispositivo con `-d`. Si hay más de uno encendido, Flutter pregunta cuál usar y es fácil mezclar el archivo `env` equivocado.

Simulador de iOS (localhost llega a tu Mac):

```bash
cd "/Users/waltercordova/Documents/Desarrollo Creativo/SelesteExpress/seleste_express_mobile"
flutter run -d "iPhone 17" --flavor dev --dart-define-from-file=env/dev.json
```

Emulador de Android: el host de la Mac se ve como `10.0.2.2`, no como localhost.

```bash
flutter run -d emulator-5554 --flavor dev --dart-define-from-file=env/dev-android.json
```

Usa el nombre o id que muestre `flutter devices`.

En iOS, `Target native_assets required define SdkRoot but it was not provided` es solo un aviso; la app arranca igual.

Producción: edita `env/prod.json` con el host HTTPS real y corre `--flavor prod --dart-define-from-file=env/prod.json`. El flavor `prod` no permite HTTP en Android.

### Si algo deja de compilar

```bash
flutter clean
flutter pub get
cd ios && rm -rf Pods Podfile.lock && pod install && cd ..
```

## Ajustes por versiones (Flutter 3.41.5, Dart 3.11.3, Xcode 27)

Estos cambios ya están aplicados. Se pueden revertir al actualizar Flutter (`flutter upgrade`) a una versión con Dart 3.12 o superior.

| Dónde | Ajuste | Por qué |
|---|---|---|
| `pubspec.yaml` | `dependency_overrides: image: 4.10.2` | `image` 4.11.0 usa `ZLibDecoder.decodeLazy`, que no existe en `archive` 4.0.9. `printing` 5.14 (vía `pdf` 3.12) no deja subir `archive`, y `printing` 5.15 pide Dart 3.12. Al actualizar Flutter: quitar el override y subir `printing` a `^5.15.1`. |
| `ios/Podfile` | `platform :ios, '15.0'` y `IPHONEOS_DEPLOYMENT_TARGET = 15.0` en `post_install` | Xcode 27 no acepta un mínimo menor a iOS 15. |
| `ios/Runner.xcodeproj` | `IPHONEOS_DEPLOYMENT_TARGET = 15.0` en todas las configuraciones | Mismo motivo. |
| `ios/Flutter/Debug.xcconfig` | `EXCLUDED_ARCHS[sdk=iphonesimulator*] = i386 x86_64` | Flutter 3.41.5 corre `lipo -verify_arch arm64 x86_64` y el `lipo` de Xcode 27 solo acepta una arquitectura. El simulador en Apple Silicon solo necesita `arm64`. |

## Desde VS Code

1. Instala la extensión **Flutter** (incluye Dart).
2. Abre la carpeta de la app: `/Users/waltercordova/Documents/Desarrollo Creativo/SelesteExpress/seleste_express_mobile`. Es la que tiene el `pubspec.yaml`.
3. Deja la API corriendo (`php spark serve --host 127.0.0.1 --port 8080`).
4. En la barra de estado, elige el dispositivo:
   - iOS: un simulador (si no aparece, ábrelo una vez desde Xcode).
   - Android: un emulador ya iniciado, o créalo en Device Manager.
5. Ve a **Run and Debug** y elige:
   - **Seleste Dev (iOS)** si el destino es el simulador. Usa `http://localhost:8080`.
   - **Seleste Dev (Android)** si el destino es el emulador. Usa `http://10.0.2.2:8080`.
6. Pulsa F5.

La primera vez en iOS, VS Code puede pedir el equipo de firma en Xcode. Abre siempre `ios/Runner.xcworkspace` (no el `.xcodeproj`, que no incluye los Pods):

```bash
open ios/Runner.xcworkspace
```

Elige tu team en **Signing & Capabilities**. El flavor `dev` instala la app como **Seleste Dev**.

## Flavors

| Flavor | App | URL |
|---|---|---|
| `dev` | Seleste Dev | `env/dev.json` en iOS, `env/dev-android.json` en el emulador |
| `prod` | Seleste Express | `env/prod.json` |
