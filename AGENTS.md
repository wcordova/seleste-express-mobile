# seleste_express_mobile

App móvil (Android e iOS) de Seleste Express para crear órdenes desde el teléfono. Consume la API `/api/v1` del backend CodeIgniter en `../seleste-express`. La guía de uso está en `README.md`.

> Las reglas personales viven en `~/.claude/CLAUDE.md` (Claude Code) y en las
> User Rules de Cursor. Este archivo solo contiene lo **específico de este repo**
> más el perfil aplicado: **work-flutter**.

## Stack

- Stack detectado: flutter
- Dart SDK `^3.11.3`, Material 3.
- `flutter_riverpod` 2.6 **sin generación de código** (`Provider`, `FutureProvider.family`, `AsyncNotifier`, `StateProvider`).
- `go_router` 14, `dio` 5, `flutter_secure_storage` (token), `shared_preferences` (clientes recientes).
- `printing` + `share_plus` + `path_provider` para ver y compartir el PDF de la orden.
- Lints: `flutter_lints`.

## Estructura

- `lib/main.dart`, `lib/app.dart`: arranque y `MaterialApp.router`.
- `lib/core/`: compartido.
  - `api/api_client.dart` y `api/api_exception.dart`: cliente Dio y errores de la API. `page_result.dart` para listas paginadas.
  - `providers.dart`: `apiClientProvider` (Dio + token Bearer + 401), `tokenStoreProvider`, `listasVersionProvider`.
  - `router/app_router.dart`: rutas y redirects de sesión.
  - `json.dart`: helpers `asInt`, `asDouble`, `asString`… para parsear JSON a mano.
  - `env.dart`: configuración leída de `--dart-define-from-file`.
  - `sesion_puerta.dart`: puente para cerrar sesión ante un 401.
  - `widgets/`: `app_shell.dart`, `error_view.dart`. `theme.dart`, `mensajes.dart`.
- `lib/features/<feature>/{data,domain,presentation}`: `auth`, `home`, `clientes`, `ordenes`, `embarques`, `catalogos`.
- `env/`: `dev.json` (iOS), `dev-android.json` (Android, host `10.0.2.2`), `prod.json`.
- `test/`: unit tests (`api_exception_test.dart`, `peso_volumetrico_test.dart`).

## Comandos

- Build: `flutter pub get`
- Tests: `flutter test`
- Análisis: `flutter analyze`
- API local (en `../seleste-express`): `php spark serve --host 127.0.0.1 --port 8080`
- Run iOS: `flutter run -d "iPhone 17" --flavor dev --dart-define-from-file=env/dev.json`
- Run Android: `flutter run -d emulator-5554 --flavor dev --dart-define-from-file=env/dev-android.json`
- Siempre pasar `-d` y el `env/*.json` que corresponde al dispositivo.

## Decisiones de arquitectura

- Modelos escritos a mano con `fromJson`/`toJson` usando los helpers de `core/json.dart`. **No** introducir `json_serializable`, `freezed` ni `build_runner`.
- Cada feature expone su API como `Provider` (`clientesApiProvider`, `authApiProvider`…) que usa `apiClientProvider`; los widgets nunca usan Dio directo.
- Sesión: `sesionProvider` (`AsyncNotifier<Sesion?>`). Un 401 dispara `sesionPuertaProvider.alExpirar` y el router redirige al login.
- Refresco de listas: tras crear/editar/completar se incrementa `listasVersionProvider` y/o se hace `ref.invalidate(...)` del provider del detalle.
- La orden se arma en un wizard de tres pasos (`wizard_controller.dart`, `AutoDisposeFamilyAsyncNotifier`) y se guarda como iniciada al salir del primer paso.
- Permisos por rol: rol 4 solo ve embarques abiertos; rol 1 puede crear, editar y cerrar embarques.

## Glosario del dominio

- **Orden / guía**: envío de un cliente; `estado` 0 iniciada, 1 completada, 9 cancelada.
- **Origen / destino**: cliente remitente (GT) y destinatario (US).
- **Ítem**: línea de la orden con tipo de producto, tarifa, peso y peso volumétrico.
- **Peso volumétrico**: peso calculado por dimensiones (`ordenes/domain/peso.dart`).
- **Embarque**: agrupación de órdenes que viajan juntas; `estado` 0 abierto, otro valor cerrado.
- **Catálogos**: ciudades y tipos de producto, cargados al entrar.

---

## Perfil: work-flutter (trabajo, Flutter/Dart)

Aplica igual en Claude y en Cursor. Responder y comentar en español.

### Stack

- Flutter estable + Dart 3 (null safety, records, pattern matching).
- Antes de escribir código, revisar `pubspec.yaml` y **respetar las versiones y paquetes que ya usa el proyecto**. No agregar dependencias nuevas sin acuerdo.
- No mezclar APIs de versiones mayores distintas de un paquete (ej. Riverpod 2 vs 3, go_router con API vieja vs nueva).

### Skills a usar

Las skills están instaladas globalmente en `~/.claude/skills`. Usarlas cuando aplique, sin esperar a que se nombren:

- Nueva feature o refactor de capas → `flutter-apply-architecture-best-practices`.
- Rutas, redirects o deep links → `flutter-setup-declarative-routing`.
- Modelos que vienen de la API → `flutter-implement-json-serialization` (adaptado al patrón de parseo que ya use el proyecto).
- Overflow, constraints, teclado tapando contenido → `flutter-fix-layout-issues`.
- Pantallas que deben verse bien en teléfono y tablet → `flutter-build-responsive-layout`.
- Tests de widgets → `flutter-add-widget-test`; tests de lógica pura → `dart-add-unit-test`.
- Excepciones en tiempo de ejecución → `dart-fix-runtime-errors`.
- Conflictos de versiones en `pubspec` → `dart-resolve-package-conflicts`.
- **Después de cada cambio** → `dart-run-static-analysis` (`flutter analyze` sin issues nuevos).

Ignorar de las skills lo que contradiga este perfil o el código existente (ej. `package:http` si el proyecto usa Dio).

### Arquitectura

- Organización por feature: `lib/features/<feature>/{data,domain,presentation}` y lo compartido en `lib/core/`.
- `domain`: modelos inmutables y lógica pura, sin imports de Flutter ni de Dio.
- `data`: acceso a API/almacenamiento; traduce errores HTTP a excepciones propias del proyecto.
- `presentation`: pantallas y controllers/providers. Sin llamadas HTTP directas desde widgets.
- Un archivo, una responsabilidad. Extraer widgets privados o archivos nuevos antes que pantallas de cientos de líneas.

### Estado (Riverpod)

- Seguir el estilo que ya use el proyecto (con o sin generación de código). No introducir `riverpod_generator`, `freezed` ni `build_runner` sin acuerdo.
- `Provider` para dependencias (clientes API, stores), `FutureProvider`/`AsyncNotifier` para datos async, `autoDispose` y `family` cuando el estado depende de un parámetro o de una pantalla.
- `ref.watch` en `build`, `ref.read` en callbacks. Nunca `ref.read` dentro de `build` para obtener estado que debe reaccionar.
- Exponer `AsyncValue` y renderizar con `.when(data:, loading:, error:)`; los errores muestran una vista con reintento (`ref.invalidate`).
- Tras crear/editar/borrar, invalidar o refrescar los providers afectados en lugar de mutar listas a mano.

### Navegación (go_router)

- Rutas centralizadas en el router del proyecto; no usar `Navigator.push` con rutas sueltas.
- Redirecciones de sesión (login/logout/401) en `redirect` del router, no en cada pantalla.
- `context.go` para cambiar de sección, `context.push` cuando se espera volver (y recibir resultado).

### HTTP / API

- Un único cliente HTTP configurado (base URL, timeouts, headers, token) inyectado por provider.
- Token en `flutter_secure_storage`, nunca en `shared_preferences` ni en logs.
- 401 → cerrar sesión de forma centralizada. Errores de red/servidor → mensaje entendible para el usuario, no el stacktrace.
- Configuración por entorno con `--dart-define-from-file`; no hardcodear URLs ni credenciales.

### Widgets y UI

- Material 3 con el `ThemeData` del proyecto; colores y textos desde `Theme.of(context)`, no valores sueltos.
- Constructores `const` siempre que se pueda; `Key` en listas dinámicas.
- Formularios con `Form` + `TextFormField` + `validator`; validar también en el backend.
- Revisar `mounted`/`context.mounted` antes de usar `context` después de un `await`.
- Probar con teclado abierto y pantallas pequeñas (scroll, `SafeArea`).

### Dart

- Seguir `analysis_options.yaml` (`flutter_lints`); no silenciar lints con `// ignore` sin justificar.
- Tipos explícitos en APIs públicas; evitar `dynamic` salvo al parsear JSON.
- No capturar excepciones para ignorarlas (`catch (_) {}` vacío).
- `final` por defecto; clases de modelo inmutables con `copyWith` cuando haga falta.

### Tests

- `flutter test` debe pasar antes de dar una tarea por terminada.
- Lógica pura (cálculos, parseo) con unit tests; pantallas críticas con widget tests sobreescribiendo providers (`ProviderScope(overrides: ...)`), sin llamar a la API real.
- Mínimo por caso de uso: happy path + 1 caso de error.

### Plataformas

- Android e iOS. Cambios en `android/` o `ios/` (permisos, flavors, firma) solo con acuerdo y explicando el impacto.
- No subir versión de `minSdk`, deployment target de iOS ni Gradle/AGP "de paso".
