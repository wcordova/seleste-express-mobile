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

La API local tiene que estar en marcha (`php spark serve` en el puerto 8080).

Simulador de iOS (localhost llega a tu Mac):

```bash
cd "/Users/waltercordova/Documents/Desarrollo Creativo/SelesteExpress/seleste_express_mobile"
flutter run --flavor dev --dart-define-from-file=env/dev.json
```

Emulador de Android: el host de la Mac se ve como `10.0.2.2`, no como localhost.

```bash
flutter run --flavor dev --dart-define-from-file=env/dev-android.json
```

Producción: edita `env/prod.json` con el host HTTPS real y corre `--flavor prod --dart-define-from-file=env/prod.json`. El flavor `prod` no permite HTTP en Android.

## Desde VS Code

1. Instala la extensión **Flutter** (incluye Dart).
2. Abre la carpeta de la app: `/Users/waltercordova/Documents/Desarrollo Creativo/SelesteExpress/seleste_express_mobile`. Es la que tiene el `pubspec.yaml`.
3. Deja la API corriendo (`php spark serve` en el puerto 8080).
4. En la barra de estado, elige el dispositivo:
   - iOS: un simulador (si no aparece, ábrelo una vez desde Xcode).
   - Android: un emulador ya iniciado, o créalo en Device Manager.
5. Ve a **Run and Debug** y elige:
   - **Seleste Dev (iOS)** si el destino es el simulador. Usa `http://localhost:8080`.
   - **Seleste Dev (Android)** si el destino es el emulador. Usa `http://10.0.2.2:8080`.
6. Pulsa F5.

La primera vez en iOS, VS Code puede pedir el equipo de firma en Xcode. Ábrelo con el proyecto `ios/Runner.xcworkspace` si CocoaPods ya generó ese archivo, o `ios/Runner.xcodeproj`, y elige tu team en Signing. El flavor `dev` instala la app como **Seleste Dev**.

## Flavors

| Flavor | App | URL |
|---|---|---|
| `dev` | Seleste Dev | `env/dev.json` en iOS, `env/dev-android.json` en el emulador |
| `prod` | Seleste Express | `env/prod.json` |
